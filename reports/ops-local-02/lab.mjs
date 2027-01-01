import { execFile } from 'node:child_process';
import { generateKeyPairSync, randomBytes } from 'node:crypto';
import { lstatSync, readFileSync, realpathSync } from 'node:fs';
import { createServer } from 'node:https';
import { tmpdir } from 'node:os';
import { basename, dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StreamableHTTPServerTransport } from '@modelcontextprotocol/sdk/server/streamableHttp.js';
import { Provider } from 'oidc-provider';
import { z } from 'zod';

const SCOPE = 'fixture:read';
const READERS = new Set(['reader-a', 'reader-b', 'expiring-client']);
const TOOL = 'read_eax_probe';
const gateway = fileURLToPath(new URL('../ops-local-01/gateway.mjs', import.meta.url));
const tokenPath = '/oauth/token';
const revokePath = '/oauth/revoke';
const wellKnown = '/.well-known/oauth-protected-resource/mcp';
const SYNTHETIC = /^EAX-OPS-LOCAL-02 synthetic nonce [0-9a-f]{24}\r\n$/;

function enrollment(directory) {
  const staging = realpathSync.native(directory);
  if (dirname(staging).toLowerCase() !== realpathSync.native(tmpdir()).toLowerCase()
      || !/^eax-ops-02-[\w-]+$/.test(basename(staging))) throw new Error('Synthetic staging required.');
  const fixture = join(staging, 'enrolled', 'probe.txt');
  const stat = lstatSync(fixture, { bigint: true });
  if (realpathSync.native(fixture).toLowerCase() !== fixture.toLowerCase() || !stat.isFile()
      || stat.nlink !== 1n || stat.size > 100n
      || !SYNTHETIC.test(readFileSync(fixture, 'utf8'))) {
    throw new Error('Synthetic fixture required.');
  }
  return { fixture, argv: ['--permission', '--allow-fs-read=' + gateway, '--allow-fs-read=' + fixture,
    gateway, fixture, String(stat.dev), String(stat.ino), 'fixture'] };
}

function readFixture(enrolled, signal, audit) {
  const issue = (method, id, params) => JSON.stringify({ jsonrpc: '2.0', method, id, params });
  const input = [
    issue('initialize', 1, { protocolVersion: '2025-11-25' }),
    issue('notifications/initialized'),
    issue('tools/call', 2, { name: TOOL, arguments: {} }),
  ].join('\n') + '\n';
  return new Promise((resolve, reject) => {
    if (signal.aborted) return reject(new Error('Closed request.'));
    const proc = execFile(process.execPath, enrolled.argv, {
      windowsHide: true, encoding: 'utf8', timeout: 3500, maxBuffer: 36 * 1024, signal,
      env: { SystemRoot: process.env.SystemRoot ?? 'C:\\Windows' },
    }, (error, output) => {
      if (error) {
        if (signal.aborted) audit('backend_cancelled');
        reject(new Error('Enrolled fixture unavailable.'));
        return;
      }
      try {
        const reply = output.trim().split('\n').map(line => JSON.parse(line)).find(item => item.id === 2);
        const result = reply?.result;
        if (!result || result.structuredContent?.scope !== 'fixture'
            || !SYNTHETIC.test(result.structuredContent.text)
            || result.structuredContent.physical_path.toLowerCase() !== enrolled.fixture.toLowerCase()) {
          throw new Error();
        }
        // Recreate the text representation from the validated data rather than relay raw tool output.
        resolve({ structuredContent: result.structuredContent,
          content: [{ type: 'text', text: JSON.stringify(result.structuredContent) }] });
      } catch { reject(new Error('Enrolled fixture unavailable.')); }
    });
    audit('backend_started');
    proc.stdin.on('error', () => {});
    proc.stdin.end(input);
  });
}

function json(res, status, body, headers = {}) {
  if (res.headersSent || res.destroyed) return;
  res.writeHead(status, { 'Content-Type': 'application/json', 'Cache-Control': 'no-store', ...headers });
  res.end(JSON.stringify(body));
}

export async function startLab({ key, cert, directory, identities, port = 0, audit = () => {} }) {
  const enrolled = enrollment(directory);
  if (!key || !cert || Object.keys(identities).sort().join(',') !==
      'expiring-client,fixture-owner,other-client,reader-a,reader-b') throw new Error('Fixture identities required.');
  let origin;
  let resource;
  let provider;
  let closing;
  const server = createServer({ key, cert, requestTimeout: 7500, headersTimeout: 6000,
    maxHeaderSize: 8192, minVersion: 'TLSv1.2' }, (req, res) => {
    void handle(req, res).catch(() => {
      audit('request_failure');
      json(res, 500, { error: 'server_error' });
    });
  });

  async function handle(req, res) {
    if (!provider) return json(res, 503, { error: 'unavailable' });
    if (req.headers.host !== new URL(origin).host ||
        (req.headers.origin !== undefined && req.headers.origin !== origin)) {
      return json(res, 403, { error: 'origin_denied' });
    }
    if (req.url === wellKnown && req.method === 'GET') {
      return json(res, 200, { resource, authorization_servers: [origin],
        scopes_supported: [SCOPE], bearer_methods_supported: ['header'] });
    }
    if ((req.method === 'POST' && [tokenPath, revokePath].includes(req.url)) ||
        (req.method === 'GET' && '/.well-known/openid-configuration' === req.url)) {
      return provider.callback()(req, res);
    }
    if (req.url !== '/mcp') return json(res, 404, { error: 'not_found' });
    audit('mcp_request');
    const authorization = req.headers.authorization ?? '';
    const bearer = /^Bearer ([a-zA-Z0-9._~-]{16,1024})$/.exec(authorization);
    const access = bearer ? await provider.ClientCredentials.find(bearer[1]) : undefined;
    if (!access || access.isExpired || !access.exp || access.exp <= Math.floor(Date.now() / 1000)) {
      return json(res, 401, { error: 'invalid_token' },
        { 'WWW-Authenticate': 'Bearer resource_metadata="' + origin + wellKnown + '"' });
    }
    const audience = Array.isArray(access.aud) ? access.aud : [access.aud];
    if (!READERS.has(access.clientId) || audience.length !== 1 || audience[0] !== resource) {
      return json(res, 403, { error: 'access_denied' });
    }
    if (!(access.scope ?? '').split(' ').includes(SCOPE)) {
      return json(res, 403, { error: 'insufficient_scope' }, { 'WWW-Authenticate': 'Bearer scope="' + SCOPE + '"' });
    }
    if (req.method !== 'POST') return json(res, 405, { error: 'method_not_allowed' }, { Allow: 'POST' });
    audit('mcp_authorized_post');
    if (req.headers['mcp-session-id'] !== undefined) return json(res, 400, { error: 'stateless_endpoint' });
    const chunks = [];
    let total = 0;
    for await (const chunk of req) {
      total += chunk.length;
      if (total > 16384) return json(res, 413, { error: 'request_too_large' });
      chunks.push(chunk);
    }
    let body;
    try { body = JSON.parse(Buffer.concat(chunks).toString('utf8')); }
    catch { return json(res, 400, { error: 'invalid_json' }); }
    if (!body || typeof body !== 'object' || Array.isArray(body)) return json(res, 400, { error: 'invalid_request' });
    const control = new AbortController();
    const mcp = new McpServer({ name: 'eax-synthetic-read-only', version: '1.0.0' });
    const transport = new StreamableHTTPServerTransport({ sessionIdGenerator: undefined, enableJsonResponse: true });
    res.once('close', () => {
      control.abort();
      void mcp.close().catch(() => {});
    });
    mcp.registerTool(TOOL, {
      description: 'Read the enrolled synthetic EAX fixture.',
      inputSchema: z.strictObject({}),
      annotations: { readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false },
    }, async () => {
      try {
        const result = await readFixture(enrolled, control.signal, audit);
        const current = await provider.ClientCredentials.find(bearer[1]);
        if (control.signal.aborted || !current || current.isExpired
            || current.exp <= Math.floor(Date.now() / 1000)) throw new Error('Expired access.');
        return result;
      }
      catch { return { isError: true, content: [{ type: 'text', text: 'Fixture unavailable or denied.' }] }; }
    });
    await mcp.connect(transport);
    await transport.handleRequest(req, res, body);
  }

  await new Promise((resolve, reject) => {
    server.once('error', reject);
    server.listen(port, '127.0.0.1', resolve);
  });
  port = server.address().port;
  origin = 'https://127.0.0.1:' + port;
  resource = origin + '/mcp';
  const close = () => closing ??= new Promise(resolve => {
    server.close(resolve);
    server.closeAllConnections();
  });
  try {
    const jwk = generateKeyPairSync('rsa', { modulusLength: 2048 }).privateKey.export({ format: 'jwk' });
    provider = new Provider(origin, {
      clients: Object.entries(identities).map(([id, secret]) => ({
        client_id: id, client_secret: secret, grant_types: ['client_credentials'],
        token_endpoint_auth_method: 'client_secret_basic', response_types: [], redirect_uris: [],
      })),
      cookies: { keys: [randomBytes(32).toString('hex')] },
      jwks: { keys: [{ ...jwk, alg: 'RS256', use: 'sig', kid: randomBytes(12).toString('hex') }] },
      routes: { token: tokenPath, revocation: revokePath },
      features: {
        devInteractions: { enabled: false }, clientCredentials: { enabled: true },
        revocation: { enabled: true, allowedPolicy(_ctx, client, token) {
          return client.clientId === 'fixture-owner' || client.clientId === token.clientId;
        } },
        resourceIndicators: { enabled: true, async getResourceServerInfo(_ctx, indicator) {
          if (![resource, origin + '/other'].includes(indicator)) throw new Error('Invalid synthetic resource.');
          return { audience: indicator, scope: 'fixture:read fixture:other', accessTokenFormat: 'opaque' };
        } },
      },
      ttl: { ClientCredentials: (_ctx, token) => token.clientId === 'expiring-client' ? 1 : 180 },
    });
  } catch (error) { await close(); throw error; }
  return { origin, resource, port, tokenPath, revokePath, close };
}

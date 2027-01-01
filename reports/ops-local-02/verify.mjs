import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash, randomBytes } from 'node:crypto';
import { linkSync, lstatSync, mkdtempSync, mkdirSync, readFileSync, realpathSync, renameSync,
  symlinkSync, unlinkSync, writeFileSync } from 'node:fs';
import { request } from 'node:https';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { setTimeout as delay } from 'node:timers/promises';
import { startLab } from './lab.mjs';
import { codexRead } from './codex-read.mjs';

const openssl = process.argv[2];
assert(openssl && process.versions.node === '26.15.1' && process.platform === 'win32');
const dir = realpathSync.native(mkdtempSync(join(tmpdir(), 'eax-ops-02-')));
mkdirSync(join(dir, 'enrolled'));
const fixture = join(dir, 'enrolled', 'probe.txt');
const outside = join(dir, 'excluded.txt');
const sentinel = 'synthetic-excluded-sentinel';
const nonce = () => 'EAX-OPS-LOCAL-02 synthetic nonce ' + randomBytes(12).toString('hex') + '\r\n';
const keyFile = join(dir, 'tls.key');
const certFile = join(dir, 'tls.crt');
const caKeyFile = join(dir, 'ca.key');
const caFile = join(dir, 'ca.crt');
const requestFile = join(dir, 'tls.csr');
const extensions = join(dir, 'tls.ext');
writeFileSync(fixture, nonce(), { flag: 'wx' });
writeFileSync(outside, sentinel, { flag: 'wx' });
writeFileSync(extensions, 'basicConstraints=critical,CA:FALSE\nkeyUsage=critical,digitalSignature,keyEncipherment\n'
  + 'extendedKeyUsage=serverAuth\nsubjectAltName=IP:127.0.0.1\n', { flag: 'wx' });
const ssl = (...args) => execFileSync(openssl, args, { stdio: 'ignore' });
ssl('req', '-newkey', 'rsa:2048', '-sha256', '-x509', '-nodes', '-days', '1',
  '-subj', '/CN=EAX Synthetic CA', '-addext', 'basicConstraints=critical,CA:TRUE',
  '-addext', 'keyUsage=critical,keyCertSign,cRLSign', '-keyout', caKeyFile, '-out', caFile);
ssl('req', '-newkey', 'rsa:2048', '-nodes', '-subj', '/CN=EAX Synthetic Loopback',
  '-keyout', keyFile, '-out', requestFile);
ssl('x509', '-req', '-in', requestFile, '-CA', caFile, '-CAkey', caKeyFile,
  '-set_serial', '1', '-days', '1', '-sha256', '-extfile', extensions, '-out', certFile);
const cert = readFileSync(certFile);
const ca = readFileSync(caFile);
const key = readFileSync(keyFile);
const stat = lstatSync(fixture, { bigint: true });
const physical = [String(stat.dev), String(stat.ino)].join(':');
const ids = ['reader-a', 'reader-b', 'other-client', 'expiring-client', 'fixture-owner'];
const clients = Object.fromEntries(ids.map(id => [id, randomBytes(24).toString('hex')]));
const checks = [];
const secrets = [...Object.values(clients)];
const audit = [];
let lab;
let resolveInFlight;
let second;

function send(path, { method = 'GET', headers = {}, body, signal, trust = ca } = {}) {
  return new Promise((resolve, reject) => {
    const req = request(lab.origin + path, { method, headers, ca: trust, signal }, res => {
      let payload = '';
      res.setEncoding('utf8');
      res.on('data', s => { payload += s; });
      res.on('error', reject);
      res.on('end', () => resolve({ status: res.statusCode, headers: res.headers, payload }));
    });
    req.setTimeout(6000, () => req.destroy(new Error('Client timeout.')));
    req.on('error', reject);
    req.end(body);
  });
}
const basic = id => 'Basic ' + Buffer.from(id + ':' + clients[id]).toString('base64');
const bearer = token => token ? { Authorization: 'Bearer ' + token } : {};
const authForm = (path, id, form) => send(path, { method: 'POST',
  headers: { Authorization: basic(id), 'Content-Type': 'application/x-www-form-urlencoded' },
  body: new URLSearchParams(form).toString() });
async function token(id, audience = lab.resource, scope = 'fixture:read') {
  const reply = await authForm(lab.tokenPath, id, { grant_type: 'client_credentials', scope, resource: audience });
  assert.equal(reply.status, 200, reply.payload);
  const access = JSON.parse(reply.payload).access_token;
  assert.equal(typeof access, 'string');
  secrets.push(access);
  return access;
}
async function rpc(token, method, params = {}, headers = {}, signal) {
  const r = await send('/mcp', { method: 'POST', signal, headers: {
    ...bearer(token), Accept: 'application/json, text/event-stream', 'Content-Type': 'application/json',
    'MCP-Protocol-Version': '2025-11-25', ...headers },
    body: JSON.stringify({ jsonrpc: '2.0', id: 1, method, params }),
  });
  for (const s of [...secrets, sentinel]) assert(!r.payload.includes(s), 'Sensitive payload in MCP response.');
  return r;
}
const tool = (t, args = {}, headers = {}, signal) => rpc(t, 'tools/call',
  { name: 'read_eax_probe', arguments: args }, headers, signal);
function result(r) { assert.equal(r.status, 200, r.payload); return JSON.parse(r.payload).result; }
function checkFile(r) {
  const data = result(r).structuredContent;
  assert.equal(data.physical_identity, physical);
  assert.equal(data.physical_path.toLowerCase(), fixture.toLowerCase());
  assert.equal(data.sha256, createHash('sha256').update(readFileSync(fixture)).digest('hex'));
  return { identity: data.physical_identity, sha256: data.sha256 };
}
const failedTool = r => assert(r.status === 200 &&
  (JSON.parse(r.payload).error || JSON.parse(r.payload).result?.isError === true), r.payload);
const check = (name, test) => test().then(() => checks.push(name));
async function fixtureWithAlias(kind, t) {
  const saved = fixture + '.saved';
  renameSync(fixture, saved);
  try {
    if (kind === 'symlink') symlinkSync(outside, fixture, 'file');
    else linkSync(outside, fixture);
    failedTool(await tool(t));
  } finally { unlinkSync(fixture); renameSync(saved, fixture); }
}

try {
  lab = await startLab({ key, cert, directory: dir, identities: clients, audit: event => {
    audit.push(event);
    if (event === 'backend_started') resolveInFlight?.();
  }});
  if (process.argv.includes('--codex-only')) {
    const read = async () => {
      const bytes = readFileSync(fixture);
      return codexRead({ dir, resource: lab.resource, ca: caFile, bearer: await token('reader-a'),
        fixture, identity: physical, sha256: createHash('sha256').update(bytes).digest('hex'),
        nonce: bytes.toString().match(/[a-f0-9]{24}/)[0] });
    };
    const before = await read();
    writeFileSync(fixture, nonce(), { flag: 'r+' });
    const after = await read();
    assert.notEqual(before.sha256, after.sha256);
    console.log(JSON.stringify({ before, after }, null, 2));
  } else {
    const init = { protocolVersion: '2025-11-25', capabilities: {},
      clientInfo: { name: 'eax-proof-client', version: '1' } };
    await check('tls_without_fixture_ca_rejected', async () => {
      await assert.rejects(send('/.well-known/oauth-protected-resource/mcp', { trust: null }),
        error => /SELF_SIGNED|CERT|UNABLE_TO_VERIFY_LEAF/.test(error.code));
    });
    await check('metadata_resource_pin', async () => {
      const r = await send('/.well-known/oauth-protected-resource/mcp');
      assert.equal(r.status, 200);
      assert.equal(JSON.parse(r.payload).resource, lab.resource);
    });
    await check('missing_token', async () => assert.equal((await rpc(null, 'initialize', init)).status, 401));
    const a = await token('reader-a');
    const b = await token('reader-b');
    const wrongAud = await token('reader-a', lab.origin + '/other');
    const wrongId = await token('other-client');
    const wrongScope = await token('reader-a', lab.resource, 'fixture:other');
    const expires = await token('expiring-client');
    await check('invalid_client_credentials', async () => {
      const r = await send(lab.tokenPath, { method: 'POST',
        headers: { Authorization: 'Basic ' + Buffer.from('reader-a:deliberately-invalid').toString('base64'),
          'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({ grant_type: 'client_credentials', resource: lab.resource }).toString() });
      assert.equal(r.status, 401);
    });
    await check('wrong_audience', async () => assert.equal((await tool(wrongAud)).status, 403));
    await check('wrong_client', async () => assert.equal((await tool(wrongId)).status, 403));
    await check('wrong_scope', async () => assert.equal((await tool(wrongScope)).status, 403));
    await delay(2100);
    await check('expired_token', async () => assert.equal((await tool(expires)).status, 401));
    await check('invalid_origin', async () => assert.equal((await tool(a, {}, { Origin: 'https://example.invalid' })).status, 403));
    await check('direct_backend_and_stream_denied', async () => {
      assert.equal((await send('/backend', { headers: bearer(a) })).status, 404);
      assert.equal((await send('/mcp', { headers: bearer(a) })).status, 405);
    });
    await check('initialize_and_single_readonly_tool', async () => {
      assert.equal(result(await rpc(a, 'initialize', init)).protocolVersion, '2025-11-25');
      const tools = result(await rpc(b, 'tools/list')).tools;
      assert.deepEqual(tools.map(t => t.name), ['read_eax_probe']);
      assert.equal(tools[0].annotations.readOnlyHint, true);
    });
    const before = checkFile(await tool(a));
    writeFileSync(fixture, nonce(), { flag: 'r+' });
    const after = checkFile(await tool(b));
    await check('same_file_changed_locally', async () => {
      assert.equal(before.identity, after.identity);
      assert.notEqual(before.sha256, after.sha256);
    });
    await check('non_synthetic_content_refused_after_enrollment', async () => {
      const content = readFileSync(fixture);
      writeFileSync(fixture, sentinel);
      try { failedTool(await tool(a)); }
      finally { writeFileSync(fixture, content); }
      assert.deepEqual(checkFile(await tool(a)), after);
    });
    await check('overlapping_rpc_ids_and_clients', async () => {
      for (const r of await Promise.all(Array.from({ length: 8 }, (_, i) => tool(i % 2 ? a : b)))) {
        assert.deepEqual(checkFile(r), after);
      }
    });
    await check('write_and_arbitrary_paths_denied', async () => {
      const count = audit.filter(e => e === 'backend_started').length;
      failedTool(await rpc(a, 'tools/call', { name: 'write_file', arguments: {} }));
      for (const path of ['../excluded.txt', outside, '.git/config', 'G7/sealed.txt']) {
        failedTool(await tool(a, { path }));
      }
      assert.equal(audit.filter(e => e === 'backend_started').length, count);
    });
    await check('symlink_denied', () => fixtureWithAlias('symlink', a));
    await check('hardlink_denied', () => fixtureWithAlias('hardlink', a));
    await check('junction_denied', async () => {
      const parent = join(dir, 'enrolled');
      const target = join(dir, 'junction-target');
      mkdirSync(target);
      writeFileSync(join(target, 'probe.txt'), sentinel);
      renameSync(parent, parent + '.saved');
      symlinkSync(target, parent, 'junction');
      try { failedTool(await tool(a)); }
      finally { unlinkSync(parent); renameSync(parent + '.saved', parent); }
    });
    await check('disconnect_cancels_backend', async () => {
      const controller = new AbortController();
      const started = new Promise(resolve => { resolveInFlight = resolve; });
      const pending = tool(a, {}, {}, controller.signal).catch(e => e.name);
      await started;
      resolveInFlight = null;
      controller.abort();
      assert.equal(await pending, 'AbortError');
      for (let i = 0; i < 40 && !audit.includes('backend_cancelled'); i++) await delay(25);
      assert(audit.includes('backend_cancelled'));
    });
    await check('revoked_token_and_peer_unchanged', async () => {
      assert.equal((await authForm(lab.revokePath, 'reader-b', { token: a })).status, 200);
      assert.deepEqual(checkFile(await tool(a)), after);
      assert.equal((await authForm(lab.revokePath, 'reader-a', { token: a })).status, 200);
      assert.equal((await tool(a)).status, 401);
      assert.deepEqual(checkFile(await tool(b)), after);
    });
    await check('owner_revocation_and_no_read_authority', async () => {
      const t = await token('reader-a');
      assert.equal((await tool(await token('fixture-owner'))).status, 403);
      assert.equal((await authForm(lab.revokePath, 'fixture-owner', { token: t })).status, 200);
      assert.equal((await tool(t)).status, 401);
    });
    const port = lab.port;
    await lab.close();
    second = await startLab({ key, cert, directory: dir, identities: clients, port });
    lab = second;
    await check('restart_invalidates_old_tokens', async () => {
      assert.equal((await tool(b)).status, 401);
      assert.deepEqual(checkFile(await tool(await token('reader-b'))), after);
    });
    const evidence = { checks, before, after, fixture_path: fixture, tls: 'loopback, pinned synthetic CA',
      grant: 'OAuth client_credentials with resource indicators; machine fixture only',
      independent_agent_ack: { inherited_codex_local: 'VERIFIED', additional_mobile_or_web: 'BLOCKED' } };
    const publicOutput = JSON.stringify(evidence, null, 2);
    for (const s of [...secrets, sentinel, key.toString()]) assert(!publicOutput.includes(s));
    console.log(publicOutput);
  }
} catch (e) {
  // Reproduction can inspect status and stage without printing a credential or raw response.
  const counts = Object.fromEntries([...new Set(audit)].map(event => [event, audit.filter(x => x === event).length]));
  console.error(JSON.stringify({ checks, audit: counts, failure: e.code ?? e.name,
    diagnostic: String(e.message).replace(/[\x00-\x1f]/g, ' ').split('{')[0].slice(0, 180) }));
  process.exitCode = 1;
} finally {
  await lab?.close();
  for (const path of [keyFile, certFile, caFile, caKeyFile, requestFile, extensions]) unlinkSync(path);
}

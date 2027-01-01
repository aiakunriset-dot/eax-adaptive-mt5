import assert from 'node:assert/strict';
import { execFile } from 'node:child_process';
import { mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { promisify } from 'node:util';

const execute = promisify(execFile);
const server = 'eax_ops_https_fixture';
const tool = 'read_eax_probe';
const setting = 'mcp_servers.' + server + '.';
const prompt = 'EAX-OPS-LOCAL-02 synthetic fixture test. Use only the configured read_eax_probe MCP tool exactly once. '
  + 'Do not use shell, web, filesystem, delegation, or other tools. Report ACK SOP-EAX-20270101-01 and the exact sha256, '
  + 'physical_path, physical_identity and synthetic nonce from the MCP tool. If unavailable report BLOCKED.';

export async function codexRead({ dir, resource, ca, bearer, fixture, sha256, identity, nonce }) {
  const cwd = join(dir, 'codex');
  mkdirSync(cwd, { recursive: true });
  let stdout;
  try {
    ({ stdout } = await execute(process.env.EAX_OPS_CODEX_EXE || 'codex.exe', ['-a', 'never', 'exec', '--ignore-user-config', '--ephemeral',
      '--no-subagents', '--no-read-memories', '--skip-git-repo-check', '--web-search', 'disabled',
      '--sandbox', 'read-only', '--color', 'never', '--json', '-c', setting + 'url=' + JSON.stringify(resource),
      '-c', setting + 'bearer_token_env_var="EAX_OPS02_FIXTURE_BEARER"', '-c', setting + 'required=true',
      '-c', setting + 'enabled_tools=' + JSON.stringify([tool]), prompt], {
      cwd, timeout: 50000, maxBuffer: 1024 * 1024, windowsHide: true,
      env: { ...process.env, CODEX_CA_CERTIFICATE: ca,
        NO_PROXY: [process.env.NO_PROXY, '127.0.0.1'].filter(Boolean).join(','),
        EAX_OPS02_FIXTURE_BEARER: bearer },
    }));
  } catch (e) {
    const trace = String(e.stdout ?? '') + String(e.stderr ?? '');
    const hints = ['certificate', 'rate limit', 'quota', 'unauthorized', 'failed to start', 'timed out', 'untrusted',
      'MCP startup failed', 'error sending request'].filter(s => trace.toLowerCase().includes(s.toLowerCase()));
    const safeCode = /^[A-Z0-9_-]+$/i.test(String(e.code)) ? String(e.code) : 'unknown';
    const description = hints.join(', ') || (e.killed ? 'time limit' : 'client startup or request failure');
    throw new Error('Codex HTTPS fixture probe blocked: ' + safeCode + ', ' + description);
  }
  const items = stdout.split(/\r?\n/).flatMap(line => {
    try {
      const event = JSON.parse(line);
      return event.type === 'item.completed' ? [event.item] : [];
    } catch { return []; }
  });
  assert(!items.some(i => ['command_execution', 'file_change', 'web_search', 'collab_tool_call'].includes(i.type)));
  const calls = items.filter(i => i.type === 'mcp_tool_call');
  assert(calls.length === 1 && calls[0].server === server && calls[0].tool === tool &&
    calls[0].status === 'completed', 'Codex did not complete exactly one selected MCP call.');
  const payload = JSON.stringify(calls[0]);
  assert([sha256, identity, nonce].every(value => payload.includes(value)));
  const confirmation = items.filter(i => i.type === 'agent_message').map(i => i.text).join('\n');
  assert([sha256, identity, nonce, 'ACK', 'SOP-EAX-20270101-01'].every(value => confirmation.includes(value)));
  assert(confirmation.replaceAll('\\\\', '\\').toLowerCase().includes(fixture.toLowerCase()));
  return { client: 'Codex CLI', transport: 'HTTPS loopback', ack: 'SOP-EAX-20270101-01',
    sha256, physical_identity: identity, physical_path: fixture, nonce };
}

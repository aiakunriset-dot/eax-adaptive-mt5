import { createHash } from 'node:crypto';
import { closeSync, fstatSync, lstatSync, openSync, readSync, realpathSync } from 'node:fs';
import { resolve } from 'node:path';

const FILE_LIMIT = 16 * 1024;
const MESSAGE_LIMIT = 32 * 1024;
const VERSIONS = new Set(['2024-11-05', '2025-03-26', '2025-06-18', '2025-11-25']);
const TOOL = {
  name: 'read_eax_probe',
  description: 'Read the single enrolled local fixture or published EAX entrypoint and return its SHA-256.',
  inputSchema: { type: 'object', properties: {}, additionalProperties: false },
  annotations: { readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false },
};
const [file, device, inode, scope] = process.argv.slice(2);
if (process.argv.length !== 6 || process.platform !== 'win32' || process.versions.node !== '26.15.1'
    || !process.permission || !file || file !== resolve(file)
    || !/^[0-9]+$/.test(device ?? '') || !/^[1-9][0-9]*$/.test(inode ?? '')
    || !['fixture', 'eax-entrypoint'].includes(scope)
    || !process.permission.has('fs.read', file) || process.permission.has('fs.write', file)) {
  console.error('EAX gateway requires the pinned Windows runtime, restricted permissions, and an enrolled file.');
  process.exit(2);
}

function assertIdentity(stat) {
  if (!stat.isFile() || stat.isSymbolicLink() || stat.nlink !== 1n
      || stat.dev !== BigInt(device) || stat.ino !== BigInt(inode)
      || stat.size > BigInt(FILE_LIMIT)) throw new Error('File identity refused.');
}

function assertPath() {
  if (realpathSync.native(file).toLowerCase() !== file.toLowerCase()) {
    throw new Error('Redirected path refused.');
  }
  assertIdentity(lstatSync(file, { bigint: true }));
}

function readProbe() {
  assertPath();
  const handle = openSync(file, 'r');
  try {
    const before = fstatSync(handle, { bigint: true });
    assertIdentity(before);
    const buffer = Buffer.alloc(FILE_LIMIT + 1);
    let offset = 0;
    while (offset < buffer.length) {
      const size = readSync(handle, buffer, offset, buffer.length - offset, null);
      if (size === 0) break;
      offset += size;
    }
    const after = fstatSync(handle, { bigint: true });
    assertIdentity(after);
    assertPath();
    if (offset > FILE_LIMIT || BigInt(offset) !== before.size || before.size !== after.size
        || before.mtimeNs !== after.mtimeNs || before.ctimeNs !== after.ctimeNs) {
      throw new Error('File changed during read.');
    }
    const bytes = buffer.subarray(0, offset);
    const data = {
      scope,
      physical_path: file,
      physical_identity: [device, inode].join(':'),
      bytes: bytes.length,
      sha256: createHash('sha256').update(bytes).digest('hex'),
      text: new TextDecoder('utf-8', { fatal: true }).decode(bytes),
    };
    return { content: [{ type: 'text', text: JSON.stringify(data) }], structuredContent: data };
  } finally {
    closeSync(handle);
  }
}

const send = value => process.stdout.write(JSON.stringify({ jsonrpc: '2.0', ...value }) + '\n');
const error = (id, code, message) => send({ id, error: { code, message } });
const isRecord = value => value !== null && typeof value === 'object' && !Array.isArray(value);
let state = 'new';

function receive(payload) {
  let req;
  try { req = JSON.parse(payload); } catch { error(null, -32700, 'Invalid JSON.'); return; }
  if (!isRecord(req) || req.jsonrpc !== '2.0' || typeof req.method !== 'string') {
    error(null, -32600, 'Invalid request.');
    return;
  }
  if (!Object.hasOwn(req, 'id')) {
    if (req.method === 'notifications/initialized' && state === 'selected') state = 'ready';
    return;
  }
  const { id, method, params } = req;
  if (typeof id !== 'string' && typeof id !== 'number') {
    error(null, -32600, 'Invalid request ID.');
    return;
  }
  if (method === 'initialize' && state === 'new') {
    state = 'selected';
    const version = params?.protocolVersion;
    send({ id, result: {
      protocolVersion: VERSIONS.has(version) ? version : '2025-11-25',
      capabilities: { tools: {} },
      serverInfo: { name: 'eax-local-readonly', version: '1.0.0' },
    } });
  } else if (method === 'ping') {
    send({ id, result: {} });
  } else if (state !== 'ready') {
    error(id, -32000, 'Initialization required.');
  } else if (method === 'tools/list') {
    send({ id, result: { tools: [TOOL] } });
  } else if (method === 'tools/call') {
    if (!isRecord(params) || params.name !== TOOL.name
        || Object.keys(params).some(key => !['name', 'arguments', '_meta'].includes(key))
        || (Object.hasOwn(params, 'arguments')
            && (!isRecord(params.arguments) || Object.keys(params.arguments).length !== 0))) {
      error(id, -32602, 'Tool or arguments denied.');
      return;
    }
    try { send({ id, result: readProbe() }); }
    catch { error(id, -32001, 'Enrolled file unavailable or denied.'); }
  } else {
    error(id, -32601, 'Method not available.');
  }
}

let pending = Buffer.alloc(0);
process.stdin.on('data', chunk => {
  let start = 0;
  while (start < chunk.length) {
    const next = chunk.indexOf(10, start);
    const end = next < 0 ? chunk.length : next;
    if (pending.length + end - start > MESSAGE_LIMIT) process.exit(3);
    pending = Buffer.concat([pending, chunk.subarray(start, end)]);
    if (next < 0) break;
    receive(pending.toString('utf8'));
    pending = Buffer.alloc(0);
    start = next + 1;
  }
});
process.stdout.on('error', () => process.exit(4));

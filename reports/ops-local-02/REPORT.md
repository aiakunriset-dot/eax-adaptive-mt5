# EAX-OPS-LOCAL-02 · Unified local workspace and authenticated fixture proof

**PARTIALLY VERIFIED.** Scope is the [owner-approved OPS-LOCAL-02 mandate](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/8#issuecomment-8292144614). GitHub main is the SSOT at `be7ea81a2bfc28b6970582f71837235d1764bc73`. This isolated branch is based on OPS-LOCAL-01 `c5be317cff52ad557bf081f3524eb80c05aa94f9`. D05-C remains at `bdfabaffb0de39ec4a1121a6ae6c4224b896255c`.

## Actual access by role

| Role | Status | Allowed scope and measured result |
| --- | --- | --- |
| Claude Free on phone | BLOCKED | No owner phone session is available here. Claude Code on this Windows host reports `loggedIn=false`; the strict fixture config exists. Prefer Claude’s native GitHub integration for approved audit material or an owner relay if narrow permissions are unavailable. Claude documents one custom connector on Free, with mobile connector installation in beta. Actual account, phone client availability and repo grant are pending. |
| ChatGPT | VERIFIED / BLOCKED | The private GitHub connector read the exact canonical ref and PR mandate in this session. Remote custom MCP remains blocked pending target workspace entitlement and approved HTTPS ingress. OpenAI documents custom MCP setup on eligible web workspaces and excludes mobile setup. |
| Codex | VERIFIED / BLOCKED | Retains the OPS-LOCAL-01 local one-file read with the prior before/after evidence. Isolated technical-proof writes and GitHub draft handoff are scoped to this branch. The optional independent HTTPS CLI probe did not complete after three attempts. The last attempt timed out and the lab observed zero MCP requests from that client. No specific upstream cause was established. |
| Antigravity | NOT VERIFIED | A process is running and the existing global and fixture workspace configurations exist. No independent IDE model read or quota evidence is available. The global configuration was preserved. Production writes remain subject to D01 and owner gates. |
| Owner | VERIFIED in lab | The synthetic owner identity can revoke another fixture client's token but receives no fixture read authority. The owner retains enrollment, exposure approval, revocation and merge responsibility outside the lab. |

The existing local Codex fixture, Antigravity workspace config and Claude fixture config were checked in place. No VERIFIED local tests were repeated. No `cloudflared`, `tailscale`, or `tunnel-client` command was present. [Client observations](evidence.json) · [OPS-LOCAL-01](../ops-local-01/REPORT.md)

Vendor compatibility references. [Claude connector availability](https://support.claude.com/en/articles/11176164-use-connectors-to-extend-claude-s-capabilities) · [Claude GitHub integration](https://support.claude.com/en/articles/10167454-use-the-github-integration) · [ChatGPT custom MCP](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt) · [Antigravity MCP](https://antigravity.google/docs/mcp/?tab=ide)

## Authenticated HTTPS proof

**VERIFIED** within the loopback synthetic fixture. [Threat boundary and test plan](PLAN.md) · [Evidence](evidence.json)

- The lab binds `127.0.0.1` over HTTPS with an ephemeral certificate explicitly trusted by the test client. The resource server uses a fresh stateless Streamable HTTP transport per POST. The MCP backend is the unchanged OPS-LOCAL-01 stdio gateway running with its read-only Node permissions. There is no direct filesystem listener.
- The ephemeral OAuth issuer issues opaque access tokens via `client_credentials` with resource indicators. Every MCP request checks audience, expiry, allowed client and `fixture:read`. Token validity is checked again before returning a read. The owning client or the lab owner can revoke a token. Credential material stays in process memory. The generated TLS key stays in the local temp directory and is removed on normal test exit.
- RED observed a synthetic excluded sentinel in a response after an in-place write. GREEN rechecks the content shape on each result and refuses non-synthetic data even when the physical file ID is unchanged. The relay reconstructs the response from the validated payload. Untrusted origins, arbitrary tools and file path arguments, symlink, junction and hardlink redirection, and direct backend/stream access were refused.
- All **22** checks passed, including missing and expired tokens, invalid client authentication, wrong audience, identity and scope, revocation, overlapping RPC IDs across eight concurrent reads, cancellation of an in-flight backend on disconnect, and old token rejection after a service restart. The two authorized test clients saw different SHA-256 values for the same NTFS identity after the local nonce update without a GitHub push.
- The issuer uses a development-only in-memory store and ephemeral signing keys. Client Credentials tests machine identity. Interactive authorization code with PKCE, public-trust ingress, real user enrollment, OAuth refresh and end-to-end phone/web connector compatibility remain **NOT VERIFIED**. No Windows trust store, global MCP settings, or public route was changed.
- The initial dependency audit found one high advisory in Zod 4.4.3. The lock now pins Zod 4.6.7. The audit of the updated lock reported zero advisories, and all 22 loopback controls passed again. [Zod advisory](https://github.com/advisories/GHSA-mrhx-c7xc-m3w5)

[MCP authorization specification](https://modelcontextprotocol.io/specification/2025-11-25/basic/authorization) · [MCP Streamable HTTP](https://modelcontextprotocol.io/specification/2025-11-25/basic/transports) · [OAuth resource indicators](https://www.rfc-editor.org/rfc/rfc8707)

### Threat model

| Threat | Control boundary and residual |
| --- | --- |
| Unauthenticated caller or misissued token | Loopback TLS, explicit Host/Origin gate, audience and scope checks, role-bound identities, and fresh token lookup. Untrusted public ingress, account enrollment and internet abuse controls require a separate review. |
| Local file redirection, injected content or arbitrary tool | Pinned stdio file identity, size and link checks, strict empty args, and a synthetic-only data check on every response. The Windows operator that can alter the gateway source or runtime remains trusted. |
| Credential or response mix-up | Ephemeral client secrets, stateless per-request SDK transport, bounded child lifetime, cancellation and sanitized observations. Concurrent requests with overlapping JSON-RPC IDs were tested. Persistent credential-store and multi-process authorization behavior remain outside this proof. |

## Reproduce, revoke and stop

Use the isolated worktree and Node v26.15.1. The lock pins SDK, OIDC provider and transitive dependencies. From this directory:

```powershell
npm.cmd ci --ignore-scripts --no-audit --no-fund
$ssl = @('C:/Program Files/Git/usr/bin/openssl.exe', 'C:/Program Files/Git/mingw64/bin/openssl.exe') |
  Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
node verify.mjs $ssl
node verify.mjs $ssl --codex-only
```

The final optional command is the separate Codex HTTPS client probe. It uses only a synthetic endpoint, a process-local CA and an ephemeral token passed by environment variable. The script does not save model transcripts or credentials. The proof has no public start command, deployment scripts, actual repository resource enrollment or persistent service.

In the lab, authenticate to `POST /oauth/revoke` as the token owner or the synthetic owner client. Send the token in a form-encoded `token` field over HTTPS. Use process-local secrets and avoid placing tokens on a command line. Stop the test process to close its loopback listener and stdio children. All old tokens become invalid when the lab is restarted. If interrupted before normal cleanup, remove only `tls.key`, `tls.crt`, `tls.csr`, `tls.ext`, `ca.key` and `ca.crt` in the exact generated `eax-ops-02-*` temp directory. Closing the fixture-only clients or removing their workspace-scoped config rolls back local onboarding. No active worktree or global settings need to be reset.

## Claude Free HP first, then other independent clients

1. For immediate audit handoff, the owner opens Claude web under the same account used on the phone and checks whether the GitHub integration is available. If the approved private repository can be granted narrowly, select only the approved files below at the pinned refs. Otherwise relay the sanitized report and evidence through the owner. In the actual phone session, request the pinned commit, exact file hash from the journal, and an independent SOP ACK. Record the client and verdict separately from this lab.
2. Before attempting a synthetic custom connector on the phone, obtain independent security review and identify an approved, vendor-reachable **authenticated** HTTPS ingress and issuer with authorization code + PKCE. Owner verifies Free connector availability and adds the synthetic connector in Claude web if necessary, completes OAuth under their own account, then uses the same account on the phone to verify denied access, before/after hash and revocation. Use individual enrollment for the phone.
3. Antigravity opens only the existing `antigravity-fixture-workspace` recorded in OPS-LOCAL-01 and confirms the workspace-scoped `eax_local_probe` tool. Run two independent fixture reads around an in-place operator nonce update. For ChatGPT remote, the owner first verifies the web workspace’s custom MCP and approved tunnel/connection permission. Repeat the synthetic access proof for that specific client if approved.

## Real EAX allowlist proposal · NOT ENROLLED

Review candidate paths only. Each path needs explicit owner approval and a ref/hash pin before any future remote read. No directory or workspace root grant.

| Ref | Exact path |
| --- | --- |
| `be7ea81a2bfc28b6970582f71837235d1764bc73` | `docs/notion-migration/START-HERE.md` |
| `be7ea81a2bfc28b6970582f71837235d1764bc73` | `docs/spec/HANDOFF-CURRENT.md` |
| `bdfabaffb0de39ec4a1121a6ae6c4224b896255c` | `reports/d05c-20270101/REPORT.md` |
| `bdfabaffb0de39ec4a1121a6ae6c4224b896255c` | `reports/d05c-20270101/D05CProof.mq5` |
| `bdfabaffb0de39ec4a1121a6ae6c4224b896255c` | `reports/d05c-20270101/verification.json` |

Claude independent review is pending. Review host/origin behavior, exact scope checks, revocation ownership, fail-closed content/read path, and credential handling before any external activation. Repeat the same-file/hash check after separate enrollment approval. Exclude Git internals, account data, credentials, terminal tools, shell and all G7 data. Claude audit writing remains through an approved GitHub branch or owner relay.

Logical design FROZEN · PRD and production development HOLD · G7 SEALED · Trading DISARMED · D01 and owner merge in force.

# EAX-OPS-LOCAL-01 · Windows read-only MCP proof

**PARTIALLY VERIFIED.** Local gateway, synthetic controls, one EAX entrypoint, and the two Codex CLI reads are VERIFIED. Independent agent acceptance is 1/4. Remote activation is BLOCKED by the separate approval and review gate. See the [owner mandate](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/6#issuecomment-8283219439) and [pre-execution ACK](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/6#issuecomment-8283267514).

## Setup and boundary

The worktree was initialized from canonical main `be7ea81a2bfc28b6970582f71837235d1764bc73`. D05-C remains at `bdfabaffb0de39ec4a1121a6ae6c4224b896255c`. The original local checkout and client-global configurations were preserved.

- [Gateway](gateway.mjs) is a dependency-free stdio process pinned to Node v26.15.1 on Windows. The launch grants reads only to the gateway source and one enrolled regular file. The Node executable in this session hashed to `b1ace379282a421fdd144e7b4b6870bec23daba268f8919e3405b307d7c5500e`.
- The MCP allowlist exposes exactly one tool with zero arguments. The gateway checks the canonical path, NTFS device and file ID, link count, and file size on the opened handle. It rejects path redirection and unstable reads. Neither MCP Roots nor caller parameters change the enrolled file. Node's Permission Model adds runtime file and network restrictions. Its publisher does not treat it as an isolation boundary for malicious code. [Node permissions](https://nodejs.org/api/permissions.html)
- The initial fixture contains only a synthetic nonce. After it passed, the EAX profile exposed only the checked-out `docs/notion-migration/START-HERE.md` file in the Ops worktree. The bytes matched the canonical GitHub blob with Windows checkout line endings. This profile was verified by the local protocol harness. The independent model client received only the fixture.
- No TCP or UDP endpoint was created. The gateway has no directory enumeration, writes, shell, HTTP transport, or arbitrary path input. Tools for MT5, account data, credentials, Git internals and sealed data are outside the allowlist.

## Recorded tests

[Local evidence](local-evidence.json) records physical paths, NTFS identities and exact SHA-256 values. The synthetic checks verified denied writes, excluded and traversal arguments, resource URI access, Windows symlink and junction redirection, hard links, Node filesystem restrictions, denial of loopback bind, absence of listeners, and clean stdio shutdown. An initial test run failed to capture Node's asynchronous network denial. The corrected control observed `ERR_ACCESS_DENIED`. No real excluded file was read during the tests.

[Upstream evidence](upstream-evidence.json) and the [npm lock](upstream-package-lock.json) record the official filesystem MCP 2.6.0 result. The release requires Node >=24, defaults to stdio, and supports Streamable HTTP explicitly. The packaged license identifies an Apache-2.0 transition with remaining MIT contributions. The exact tarball passed npm SHA-512 integrity verification. A runtime test on synthetic data used `--read-only --confine-roots`, listed 10 read-only tools and denied `write_file`. The server still advertises resource access and directory/search functions, so the deployed EAX profile uses the narrower single-file gateway. Upstream dependencies were installed only in a disposable test staging area with lifecycle scripts disabled. [Official filesystem server](https://github.com/modelcontextprotocol/servers/tree/main/src/filesystem)

| Client | Status | Evidence or dependency |
| --- | --- | --- |
| Codex CLI 0.180.0 | VERIFIED | Existing ChatGPT sign-in. Two fresh sessions used only `eax_local_probe/read_eax_probe` and returned the same physical identity and SOP ACK. The in-place nonce update changed SHA-256 from `823a50774d16d22c4c89b81e01a9e86bff9a9a26ee4e05585cef198a9600f434` to `0b462a0a95c31faf4a75415b908aa3031bf6fe14201d6ef992bc929498a97aec` without a GitHub push. |
| Claude Code 2.1.356 | BLOCKED | Installed binary verified directly. `claude auth status` returned `loggedIn=false` and `authMethod=none`. Existing MetaEditor and MetaTrader entries were identified by name only. A strict fixture-only config is ready. |
| Antigravity | NOT VERIFIED | Installed app identified. The documented global config exists and contains MetaEditor and MetaTrader entries. A separate fixture workspace with `.agents/mcp_config.json` is ready. An IDE session and independent ACK are still required. Account quota and plan were not established. |
| ChatGPT web | BLOCKED | Local stdio cannot satisfy web connector acceptance. No approved remote server, tunnel, workspace entitlement or independent fixture session was available. |

## Reproduce

From this report directory in the isolated worktree:

```powershell
node --version
python -B verify_gateway.py
python -B verify_clients.py '<runtime printed by verify_gateway.py>'
python -B verify_upstream.py
```

`verify_gateway.py` creates two local profiles in the printed runtime folder. `fixture-mcp.json` is for agent tests. `eax-entrypoint-mcp.json` is the read-only EAX profile for the local owner-authorized workflow. `verify_clients.py` performs two ephemeral Codex sessions and prepares an Antigravity fixture workspace without writing global settings. The upstream verifier uses the committed lock with `npm ci --ignore-scripts`; it installs only in its temporary test directory.

## Pending independent reads

Use the runtime path recorded in [local-evidence.json](local-evidence.json). For each missing client, read the fixture with only `read_eax_probe`, then repeat after the operator updates the nonce. Report exact text nonce, SHA-256, physical path, physical identity and `ACK SOP-EAX-20270101-01`. Keep the fixture outside Git and use the same physical file in both rounds.

1. Claude Code: owner signs in using `claude auth login`. If the WinGet alias fails, resolve its target and invoke the installed binary directly. Launch from an empty scratch folder with `-p --strict-mcp-config --mcp-config "<runtime>\fixture-mcp.json" --tools "" --allowedTools mcp__eax_local_probe__read_eax_probe --permission-mode dontAsk --no-session-persistence` and the fixture prompt. [Claude Code CLI](https://code.claude.com/docs/en/cli-reference)
2. Antigravity: open the generated `antigravity-fixture-workspace` as a new window, confirm workspace trust only for that fixture, and verify the probe appears in MCP Servers. Use the fixture tool exclusively. The global configuration remains untouched. Owner can verify the selected plan and model quota from the local Account or Usage view. [Antigravity MCP](https://antigravity.google/docs/mcp/?tab=ide) · [Antigravity plans](https://antigravity.google/docs/plans/)
3. To advance the synthetic nonce, overwrite the contents of the enrolled `probe.txt` in place as the local operator and run `Get-FileHash -LiteralPath '<runtime>\probe.txt' -Algorithm SHA256`. Do not replace the file by rename, because replacement deliberately invalidates enrollment.

## Remote decision and rollback

Remote configuration stays BLOCKED. The local process never binds a port, so this evidence verifies the absence of a remote surface. Rejection by an authenticated remote endpoint is NOT VERIFIED. A later approval must scope a synthetic-only remote fixture, confirm identity/authorization controls and independent security review, and separately authorize any expansion to EAX. No remote mode or tunnel was activated.

- ChatGPT web requires an eligible workspace and app creation permissions. Official documentation lists Business and Enterprise/Edu for custom MCP connections and describes OAuth configuration plus approved Secure MCP Tunnel or reachable HTTPS. Workspace plan and tunnel entitlement remain NOT VERIFIED. The owner would confirm app permissions in workspace settings and create a read-only synthetic connection after the gate. [ChatGPT custom connectors](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt) · [OpenAI Secure MCP Tunnel](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels)
- Claude custom cloud connectors support authenticated remote MCP across its listed plans, with plan-specific limits. Anthropic's cloud connects over HTTPS; its documented private MCP tunnel is an Enterprise option. Actual account plan and tunnel entitlement remain NOT VERIFIED. The owner would add the approved endpoint in Settings > Connectors and complete OAuth after the gate. [Claude remote connector guidance](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp)
- Rollback: close the fixture-only clients, then remove or disable the workspace-scoped `eax_local_probe` config and stop using the two generated runtime profiles. Closing stdin removes the stdio process. The fixture profiles can be regenerated without touching user-global MCP servers or active worktrees.

Claude independent review pending. GitHub main remains SSOT. D01 and owner merge remain in force. Logical design FROZEN · PRD and production development HOLD · G7 SEALED · Trading DISARMED.

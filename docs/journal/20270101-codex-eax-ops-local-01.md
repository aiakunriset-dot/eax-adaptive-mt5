# EAX-OPS-LOCAL-01 · Local read-only operations proof

- Agent and role: Codex, Technical Proof & QA Engineer.
- SOP: SOP-EAX-20270101-01.
- Timestamp WIB: 2027-01-01 21:44:09.
- Repository: `aiakunriset-dot/eax-adaptive-mt5`.
- Branch and HEAD: `proof/eax-ops-local-01-20270101`, initialized clean at `be7ea81a2bfc28b6970582f71837235d1764bc73`. D05-C proof ref remains `bdfabaffb0de39ec4a1121a6ae6c4224b896255c`.
- MDR/requirement reference: [Owner handoff, PR #6 comment 8283219439](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/6#issuecomment-8283219439), MDR-20270101-01, D01 and GitHub SSOT.
- Owner authorization: Isolated infrastructure and non-trading proof, synthetic first, then a fixed allowlisted EAX subtree. Cross-agent reads of the benign fixture. Remote activation and exposure require separate approval.
- Task ID: EAX-OPS-LOCAL-01.
- Scope: Windows workspace setup, local protocol and security verification, cross-client rollout and remote capability assessment. Risk-critical access boundary.
- Changes: A pinned, dependency-free stdio gateway and two scoped runtime profiles. Upstream 2.6.0 was verified in disposable synthetic staging with a locked dependency graph. Prepared an isolated Antigravity workspace and a strict Claude fixture profile. No change to user-global MCP configuration.
- Acceptance criteria: One fixed benign file per profile; deny write, disallowed path/resource access, symlink, junction, hardlink and network access; exit on disconnect; preserve physical identity and observe local nonce change from each of four independent agents; publish evidence and rollback instructions.
- Verification commands: `git fetch origin main`, `git worktree list`, `git rev-parse HEAD origin/main`, `node --check gateway.mjs`, `python -B verify_gateway.py`, `python -B verify_clients.py <runtime>`, and `python -B verify_upstream.py`.
- Actual results: 12 local control categories verified, followed by the one-file EAX profile. An independent Codex CLI pair returned exact before/after hash, file identity and SOP ACK without a GitHub push. The official runtime exposed 10 read-only tools and denied a write. Verified 13 exact upstream package entries. Independent client acceptance is 1/4.
- Evidence paths and hashes: [Report and rollback](../../reports/ops-local-01/REPORT.md). [Local evidence](../../reports/ops-local-01/local-evidence.json) SHA-256 `c4620af88b4b305d1b668f668ac887404fe6540605b9c22fccea7cbd0d3f1367`. [Gateway](../../reports/ops-local-01/gateway.mjs) SHA-256 `8181382bfdc2a295c0077d9fec1e20437ee5936d25d9ce2985a3719cff84a94b`. [Upstream lock](../../reports/ops-local-01/upstream-package-lock.json) SHA-256 `7ffaa726e58553ccdb9bfd92d07c1ba6cc902f6c32413aea6c5b2f527fdc248d`.
- Findings/blockers: Claude Code is installed with no authenticated session. Antigravity fixture workspace is configured but no independent IDE read was available. ChatGPT web requires separate remote approval and verified workspace permission. No external listener or tunnel was activated, so remote authentication testing remains open.
- Next action: Obtain independent Claude and Antigravity fixture ACKs through their own clients. Confirm remote entitlement and approval separately before a synthetic ChatGPT web trial.
- Status: PARTIALLY VERIFIED.
- SSOT ACK: [Codex acknowledged the owner handoff before setup](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/6#issuecomment-8283267514). GitHub main remains canonical. D01, owner merge, logical design FROZEN, development and PRD HOLD, G7 SEALED and trading DISARMED remain in force.

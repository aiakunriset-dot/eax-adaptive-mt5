# EAX-OPS-LOCAL-02 · Authenticated synthetic access proof

- Agent and role: Codex, Technical Proof & QA Engineer.
- SOP: SOP-EAX-20270101-01.
- Timestamp WIB: 2027-01-02 05:31:32.
- Repository: `aiakunriset-dot/eax-adaptive-mt5`.
- Branch and HEAD: `proof/eax-ops-local-02-20270102` based on OPS-LOCAL-01 `c5be317cff52ad557bf081f3524eb80c05aa94f9`. GitHub main `be7ea81a2bfc28b6970582f71837235d1764bc73`. D05-C remains `bdfabaffb0de39ec4a1121a6ae6c4224b896255c`.
- MDR/requirement reference: [Owner mandate at PR #8](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/8#issuecomment-8292144614), MDR-20270101-01, D01, GitHub SSOT.
- Owner authorization: Synthetic-only authenticated remote proof and local client onboarding using OPS-LOCAL-01. Real project enrollment and external exposure are separate owner-approved actions after independent review.
- Task ID: EAX-OPS-LOCAL-02.
- Scope: Risk-critical infrastructure proof on Windows, isolated non-trading worktree. HTTPS Streamable HTTP bound to loopback, OAuth for distinct synthetic machine clients, the unchanged read-only stdio gateway, sanitized documentation and evidence.
- Changes: Reviewed the prior gateway and profiles, added loopback lab and locked dependencies, discovered and corrected unsafe synthetic response handling, set role-bound revocation policy, documented exact future path allowlist and owner actions. Preserved client-global configuration and all worktrees.
- Acceptance criteria: Current authenticated roles, exact resource and per-client scope checks, failure controls, same physical fixture/hash across a local nonce change, readback, independent review and separate enrollment gate. See [plan](../../reports/ops-local-02/PLAN.md).
- Verification commands: `git fetch origin main proof/eax-ops-local-01-20270101`, `git worktree list`, `git rev-parse origin/main`, `claude auth status` using the installed binary, `codex login status`, `npm audit --omit=dev --json`, `node verify.mjs <openssl.exe>`, and `node verify.mjs <openssl.exe> --codex-only`.
- Actual results: RED caught synthetic non-fixture data in the relay. GREEN passed 22 controls including credential, token, link, concurrency, disconnect, revocation and restart checks. Both distinct machine clients saw the same NTFS identity over HTTPS with different SHA-256 after a local nonce write. Zod updated to 4.6.7; updated dependency audit returned zero advisories. Existing Codex local ACK and private GitHub access were retained.
- Evidence paths and hashes: [Evidence JSON](../../reports/ops-local-02/evidence.json) `55a1a292e0be5298625b9091aa8188ea3b274008ce61eea0d0212b1db6b52d2d`. [Loopback lab](../../reports/ops-local-02/lab.mjs) `1a32a59bed09aa00367528837f1a02ed041a3d6989189e380937c43db654de29`. [Dependency lock](../../reports/ops-local-02/package-lock.json) `e44484e2560845a3a220513f6823a2db91dc630c2ebd2aa2cd38ac7124bf2b6d`.
- Findings/blockers: Direct Codex HTTPS probe stopped after three attempts. Final attempt timed out with zero requests received by the lab. Claude Code is unauthenticated, Claude Free mobile is untested, Antigravity can see a prepared workspace but lacks an independent fixture read, and ChatGPT web entitlement and external ingress are unverified. The two machine identities do not substitute for independent model client ACKs. No real EAX file enrolled in the remote lab.
- Next action: Claude independent security review of the linked implementation and evidence. Owner can use the GitHub read path or sanitized relay for phone audit while synthetic external ingress and interactive OAuth are separately configured and approved.
- Status: PARTIALLY VERIFIED.
- SSOT ACK: Canonical GitHub SOP, MDR pointers and owner mandate applied. The [report](../../reports/ops-local-02/REPORT.md) has fixture onboarding, scope limits, allowlist proposal and rollback.

Logical design FROZEN · PRD and production development HOLD · G7 SEALED · Trading DISARMED. D01 and owner merge retained.

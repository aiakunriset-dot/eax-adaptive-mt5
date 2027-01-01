# EAX-SSOT-02 — ChatGPT cutover ACK and reconciliation

- Agent and role: ChatGPT, Architecture & Research Lead.
- SOP: SOP-EAX-20270101-01.
- Timestamp WIB: 2027-01-01, 21:11 session checkpoint (minute supplied by session context, not independently clocked).
- Repository: aiakunriset-dot/eax-adaptive-mt5.
- Branch and HEAD: remote main read at be7ea81a2bfc28b6970582f71837235d1764bc73; isolated documentation branch docs/chatgpt-ssot-ack-20270101 based on that SHA. Web connector only; owner local working tree not accessible.
- MDR/requirement reference: MDR-20270101-01/02, TS-03, D01, D05, owner Master Agent Synchronization & Execution Directive.
- Owner authorization: 2027-01-01 directive for synchronization, ACK, task reconciliation and evidence recovery, with owner-only merge.
- Task ID: EAX-SSOT-02.
- Scope: Standard, documentation and remote readback only; no production, PRD, trading, G7 or test changes.
- Changes: Append-only ACK and cross-branch reconciliation; no duplicate recovery or policy copy.
- Acceptance criteria: exact canonical ref, accessible canonical SOP and relevant decisions, identify active branch/evidence and blockers, record ACK on isolated branch and verify readback.
- Verification commands: GitHub connector fetch_commit(main), fetch_file(AGENTS.md, Quant-Pro, DECISIONS, START-HERE, MDR, ACTIVE-DESIGN, HANDOFF-CURRENT, TS, PRD candidate, shared memory, protocol, archive indexes and D05 review/evidence), search_branches, compare_commits(main, proof/research refs), get_pr_info(5), fetch_file at exact proof and research commits.
- Actual results: main matches cutover; proof branch 376f0fea2aa32149be43697ced1a98b1a026cb23 is 2 commits ahead, 0 behind; research branch 6ea9a765b7ae285cbaa8fea395914d8dff9edb9c is 4 ahead, 0 behind. PR #5 open draft. Codex ACK and recovery manifest read; both WP01 archive payloads accessible as base64 (blob IDs below), delta report accessible. Codex reports 133 original files and 10 attachment matches; independent full SHA-256 verification and verifier rerun not performed here. Canonical large documents retrieved, relevant extracts reviewed; exhaustive line-by-line reconciliation remains incomplete.
- Evidence paths and hashes: proof ref reports/wp01-20270101/recovery-manifest.json (Git blob 9062bd8fba2539b1cf3fd42de0e5f545c995739c); closure/proof/WP01-E0.zip blob 2f2d7179732d22026d5b698b2c9128ce558017af; WP01-R2.zip blob 73a06d9098f09f5330759ac1ae93d95d24518cc8; closure/proof/d05b-delta/REPORT.md blob 11d66096e782e2c8f8a98058bdcc5fb708274ebe. These are Git blob identifiers, not SHA-256. Research ref research/pin-resources/jackjill/JackJill(bar)_MTF.mq5 blob 9e7c88bd02bdbdcf2fd66c8364230f45bb27bf95; fetched base64. Manifest SHA-256 f134768c53df9acfab85da4c9a871931d13eff93bccda1ee94134ee18d1385f3 is recorded, not independently computed here.
- Findings/blockers: WP01 PARTIALLY VERIFIED; D05-B scoped VERIFIED per prior independent review, no new runtime claim. D05-C source access blocker resolved remotely; upstream license/provenance and actual compatibility proof remain BLOCKED. F4 NOT VERIFIED; WP02/G0 BLOCKED. Other agents' current local trees and ACKs not independently verified. No full Notion archive parity claim; no original artifact replaced.
- Next action: Codex consume exact research ref in isolated proof worktree, verify original hash, provenance/license and authorized scope before native proof; Claude independently audit recovered artifacts and D05-C evidence. Owner reviews draft PRs before merge.
- Status: PARTIALLY VERIFIED.
- SSOT ACK: ChatGPT acknowledges and applies GitHub canonical authority and tracked Quant-Pro SOP at the exact main cutover SHA. Notion historical only. ACK is not a gate or execution authorization. Full initialization review remains partial as noted.

Logical design FROZEN; PRD and production HOLD; G7 SEALED; trading DISARMED.

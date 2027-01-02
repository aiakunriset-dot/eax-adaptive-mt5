# EAX project control — current queue checkpoint (EAX-PROJECT-CONTROL-01)

2027-01-02 15:43 WIB · ChatGPT Architecture Desk · SOP-EAX-20270101-01 ACK. Read current tracked Quant-Pro, AGENTS, START-HERE, DECISIONS, ACTIVE-DESIGN, HANDOFF, relevant MDR-20270101-01/02, RC-18 and latest task evidence. Canonical main `aac2856e5a58d298e43b1045c10fdd3bcccfe8aa`. Existing coordination branch `docs/chatgpt-ssot-ack-20270101` entry HEAD `9e4ee21cd454a622ebb7ad8ba79b1f73aa9e3853`, PR #6. Scope: owner's request to track every task and use Karpathy. This is an append-only status update to the existing EAX-WF-LEAN-01 queue, not a new task system, production spec, approval, ticket or native execution. The earlier queue and evidence remain intact. Owner merge only.

## Current stage and critical path

Logical design FROZEN; engineering workflow OPERATIONAL within scope; physical PIN contract PARTIALLY VERIFIED. PRD/DEVELOPMENT HOLD; G7 SEALED; NOT READY / DISARMED. Critical path: AR02 bounded native proof -> independent acceptance; AR03/F4 and other required physical-contract gaps -> physical contract acceptance -> separately approved PRD/development. No claim of completed EA, strategy edge or live readiness. AR04 stays HOLD; research work is tracked separately, not newly expanded.

## Single queue status (readback of GitHub evidence; local activity is not live telemetry)

| ID | Owner | State / evidence | Next acceptance or blocker |
| --- | --- | --- | --- |
| EAX-WF-LEAN-01/02; setup | ChatGPT/Codex/AG | VERIFIED scoped coordination; PR #11–13 merged; canonical main now aac2856 | Reuse existing process, no more tooling. |
| D05-C / AR01 | Codex / Claude | SCOPED PASS, offline audit at main blob 8cc2531d641aca7f2322cd9b5573cadedbc240ba; PR #10 at 4fea851f088b9634569af50ef426f4af5b850350 | Preserve; no rerun absent material regression. |
| AR05 | Codex / Claude | SCOPED PASS, offline relay; same evidence | Preserve; full original verifier and native re-run not verified by Claude. |
| AR02 / B1 | Codex | A approved; static issue confirmed; native implementation NOT VERIFIED; PR #14 at a402f95fd1f90a20b5ada382d1fc9636451155c9 | Original native RED then transactional all-TF rebind, trusted active/peer preserved, failure rejects candidate; only after gates. |
| AR02 / B2 | Codex | A approved; native implementation NOT VERIFIED; same PR | RED then ledger persists across A→B→A; actual consumer rejects same-bar delivery; new valid bar once. |
| AR02 / B3/B4 | Codex | BLOCKED before RED. A/B/J source identities reported verified by Codex, not staged/runtime verified. | Minimal approved Afterprime XAUUSD closed-bar fixture with rights, exact span and documented non-G7 exclusion; account/root/alias, dependency/path/ownership preflight; no market data read or native call before required authority. Run-time hashes/copies/zero trades are later acceptance evidence. FD-03 oracle method approved, reference not executed. |
| AR03 / F4 | Codex | design approved FD-04 A; HOLD measurement/run | Separate authorized demo session/reference/calibration; measured thresholds and final rule approval; frozen/delayed/backlog/epoch/ref-loss controls; fail closed. |
| AR04 / F3 | Codex | HOLD; F3 bounded historical proof only | Existing approval needed, no expanded research. |
| WP01 / F5; physical ABI | Architecture Desk + Codex bounded proof | PARTIALLY VERIFIED (103 descriptors, 44 groups, 20 unresolved, 8 scopes; no approved physical parser); D05-B scoped regression | Close relevant gaps under existing authority after core proof; no production ABI assumed. |
| TPV-05 broker manifest / other physical contract gaps | Existing assigned roles | NOT VERIFIED at current target | Only necessary verified capability/parameter/recovery evidence under separate authority; no broad redesign. |
| PR #15 metadata handoff | Antigravity | PARTIALLY VERIFIED / STOP scope expansion; head 02d3906902555e4b82221058d6c9d15d7100f7fc | Preserve existing metadata; exact minimal fixture blocker only. No new dataset, split durations, blind Drive retries or exporter. |
| Dukascopy existing backfill | Antigravity | Last verified reported 12:21:57 WIB: 2449 done, 36 failed, 836 remaining; 4.5352 GB; later Drive 403; current progress DATA NOT AVAILABLE | Preserve running work and dirty checkpoint 9bf6342. Optimization HOLD. No new scope. |
| WP02/G0 | Antigravity/research under owner authorization | BLOCKED | Existing data reconciliation, 36 unresolved, JP225 equivalence, WTIUSD basis, lawful development allowlist and G7 exclusion; no research run now. |
| OPS-LOCAL-01/02; OPS-ICM-01 | Existing owners | DEFERRED, not canceled; PR #8/#9 scoped proof | Reopen only by owner requirement; no infra work. |
| PR #5/#6/#7 | Existing owners | OPEN DRAFT; provenance/SSOT/PIN resources | Owner reviews documentation/evidence only; no gate promotion. |
| PRD / production / integration / demo-live | Antigravity D01 / owner | HOLD / NOT READY | Relevant physical contract and required gates verified, then separate owner approval. |

Open PRs observed: #5 bdfabaf, #6 9e4ee21 (entry), #7 03878e6, #8 c5be317, #9 3b69e9f, #10 4fea851, #14 a402f95, #15 02d3906; all draft. Merge only by owner. Prior approval of FD-01 B, FD-02 A, FD-03 A, FD-04 A and B1/B2 A+A preserved. Scope correction PR #14 comment 8302937866 / PR #15 comment 8302940157 pauses broader data work, not safety gates. No arbitrary new holdout dates or periods.

## Karpathy execution discipline — already in canonical Quant-Pro §0A

Source: https://github.com/multica-ai/andrej-karpathy-skills (community guidelines inspired by Andrej Karpathy). Apply existing four principles rather than install another skill or write another SOP: inspect existing decisions and state actual uncertainty; choose smallest sufficient change; every edit traces to task; every step has verifiable acceptance. Use the existing journal and PR as tracking record. Each authorized task update: ID | owner | status | last verified ref/time | acceptance check | actual evidence | one blocker/next action. Separate preparation from runtime completion. No arbitrary overall percentage, activity-based progress, repeated audits or invented results. Only one active critical-path proof writer; independent review and owner merge; preserve concurrent existing downloader and deferred tasks. No new tools, extra specs or tracker app.

## Next action

Codex: execute the existing correction mandate at PR #14 comment 8302937866, not a new design. Return one precise remaining pre-run blocker/necessary owner authorization and evidence; if already satisfied provide proof. Once explicitly authorized and gates closed, original RED -> minimal GREEN -> regression -> independent Claude audit -> Architecture Desk acceptance. No source patch before authorized RED. Antigravity: existing PR #15 correction 8302940157, stop expanded data prep and preserve existing work. Claude review only actual new proof or material finding. ChatGPT updates this existing queue via append-only checkpoint on each verified handoff. No claim of automated or continuous monitoring.

Verification: GitHub GET main, open PR collection, PR #14/#15 files, PR #6 files and canonical files; refs above are actual readback. No local process inspection, MT5 call, compilation, data access, source changes, tests or merge. Native readiness and agent activity since their latest published evidence NOT VERIFIED. No change to D01, Quant-Pro, MDR, owner authority or safety gates.

# Journal — EAX-AR02-NATIVE-SYNTH-SUBJECT-01 (Native Subject RED/GREEN & F-01–F-06 Regression)

## Task & Governance Metadata

- **Task ID:** `EAX-AR02-NATIVE-SYNTH-SUBJECT-01`
- **Role / Sole Subject Writer:** `Antigravity` (temporary sole subject writer while Codex is quota-paused; D01 preserved; sequential operator disclosure below; Claude independent review mandatory before acceptance)
- **Timestamp (WIB):** `2027-01-02T20:38:00+07:00`
- **SOP ID:** `SOP-EAX-20270101-01` (tracked in `.agents/skills/quant-pro/SKILL.md` §0A)
- **Canonical `origin/main`:** `aac2856e5a58d298e43b1045c10fdd3bcccfe8aa`
- **PR #14 Entry Baseline HEAD:** `633922ad50fe4fe28fb362f5adfe31420f953efc` (`proof/eax-ar02-immutable-ex5-20270102`)
- **Immutable Independent Oracle (PR #15):** `a561d25bb12d735901325f83c2b282ac1b0b3810` (`docs/eax-ar02-xauusd-data-01-20270102`, read-only / unmodified)
- **Owner Authorization (`EXECUTION APPROVED`):** `https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8307428651`
- **Architecture Desk Mandate:** `https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8307406230`
- **Native Bounded Scope Authorization:** `https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8305643983`
- **F-01–F-06 Acceptance Matrix Baseline:** `254a5ff6d90e01a5a15ff7b88e639288dd04617e` (`docs/journal/20270102-codex-eax-ar02-b3-b4-01.md`)
- **Applicable Owner Decisions:** `MDR-20261231-29`, `MDR-20270101-01`, `D01`, `FD-01 B`, `FD-02 A`, `FD-03 A`, `FD-04 A`
- **Global Gate Status:** `NOT READY / DISARMED`, `LOGICAL DESIGN FROZEN`, `PRD/DEVELOPMENT HOLD`, `G7 SEALED`, `B1/B2 SCOPED ACCEPTED`, `Independent Oracle SEALED & SCOPED ACCEPTED`, `Subject Proof PENDING CLAUDE INDEPENDENT AUDIT`, `Full Afterprime FD-01 B / XAUUSD B3/B4 BLOCKED`, `AR03/AR04 HOLD`, `WP01 PARTIALLY VERIFIED`, `WP02/G0 BLOCKED`
- **Owner Merge Rule:** Owner merge only. No merge to `main`, no edits to PR #15, no `.ex5` redistribution in Git or audit ZIP.

## SOP ACK (`SOP-EAX-20270101-01`) & One-Writer Handoff

`ACK: Antigravity explicitly read and applied tracked .agents/skills/quant-pro/SKILL.md (§0A SOP-EAX-20270101-01), AGENTS.md, Karpathy principles, and the F-01–F-06 acceptance matrix at 254a5ff, verified git fetch/rev-parse across origin/main aac2856e5a58d298e43b1045c10fdd3bcccfe8aa, PR #14 baseline 633922ad50fe4fe28fb362f5adfe31420f953efc, and immutable PR #15 oracle a561d25bb12d735901325f83c2b282ac1b0b3810, operated as temporary sole subject writer under owner authorization #issuecomment-8307428651, preserved PR #15 immutable and all safety gates (D01, HOLD, FD-01 B, G7 SEALED, owner merge), and recorded this unique append-only journal. ACK confirms reading and applying the SOP, not authorization.`

## Pinned Immutable Oracle & Upstream References (Zero Modification)

- **`oracle_seal.json` (`seal_payload_sha256`):** `471171ca799a67d50e3796b44d737dbc45892df9909675c0f1e1e050b1d56264`
- **`oracle_seal.json` (file SHA-256):** `ab2f63b55cc441898d955b33780492a9e81ca31c4a3cccc133a86d910ab594e3`
- **`comparator.json` (file SHA-256):** `23a1dc8f743c3f147ccf749f3478ac9ac0c3f152aeaa603fd08725834f19584c`
- **`oracle_rows.json` (file SHA-256):** `d07c0a3f29cd653a44b9b9a4880eb3be222ca60cfb96c16c6e16e210795280e5`
- **`fixture.json` / `Manufactured.mqh`:** `4e067d780bc14cddac1e34af337895597aa259ed30fc07fe0cb73648d78b116a` / `9bc779cdca2cf35239615f0de02587c78116a2c4ce35367504240d19ba6a93b5`
- **Tolerance Relaxation:** `False` (100% exact IEEE-754 `u64` bitwise equality required and observed).

## Scoped Temporary `NSS0` Isolation, WFP Enforcement & Cleanup Evidence

1. **Pre-Dispatch Controls & `NSreject01` Negative Control:**
   - Pre-change ActiveStore outbound block rules: `3` (Codex rules only); `0` Allow rules matching `*terminal64*`; `0` reparse points along `NSS0` path.
   - `NSreject01` verified strictly offline: path digest `3b61bab7...` vs actual file (`8,324 B`, `c56756fc...`) -> `REJECTED_BEFORE_DISPATCH`; `terminal64.exe` absent (`False`); never launched; zero firewall rule created.
   - `SHGetFolderPathW` verified under redirected child process context: `SH_ROAMING`, `SH_LOCAL`, `SH_DOCUMENTS` all resolved strictly inside `NSS0\profile\...`.
2. **Task-Owned `NSS0` Deny-Only Rules & Kernel WFP Verification (Verified Before Dispatch):**
   - Created `4` rules scoped strictly to canonical `NSS0\terminal64.exe` (`fd9bbf72...`): `EAX_TMP_AR02_SUBJECT_NSS0_{OUT,IN,LOOP_TCP,LOOP_UDP}` (`Profile=Any`, loopback `127.0.0.0/8,::/127`).
   - Parsed `netsh wfp show filters` XML: `36` kernel WFP filters matched exact NT device path `\device\harddiskvolume3\...\disposable-mt5-fixture\nss0\terminal64.exe`: `24` `FWP_ACTION_BLOCK` filters across `FWPM_LAYER_ALE_AUTH_CONNECT_V4/V6` and `FWPM_LAYER_ALE_AUTH_RECV_ACCEPT_V4/V6`, plus `12` standard Windows Firewall `FWP_ACTION_PERMIT` bind/listen entries paired with the inbound `RECV_ACCEPT` block.
   - Live runtime telemetry across all `4` `NSS0` sessions: `479` live TCP polls (`47 + 57 + 315 + 60`) observed **`0` remote established TCP connections**, **`0` UDP endpoints**, **`0` child/helper processes**, `MQL5.community authorization failed`, `accounts.dat=0`, `.chr=0`, and history strictly scoped to `5` files under `bases/Custom/history/EAX_SYN_AR02_70102/`.
   - **Explicit Audit Disclosure:** Windows global WFP Event ID `5152/5157` auditing was `No Auditing` and `LogBlocked=False`; left unchanged per no-global-policy-change mandate.
3. **Post-Run Cleanup & Non-Interference:**
   - Verified `FIXTURE_PROCS_ALIVE=0` before removing ONLY `EAX_TMP_AR02_SUBJECT_NSS0_*` (`REMOVING_TEMP_RULES=4`, `POST_TEMP_RULE_COUNT=0`).
   - Verified `POST_OUTBOUND_BLOCK_COUNT=3` (all three Codex rules preserved with original GUIDs) and profiles unchanged.
   - Removed temporary staged service `.ex5` binaries from `NSS0\MQL5\Services\`; re-verified pre/post SHA-256 of `terminal64.exe`, `MetaEditor64.exe`, and original + `NSS0` read-only `A`/`B`/`J` EX5 binaries (`100%` match; `0` `.ex5` in Git or audit ZIP).
   - Active Afterprime terminal (`PID 6956`), MetaEditor (`PID 9824`), PR #15 (`a561d25b...`), root `main` (`153fc092...`), and Dukascopy dirty checkout (`9bf63424...`, `config.yaml` `59874679...`) remained untouched.

## Native Subject Architecture, Compilation & RED → GREEN Results

Unlike the stateless direct-read oracle (`AR02Reference.mq5`), the subject (`AR02SubjectRed.mq5` / `AR02SubjectKernel.mqh`) implements the stateful multi-TF `NativeBinding` lifecycle (`3` simultaneous TF handles `[M1, M5, M15]`, atomic all-TF commit barrier, generation counter, full-digest + IEEE-754 typed-param identity key, active authorization gate, per-TF closed-bar baseline, sole public `Entry()` delivery path, bounded full-key consumption ledger, and cross-slot/candidate `HandleRegistry` calling real MT5 `IndicatorRelease` only when last logical owner retires).

All `8` services compiled via verified `MetaEditor64.exe` (`197dc3a0...`) with **`0 errors, 0 warnings`** (path-redacted logs in `reports/ar02-20270102/native-synth-subject/*.compile.txt`). Unified minimal diff archived in `reports/ar02-20270102/native-synth-subject/red-to-green.diff`.

### Session & Run Matrix (`NSS0`, Build 6410, `Allow Algo Trading = Off`, `exit 0`)

| Session / Service | PID | 90-Row Oracle Match | Checks | Failures | Handle Accounting (`acq / kept / rel / acks / rej`) | Key Finding |
| --- | ---: | :---: | ---: | ---: | --- | --- |
| **Session 1 — Original RED** (`AR02SubjectRed`) | `9756` | `90/90` exact bitwise | `26` | **`5`** | `91 / 15 / 76 / 76 / 0` | Exposes 3 genuine `AR02Logic.mqh` gaps promoted to native: `F01_pre_baseline_rejected`, `F01_equal_baseline_rejected`, `F01_restart_reinit_baseline`, `F02_reconfirm_unready_blocks`, `F05_ledger_capacity_fail_closed` (accepted B1/B2 invariants pass) |
| **Session 2 — Initial GREEN** (`AR02SubjectGreen`) | `9952` | `90/90` exact bitwise | `26` | **`0`** | `91 / 15 / 76 / 76 / 0` | All 90 oracle rows bit-for-bit identical; all 26 F-01–F-06 checks pass; `67/67` custom loads/removals (`A`/`B`/`J` only) |
| **Session 3 — `AR02SubMutBaseline` (F-01)** | `11132` | n/a (`capture90=0`) | `25` | **`3`** | `61 / 15 / 46 / 46 / 0` | Kills baseline bypass: `F01_pre_baseline_rejected`, `F01_equal_baseline_rejected`, `F01_restart_reinit_baseline` |
| **Session 3 — `AR02SubMutReconfirm` (F-02)** | `11132` | n/a | `25` | **`1`** | `61 / 15 / 46 / 46 / 0` | Kills unconditional reconfirm: `F02_reconfirm_unready_blocks` |
| **Session 3 — `AR02SubMutAuth` (F-04)** | `11132` | n/a | `25` | **`1`** | `61 / 15 / 46 / 46 / 0` | Kills auth bypass: `F04_invalid_static_denies_fresh` |
| **Session 3 — `AR02SubMutReadiness` (F-04)** | `11132` | n/a | `25` | **`5`** | `43 / 21 / 22 / 22 / 0` | Kills readiness/marker bypass: `F02_*`, `F03_genuine_wrong_marker`, `F03_injected_fault_matrix` |
| **Session 3 — `AR02SubMutCommit` (F-04)** | `11132` | n/a | `25` | **`5`** | `40 / 23 / 17 / 17 / 0` | Kills premature partial replacement publish: `F04_commit_barrier_atomic`, `F02_failed_replace_preserves`, `F03_injected_fault_matrix`, `F05_ownership_peer_reads`, `F05_typed_change_j20_to_j205` (all `F01` checks intact) |
| **Session 3 — `AR02SubMutOwner` (F-04/F-05)** | `11132` | n/a | `25` | **`11`** | `55 / 0 / 55 / 46 / 9` | Kills ownership bypass: `kept=0`, real MT5 `IndicatorRelease` fails `9` times (`rejected_acks=9`), `peer` live `CopyBuffer` fails (`F05_ownership_peer_reads ok=0`), `logical_and_native_balance ok=0` |
| **Session 4 — Final Restored GREEN** (`AR02SubjectGreen`, same EX5 `80fe7d11...`) | `10248` | `90/90` exact bitwise | `26` | **`0`** | `91 / 15 / 76 / 76 / 0` | Bitwise identical to Session 2 GREEN and sealed PR #15 oracle; `67/67` custom loads/removals |

## F-01 through F-06 Traceability & Explicit `NOT VERIFIED` Boundaries

- **F-01 (`VERIFIED` within synthetic scope):** `DeliverInternal` is `private`; `Entry()` is sole public delivery path; isolated `TestSeamDeliver` strictly for ledger isolation; pre-baseline, equal-open, post-baseline once, and restart/reinit baseline verified on real native bars; `AR02SubMutBaseline` killed (`3` targeted failures).
- **F-02 (`VERIFIED` within synthetic scope):** Failed replacement across TF 0/1/2 preserves trusted active observations & peer while blocking delivery; same-config reconfirm re-probes all 3 active handles (`IndicatorParameters`, `BarsCalculated`, `CopyBuffer`, causal closed bar), blocks when TF1 is unready, and restores `authorized=true` without generation churn on clean reprobe; `AR02SubMutReconfirm` killed (`1` targeted failure).
- **F-03 (`PARTIALLY VERIFIED` — genuine vs injected cleanly separated):**
  - **Genuine MT5 faults verified safely with pinned artifacts:** `MISSING_PROVIDER` (`iCustom` -> `handle=-1`, `err=4802`), `ONINIT_BUILTIN` (`iMACD(fast=0)` -> `handle=-1`, `err=4002`), `COPYBUFFER_BAD_BUF` (`CopyBuffer(buf=99)` -> `-1`, `err=4806`), `COPYBUFFER_SHORT_OOR` (`CopyBuffer(shift=2000)` -> `-1`, `err=4806`), `WRONG_CLOSED_BAR` (`CopyRates` adjacent bar `978396180 != 978396240`), `WRONG_MARKER` (pinned `B` `2002.050025` validated against `A` `1001.05`), and `BARS_CALC_INITIAL_PROBE` (`BarsCalculated` immediately after `iCustom(J20,M15)` observed genuine transient `bc=-1`, `err=4806`).
  - **Injected fault matrix explicitly labeled `class=INJECTED`:** `5` fault kinds × `3` TFs (`15` abort cases) verified clean.
  - **Unsupported / `NOT VERIFIED`:** Custom EX5 `OnInit` rejection is explicitly **`NOT VERIFIED`** (never dispatched an unpinned fault EX5).
- **F-04 (`VERIFIED` within synthetic scope):** Invalid static requests (`period=1.0`, duplicate TF `PERIOD_M5`) deny fresh unused post-baseline delivery (`cut=1500`) without consuming ledger; all `4` independent discriminating mutants (`Auth`, `Readiness`, `Commit`, `Owner`) killed cleanly.
- **F-05 (`VERIFIED` within synthetic scope; physical reclamation `NOT CLAIMED`):** `HandleRegistry` tracks all active/candidate/alias/peer claims; `peer` genuinely reads live MT5 `CopyBuffer` after `e` switches away (`SUB|KEEP`); native `MACD -> J20 -> J20.5 -> MACD` verifies typed IEEE-754 double change (`20.0` vs `20.5`, distinct `bitsA`) and same-bar non-renewal across `A->B->A` & direction flip; independent slot/TF deliver once; bounded capacity fails closed and recovers only after reinit + trusted reprobe. Logical owner counts and `IndicatorRelease` acknowledgement are tracked separately with **no claim of physical OS/MT5 memory reclamation**.
- **F-06 (`VERIFIED` within synthetic scope):** Full structured transition records (`HANDLE`/`PARAM`/`COMMIT`/`ABORT`/`KEEP`/`RELEASE`/`FAULT`/`ROW`/`CHECK`/`END`) verified across all `4` sessions + `10/10` offline verifier negative controls (`verify_subject.py` exit `0`), external hash reconciliation, and standalone Claude offline audit ZIP (`eax-ar02-native-synth-subject-audit-20270102.zip`).

## Explicit Limits & Mandatory Independent Review

1. **Sequential Operator Disclosure:** Antigravity sequentially executed the frozen oracle (PR #15) and this native subject proof (PR #14). Antigravity **cannot self-accept** subject proof; **Claude independent offline audit is mandatory** before Architecture Desk disposition.
2. **Synthetic Scope Only:** Covers manufactured custom symbol `EAX_SYN_AR02_70102` only; zero broker/market data accessed. Full Afterprime `FD-01 B` / XAUUSD B3/B4 and Strategy Tester parity remain **`BLOCKED`**.
3. **Reproduction Commands:**
   - Inside PR #14 checkout: `python -B -I reports/ar02-20270102/native-synth-subject/verify_subject.py`
   - From unpacked Claude audit ZIP (`reports/ar02-20270102/native-synth-subject/eax-ar02-native-synth-subject-audit-20270102.zip`): `python -B -I audit_offline.py`

## Next Action

Hand off PR #14 commit and self-contained offline audit ZIP (`reports/ar02-20270102/native-synth-subject/eax-ar02-native-synth-subject-audit-20270102.zip`) to Claude for independent audit and Architecture Desk disposition. Owner merge only; no automatic merge.

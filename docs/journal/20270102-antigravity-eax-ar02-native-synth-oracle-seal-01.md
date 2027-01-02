# Journal — EAX-AR02-NATIVE-SYNTH-ORACLE-01 (Independent Native Oracle Execution & Seal)

## Task & Governance Metadata

- **Task ID:** `EAX-AR02-NATIVE-SYNTH-ORACLE-01`
- **Role / Writer:** `Antigravity` (Independent Reference Custodian & temporary operational PIC; D01 preserved; Codex PR #14 untouched)
- **Timestamp (WIB):** `2027-01-02T19:16:00+07:00`
- **SOP ID:** `SOP-EAX-20270101-01` (tracked in `.agents/skills/quant-pro/SKILL.md` §0A)
- **Canonical `origin/main`:** `aac2856e5a58d298e43b1045c10fdd3bcccfe8aa`
- **Codex PR #14 Baseline HEAD:** `633922ad50fe4fe28fb362f5adfe31420f953efc` (`proof/eax-ar02-immutable-ex5-20270102`, read-only / untouched)
- **PR #15 Entry Baseline HEAD:** `8f692862398b6892e8afd754b905091802675024` (`docs/eax-ar02-xauusd-data-01-20270102`)
- **Owner Authorization (`EXECUTION APPROVED`):** `https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/15#issuecomment-8306239165`
- **Prior Mandate:** `https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/15#issuecomment-8306054806`
- **Applicable Owner Decisions:** `MDR-20261231-29`, `MDR-20270101-01`, `D01`, `FD-01 B`, `FD-02 A`, `FD-03 A`, `FD-04 A`
- **Global Gate Status:** `NOT READY / DISARMED`, `LOGICAL DESIGN FROZEN`, `PRD/DEVELOPMENT HOLD`, `G7 SEALED`, `B1/B2 SCOPED ACCEPTED`, `AR03/AR04 HOLD`, `WP01 PARTIALLY VERIFIED`, `WP02/G0 BLOCKED`, `Full Afterprime B3/B4 BLOCKED`, `Subject Execution (NSS0/NSreject01) BLOCKED pending Architecture Desk seal acceptance`
- **Risk Class:** Risk-critical verification evidence (bounded non-trading synthetic fixture only)
- **Owner Merge Rule:** Owner merge only. No merge to `main`, no edits to PR #14 branch, no `.ex5` redistribution in Git.

## SOP ACK (`SOP-EAX-20270101-01`)

`ACK: Antigravity explicitly read and applied tracked .agents/skills/quant-pro/SKILL.md (§0A SOP-EAX-20270101-01), verified git status/branch/HEAD across all active worktrees against canonical origin/main aac2856e5a58d298e43b1045c10fdd3bcccfe8aa, operated strictly within owner-approved bounded execution authority #issuecomment-8306239165, preserved D01/HOLD/FD-01 B/G7 SEALED/owner merge, and recorded this unique append-only journal. ACK confirms reading and applying the SOP, not authorization.`

## Scope & Out-of-Scope

- **In Scope:**
  1. Establish temporary scoped deny-only Windows Firewall isolation strictly for disposable `NSR1\terminal64.exe` and `NSR2\terminal64.exe`.
  2. Verify effective isolation in ActiveStore and WFP before dispatch.
  3. Execute two independent native reference runs (`NSR1`, `NSR2`) reusing existing compiled `AR02Reference.ex5` and immutable `A`/`B`/`J` EX5s (`Allow Algo Trading` unchecked).
  4. Validate all `180` reference rows (`90`/run) and `60` acquire/release pairs (`30`/run), typed parameters, `A`/`B`/`J20`/`J20.5`/`MACD` outputs, bitwise repeatability, closed-bar prefix-vs-extension stability, and `10` discriminating negative controls.
  5. Seal independent oracle & comparator under `reports/ar02-20270102/native-synth-oracle/`.
  6. Stop and remove fixture services, verify `0` fixture processes alive before removing task-owned temporary firewall rules, and verify post-run binary immutability & non-interference.
  7. Publish evidence on PR #15 and relay seal digests to PR #14.
- **Out of Scope (Preserved Untouched):**
  - Subject execution (`NSS0`, `NSreject01`), recompilation, fixture regeneration, global firewall changes, Windows account changes, Codex sandbox rule edits, active terminal interference, market data / Afterprime history access, trading, production code, PRD/tickets, G7, Dukascopy dirty checkout (`9bf6342`), Codex PR #14 worktree (`633922a`), and root `main` (`153fc09`).

## Execution & Isolation Evidence

### 1. Temporary Scoped Firewall Isolation (Pre / During / Post)

- **Reparse point check on fixture path:** `0` reparse points across `C:\EAX` through `disposable-mt5-fixture`, `NSR1`, and `NSR2`.
- **Pre-change state:** `PRE_OUTBOUND_BLOCK_COUNT=3` (Codex sandbox rules only); `Domain`/`Private`/`Public` profiles `Enabled=True`, `Inbound=Block`, `Outbound=Allow`.
- **During run (verified before dispatch):**
  - Created `8` temporary deny-only rules (`EAX_TMP_AR02_ORACLE_{NSR1,NSR2}_{OUT,IN,LOOP_TCP,LOOP_UDP}`) bound strictly to canonical `NSR1\terminal64.exe` and `NSR2\terminal64.exe`, `Profile=Any`, loopback CIDRs `127.0.0.0/8, ::/127`.
  - ActiveStore verification: `TEMP_RULE_COUNT=8`, `CODEX_RULES_PRESERVED=3`.
  - WFP verification (`netsh wfp show filters`): `WFP_MATCH_LINES=72`.
  - Runtime confirmation: both `nsr1.terminal.txt` and `nsr2.terminal.txt` logged `MQL5.community authorization failed` with zero broker/server connections.
- **Post-run cleanup (strictly after process termination):**
  - Process check before rule removal: `FIXTURE_PROCS_ALIVE=0`.
  - Removed ONLY `EAX_TMP_AR02_ORACLE_*` rules: `POST_TEMP_RULE_COUNT=0`.
  - Post-change state: `POST_OUTBOUND_BLOCK_COUNT=3` with all three Codex rules intact (`{F2D86FE4-9974-46D3-95AD-F5C04F12EB85}`, `{7F46EBDB-7017-4B5B-BE32-C44B8F25A068}`, `{D2774828-A230-409A-95F9-70EE1D1FC4D7}`), and `Domain`/`Private`/`Public` profiles unchanged (`Enabled=True`, `In=Block`, `Out=Allow`).

### 2. Pre-Run & Post-Run Binary Immutability (Zero `.ex5` in Git)

| Artifact | Bytes | Read-Only | Verified SHA-256 (Orig = NSR1 = NSR2 Pre & Post) |
| --- | ---: | :---: | --- |
| `terminal64.exe` | 121,120,528 | n/a | `fd9bbf7214ed3583c49af6816f243ff68245c1754e054b7a3dfb7b82e544cd82` |
| `AR02Reference.ex5` | 16,408 | `True` | `4f81dbad8fcb9b94610f2023b7f1bc75c2ee470f2b95800c27b8f4deb44bf68b` |
| `TPV_PinProviderA.ex5` | 8,448 | `True` | `3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6` |
| `TPV_PinProviderB.ex5` | 8,324 | `True` | `c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9` |
| `JackJill(bar)_MTF.ex5` | 43,802 | `True` | `66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6` |

### 3. Independent Runs (`NSR1` & `NSR2`) Lifecycle & Store Audit

| Check | `NSR1` | `NSR2` | Status |
| --- | --- | --- | --- |
| Process ID / Exit Code | `PID 11792` / `0` | `PID 7668` / `0` | `VERIFIED` |
| `Allow Algo Trading` | `Off` (`false`) | `Off` (`false`) | `VERIFIED` |
| Child Processes Observed | `0` | `0` | `VERIFIED` |
| Service Instance Cleanup | `1 -> 0` (`disabled`) | `1 -> 0` (`disabled`) | `VERIFIED` |
| Terminal Lifecycle | `started -> stopped -> disabled -> shutdown with 0` | `started -> stopped -> disabled -> shutdown with 0` | `VERIFIED` |
| Custom Indicator Loads / Removals | `24 / 24` | `24 / 24` | `VERIFIED` |
| `accounts.dat` / `.chr` Files | `0 / 0` | `0 / 0` | `VERIFIED` |
| History Store Scope | `5` files strictly under `bases/Custom/history/EAX_SYN_AR02_70102/` | `5` files strictly under `bases/Custom/history/EAX_SYN_AR02_70102/` | `VERIFIED` |
| Raw Experts Log (`UTF-16LE`) | `42,022 B` (`b7a88ddb...a26b6d`) | `42,022 B` (`dc58adde...de47daf`) | `VERIFIED` |
| Raw Terminal Log (`UTF-16LE`) | `11,930 B` (`795499af...5691d5`) | `12,340 B` (`408997c5...0556ed`) | `VERIFIED` |

### 4. Offline Verification Summary (`python -B -I reports/ar02-20270102/native-synth-oracle/verify_oracle.py`)

- **Reference Rows:** `180` total (`90` unique rows/run = `15` prefix at `phase=1440` + `75` extension at `phase=1500`).
- **Acquire/Release & Typed Params:** `60` acquire/release pairs (`30`/run, all `err=0`, `ack=1`) + `60` `REF|PARAM` typed signatures (`p=0: kind=43, count=2, offset=1`; `p=1: kind=43, count=3, offset=1`; `p=2/3: kind=43, count=17, offset=1`; `p=4: kind=23, count=4, offset=0`).
- **Provider A (`p=0`) & B (`p=1`):** `18` rows each; exact mathematical match to `close[idx] - close[idx-5]`; `A` dirs `{+1: 14, -1: 4, 0: 0}`, `B` exact opposite `{+1: 4, -1: 14, 0: 0}`; exact IEEE-754 marker bits `4652016544738862694` (`1001.05`) and `4656519924573858798` (`2002.050025`).
- **JackJill MTF `J20` (`p=2`) vs `J20.5` (`p=3`):** `18` rows each; finite non-`EMPTY_VALUE`; dirs `{+1: 10, -1: 8, 0: 0}`; buffer 3 exact discrete agreement with sign of buffer 2; **`18/18` distinct `bitsA_u64` between `J20` and `J20.5`** (proving `TYPE_DOUBLE` `20.0` vs `20.5` fidelity without integer truncation).
- **Native `iMACD(12,26,9,PRICE_CLOSE)` (`p=4`):** `18` rows; finite non-`EMPTY_VALUE`; dirs `{+1: 10, -1: 8, 0: 0}`; independent Python EMA(12)/EMA(26)/SMA(9) cross-check max absolute error `2.842e-14` (main) and `2.309e-14` (signal).
- **Bitwise Repeatability (`NSR1` vs `NSR2`):** `100%` exact payload & IEEE-754 `u64` bit equality across all `184` lines and all `90` rows (zero tolerance relaxation).
- **Closed-Bar Stability (`phase=1440` vs `phase=1500` at `cut=1440`):** `15/15` (`100%`) bitwise-identical `(open, close, bufA, bufB, bitsA_u64, bitsB_u64, dir)` with exact shift increment `+60/+12/+4` for M1/M5/M15.
- **Negative Controls (`10/10` rejected with exact reason code):** `wrong_tf`, `adjacent_bar`, `swapped_buffers`, `mutated_ieee754_bit`, `mutated_direction`, `truncated_row_count`, `duplicate_row_key`, `failed_release_ack`, `wrong_param_signature`, `prefix_stability_drift`.
- **Hygiene & Security Audit:** `SECURITY_LEAKS=0`, `CRLF_FILES=0`, `EX5_FILES=0`.

## Sealed Artifact Digests (`reports/ar02-20270102/native-synth-oracle/`)

- **`oracle_seal.json` (`seal_payload_sha256`):** `471171ca799a67d50e3796b44d737dbc45892df9909675c0f1e1e050b1d56264`
- **`oracle_seal.json` (file SHA-256):** `ab2f63b55cc441898d955b33780492a9e81ca31c4a3cccc133a86d910ab594e3`
- **`manifest.json` (file SHA-256):** `0341a0f943459d376b97cf2d5a7a5c97ce2e2f6e40f71521aae749dcceee52fa`
- **`oracle_rows.json` (file SHA-256):** `d07c0a3f29cd653a44b9b9a4880eb3be222ca60cfb96c16c6e16e210795280e5`
- **`comparator.json` (file SHA-256):** `23a1dc8f743c3f147ccf749f3478ac9ac0c3f152aeaa603fd08725834f19584c`
- **`provenance.json` (file SHA-256):** `765d0f109d98e85fcb820a45140dee374f8000a6df051dc2ca4cfd6dc12f3b1d`
- **`verify_oracle.py` (file SHA-256):** `df6f7b31ad870f9b0b237172bada1a7dfb586c242e378cbe9cdb4e9f6432bcb9`
- **`verification.json` (file SHA-256):** `eafd0047eb598edd1fa586edb330ff848703ba9cbce6d0c354ab821ca747a2db`

## Explicit Limits & Remaining Blockers

1. **Synthetic Only:** Evidence covers manufactured synthetic series `EAX_SYN_AR02_70102` only; zero broker or market data accessed.
2. **Full Afterprime `FD-01 B` / XAUUSD B3/B4 Remains `BLOCKED`:** Separate development-only Afterprime XAUUSD snapshot acquisition and owner boundary approval remain unresolved.
3. **Subject Execution Remains `BLOCKED`:** Neither `NSS0` nor `NSreject01` has been executed. Subject dispatch MUST wait for Architecture Desk acceptance of this sealed oracle (`471171ca799a67d50e3796b44d737dbc45892df9909675c0f1e1e050b1d56264`) and explicit execution authorization.

## Next Action & Continuation Prompt

- **Next Action:** Architecture Desk review and formal acceptance/rejection of the independent native oracle seal on PR #15 (`oracle_seal.json` payload SHA-256 `471171ca799a67d50e3796b44d737dbc45892df9909675c0f1e1e050b1d56264`) before authorizing any isolated subject proof (`NSS0` / `NSreject01`).
- **Owner / Architecture Desk Continuation Prompt:**
  > Review PR #15 sealed independent native oracle (`reports/ar02-20270102/native-synth-oracle/oracle_seal.json`, `seal_payload_sha256: 471171ca799a67d50e3796b44d737dbc45892df9909675c0f1e1e050b1d56264`) and confirm `python -B -I reports/ar02-20270102/native-synth-oracle/verify_oracle.py` passes cleanly. If accepted, issue explicit bounded authorization for the next scoped subject comparison (`NSS0` / `NSreject01`) against the frozen comparator (`23a1dc8f743c3f147ccf749f3478ac9ac0c3f152aeaa603fd08725834f19584c`), keeping `HOLD`, `D01`, `FD-01 B`, `G7 SEALED`, and owner merge intact.

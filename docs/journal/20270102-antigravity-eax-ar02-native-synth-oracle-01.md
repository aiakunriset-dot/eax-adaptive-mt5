# EAX-AR02-NATIVE-SYNTH-ORACLE-01 — Independent Pre-Dispatch Audit & Fail-Closed Sandbox Isolation Blocker

| Field | Value |
| --- | --- |
| `ENTRY_ID` | `EAX-AR02-NATIVE-SYNTH-ORACLE-01` |
| `TIMESTAMP_WIB` | `2027-01-02 18:50 WIB` (`UTC+07:00`) |
| `AGENT / ROLE` | `Antigravity` — Temporary Operational PIC & Independent Reference Custodian (independent of Codex subject outputs) |
| `MANDATE_REFS` | [`PR #15#8306054806`](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/15#issuecomment-8306054806), [`PR #14#8305881732`](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8305881732), [`PR #14#8305643983`](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8305643983), [`PR #14#8305762886`](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8305762886) |
| `SOP_ACK` | `SOP-EAX-20270101-01` (`Quant-Pro` + Karpathy) — read and applied tracked `AGENTS.md`, `.agents/skills/quant-pro/SKILL.md` (`SHA-256: 08f1532ad5f0b7d27b2a61ffea592ec99e405bb7b00e5a1f5e97acf08821bdd0`), `docs/DECISIONS.md`, `docs/spec/ACTIVE-DESIGN.md`, `docs/spec/HANDOFF-CURRENT.md`, `docs/notion-migration/START-HERE.md`, Codex PR #14 `633922a` journal & sources, and mandates `8306054806`/`8305881732`/`8305643983`/`8305762886`. |
| `REFS VERIFIED` | Canonical `origin/main` `aac2856e5a58d298e43b1045c10fdd3bcccfe8aa`; Codex PR #14 `633922ad50fe4fe28fb362f5adfe31420f953efc`; PR #15 entry HEAD `50b1c141a3e2077a84b81b5303dee4d828ac3f84` on `docs/eax-ar02-xauusd-data-01-20270102` |
| `VERDICT` | **PRE-DISPATCH AUDIT `VERIFIED` · `NSR1`/`NSR2` EXECUTION `BLOCKED` (NO VERIFIED OFFLINE SANDBOX FOR ANTIGRAVITY ACCOUNT) · INDEPENDENT ORACLE `NOT SEALED`** |

> **Fail-Closed Stop Honored Verbatim (`PR #14#8305881732`):** *"Use only proven offline sandbox, isolated profile, separate clean roots, no shared state, no login, no broker, no tester. **If your execution account lacks verified isolation stop and report.**"* Zero `terminal64.exe` launches, zero firewall/account modifications, zero `AR02Reference.ex5` copies into `NSR1`/`NSR2`, zero `NSS0`/`NSreject01` access, zero subject dispatch, zero market data or G7 access, and zero edits to PR #14 occurred.

---

## 1. Exact Execution Blocker (Sandbox Identity & Firewall Mismatch)

| Check | Exact Command Output (Verified `2027-01-02 18:46–18:47 WIB`) | Gate Verdict |
| --- | --- | --- |
| Antigravity shell user & SID (`whoami /user`) | `win-0t82ig2lbq9\administrator` · `SID: S-1-5-21-1260321745-1262413113-3082691816-500` | Unisolated host Administrator |
| Active firewall profiles (`Get-NetFirewallProfile -PolicyStore ActiveStore`) | `Domain`, `Private`, `Public`: all `Enabled=True`, `DefaultInboundAction=Block`, **`DefaultOutboundAction=Allow`** | Outbound allowed by default |
| Active outbound block rules (`Get-NetFirewallRule -PolicyStore ActiveStore -Enabled True -Direction Outbound -Action Block`) | Exactly **3** rules (`codex_sandbox_offline_block_outbound`, `codex_sandbox_offline_block_loopback_tcp`, `codex_sandbox_offline_block_loopback_udp`), **all** scoped exclusively to `LocalUser=O:LSD:(A;;CC;;;S-1-5-21-1260321745-1262413113-3082691816-1001)` (`CodexSandboxOffline`) | **FAIL for `...-500` (`Administrator`)** |
| Running MT5 processes (`Get-Process -Name terminal64,metatester64`) | None observed at inspection | Clean host state |

- **Why Execution Stopped:** Launching `terminal64.exe` directly under `Administrator` (`...-500`) has **zero** outbound or loopback firewall block, violating the mandatory *"existing effective broker egress denial"* gate (`8305643983` §1, `8305881732`, `8306054806`). Modifying Windows Firewall rules, creating a new local user, or resetting/bypassing `CodexSandboxOffline` (`...-1001`) credentials is explicitly prohibited by *"No network/account settings changes"* (`8305643983`, `8306054806`) and host access-control boundaries.
- **Consequence:** `NSR1` and `NSR2` were **not** launched (`observed_reference_rows = 0`); independent oracle remains **`NOT SEALED`**; subject execution remains **`BLOCKED`**.

---

## 2. Independent Pre-Dispatch Verification Completed (`VERIFIED`)

All pinned artifacts from Codex commit `633922ad50fe4fe28fb362f5adfe31420f953efc` were independently reviewed and hash-verified prior to the sandbox gate stop:

### 2.1 Pinned Source, Fixture & Offline Verification (`7/7` Exact LF SHA-256 Match)

| Artifact (`reports/ar02-20270102/native-synth/`) | Verified LF SHA-256 | Match vs `manifest.json` / Preregistration |
| --- | --- | --- |
| `AR02Reference.mq5` | `1a6d10ac782a0d624c8ca6c9c6f3d95a92b46cd34248ce0f5ae5b15f49d10abd` | MATCH (`8305881732` + `manifest.json`) |
| `Manufactured.mqh` | `9bc779cdca2cf35239615f0de02587c78116a2c4ce35367504240d19ba6a93b5` | MATCH (`8305881732` + `manifest.json`) |
| `fixture.json` | `4e067d780bc14cddac1e34af337895597aa259ed30fc07fe0cb73648d78b116a` | MATCH (`8305762886` + `manifest.json`) |
| `fixture.py` | `1b8a2add52f99692ec4a8bfa5606df852fc010b1d9925919c64b2f96fd85dde7` | MATCH (`manifest.json`) |
| `staging.json` | `8c8489448cc73e3b0e0da90967ce85086830f3838f97e395f3b3de3178687613` | MATCH (`manifest.json`) |
| `provenance.json` | `011a18f09b78b845546b04017ede65898a02822ef7e95f3497bf65dfc7276c56` | MATCH (`manifest.json`) |
| `verify_grid.py` | `5e1267808f15ed78159b15186238d2f45dcaeaf42da0469d6f028cc5b06ffdb3` | MATCH (`manifest.json`) |

- **`python -B -I verify_grid.py`:** Exit `0` — confirmed `fixture.json` (`m1_sha256: bda96c2c8381a1477b8a175b80693734d60d4c39cff22d33932b558376f7c3d0`), 6 manufactured grids (`1440/288/96`, `1500/300/100`), `90` unique expected row keys, and offline TF/bar/buffer key negatives.

### 2.2 Compiled Reference Binary, Standalone Terminal & Immutable A/B/J Deployment (`11/11` Exact Match)

| Artifact | Location / Role | Bytes | Verified SHA-256 | Attributes / Path Chars |
| --- | --- | ---: | --- | --- |
| `AR02Reference.ex5` | `%TEMP%\EAX-NS-R01\AR02Reference.ex5` | `16,408` | `4f81dbad8fcb9b94610f2023b7f1bc75c2ee470f2b95800c27b8f4deb44bf68b` | Compile log `0 errors, 0 warnings` |
| `terminal64.exe` | `disposable-mt5-fixture\terminal64.exe` | — | `fd9bbf7214ed3583c49af6816f243ff68245c1754e054b7a3dfb7b82e544cd82` | Matches `provenance.json` |
| `TPV_PinProviderA.ex5` (v1.00) | Original + `NSR1` + `NSR2` (3 copies) | `8,448` | `3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6` | `NSR1`/`NSR2`: `ro=True`, `226` chars |
| `TPV_PinProviderB.ex5` (v2.00) | Original + `NSR1` + `NSR2` (3 copies) | `8,324` | `c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9` | `NSR1`/`NSR2`: `ro=True`, `226` chars |
| `JackJill(bar)_MTF.ex5` (v1.02) | Original + `NSR1` + `NSR2` (3 copies) | `43,802` | `66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6` | `NSR1`/`NSR2`: `ro=True`, `227` chars |

- Verified `NSR1` and `NSR2` each contain **exact `FILE_COUNT=3`** (zero shadow binaries, zero extra files). `NSS0` and `NSreject01` were not accessed.

### 2.3 Independent Static Review of `AR02Reference.mq5` & Offline A/B Mathematical Derivation

- **Code Audit (`AR02Reference.mq5` + `Manufactured.mqh`):** Zero subject includes, selectors, handles, caches, trade/order APIs, DLL imports, or broker symbols; `CustomSymbolCreate(SYN, "EAX", NULL)` enforces `SYMBOL_TRADE_MODE_DISABLED`; `PA`/`PB`/`PJ` full-digest paths match `A`/`B`/`J`; `Types()` checks exact typed parameters for `A(5)`, `B(5, 0.25)`, `J20(PERIOD_CURRENT, PRICE_CLOSE, 20.0, 81, false)`, `J20.5(..., 20.5, 81, false)`, and `MACD(12, 26, 9, PRICE_CLOSE)`; exact `30` acquires/releases (`2 phases × 3 TFs × 5 providers`) and `90` unique rows (`15` prefix + `75` extension) with `BarsCalculated == n`, `CopyBuffer == 1`, and per-bar close verification against `close_units()`.
- **Independent Python A/B Derivation (`36` rows / `18` pairs on `fixture.py`):**
  - `A` marker `1001.05` → IEEE-754 unsigned bits `4652016544738862694`; `B` marker `2002.050025` → IEEE-754 unsigned bits `4656519924573858798`.
  - Exact lag-5 close direction counts across the `18` `(phase, tf, cutoff)` pairs: `A = {+1: 14, -1: 4, 0: 0}`, `B = {+1: 4, -1: 14, 0: 0}` (strictly opposite on all 18 pairs).
  - Native `J20`/`J20.5`/`MACD` outputs, `BarsCalculated` readiness, runtime loader resolution, bitwise repeatability across `NSR1`/`NSR2`, and closed-bar stability remain **`NOT VERIFIED`** until isolated execution is unblocked.

---

## 3. Smallest Owner Options to Unblock `NSR1`/`NSR2` Execution (Choose One)

1. **Option O-1 (Recommended While Codex Is Quota-Paused — Scoped Temporary Firewall Block for Disposable Roots Only):** Owner explicitly authorizes adding temporary, reversible Windows Firewall outbound block rules scoped strictly to the two disposable executables `...\NSR1\terminal64.exe` and `...\NSR2\terminal64.exe` (blocking external + loopback traffic for those two binaries only, without altering active terminal or default host firewall posture) — OR creates/provisions an owner-controlled offline local user for Antigravity — after which Antigravity immediately executes `NSR1` & `NSR2`, validates all 90 rows/30 acquires/bitwise repeatability/negatives, verifies cleanup/post-hashes, and seals the independent oracle.
2. **Option O-2 (Owner-Executed Offline Capture, Antigravity Independent Verification & Seal):** Owner executes the two clean `NSR1` & `NSR2` portable runs locally under an owner-isolated offline account/air-gapped session and hands the raw `NSR1`/`NSR2` logs & post-run roots to Antigravity for independent verification, negative-control checks, and sealing.
3. **Option O-3 (Defer Until `CodexSandboxOffline` Runner Available):** Hold `NSR1`/`NSR2` dispatch until an approved offline-sandboxed runner executing under `CodexSandboxOffline` (`...-1001`) can run without network/account changes.

---

## 4. Non-Interference & Preserved Gates

- Root `main` (`153fc09`), Codex PR #14 worktree (`633922a`), dirty Dukascopy worktree (`9bf6342`), active Colab downloader, `NSR1`/`NSR2` staged roots, `NSS0`/`NSreject01`, Windows Firewall, and Windows user accounts remain **100% unchanged**.
- Preserved: `FD-01 B` (full Afterprime `XAUUSD` `BLOCKED`), `B1/B2` scoped `ACCEPTED`, `F-01–F-06` native subject regression pending, `Quant-Pro`, Karpathy, `D01`, owner merge, `AR03` collection / `AR04` `HOLD`, `WP01` `PARTIALLY VERIFIED`, `WP02/G0` `BLOCKED`, deferred `OPS-LOCAL-01/02` & `OPS-ICM-01`, `LOGICAL DESIGN FROZEN`, `PRD/DEVELOPMENT HOLD`, `G7 SEALED`, `NOT READY / DISARMED`.

---

## 5. Continuation Prompt

```text
Resume EAX-AR02-NATIVE-SYNTH-ORACLE-01 on PR #15 (docs/eax-ar02-xauusd-data-01-20270102) aligned with Codex PR #14 (633922ad50fe4fe28fb362f5adfe31420f953efc) and canonical main aac2856e5a58d298e43b1045c10fdd3bcccfe8aa.
Read AGENTS.md, .agents/skills/quant-pro/SKILL.md (SOP-EAX-20270101-01), PR #15 comment 8306054806, PR #14 comments 8305643983/8305762886/8305881732, and docs/journal/20270102-antigravity-eax-ar02-native-synth-oracle-01.md; issue fresh SOP ACK.

Verified state (2027-01-02 18:50 WIB):
- Pre-dispatch audit 100% VERIFIED: 7/7 source/fixture LF SHA-256 match, verify_grid.py exit 0 (6 grids, 90 keys), AR02Reference.ex5 (16408 B, 4f81dbad...), terminal64.exe (fd9bbf72...), 9/9 original+NSR1+NSR2 A/B/J EX5 hashes (ro=True, 226/227 chars, FILE_COUNT=3 each), independent Python A/B math (36 rows, A 14/+1 4/-1, B exact opposite, IEEE-754 markers verified).
- Execution BLOCKED (fail-closed): Antigravity runs as Administrator (SID ...-500, firewall DefaultOutboundAction=Allow on all 3 profiles); all 3 active outbound/loopback block rules apply exclusively to CodexSandboxOffline (SID ...-1001). Per 8305881732 ("If your execution account lacks verified isolation stop and report") and "No network/account settings changes", zero processes launched and oracle remains NOT SEALED.

Owner decision needed to unblock NSR1/NSR2:
- Choose O-1 (authorize temporary reversible program-scoped outbound/loopback firewall blocks strictly for NSR1\terminal64.exe and NSR2\terminal64.exe, or owner-provisioned offline user for AG), O-2 (owner executes NSR1/NSR2 offline and hands raw logs to AG for independent verification & seal), or O-3 (wait for CodexSandboxOffline runner).
Preserve Quant-Pro, Karpathy, D01, FD-01 B, B1/B2 ACCEPTED, F-01-F-06, owner merge, G7 SEALED, PRD/DEVELOPMENT HOLD, NOT READY/DISARMED.
```

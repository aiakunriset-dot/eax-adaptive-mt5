# EAX-MOLI-INT-01 — Moli Integration & Acceptance

- **Task ID:** `EAX-MOLI-INT-01` (follows `EAX-MOLI-EVAL-01` @ `1897c33`)
- **SOP ACK:** `SOP-EAX-20270101-01` — `2027-01-02 10:20 WIB` (`UTC+07:00`) — Antigravity (`D01`).
- **Canonical `main`:** `be7ea81a2bfc28b6970582f71837235d1764bc73`
- **Branch / PR:** `docs/eax-wf-lean-02-20270102` ([Draft PR #12](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/12)) — previous HEAD `1897c33265377d17da55c78fb443f7cc19adff5a`.
- **Governance State:** `D01` · Owner merge · `LOGICAL DESIGN FROZEN` · `PRD HOLD` · `DEVELOPMENT HOLD` · `G7 SEALED` · `NOT READY / DISARMED`.
- **Adoption Verdict:** **`CONDITIONAL GO — On-Demand CLI Web-Fetch Only`** for offline EAX technical/broker/quant research; **`BLOCK`** for EAX live/MT5 execution, permanent CDP services, and Claude Free automation. Zero new infrastructure added; Moli was NOT reinstalled.

---

## 1. Phase 1 — Verified Installed Binary & Shared Environment

- **Executable:** `C:\Users\Administrator\AppData\Local\Moli\bin\moli.exe` (`moli 1.1.39`, `109.08 MiB`)
- **Binary SHA-256:** `244ad273733fce134577a903cf3645f6e3d55b24e7afc0b06fb3268d700292f3`
- **Release ZIP SHA-256 (`v1.1.39`):** `b4c848a5724b248e6d65a01f72a90be03a09ee50af6642dac8a7cb3807e39fc8` (exact match to GitHub Release digest; `Apache-2.0 OR MIT`; Authenticode `NotSigned`)
- **Shared terminal availability:** `in_user_path: true` (available to both Antigravity and Codex shells with zero duplicate install; already-open terminals can call `%LOCALAPPDATA%\Moli\bin\moli.exe`).
- **Process cleanup:** `orphan_moli_procs: 0` after all 12 benchmark/validation runs. Zero persistent daemon/service.
- **Prior baseline metrics (`EAX-MOLI-EVAL-01`):** startup `--version` median `51.07 ms`; `example.com` `32.39–34.67 MiB` peak WS (`11.69–12.03 MiB` peak private); synthetic JS V8 execution verified; CDP loopback ready `131.6 ms` (`9.67 MiB` WS, `0` orphans).

---

## 2. Phase 2 — Official Moli Skills Optimization Matrix

No Node.js, Playwright, Chromium, permanent CDP service, or extra MCP server was introduced. `Quant-Pro` remains the sole engineering SOP.

| Skill (`~/.gemini/config/skills/`) | `SKILL.md` SHA-256 (8) | Integration Decision | Rationale |
| --- | --- | --- | --- |
| `moli-webfetch` | `f05972aa` | **ADOPT (on-demand CLI)** | Covers JS-rendered public docs, broker specs, JSON/Markdown extraction, and `--eval`. |
| `moli-websearch` | `ac2b17c9` | **FALLBACK ONLY** | Prefer built-in `search_web` first; search engines frequently gate CLI scrapers with CAPTCHAs. |
| `moli-cdp-server` | `126bfefe` | **DEFER / DO NOT ENABLE BY DEFAULT** | No current EAX requirement justifies Node/Playwright/Chromium or a persistent CDP server. |

---

## 3. Phase 3 — Functional Validation on 6 Authorized Public EAX Sources

Exact Win32 kernel counters (`GetProcessMemoryInfo` / `GetProcessTimes`), `--timeout-ms 12000`, zero auth/CAPTCHA bypass:

| Source URL | HTTP | Title Verified | JSON Elapsed / Peak WS | MD Elapsed / Bytes / Peak WS / Priv / CPU | Keyword Hits | Result |
| --- | ---: | --- | --- | --- | --- | --- |
| `mql5.com/en/docs/indicators/icustom` | `200` | `iCustom - Technical Indicators - MQL5 Reference` | `7,550.9 ms` / `67.42 MiB` | `2,303.5 ms` / `19,256 B` / **`69.29 MiB`** / `39.89 MiB` / `0.97 s` | `iCustom`, `handle`, `symbol` (3/3) | **PASS** |
| `afterprime.com/indices` | `200` | `Index CFD Trading: US500, NAS100 & More \| Afterprime` | `11,253.6 ms` / `94.29 MiB` | `12,784.1 ms` / `16,878 B` / **`91.07 MiB`** / `53.81 MiB` / `3.66 s` | `JPN225`, `NAS100` (2/2) | **PASS** |
| `afterprime.com/metals/xauusd` | `200` | `XAUUSD Spreads & Lowest Verified Trading Costs \| Afterprime` | `6,655.5 ms` / `91.14 MiB` | `11,772.8 ms` / `49,566 B` / **`86.15 MiB`** / `50.96 MiB` / `2.52 s` | `XAUUSD`, `100` (2/2) | **PASS** |
| `dukascopy-node.app/instruments` | `200` | `Forex, stock & crypto historical data: 1,506 instruments` | `1,701.9 ms` / `48.34 MiB` | `1,247.0 ms` / `10,578 B` / **`47.19 MiB`** / `19.23 MiB` / `0.56 s` | `jpnidxjpy`/`lightcmdusd`/`xauusd` (0/3 on landing page; IDs live on subpages) | **PARTIAL** |
| `arxiv.org/abs/1407.3025` *(extraction accuracy check)* | `200` | `[1407.3025] The optical variability of SDSS quasars...` | `5,090.4 ms` / `54.61 MiB` | `3,225.5 ms` / `6,508 B` / **`54.87 MiB`** / `25.14 MiB` / `0.91 s` | Correctly surfaced non-DSR paper (no hallucination) | **PASS (accuracy)** |
| `forex-station.com/` | `null` | *(timeout)* | `12,499.3 ms` / `91.98 MiB` | — | Not retried or bypassed | **BLOCKED (timeout)** |

- **Real-world RAM envelope:** `32–35 MiB` peak WS (simple pages like `example.com`) and **`47–94 MiB` peak WS** (`19–59 MiB` peak private) on JS-heavy public docs and broker sites, **`0` orphan processes**.
- **Source URL traceability:** JSON mode returns exact `final_url`, `status`, `redirect_chain`, `headers`, `title`, and rendered `html`.
- **Note on `arxiv` ID:** `1407.3025` actually points to an astrophysics paper (confirming faithful extraction without hallucinating Deflated Sharpe Ratio content; note DSR is a different SSRN/arXiv ID).

### Selection Criteria vs Existing Antigravity Tools

| Need | Preferred Tool | Why |
| --- | --- | --- |
| Quick keyword search / factual summary | Built-in `search_web` | Zero local RAM/CPU, lower CAPTCHA failure rate |
| Exact JS-rendered public doc / broker spec / JSON / `--eval` | **`moli fetch` (direct CLI)** | Deterministic stdout, `47–94 MiB` WS, `<1–13 s`, full URL/status traceability, zero GUI Chrome |
| Interactive authenticated UI / visual debugging | `browser` subagent | Required for stateful human/login flows (not measured RAM here: `DATA NOT AVAILABLE`) |
| External independent audit | **Claude Free Mobile (owner-mediated)** | Zero automation / credential / ToS risk |

---

## 4. Phase 4 — Claude Free Boundary (Mandatory)

- Claude Free remains an **independent external auditor** accessed via official **Claude Mobile / Web** through owner-mediated sanitized packages (D05-C ZIP `8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1`).
- **Strictly PROHIBITED:** `moli import`, `--cookie-jar`, `--disable-web-security`, `--insecure-disable-tls-host-verification`, session/credential extraction, auth/CAPTCHA bypass, automated consumer Claude inference, or undocumented endpoints.

---

## 5. Phase 5 — Shared Invocation Examples, Limits & Rollback

```powershell
# Preferred one-shot Markdown extraction (both Antigravity & Codex terminals):
moli fetch --timeout-ms 10000 --dump markdown "https://www.mql5.com/en/docs/indicators/icustom"

# Structured JSON with HTTP status, final_url, redirect_chain, and title:
moli fetch --timeout-ms 12000 --dump json "https://afterprime.com/indices"

# Already-open terminal fallback without restarting shell:
& "$env:LOCALAPPDATA\Moli\bin\moli.exe" fetch --timeout-ms 10000 --eval "document.title" "https://example.com"
```

- **Hard limits:** Read-only public URLs only; never pass EAX secrets, cookies, or private GitHub tokens to Moli; stop on timeout/anti-bot (`forex-station.com/` pattern) rather than bypassing; binary is `NotSigned` (verify pinned SHA-256 `244ad273...` on upgrades).
- **Rollback:** Exact 3-step PowerShell removal block (binary dir + User `PATH` + 3 skill dirs) is preserved in `docs/journal/20270102-antigravity-eax-moli-eval-01.md` §5.

---

## 6. Phase 6 — Continuity & Complete Continuation Prompt

All EAX checkpoints remain untouched: Draft PR #11 (`cdd87f1`), Draft PR #12 (this journal + Codex QA `4cdb579` + `EAX-DUKASCOPY-PERF-01` `9a73968`), active Dukascopy Colab downloader (`max_parallel_symbols=2`), dirty local Dukascopy worktree (`max_parallel_symbols=1`), D05-C offline ZIP (`8a9e0a9b...`), WP01, D05-B, AR02–AR04/F4, WP02/G0, and deferred OPS-LOCAL-01/02 & OPS-ICM-01 (PR #8 comment `8292517925`).

```text
Resume EAX Adaptive MT5 from Draft PR #12 (docs/eax-wf-lean-02-20270102) and canonical main be7ea81a2bfc28b6970582f71837235d1764bc73.
Read AGENTS.md, .agents/skills/quant-pro/SKILL.md (SOP-EAX-20270101-01), and docs/notion-migration/START-HERE.md before work.
Keep D01, Quant-Pro, owner merge, LOGICAL DESIGN FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, and NOT READY / DISARMED. Infrastructure expansion remains STOPPED.

Moli integration complete (2027-01-02):
- moli 1.1.39 verified (SHA-256 244ad273..., NotSigned, Apache-2.0 OR MIT, in User PATH, 0 orphans).
- CONDITIONAL GO as on-demand direct CLI web-fetch only (moli-webfetch adopted; moli-websearch fallback; moli-cdp-server deferred). Peak RAM 32-35 MiB simple / 47-94 MiB JS-heavy public docs (mql5, afterprime, dukascopy-node, arxiv verified; forex-station timed out at 12s).
- Zero Claude Free automation, credential extraction, moli import, or TLS bypass. Rollback in 20270102-antigravity-eax-moli-eval-01.md §5.

Core EAX next actions (owner-gated):
1. Review/merge Draft PR #11 and PR #12.
2. Privately relay sanitized D05-C ZIP (8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1) to Claude Free Mobile for PR #10 independent audit.
3. Decide on EAX-DUKASCOPY-PERF-01 (Opt-1..5) and post-backfill G0 prerequisites (36 empties, JP225/WTIUSD, explicit dev-only/G7 cutoff) + AR02-AR04/F4 prerequisites.
```

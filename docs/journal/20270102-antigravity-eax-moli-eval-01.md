# EAX-MOLI-EVAL-01 — Moli Rust Lightweight Client Evaluation

- **Task ID:** `EAX-MOLI-EVAL-01`
- **Candidate:** [`lexmount/moli`](https://github.com/lexmount/moli) (`v1.1.39`, Rust workspace, V8 `15.8.62.23-rusty`, dual license `Apache-2.0 OR MIT`)
- **SOP ACK:** `SOP-EAX-20270101-01` — `2027-01-02 10:08 WIB` (`UTC+07:00`) — Antigravity (`D01`).
- **Canonical `main`:** `be7ea81a2bfc28b6970582f71837235d1764bc73`
- **Branch / PR:** `docs/eax-wf-lean-02-20270102` ([Draft PR #12](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/12)) — previous HEAD `9a73968aac105248afb2265b370bc76467442ebd`.
- **Governance State:** `D01` · Owner merge · `LOGICAL DESIGN FROZEN` · `PRD HOLD` · `DEVELOPMENT HOLD` · `G7 SEALED` · `NOT READY / DISARMED`.
- **Verdict:**
  - **EAX Core / MT5 / Live Execution:** **`BLOCK`** (zero external CLI dependency allowed in EAX runtime).
  - **Offline Public Web Research / Doc & Broker-Spec CLI Utility:** **`CONDITIONAL GO (Portable Pinned Binary Only)`** — subject to owner disposition of the prior turn's global User `PATH` / skills install and strict security guardrails below.

---

## 1. Repository, Provenance & Security Assessment

| Item | Observed Fact |
| --- | --- |
| Repository | `lexmount/moli`, public, not archived, `25,784` stars, `pushed_at: 2027-01-02T02:46:19Z` |
| License | **`Apache-2.0 OR MIT`** (`license-metadata.json`, `LICENSE-APACHE`, `LICENSE-MIT`) |
| Pinned release | **`v1.1.39`** (`published_at: 2026-12-31T20:35:06Z`, non-prerelease; recent cadence `v1.1.37` → `v1.1.39` over 4 days) |
| Windows x64 archive | `moli-x86_64-pc-windows-msvc.zip` (`47,344,958 B`) |
| Verified archive SHA-256 | `b4c848a5724b248e6d65a01f72a90be03a09ee50af6642dac8a7cb3807e39fc8` (exact match to GitHub Release digest) |
| Extracted binary | `moli.exe` (`109.08 MiB` / `114,378,752 B` approx. uncompressed), SHA-256 **`244ad273733fce134577a903cf3645f6e3d55b24e7afc0b06fb3268d700292f3`** |
| Authenticode signature | **`NotSigned`** (`Get-AuthenticodeSignature`). No publisher code-signing cert; provenance relies strictly on pinned GitHub Release SHA-256. |
| Remote installer script | **NOT executed** (`irm ... | iex` avoided; ZIP downloaded and verified by SHA-256 before extraction). |

### Security Risk Controls (Mandatory for EAX)
1. **Unsigned binary risk:** Because `moli.exe` is `NotSigned`, pin exact release `v1.1.39` and verify SHA-256 (`244ad273...`) before upgrades. Do not auto-update.
2. **Prohibited flags & features:** `moli import` (`moli-cookie-import` beta), `--disable-web-security`, `--insecure-disable-tls-host-verification`, and `--cookie-jar` are **PROHIBITED** for EAX workflows.
3. **Claude Free boundary:** Never automate Claude Free inference, extract cookies/credentials, or hit undocumented Claude endpoints. Retain **Claude Free Mobile** with owner-mediated sanitized evidence packages (e.g., D05-C ZIP `8a9e0a9b...`).
4. **No persistent daemon / no subscription:** Run one-shot `moli fetch` only; if `moli serve` is ever used on loopback `127.0.0.1`, stop it cleanly after the task and verify 0 orphan processes.

### Prior-Turn Installation Disclosure (Requirement 3)
In the immediately preceding direct user-requested turn (`Install the skills... download and install the latest prebuilt Moli binary`), `moli.exe` was installed to `%LOCALAPPDATA%\Moli\bin\moli.exe` with User `PATH` updated, and 3 skills were copied to `~/.gemini/config/skills/moli-{cdp-server,webfetch,websearch}`. No files were added inside `c:\EAX\eax-adaptive-mt5`, and no persistent daemon/service was registered. Exact rollback commands are provided in §5 below if strict zero-global-footprint is preferred.

---

## 2. Actual Measured Performance & Protocol Tests

All benchmarks ran locally on Windows (`v1.1.39`) against `https://example.com` and an ephemeral loopback `127.0.0.1` synthetic JS page. RAM/CPU values for one-shot `fetch` use exact Win32 kernel counters (`GetProcessMemoryInfo` `PeakWorkingSetSize` / `PeakPagefileUsage` and `GetProcessTimes`).

### 2.1 Startup Latency (`moli.exe --version`, 5 runs)
- Samples: `44.02, 46.62, 51.07, 52.93, 68.25 ms` → **median `51.07 ms`**

### 2.2 One-Shot `fetch` (Win32 Kernel-Exact Counters, Single Process Each)

| Command (`https://example.com`) | RC | Elapsed | Output Bytes | Peak Working Set | Peak Private | CPU Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `--dump markdown` | 0 | `758.5 ms` | `1,364 B` | **`34.67 MiB`** | **`11.99 MiB`** | `0.1250 s` |
| `--dump json` *(valid JSON)* | 0 | `935.3 ms` | `3,303 B` | **`32.39 MiB`** | **`11.70 MiB`** | `0.2188 s` |
| `--dump semantic_tree_text` | 0 | `540.4 ms` | `2,391 B` | **`34.63 MiB`** | **`12.03 MiB`** | `0.1094 s` |
| `--eval document.title` | 0 | `455.9 ms` | `15 B` | **`32.73 MiB`** | **`11.69 MiB`** | `0.1719 s` |

- `--dump json` parsed cleanly with keys: `final_url, headers, html, redirect_chain, status, title`.

### 2.3 JavaScript Compatibility (Synthetic Local Page on `127.0.0.1`)
- Page rendered `<div id="js-out">NOT_EXECUTED</div>` mutated by inline `<script>` to `JS_EXECUTED_SUM_42`.
- `--dump markdown`: `RC=0`, `1,391.0 ms`, rendered `# Synthetic JS Page\n\nJS\_EXECUTED\_SUM\_42` (Markdown-escaped underscores).
- `--eval 'document.getElementById("js-out").textContent'`: `RC=0`, `2,788.4 ms`, returned `JS_EXECUTED_SUM_42`.

### 2.4 Documented Automation Protocol (`moli serve` CDP Loopback)
- Bound to `127.0.0.1:50444` (ephemeral port).
- `/json/version` ready in **`131.6 ms`** (`Protocol-Version: 1.3`, `V8-Version: 15.8.62.23-rusty`, `Moli-Version: 1.1.39`, `1` target).
- Active process tree: `1` process, Working Set **`9.67 MiB`** (`10,137,600 B`), Private **`3.73 MiB`** (`3,820 KiB`), CPU `0.0312 s`.
- Cleanup: terminated cleanly; **`0` orphan `moli.exe` processes**.
- *(Note: WebDriver Classic and WebDriver BiDi appear in `moli serve --help` but were not exercised in this bounded evaluation.)*

---

## 3. Comparison vs Existing Antigravity Web Capabilities

| Capability | `search_web` (built-in) | `browser` subagent (Chrome DevTools) | `moli.exe` `v1.1.39` (CLI) |
| --- | --- | --- | --- |
| Keyword search summaries | Yes (built-in) | Indirect | Via search engine URLs (fragile to CAPTCHA) |
| Live JS-rendered DOM + `--eval` | No | Yes (interactive GUI) | **Yes (one-shot CLI, V8)** |
| Structured JSON / `semantic_tree_text` | No | Indirect via subagent | **Yes (deterministic stdout)** |
| RAM / startup measured here | N/A (cloud tool) | `DATA NOT AVAILABLE` (not launched/measured) | **`32.4–34.7 MiB` peak WS, `51 ms` startup** |
| Best EAX role | Quick factual lookup | Interactive authenticated UI | **Scriptable read-only public docs & broker specs** |

**Incremental benefit:** Deterministic, `<1 s`, `~33 MiB` peak WS CLI extraction of JS-rendered public pages (e.g., Afterprime symbol specs, Dukascopy catalog checks, MQL5 docs) without spawning a GUI Chrome session or burning subagent turns.

---

## 4. Verdict & Preserved EAX Tasks

- **EAX Core / MT5 / Live Execution:** **`BLOCK`** — no external CLI dependency permitted.
- **Offline Public Research CLI Utility:** **`CONDITIONAL GO (Portable Pinned Binary Only)`** — keep pinned `v1.1.39` SHA-256 verified, prohibit `moli import` / TLS-bypass / Claude Free automation / persistent daemon.
- **Zero impact on active EAX milestones:** All AG/Codex tasks, active Dukascopy Colab downloader (`max_parallel_symbols=2`), dirty local Dukascopy worktree (`max_parallel_symbols=1`), D05-C offline ZIP (`8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1`), WP01, AR02–AR04/F4, WP02/G0, and deferred OPS-LOCAL/OPS-ICM checkpoints remain completely untouched.

---

## 5. Rollback Procedure (Reversing Prior-Turn Install)

Run in PowerShell to remove Moli completely (leaves EAX repo untouched):

```powershell
# 1. Remove Moli binary directory
if (Test-Path "$env:LOCALAPPDATA\Moli") { Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Moli" }

# 2. Remove Moli bin entry from User PATH
$target = "$env:LOCALAPPDATA\Moli\bin"
$cur = [Environment]::GetEnvironmentVariable('Path', 'User')
$clean = ($cur -split ';' | Where-Object { $_ -and $_ -ne $target }) -join ';'
[Environment]::SetEnvironmentVariable('Path', $clean, 'User')

# 3. Remove the three global Moli skills
foreach ($s in 'moli-cdp-server','moli-webfetch','moli-websearch') {
  $p = "$env:USERPROFILE\.gemini\config\skills\$s"
  if (Test-Path $p) { Remove-Item -Recurse -Force $p }
}
```

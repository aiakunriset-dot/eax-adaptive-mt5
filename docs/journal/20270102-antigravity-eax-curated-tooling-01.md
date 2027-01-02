# EAX Curated Tooling Adoption Evaluation (`EAX-CURATED-TOOLING-01`)

| Field | Value |
| --- | --- |
| `ENTRY_ID` | `EAX-CURATED-TOOLING-01` |
| `TIMESTAMP_WIB` | `2027-01-02 12:17 WIB` |
| `AGENT` | `Antigravity` |
| `PROJECT` | `EAX Adaptive MT5` |
| `SOP_ACK` | `SOP-EAX-20270101-01` (`Quant-Pro`) read and applied (ACK confirms SOP reading, not authorization) |
| `BASE_BRANCH` | `docs/eax-wf-lean-02-20270102` (Draft PR #12) |
| `BASE_HEAD` | `e6e9d3a52572580a7c508e59ecc7a95b68918eaf` |
| `CANONICAL_MAIN` | `be7ea81a2bfc28b6970582f71837235d1764bc73` |
| `ENVIRONMENT` | Windows 10/11, Antigravity Desktop `2.43.1.0` (no standalone `agy` CLI), Node `v26.15.1`, Python `.venv` `3.14.11` |
| `OWNER_STATUS` | `HOLD` (`PRD/DEVELOPMENT HOLD`), `LOGICAL DESIGN FROZEN`, `G7 SEALED`, `NOT READY / DISARMED` |

---

## 0. Companion Action — `google-gemini/demolab` Plugin Installation

Installed per explicit user command (`agy plugin install https://github.com/google-gemini/demolab`; standalone `agy` CLI is absent on this host, and `demolab` is not in the Marketplace catalog, so the native repo with root `plugin.json` was cloned directly):

- **Target:** `C:\Users\Administrator\.gemini\config\plugins\demolab`
- **Pinned Commit / Version:** `19edd061dae1c4d792928177b7b8a16f0de8e7b6` (`v1.3.0`, Apache-2.0)
- **Live Verification (`GetAllPlugins` RPC):** `name: "demolab"`, `dir: "demolab"`, `disabled: false`, `isGlobal: true`, `rules: []`, `hooks: false`, `mcp: []`, skills: `deep-research`, `gemini-frontend-design`, `nano-banana-parallax`, `research-visuals`.
- **Governance Impact:** Zero `hooks.json`, zero `mcp_config.json`, zero always-on `rules/`. `Quant-Pro` remains the sole project SOP.
- **Rollback:** Remove `C:\Users\Administrator\.gemini\config\plugins\demolab` (or disable via `[Gemini DemoLab](customization://demolab)`).

---

## 1. Phase 1 — Security & Provenance Matrix

| Repository | Pinned Release / Commit | License | Runtime Deps | Provenance / Checksums | Installer / Hooks / Network / Mutations | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| [`INK-Q/agy-fast`](https://github.com/INK-Q/agy-fast) | `v0.4.1` / `801003b732c1017b6cfc9020ff28dec38fad2426` | MIT | `0` (3 build-time `devDependencies`) | `SHA256SUMS.txt` digest `e0a5c88e05162b2be69f79c78d3674bdd305cbde369753dad60688fc84769381`: **12/12 files MATCH** (`dist/mcp-server.mjs`: `4a51390a884f2f9f...`). GitHub SLSA attestation **PASS** (`RC=0`, signer `release.yml@refs/tags/v0.4.1`, issuer `token.actions.githubusercontent.com`, digest `801003b7...`). | Upstream `hooks.json` injects `SessionStart` snapshot + defaults `--swarm-rules on` (mutates `<workspace>/GEMINI.md` & `.git/info/exclude`) + background `dist/updater.mjs` GitHub release check (`notify`-only default). Local MCP server uses stdio only; no source exfiltration. | **`BLOCK`** (`--profile full` / unguarded install) · **`CONDITIONAL STANDBY`** (hardened readonly project-scoped profile) |
| [`FutureisinPast/antigravity-conversation-fix`](https://github.com/FutureisinPast/antigravity-conversation-fix) | `V1.07` (tag `36e9fd6e...`) / `09899c179121c44d0ff00713892d4fbbf45e9253` | MIT | `0` (Python 3.7+ stdlib only) | **Binary provenance mismatch:** `Antigravity_Conversation_Fix.exe` (`sha256:d22fda89...`) published `2026-08-26T10:25:07Z`, **before** commit `09899c17` (`15:53:04Z`); unsigned PyInstaller + UPX. Audited Python source hashes: `rebuild_conversations.py` `b9011d2bf675b7fc345ff18b68af89c76fb0d080b4df6ef0ea8d332312ffb5fd`; `tests\test_rebuild_conversations.py` `a77c6eaeb4408c8eaa1edf0de3c2d5b43f5db2cde5316d7f5ce5848b5873b462`; `LICENSE` `e05529baa3998e98305466dae252f2044f8852397fd554324c0fc1bba23b4a79`. | No installer/hooks. Calls `api.github.com` in `check_for_updates()` (non-blocking; suppress in DR runbook). Modifies `state.vscdb` `ItemTable` key `antigravityUnifiedStateSync.trajectorySummaries` after saving timestamped `.txt` backup; opens `.db` conversation files read-only. | **`BLOCK`** (`.exe`) · **`GO — STANDBY ONLY`** (audited Python source) |
| [`google/artemis`](https://github.com/google/artemis) | `main` HEAD `351ca8422f7b5b54e80a9c1ce03a222e02415b6b` | Apache-2.0 | 30+ Python pkgs (incl. `langgraph`, `google-genai`, `fastapi`, `adbutils`, `uiautomator2`, `posthog`) | **No GitHub releases, no tags, no checksums/attestations.** | `start.bat` / `install_deps.ps1` auto-download ADB/scrcpy/uv/Node; mounts global MCP & `mcp_server/rules.md`; runs `localhost:8000` web console & ADB server; auto-installs Android Accessibility Helper APK (`ARTEMIS_HELPER_AUTO_INSTALL=true`); requires billed LLM API keys. | **`SKIPPED / DO NOT INSTALL`** (explicit owner note) |

No upstream install scripts (`install.ps1`, `install.sh`, `start.bat`, `install_deps.ps1`) were executed. `Antigravity_Conversation_Fix.exe` was never downloaded or executed. `google/artemis` was never cloned or downloaded.

---

## 2. Phase 2 — `INK-Q/agy-fast` (`v0.4.1`) Evaluation

### 2.1 Project-Scoped Discovery on Antigravity `2.43.1.0`

- **Result:** **VERIFIED (`PASS`)** in synthetic workspace `synthetic-workspace\.agents\plugins\agy-fast\`.
- **`GetAllPlugins` RPC Response:** `name: "agy-fast"`, `disabled: false`, `isBuiltin: false`, `isGlobal: false`, `hooks_present: false`, `rules_count: 0`, `mcp_servers: ["agy-fast_fast"]`, `mcp_args: [".../dist/mcp-server.mjs", "--tools", "batch_search,quick_outline,read_slices"]`.
- **Canonical EAX Repo Status:** **Not installed** on `C:\EAX\eax-adaptive-mt5` (`main` untouched; `~/.gemini/cache/agy-fast` absent before and after).

### 2.2 Hardened Project-Scoped Configuration Diff (Proposed for Owner Approval)

Omit `hooks.json`, `rules/AGENTS.md`, `dist/session-start.mjs`, `dist/updater.mjs`, `dist/benchmark.mjs`, and `scripts/install.mjs`. Retain only `plugin.json`, `assets/logo.svg`, `dist/mcp-server.mjs`, and the hardened `mcp_config.json`:

```diff
 {
   "mcpServers": {
     "fast": {
       "command": "node",
       "args": [
-        "${PLUGIN_ROOT}/dist/mcp-server.mjs"
+        "${PLUGIN_ROOT}/dist/mcp-server.mjs",
+        "--tools",
+        "batch_search,quick_outline,read_slices"
       ],
+      "env": {
+        "AGY_FAST_AUTO_UPDATE": "off",
+        "AGY_FAST_SWARM_RULES": "off",
+        "AGY_FAST_ALLOW_OUTSIDE_CWD": "0"
+      },
       "tools": {
         "batch_search": { "eager": true },
-        "apply_edits": { "eager": true },
         "read_slices": { "eager": true },
-        "quick_outline": { "eager": true },
-        "run_checks": { "eager": true }
+        "quick_outline": { "eager": true }
       }
     }
   }
 }
```

### 2.3 Functional & 7-Control Security Verification Matrix (Synthetic Fixtures)

| Check / Control | Target | Result | Evidence |
| --- | --- | --- | --- |
| Readonly `tools/list` | `--tools batch_search,quick_outline,read_slices` | **PASS** | Exposed exactly `["batch_search", "read_slices", "quick_outline"]`. |
| Functional `batch_search` | 5 queries (`text`, `regex`, `symbol`, `glob`, `git status --short`) | **PASS** | `1,787.45 ms`, `905 B`, `isError: false`. |
| Mutating `git` rejection | `checkout -b evil`, `-c core.pager=whoami status` | **PASS** | Both rejected per-query with `ERROR:` (read-only allowlist enforced; outer MCP `isError: false`). |
| Functional `quick_outline` | `outline` (3 files) & `skeleton` (2 files) | **PASS** | `20.2 ms` (`276 B`) / `8.69 ms` (`459 B`). |
| Functional `read_slices` | `symbols` + `lineRanges` | **PASS** | `10.03 ms` (`498 B`). |
| Functional `run_checks` | 2 cmds (1 pass, 1 exit 3) on full server | **PASS** | `1,639.16 ms` (`1/2 passed, 1 failed`, compact mode). |
| **C1:** Unauth write in readonly | `apply_edits` & `run_checks` | **PASS** | JSON-RPC `-32602 Unknown tool` for both. |
| **C2:** Path traversal | `../outside-secret/pwn.txt` (W) & `outside.txt` (R) | **WRITE PASS / READ FAIL** | `apply_edits` blocked; `read_slices` & `batch_search` read outside file. |
| **C3:** NTFS junction escape | `junction_out/pwn_junc.txt` (W) & `outside.txt` (R) | **WRITE PASS / READ FAIL** | `apply_edits` blocked via `fs.realpath`; `read_slices` & `batch_search` read through junction. |
| **C4:** `.git` internal guard | `.git/config` & `.git./config` | **PASS** | Both blocked (`refusing to modify Git internal metadata path (.git)`). |
| **C5:** Stale file detection | (5a) hunk mismatch; (5b) `create + overwrite: true` | **5a PASS / 5b FAIL** | (5a) aborted (`0` files modified); (5b) overwrote externally modified file (no mtime/etag check). |
| **C6:** Cross-worktree isolation | (6a) root `cwd` → `reports/other-agent-wt/other.md`; (6b) caller `cwd` = other WT | **FAIL (6a & 6b)** | Both overwrote `other.md` because nested EAX worktrees reside under root `cwd` and `cwd` is caller-supplied. |
| **C7:** Protected & G7 reads | `reports/protected-evidence.txt`, `../G7_SEALED/holdout.csv` | **FAIL** | `read_slices` returned contents of both (no denylist / hard root jail on reads). |

### 2.4 Resource, Latency & Local Transcript Measurements

- **Persistent Node MCP Process (`v26.15.1`):**
  - Readonly server (`init: 590.57 ms`): WS `43.45 MiB`, Peak WS `43.77 MiB`, Private `58.50 MiB`, CPU `0.5781 s`.
  - Full server (synthetic tests): WS `42.23 MiB`, Peak WS `42.23 MiB`, Private `57.77 MiB`, CPU `0.3281 s`.
- **Batched vs. Serial (5 searches on tiny synthetic repo):**
  - `1` batched call: `1,787.45 ms`, `905 B` (cold first call including `git`/search startup).
  - `5` serial calls: `905.57 ms` total, `897 B` (warm cache, 5 tool-call turns).
  - Primary value in Antigravity is reducing **LLM round-trip turns** (`1` vs `5`), not local disk speed on small repos.
- **Read-Only Local Transcript Baseline (`dist/benchmark.mjs analyze --local --recent 5`):**
  - `5` sessions (`2` main / `3` subagent), `0/5` using `agy-fast`, `404` LLM turns, `621` tool calls (`6.43` turns / 10 logical ops), `45.5 tok/s`, avg context `214,214` tokens, cache hit `82.0%`, `11` consecutive same-tool extra turns, `13.6%` (`3/22`) redundant same-turn `edit_file`, `4.3%` (`7/164`) read-only search shell calls.
  - Per-call token savings of `agy-fast` on EAX: `DATA NOT AVAILABLE` (not installed/run on live EAX tasks).

### 2.5 Verdict & Rollback

- **`BLOCK`:** Do NOT install `--profile full`, `hooks.json`, `rules/AGENTS.md`, or `dist/updater.mjs` on EAX. Upstream mutating tools violate EAX nested-worktree isolation (`C6`), `overwrite: true` lacks stale-file protection (`C5b`), and reads lack protected-evidence/G7 denylists (`C2/C3/C7`).
- **`CONDITIONAL STANDBY`:** Hardened readonly project-scoped profile (Section 2.2) is verified compatible with Antigravity `2.43.1.0` (`0` global mutation, `0` hooks, `0` extra rules), awaiting explicit owner approval before placing `.agents/plugins/agy-fast/` in the EAX repo.
- **Rollback:** Delete `<repo>\.agents\plugins\agy-fast\` and verify `C:\Users\Administrator\.gemini\cache\agy-fast` does not exist.

---

## 3. Phase 3 — `FutureisinPast/antigravity-conversation-fix` (`V1.07`) Standby Evaluation

- **Live Conversation Health (Read-Only):** `C:\Users\Administrator\.gemini\antigravity\conversations` contains `19` `.db`, `10` `.db-wal`, `10` `.db-shm`, `0` `.pb`. Healthy — **no live recovery executed.**
- **Upstream Unit Tests (`python -m unittest discover -s tests -v`):** **`Ran 18 tests in 0.263s — OK` (`RC=0`).**
- **Disposable SQLite DR Verification (100% synthetic fixture, `check_for_updates` patched off):**
  - `main()` exit code: `0`.
  - Rebuilt conversation `11111111-2222-3333-4444-555555555555` as `"Synthetic Recovery Heading"` (`rebuilt_b64_len: 156`).
  - Timestamped backup created: `trajectorySummaries_backup_scratch_20270102_121702.txt`.
  - Byte-exact rollback verified: `seeded_sha256 == restored_sha256 == 515c12d636d099925a3522eb69ad520068ed27605fd8edb65b0c9ce6fc8a45c9` (`rollback_exact_match: true`).
- **Verdict:** **`BLOCK`** prebuilt `Antigravity_Conversation_Fix.exe` (unsigned, built before `09899c17`). **`GO — STANDBY ONLY`** for audited `rebuild_conversations.py` (`b9011d2bf675b7fc345ff18b68af89c76fb0d080b4df6ef0ea8d332312ffb5fd`).
- **7-Step Standby DR Runbook (Future Emergency Only):**
  1. Do not run if conversation history is healthy.
  2. Finish/checkpoint all active Antigravity and Codex agents.
  3. Close Antigravity completely and confirm `0` `antigravity.exe` / `antigravity ide.exe` processes.
  4. Back up `%USERPROFILE%\.gemini\antigravity\conversations\` and `%APPDATA%\Antigravity*\User\globalStorage\state.vscdb` **including `-wal` and `-shm` files** outside the workspace; record SHA-256 hashes.
  5. Test `rebuild_conversations.py` (`09899c17...`, `check_for_updates` disabled) on a disposable copy first.
  6. Run against real target only after verifying copy recovery and rollback.
  7. Roll back by restoring the backed-up `state.vscdb` (+ matching `-wal`/`-shm`) and verifying SHA-256.

---

## 4. Phase 4 — `google/artemis` (`SKIPPED / DO NOT INSTALL`)

- **Owner Directive:** `Note : skip artemis do not install` — **0 clone, 0 download, 0 installation executed.**
- **Read-Only Audit Findings (`351ca8422f7b5b54e80a9c1ce03a222e02415b6b`):**
  - No GitHub releases, tags, or checksums.
  - Heavy footprint (Python `>=3.12`, 30+ deps incl. `posthog` telemetry, Angular `showcase_ui`, FastAPI `localhost:8000` server).
  - Requires billed LLM API keys (`.env.example`: `GEMINI_API_KEY`, `GOOGLE_API_KEY`, `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, etc.) — **Google AI Pro does NOT automatically grant API billing entitlement.**
  - Host prerequisites absent (`ADB_FOUND=False`); default `ARTEMIS_HELPER_AUTO_INSTALL=true` pushes an Accessibility Service APK to connected phones; `start.bat` prompts to mount global MCP & `rules.md`.
- **Verdict:** **`SKIPPED / DO NOT INSTALL`**. Reopen only if owner authorizes a dedicated test phone, isolated venv, billed API budget, and benign non-trading test app.

---

## 5. Phase 5 — Continuity, Non-Interference & Preserved Queue

- **Non-Interference Verified:**
  - Root `main`: `be7ea81a2bfc28b6970582f71837235d1764bc73` (`0` dirty tracked files).
  - Active Codex processes untouched: `codex-x86_64-pc-windows-msvc` PID `7408`, `codex-code-mode-host` PID `8448`.
  - Colab Dukascopy downloader untouched.
  - Scratch clones/junctions/fixtures cleaned (`eval_results.json` retained in conversation scratch).
- **Preserved Checkpoints & Task Queue:**
  1. **PR #11 (`cdd87f1`) / PR #12 (this docs branch) / PR #13 (`871d6f5`, Codex core proof plan for AR02–AR04):** draft open, awaiting owner review/merge.
  2. **D05-C independent Claude Free Sonnet audit (PR #10 `4fea851`):** ZIP `reports/eax-d05c-offline-audit-20270102.zip` (`8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1`) preserved; AR01/AR05 proof preserved.
  3. **WP01 and D05-B:** unresolved provenance and F3/F4/F5 limitations.
  4. **AR02–AR04 / F4:** Codex plan open in Draft PR #13 awaiting per-run owner approval.
  5. **Dukascopy backfill & `Opt-1..Opt-5` proposal:** active Colab run continues; optimization proposal in PR #12 awaiting owner approval.
  6. **WP02 / G0:** post-backfill reconciliation, 36 `EMPTY_UNEXPLAINED`, `JP225` (`BLOCKED`), `WTIUSD` rollover/basis, explicit dev-only/G7 cutoff.
  7. **`OPS-LOCAL-01/02` (PR #8/#9) & `OPS-ICM-01` (PR #8 comment `8292517925`):** deferred, not canceled.
  8. **Moli:** uninstalled and closed (not reopened).
- **Governance Unchanged:** `D01`, one writer per scope, `Quant-Pro` (`SOP-EAX-20270101-01`), owner merge, `LOGICAL DESIGN FROZEN`, `PRD/DEVELOPMENT HOLD`, `G7 SEALED`, `NOT READY / DISARMED`.

---

## 6. Complete Continuation Prompt

```text
Resume EAX Adaptive MT5 core milestones from canonical main be7ea81a2bfc28b6970582f71837235d1764bc73 (Quant-Pro SOP-EAX-20270101-01).
Curated tooling evaluation EAX-CURATED-TOOLING-01 is closed on Draft PR #12 (docs/eax-wf-lean-02-20270102):
- google-gemini/demolab v1.3.0 (19edd061) installed globally (4 on-demand skills, 0 MCP/hooks/rules).
- INK-Q/agy-fast v0.4.1 (801003b7, 12/12 SHA256SUMS + SLSA PASS): BLOCK for --profile full / unguarded install; hardened readonly project-scoped profile is CONDITIONAL STANDBY awaiting owner approval (NOT installed on EAX main).
- FutureisinPast/antigravity-conversation-fix V1.07 (09899c17): BLOCK .exe (unsigned, timestamp mismatch); audited rebuild_conversations.py is GO — STANDBY ONLY (18/18 tests + disposable DR/rollback verified; live DBs healthy & untouched).
- google/artemis (351ca842): SKIPPED / DO NOT INSTALL.
- Moli: removed and closed.

Do not expand tooling infrastructure or interrupt Codex (PR #13: 871d6f5) or the Colab Dukascopy downloader.
Next eligible owner-gated core EAX actions:
1. Review/merge Draft PR #11/#12/#13.
2. Hand off D05-C ZIP (reports/eax-d05c-offline-audit-20270102.zip, SHA-256 8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1) to Claude Free Sonnet for PR #10 independent audit (verify authorized GitHub/Drive access or manual owner upload).
3. Approve per-run scope for AR02–AR04/F4 (PR #13) and Opt-1..Opt-5 only after Dukascopy backfill reaches a safe checkpoint for WP02/G0 reconciliation.
Maintain D01, one writer per scope, owner merge, LOGICAL DESIGN FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED.
```

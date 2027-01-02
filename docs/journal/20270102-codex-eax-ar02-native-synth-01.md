# EAX-AR02-NATIVE-SYNTH-01 | PARTIALLY VERIFIED

Codex · Technical Proof & QA · 2027-01-02 18:36 WIB checkpoint · risk-critical · [Owner approval](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8305643983). **SSOT ACK · SOP-EAX-20270101-01**. Tracked Quant-Pro, Karpathy, AGENTS, GitHub START-HERE, DECISIONS, MDR-20270101-01/02, ACTIVE-DESIGN, HANDOFF-CURRENT and [F-01–06 acceptance](20270102-codex-eax-ar02-b3-b4-01.md) applied. aiakunriset-dot/eax-adaptive-mt5, draft PR #14 proof/eax-ar02-immutable-ex5-20270102 entered clean at 254a5ff6d90e01a5a15ff7b88e639288dd04617e. git fetch --no-tags origin main proof/eax-ar02-immutable-ex5-20270102 and git rev-parse confirmed matching remote and main aac2856e5a58d298e43b1045c10fdd3bcccfe8aa. Governance diff empty. No repeat of B1/B2 or PR #15 metadata work.

## Executed on manufactured data only

[Preregistration](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8305762886) preceded compilation and dispatch. [Generator and parameters](../../reports/ar02-20270102/native-synth/fixture.json) SHA-256 4e067d780bc14cddac1e34af337895597aa259ed30fc07fe0cb73648d78b116a. Integer cents, UTC-like artificial labels only, CSV integer rows with LF, last row is context. [MQL5 fixture](../../reports/ar02-20270102/native-synth/Manufactured.mqh) uses [CustomSymbolCreate](https://www.mql5.com/en/docs/customsymbols/customsymbolcreate) without origin and [CustomRatesReplace](https://www.mql5.com/en/docs/customsymbols/customratesreplace) only on the new custom alias. [Grid service](../../reports/ar02-20270102/native-synth/AR02Grid.mq5) compares every returned timestamp, OHLC, tick and real volume and spread against the specification. [Native log](../../reports/ar02-20270102/native-synth/grid.native.txt) · [terminal projection](../../reports/ar02-20270102/native-synth/grid.terminal.txt).

| Check | Actual result | Status |
|---|---|---|
| NSG01 build 6410 | EAX_SYN_AR02_70102, custom, 2 digits, tick 0.01, contract 1, 7 full quote sessions, trading disabled. First write 1,441 rows, append 60. | VERIFIED |
| Prefix and extension | Closed M1/M5/M15 1440/288/96 then 1500/300/100. Six synchronized exact grids, no missing or extra rows. Each excludes one context bar. | VERIFIED |
| Depth | Both M15 windows exceed 82 complete bars for RMS 81. Actual provider stabilization, BarsCalculated and buffers require independent execution. | Depth VERIFIED, indicator readiness NOT VERIFIED |
| Identity preflight | [Staging records](../../reports/ar02-20270102/native-synth/staging.json) show nine read-only copies matching originals by length and SHA-256. Correct A digest path containing B bytes in separate nonlaunchable NSreject01 rejected before dispatch. | VERIFIED for copying only |
| Key controls | Offline strict key check rejected wrong TF, adjacent bar and swapped indices with no value predicate. | VERIFIED for key comparison only |
| Oracle | [Reference-only source](../../reports/ar02-20270102/native-synth/AR02Reference.mq5) compiled. Zero reference rows observed by Codex. No seal available at checkpoint. | NOT VERIFIED |
| Subject | No provider dispatched by Codex. No runtime loader identity, handle, buffer, restart, native fault RED, correction, mutants, regression or F-01–06 acceptance claimed. | BLOCKED |

## Command and custody record

- Get-NetFirewallRule -PolicyStore ActiveStore -Enabled True -Direction Outbound -Action Block and application, port, address and security filters matched existing CodexSandboxOffline SID and enforced outbound and loopback blocks. Fresh empty NSG01 below reports/ar02-20270102/disposable-mt5-fixture, no inherited stores, links or accounts. Redirected fixture process USERPROFILE, APPDATA, LOCALAPPDATA, TEMP/TMP. Child identity and SHGetFolderPathW Documents, Roaming and Local confirmed before launch. Initial files only hash-checked standalone terminal64.exe and AR02Grid.ex5. No tester or MCP dispatch.
- [Compiler and log provenance](../../reports/ar02-20270102/native-synth/provenance.json). Existing TPV29Lab MetaEditor64 only, source copies byte-verified. Commands below show the two individual compiler calls in execution order. Grid compiled before NSG01. Reference compiled after grid cleanup, for independent custody. Both processes returned 1 and emitted EX5 with **0 errors, 0 warnings**. Compiler notices about implicit tester indicators do not demonstrate loading.

```powershell
$compiler="$env:LOCALAPPDATA\Temp\TPV29Lab\MetaEditor64.exe"
# G01 AR02Grid.mq5 and R01 AR02Reference.mq5, each with Manufactured.mqh
$target=Join-Path $env:TEMP 'EAX-NS-G01\AR02Grid.mq5'
$p=Start-Process -FilePath $compiler -ArgumentList @('/portable',('/compile:"'+$target+'"'),'/log') -WindowStyle Hidden -PassThru -Wait
# Only under the validated offline identity and redirected NSG01 context
$p=Start-Process -FilePath "$root\terminal64.exe" -WorkingDirectory $root -ArgumentList '/portable' -WindowStyle Hidden -PassThru
# Separate compilation only
$target=Join-Path $env:TEMP 'EAX-NS-R01\AR02Reference.mq5'
$p=Start-Process -FilePath $compiler -ArgumentList @('/portable',('/compile:"'+$target+'"'),'/log') -WindowStyle Hidden -PassThru -Wait
```

- Fixture PID 5692 only. Canceled Open an Account, Navigator → Services → AR02Grid → Add Service, verified Allow Algo Trading unchecked. Native start 18:29:36.329, stop 18:29:36.561. Disabled and removed service, verified no child instance, closed fixture, shutdown 0. Active PID 6956 remained. Post-run history files all under Custom/history/EAX_SYN_AR02_70102, including terminal-created 2027.hcc. No inspection of cache contents. Exact count and endpoints verified through custom series reads. No accounts.dat or chart files observed. Startup reported loopback MCP conflict, compiler notice and failed MQL5.community authorization. No observed broker session, trading request or external data. No account-wide claim.
- Staging used exclusive create, read-only attributes and external SHA-256 before and after copying. NSR1, NSR2 and NSS0 each contain only the three approved provider files at preflight, absolute path lengths 226/226/227. No source-to-binary claim. Digest names and read-only attributes alone do not prove loaded identity. Recheck source, exact resolved runtime paths, absence of shadows, dependency set and post-use hashes per run. Keep immutable through use. J tf_cu=PERIOD_CURRENT and _indicatorTimeFrame comparison predict no nested call at equal TF. Actual runtime dependency remains unverified. No J redistribution.
- Raw logs local. UTF-8 LF Experts stream, selected terminal events and path-redacted compilation output published. Run python -B -I fixture.py and python -B -I verify_grid.py inside reports/ar02-20270102/native-synth. [Offline verification](../../reports/ar02-20270102/native-synth/verification.json) exit 0. Python checks artifacts and the integer fixture only.

## Independent gate

Owner appointed Antigravity in chat specifically for two clean runs and the seal. [Custody handoff](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/15#issuecomment-8305881732). Codex compiled the direct-read service without dispatch. Antigravity independently inspects it and controls NSR1/NSR2. Separate terminal processes and profiles, clean custom series per run, independent from NSS0. No subject selectors, caches or output. Return immutable pre/post deployment evidence and exact logs including complete lifecycle, 30 acquisitions/releases per run and 90 distinct rows per run. ROW fields are symbol, phase, cutoff minute, provider, TF minutes, open, close, shift, buffer indices, two unsigned IEEE-754 bit patterns, direction, BarsCalculated and two copy counts. Provider 0/1 are A/B lag 5, 2/3 are J period 20/20.5 with RMS 81, 4 is native MACD 12/26/9 CLOSE. A/B signs are opposite, marker equations fixed. Raw bits must agree on both clean runs. Compare prefix to extension by closed source identity accounting for changed shift. Divergence blocks, no tolerance adjustment.

Require named, timestamped independent seal over fixture, direct-read source and EX5, both clean runs, provider identities, comparator and canonical expected rows before any subject output. F-01–06 apply to new targeted native RED/GREEN only after that gate. Existing FD-01 B Afterprime proof remains separately BLOCKED, including exclusion, snapshot, deployment and actual tester parity. No proxy, statistical claim, G7 access or production change. D01, owner merge, AR03 collection and AR04 HOLD, WP01 PARTIALLY VERIFIED, WP02/G0 BLOCKED, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED.

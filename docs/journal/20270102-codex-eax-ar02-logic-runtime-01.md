# EAX-AR02-LOGIC-RUNTIME-01 | Native MQL5 synthetic lifecycle

**VERIFIED within the bounded B1/B2 fixture. Overall AR02 PARTIALLY VERIFIED. B3/B4 BLOCKED.** Codex, Technical Proof & QA, 2027-01-02 WIB. Execution window 17:22–17:33. Independent review pending.

**SSOT ACK · SOP-EAX-20270101-01**. Applied tracked Quant-Pro and Karpathy, AGENTS, GitHub START-HERE, DECISIONS, MDR-20270101-01/02, ACTIVE-DESIGN, HANDOFF-CURRENT and A+A. PR #14 proof/eax-ar02-immutable-ex5-20270102 entered at a6e45170d63c766ed20931451adb5920b3a1bca4. git status -sb clean at entry. Fetched main aac2856e5a58d298e43b1045c10fdd3bcccfe8aa and matching proof HEAD, empty governance diff. [Owner logic approval](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8304169730), [disposable copy scope](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8304486359), [continuation](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8304569958). No change to archived RED or production code.

## Dispatch and evidence limits

The earlier [compile-only checkpoint](20270102-codex-eax-ar02-logic-red-01.md) and verification.json remain historical. Current [runtime verification](../../reports/ar02-20270102/logic/runtime-verification.json) checks actual MetaTrader 5 build 6410 service journals. No Python lifecycle model. [MetaQuotes service semantics](https://www.mql5.com/en/book/applications/script_service) checked via Exa. Context7 index /websites/mql5_en_book was relayed by Architecture Desk, unavailable directly here. [Portable mode](https://www.metatrader5.com/en/terminal/help/start_advanced/start) supplies a data location. Isolation relied on the following separate observations.

- Get-NetFirewallRule -PolicyStore ActiveStore -Enabled True -Direction Outbound -Action Block, application, address, port and security filters matched the existing CodexSandboxOffline SID, any program, enforced, all profiles. Outbound block covered IPv4 and IPv6 outside loopback. Companion rules covered loopback TCP ports 1–65535 and UDP. Child identity checked before launch under this account. No policy change, broker probe or packet capture.
- Fresh disposable portable roots for RED and GREEN. Child USERPROFILE, APPDATA, LOCALAPPDATA, TEMP and TMP redirected within each root. SHGetFolderPathW confirmed Documents, Roaming and Local under that root. Initial files limited to a copied terminal64.exe matching the installed hash and pinned test services in MQL5/Services. No inherited account, profile, price store or programs. No TPV29Lab terminal launch. The active terminal remained PID 6956. No selection, login request by operator, history API, tester, broker orders, DLL, trade or provider calls. Post-run scan found zero .chr, .hc, .hcc, .tkc, .hst or accounts.dat files. These checks cannot establish account-wide transaction counts or every OS-level access.
- Actual launch in each verified offline process: Start-Process -FilePath "$root\terminal64.exe" -WorkingDirectory $root -ArgumentList '/portable' -WindowStyle Hidden -PassThru. PID 10724 RED, 11848 GREEN. Canceled Open an Account. Used PID-scoped Navigator → Services → exact compiled name → Add Service. Confirmed Allow Algo Trading unchecked. No chart attachment. Each service stopped, was removed with confirmation and had zero child instances before fixture exit. Terminal logs show started, stopped, disabled and shutdown 0. No restart test. The terminal initialized standard files, logged a loopback MCP bind conflict, compiler update notice and unsuccessful MQL5.community authorization attempts. Service dispatch used Navigator, independent of MCP. No observed broker session.
- [Provenance](../../reports/ar02-20270102/logic/runtime-provenance.json) contains original log and EX5 digests. Complete Experts message streams normalized from UTF-16 to UTF-8 LF. Terminal excerpts omit machine/path and socket details. Compiler output paths redacted. Binaries, raw roots and account identifiers excluded.

## Actual results

| Service, WIB | Checks | Failures observed |
|---|---:|---|
| RED 17:25:13 | 13 | B1_preserve, B2_replay only |
| GREEN 17:31:31 | 51 | 0 |
| Identity 17:32:10 | 51 | identity_only |
| Generation 17:32:18 | 51 | generation_only |
| Ledger 17:32:25 | 51 | B2_replay, provider_direction_replay, old_consumed_key |
| Restored GREEN 17:32:32 | 51 | 0 |

[RED](../../reports/ar02-20270102/logic/RED.native.txt) used the unchanged compiled service cf406b56a6313cc84e2315d106a4f3a84786d53ae24ceb81d363c923ed24bd25. Before editing, verified all 13 unique IDs and the two expected failures. Failed acquisition changed generation 1→2, removed handle 104 and lost acceptance. After A→B→A the same open 1797416100 at generation 3 passed Accept and was delivered twice.

[GREEN and mutants](../../reports/ar02-20270102/logic/GREEN.native.txt) used the [same corrected kernel](../../reports/ar02-20270102/logic/AR02Logic.mqh) with wrapper constants 0/1/2/3. [Diff from RED](../../reports/ar02-20270102/logic/red-to-green.diff). Failed acquisition kept generation 1, handle 104 and accepted prior sample while blocking delivery. The second same-bar delivery returned false with identity and generation valid. All GREEN-family runs recorded 50 logical releases, 6 retained aliases and 44 distinct synthetic release acknowledgements. No physical handle claim.

- Transaction invariant: publish only after all three candidate TF checks. On rejection retire candidate claims, preserve old state and peer. On commit publish once, baseline the latest closed source bar per TF, then retire obsolete claims. Entry enforces baseline. Direct Deliver calls isolate duplicate suppression. Explicit reconfirmation restores authorization after a failed request.
- Consumption invariant: at most one accepted delivery per instance, fixed XAUUSD, logical slot, TF and closed open. Instance/symbol/slot are fixed by the lifetime of each Binding. Ledger stores TF and open, survives Drop/rebind and resets only at fixture initialization in GREEN. Invalid, NONE and stale events cannot consume. A new bar delivers once. Synthetic clock rewind isolates replay from causality rejection. No persistence across program restarts claimed.
- Synthetic INIT_FAIL, NOT_READY, SHORT_COPY, WRONG_BAR and BAD_MARKER at each candidate TF, shared aliases and ownership checks cover only fixture logic. Real OnInit, BarsCalculated, chart/tester parity, actual provider outputs, authorized Afterprime snapshot, exclusion, immutable A/B/J deployment and direct oracle remain separately gated. No market or statistical claim.

## Reproduction and review

The build input directory contained the four service wrappers and AR02Logic.mqh. For each of Green, Identity, Generation and Ledger, the compiler was TPV29Lab MetaEditor64 verified against the previously pinned SHA-256. No RED rebuild.

```powershell
$compiler="$env:LOCALAPPDATA\Temp\TPV29Lab\MetaEditor64.exe"
$build=Join-Path $env:TEMP 'EAX-AR02-Logic-20270102-green01'
foreach($name in 'Green','Identity','Generation','Ledger'){
  $target=Join-Path $build "AR02$name.mq5"
  $p=Start-Process -FilePath $compiler -ArgumentList @('/portable',('/compile:"'+$target+'"'),'/log') -WindowStyle Hidden -PassThru -Wait
  $p.ExitCode
}
```

All four compiler processes returned 1 and produced fresh EX5 files with 0 errors and 0 warnings. Build and dispatched copies matched. No binary distributed. [Manifest](../../reports/ar02-20270102/logic/manifest.json) SHA-256 21a61c6c36241e82fc9f3f6fb1f8af4e01031dba9ab2919a4fe9f45b982d45be. From the logic directory run python -B -I verify_runtime.py on LF files. Exit 0, 20 hashes, six complete runs. Truncated, duplicate, missing, malformed and failed-release controls rejected for their intended reasons. Verifier checks evidence only.

Claude via owner: verify manifest against GitHub, inspect exact RED mapping and RED→GREEN diff, then independently check full case inventory, baseline bypass boundaries, candidate retirement, slot/TF separation and the three counterexamples. Report any discrepancy and bounded verdict to Architecture Desk. No independent verdict implied. B3/B4 remain BLOCKED, FD B+A+A+A and D01 preserved, owner merge only. AR03 collection and AR04 HOLD, WP01 PARTIALLY VERIFIED, WP02/G0 BLOCKED, downloader and deferred OPS unchanged. Logical design FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED.

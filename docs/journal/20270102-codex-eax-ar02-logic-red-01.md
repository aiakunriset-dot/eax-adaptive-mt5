# EAX-AR02-LOGIC-RED-01 | Compilation VERIFIED, runtime BLOCKED

Codex · Technical Proof & QA · 2027-01-02 17:01 WIB · Risk-critical · [Owner logic-only authorization](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8304169730). No further approval requested for that scope. **SSOT ACK · SOP-EAX-20270101-01**. Applied tracked Quant-Pro, AGENTS, GitHub START-HERE, DECISIONS, MDR-20270101-01/02, ACTIVE-DESIGN, HANDOFF-CURRENT and [A+A contract](20270102-codex-eax-fd-ar02-ar03-preflight-01.md). aiakunriset-dot/eax-adaptive-mt5 PR #14 proof/eax-ar02-immutable-ex5-20270102 entered clean at c6bf23b3aef64879071ab6b20663177f45d30b91. git fetch --no-tags origin main proof/eax-ar02-immutable-ex5-20270102 and git rev-parse confirmed matching remote and main aac2856e5a58d298e43b1045c10fdd3bcccfe8aa. Governance diff empty.

## Evidence

- [AR02Red.mq5](../../reports/ar02-20270102/logic/AR02Red.mq5) is an isolated MQL5 service. [Zero-context diff](../../reports/ar02-20270102/logic/original-to-red.diff) against [pinned source](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/9cf39f050e4f1c03b07e5c953a4627594ca3287f/reports/d05c-20270101/delta-01/D05CDeltaProof.mq5#L53-L142). Original SHA-256 aca9a57950daee4ebad5ccff841d306ba9692ec2771f1fd86593b3c8d22fd940. Archived files unchanged. Provider enums label synthetic states only. No provider loaded.
- B1 injects failure at index 1 after candidate acquisition at index 0 and checks trusted state, generation, old sample and peer. B2 uses the independent peer slot, consumes once, rejects immediate replay, switches MACD→JACK→MACD and submits a fresh current-generation sample for the same bar directly to Deliver. Identity, generation transition, TF, bar, direction and Accept must hold. Expected failure IDs B1_preserve and B2_replay are hypotheses. **Zero cases executed.**
- Ad hoc Python byte comparison against git show at the pinned commit restored the symbol literal to _Symbol and the synthetic acquisition call to the original expression. From class Binding up to, excluding, bool Read the restored bytes matched exactly, SHA-256 c5735ad71be148cb2b78a1885fbdbd410f3fff6587f34a0a6d75713d7508ab77. Checked original Release with only the synthetic acknowledgement substituted, PeerOwns and BufferDirection. Static scan found no direct trade, market read, provider load, file, import or network calls. No runtime safety or provider claim.
- [Verification JSON](../../reports/ar02-20270102/logic/verification.json) SHA-256 ad35a57de5d2857a9a6c3084f7fabdde8e0b42ecd86352ba068dbbaf3792f1ad covers artifact checks only. Original runtime verifier was not invoked without journals.

## Compiler evidence

Separate TPV29Lab MetaEditor64 SHA-256 197dc3a0bf13409832efc229530c9d834e8259c75ea31adbdf989901fb704b01 matched the installed build 6410 compiler. Exact invocation after creating a fresh private build directory and verifying the input copy hash:

```powershell
$compiler="$env:LOCALAPPDATA\Temp\TPV29Lab\MetaEditor64.exe"
$build=Join-Path $env:TEMP 'EAX-AR02-Logic-20270102-red01'
$target=Join-Path $build 'AR02Red.mq5'
$p=Start-Process -FilePath $compiler -ArgumentList @('/portable',('/compile:"'+$target+'"'),'/log') -WindowStyle Hidden -PassThru -Wait
"exit=$($p.ExitCode)"
Get-Content "$build/AR02Red.log" -Encoding Unicode
```

Process exit **1**. [Compiler log](../../reports/ar02-20270102/logic/compile.log.txt) reported **0 errors, 0 warnings, 3704 ms**, X64 Regular and emitted a new EX5. Recorded both signals. Log normalized from UTF-16 to UTF-8 LF with private path replaced. Original log and EX5 remain in the private build folder, hashes in JSON. No binary committed.

## Why execution stopped before dispatch

At 16:55 WIB the configured local MetaEditor and MT5 MCP endpoints returned HTTP 200 for JSON-RPC tools/list {} after initialize and notifications/initialized. No tools/call. Editor exposed compile_file for compilation. chart_add_script and chart_add_expert require a chart. service_register and service_start target the connected terminal. tester_run_backtest requires a tester job. No separate history-independent service dispatch target was established. No dedicated CLI-Anything MT5 runner resolved on PATH.

Get-Process terminal64,metatester64 showed only the existing Afterprime terminal. The disposable fixture was empty. Read-only metadata checks on the separate TPV29Lab found MQL5/Profiles/Charts/Default/chart01.chr, four base directories, and populated Login, Server and Symbol keys in both chart.ini and test.ini. No identifiers or history contents recorded. These launch configurations cannot certify absent login or implicit chart/history load. No terminal or tester launch, service registration, chart attachment, broker access, settings change or interruption. No trading requests.

**Missing capability** — an existing isolated service host demonstrably free of automatic chart/history load and account connection, independent of the active terminal. RED runtime, GREEN, mutations and regression **NOT VERIFIED**. No corrective patch or Claude runtime package before witnessed RED. No approval gap for bounded logic. B3/B4 integration remains BLOCKED. Preserve FD B+A+A+A, B1/B2 A+A, D01, owner merge, AR03 collection and AR04 HOLD, WP01 PARTIALLY VERIFIED, WP02/G0 BLOCKED, downloader and deferred OPS. Logical design FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED.

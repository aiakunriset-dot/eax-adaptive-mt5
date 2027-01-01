# EAX-D05C-DELTA-01

The bounded AR01 and AR05 checks are **VERIFIED**. The handoff is **PARTIALLY VERIFIED** pending architecture review and independent audit. Baseline `bdfabaffb0de39ec4a1121a6ae6c4224b896255c`. [Architecture review](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/8fa692e992979d298167befa48cf15809558fdc1/docs/journal/20270101-chatgpt-eax-d05c-review-01.md)

## AR01 direction at the acceptance boundary

Both `Read` and `Accept` compute the expected direction from the provider's buffers. MACD compares main and signal. JackJill requires its direction buffer to agree with the sign of its value buffer. `Accept` requires the supplied direction to equal the computed direction. Both buffers must be finite and different from `EMPTY_VALUE`. `Deliver` still rejects NONE and updates duplicate state only after all checks pass.

| Run | Assertions | Failures | MetaEditor |
| --- | ---: | ---: | --- |
| RED demo chart | 68 | 14 expected, 7 per provider | 0 errors, 0 warnings |
| GREEN demo chart | 68 | 0 | 0 errors, 0 warnings |
| GREEN Strategy Tester | 64 | 0 | Same GREEN source and EX5 SHA-256 as chart |

The 26 added assertions cover BUY, SELL, valid NONE, both out-of-range directions, conflicting values, missing value and incomplete observations. For each provider, an invalid attempt leaves the bar available for its first valid delivery. A subsequent duplicate is rejected. The cases reuse real observation identity, generation, timeframe and bar context while injecting controlled direction and buffer values. [Source diff](source.diff) · [RED log](logs/D05CDeltaRed-chart-journal.json) · [GREEN chart log](logs/D05CDeltaProof-chart-journal.json) · [GREEN tester log](logs/D05CDeltaProof-tester-journal.json)

## AR05 evidence verification

The original verifier accepted an omitted assertion, an extra assertion, `ok=2` and a nonzero final release rejection. The delta verifier binds each run to its exact assertion inventory, source digest and journal structure. A fixed manifest checks the integrity of the collected files. It rejects nine in-memory negative controls for their intended reasons, including separate source and artifact mismatches and missing and truncated journals. Semantic controls update their fixture's manifest digest in memory to reach the relevant validation. All 79 hashed original artifacts match. [RED result](ar05-red.json) · [Manifest](manifest.json) · [Verification JSON](verification.json)

## Native regression and limits

- MACD → JackJill → MACD passed. Restored MACD matched the prior D05-B MACD values exactly across M1, M5 and M15.
- C1 static rejection preserved the current binding. C2 freshness controls covered quote and epoch changes, stale or unattested observations, disconnection and unsynchronized data in the existing fixture. C3 covered typed identity, generation invalidation and rebind with the pinned custom binary. C4 covered actual missing/failed initialization on chart and injected runtime rebind failure in both hosts. [C1–C4 requirements](../../../docs/notion-migration/d05-latest-review.md)
- Shared-handle rollback preserved the peer. Each run recorded 16 logical creations and 16 logical releases, comprising seven retained shared handles, nine release acknowledgments and zero rejections.
- The EURUSD fixture used one cutoff across M1, M5 and M15. All 15 chart/tester rows aligned on closed source bars. Maximum absolute buffer delta was `1.5720758028692217e-13` at tolerance `1e-10`. After the tester advanced, the three sampled closed JackJill bars had zero value delta. The period change produced a nonzero difference.
- Tester run `7725976103775665740` produced 634 bars and 2,510 ticks with zero deals and zero trades. Chart closure was verified by chart ID. The fixture contains no trading call.
- AR02, AR03 and AR04 remain separate promotion blockers. Native loader failures and typed parameter metadata were measured on chart. Same-path binary replacement, operational F4 broker freshness and broader history coverage retain the limitations of the original proof. The prefix result applies to the sampled right extension.

## Reproduction

Run at the repository root with the delta commit checked out. Normal verification only reads archived and delta artifacts. Use the committed manifest as the reference.

```powershell
python -B reports/d05c-20270101/delta-01/red_verifier.py
python -B reports/d05c-20270101/delta-01/verify.py
git diff bdfabaffb0de39ec4a1121a6ae6c4224b896255c -- reports/d05c-20270101
```

For a native rerun, use an isolated demo MT5/MetaEditor workspace with build 6410 and the existing local MCP configuration. Fetch the PIN resource ref so commit `6ea9a765b7ae285cbaa8fea395914d8dff9edb9c` is available. Install the original source and matching EX5 under `MQL5/Indicators/EAX_D05C_20270101` as documented by the [baseline proof](../REPORT.md). The runner checks the exact source and EX5 digest before use. Use a fresh proof directory and tester profile in that MT5 workspace. The runner opens and closes its own demo chart and uses the original EURUSD tester dates and model.

```powershell
$env:EAX_D05C_DELTA_OUTPUT = Join-Path (Get-Location) 'reports/eax-d05c-delta-rerun'
python -B reports/d05c-20270101/delta-01/run_delta.py red chart
python -B reports/d05c-20270101/delta-01/run_delta.py green chart
python -B reports/d05c-20270101/delta-01/run_delta.py green tester
```

Reruns have their own timestamps, IDs and compiled digest. To verify a rerun bundle, copy this delta directory to a sibling directory under `reports/d05c-20270101`. Replace the copied native logs and generated sources with the rerun's artifacts. In that disposable copy move the published manifest aside, then run its `verify.py --seal` once. Subsequent verification reads that rerun manifest.

## Independent handoff

ChatGPT Architecture Desk reviews the delta against AR01 and AR05 and confirms control boundaries. Claude Independent Audit reproduces the negative controls, checks the source diff and artifact hashes, and records an independent verdict in GitHub. Owner controls merge. Design FROZEN, PRD and development HOLD, G7 SEALED, NOT READY / DISARMED.

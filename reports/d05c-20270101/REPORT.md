# EAX-D05-C · JackJill v1.02 compatibility proof

SOP-EAX-20270101-01. Scope is an isolated, non-trading PIN proof on MT5 build 6410. See the [approved design and handoff](../../docs/spec/HANDOFF-CURRENT.md), [D05-B audit](../../docs/notion-migration/d05-latest-review.md), and [test plan](PLAN.md).

## Resource identity

The private resource tip is `6ea9a765b7ae285cbaa8fea395914d8dff9edb9c`. The latest upload is a descendant of baseline `283abc76d6841392e4c34f34bac8a8978b25191e` and adds 17 root files. The original JackJill bar source is Git blob `9e7c88bd02bdbdcf2fd66c8364230f45bb27bf95`, SHA-256 `f134768c53df9acfab85da4c9a871931d13eff93bccda1ee94134ee18d1385f3`. The manifest, SHA256SUMS and original upload agree for all four canonical files. [Resource inventory](resource-inventory.json) covers 11 MQ5 and 10 EX5. [Adoption matrix](ADOPTION.md) records the source inspection and keeps native indicators as the baseline.

The source credits a conversion of John F. Ehlers's Jack & Jill indicator. The private-use grant is recorded on the resource branch. Independent upstream license verification remains open. The runner writes the original bytes into an isolated MT5 indicator directory, verifies their SHA-256 and compiles against MT5's standard Canvas includes. The generated EX5 fingerprint is recorded in the verification output. Uploaded EX5 resources were inventoried as opaque files.

## Contract and coverage

| Requirement | Proof |
| --- | --- |
| Typed input and identity | Chart `IndicatorParameters` returned the custom provider and 16 inputs plus the path entry. The first five were enums represented as `TYPE_INT`, period `TYPE_DOUBLE`, RMS `TYPE_INT`, and canvas `TYPE_BOOL`. The key pins the path, v1.02, generated EX5 hash, symbol, TF set and supplied arguments. Period 20.0→20.5 advances generation and changes native oscillator output. |
| Closed-bar values and warmup | Individual M1, M5 and M15 handles use `PERIOD_CURRENT` within their own contexts. Buffers 2 and 3 are read with exact-copy and domain checks. The read requires the latest expected closed source bar, positive shift and the fixture's RMS+1 warmup floor. Observe distinct TF opens and closes at the same cutoff. |
| Prefix and repaint detection | Tester captures the same three source bars before and after additional market bars arrive, using the original history start. A planted revision is rejected. The sampled right extension and chart/tester comparison cover one cutoff. Left-truncated-history independence, broad repaint guarantees and internal higher-TF projection remain open. |
| Rebind and stale signal | Native MACD → JackJill → native MACD preserves the unaffected peer. Stale generation, wrong TF, wrong identity, empty or incomplete samples, a gap and duplicate delivery enter the actual validation path. Rejected static period, RMS and duplicate-TF requests preserve the valid record and return failure. |
| Failure and ownership | Chart evidence records a true missing indicator and vendor input rejected during initialization. A failed TF2 is injected after TF1 acquisition to exercise rollback. Identical native MACD handles are shared and protected by the existing peer guard. Logical release and API acknowledgements are logged independently. |
| Freshness | The decision compares the current quote value against the attestation and checks connection, sync, causality and epoch. The real native sample remains ineligible without attestation. Positive and quote-change controls use fixture attestations. Broker-feed freshness and EX5 hot replacement at a running identical path remain open. |

The first Strategy Tester attempt is retained as a failed attempt. MT5 returned `-1` from `IndicatorParameters` and stopped when it reached the native missing-load control. The final fixture keeps runtime missing and defective initialization controls on chart. Tester evidence exercises valid loads, signal gates, injected partial rollback and chart parity. Typed runtime metadata comes from chart and changed native output is checked in tester. See the documented APIs for [iCustom](https://www.mql5.com/en/docs/indicators/icustom) and [IndicatorParameters](https://www.mql5.com/en/docs/series/indicatorparameters).

## Reproduction and Claude handoff

**VERIFIED for the bounded fixture.** RED detected 8 violations from 36 checks. Final GREEN had 0 failures across 42 chart checks and 38 tester checks. Six separate mutants detected 3/2/2/1/1/3 violations for static configuration, quote freshness, generation, duplicate delivery, bar alignment, and ownership respectively. All compiled native variants and the original vendor source had 0 errors and 0 warnings.

Chart/tester parity covered 15 rows, 9 unique native samples and one cutoff (EURUSD, 2026-12-16 10:16 server time). Maximum absolute buffer difference was `1.5720758028692217e-13` against tolerance `1e-10`. Native MACD matched the recovered D05-B baseline exactly at the printed precision. The three tester prefix samples at 10:18 and 10:36 were identical. Final tester run `7725844369162200495` used open prices, generated 634 bars and 2,510 ticks, and recorded 0 deals and 0 trades. Both final hosts reconciled 16 logical acquisitions/releases, 7 protected aliases and 9 API acknowledgements, with zero release rejections.

From this directory, with the resource ref fetched, run `python -B inventory.py` and `python -B verify.py`. The latter checks the original filtered native journals, source and vendor fingerprints, exact RED/mutant failures, chart cleanup, historical D05-B MACD regression, and the tester run ID and transaction counts. Outputs and hashes are in [verification.json](verification.json).

For a clean native rerun, use an isolated demo terminal data directory and fresh output copy. The launcher creates artifacts with no-overwrite writes. Run `python -B run_native.py D05CRed chart`, `python -B run_native.py D05CProof chart`, and `python -B run_native.py D05CProof tester`. Run each of `D05CStatic`, `D05CFresh`, `D05CGeneration`, `D05CDuplicate`, `D05CAlign`, and `D05CShared` using the same chart command. These mutate individual guards in the initial GREEN fixture. [RED-to-GREEN.diff](RED-to-GREEN.diff) compares the actual executed RED source and final proof source.

Claude review target: independently verify the typed tuple and artifact identity, original buffer roles, prefix scope, static preservation versus runtime invalidation, failure cases by backend, and shared-handle ownership. Match report claims against actual journals and verifier output. Keep F4 operational freshness, licensing, production PIN selection and statistical edge outside the compatibility verdict.

Logical design FROZEN · PRD and production development HOLD · G7 SEALED · NOT READY / DISARMED.

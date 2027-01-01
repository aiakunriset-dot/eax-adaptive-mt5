# EAX shared PIN resources

21 original files: 11 MQ5, 10 EX5. Canonical resource directory on this branch. Owner authorized private internal reference/evaluation. Upstream licensing and source-to-binary equivalence remain open. No public redistribution, no production adoption.

## Identity and reproducibility

Original resource ref: `6ea9a765b7ae285cbaa8fea395914d8dff9edb9c`. Codex inventory: [resource-inventory.json](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/bdfabaffb0de39ec4a1121a6ae6c4224b896255c/reports/d05c-20270101/resource-inventory.json). SHA-256 and byte counts in the manifest are imported from that pinned inventory. The reorganized files reuse their original Git blob IDs. Historical proof paths remain accessible at the pinned ref; do not silently change the D05-C reproduction reference. Run `python research/pin-resources/verify_manifest.py` from a clean checkout to independently recompute all 21 SHA-256 values.

## Use and priorities

- `jackjill/JackJill(bar)_MTF.mq5`: D05-C bounded compatibility fixture, not selected production signal. See [D05-C report](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/bdfabaffb0de39ec4a1121a6ae6c4224b896255c/reports/d05c-20270101/REPORT.md).
- Native MACD/RSI/ADX stay regression baselines. Other dashboards are reference-only; no new indicator strategy is approved here.
- EX5 opaque; no decompilation, no assumed ABI or equivalence. Currency_X, strength and composite votes are not activated.
- [Adoption assessment](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/bdfabaffb0de39ec4a1121a6ae6c4224b896255c/reports/d05c-20270101/ADOPTION.md).

## Agent access

Read [AGENTS.md](../../AGENTS.md), [SSOT](../../docs/notion-migration/START-HERE.md), and the manifest. Pin exact refs. Read MQ5 directly; download binary for approved black-box tests only. ACK individually; GitHub storage is not automatic agent sync.

Logical design FROZEN · PRD and production development HOLD · G7 SEALED · NOT READY / DISARMED.

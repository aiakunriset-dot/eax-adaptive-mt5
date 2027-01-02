# EAX-TPV-05 | Afterprime metadata readback

**PARTIALLY VERIFIED. Non-trading isolation BLOCKED.** Codex, Technical Proof & QA, 2027-01-02 15:59 WIB. [Architecture Desk](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8303115033) and [owner attestation and explicit authorization](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8303138379) cover private local metadata only. No separate agreement reference supplied or independent legal verification.

**SSOT ACK · SOP-EAX-20270101-01**. Applied tracked Quant-Pro, AGENTS, GitHub START-HERE, DECISIONS, MDR-20270101-01/02, ACTIVE-DESIGN and HANDOFF-CURRENT. Repository aiakunriset-dot/eax-adaptive-mt5, existing PR #14 proof/eax-ar02-immutable-ex5-20270102 entered clean at 32ebe54d18accea41f95fc55fa5fc730c4ff67e6. Checked git status -sb, git worktree list, git fetch --no-tags origin main proof/eax-ar02-immutable-ex5-20270102 and git rev-parse origin/main origin/proof/eax-ar02-immutable-ex5-20270102. Main aac2856e5a58d298e43b1045c10fdd3bcccfe8aa, remote proof matched entry. Tracked governance diff empty.

## Exact MCP calls and redacted results

Existing authenticated MetaTrader loopback MCP via Python urllib, protocol 2025-03-26. Session initialize and notifications/initialized returned 200 and 202. Initial sandbox denial and unauthenticated HTTP 401 preceded authenticated access. No secrets or account identifiers retained here. Times below are local client HTTP response times in WIB.

- 15:58:28.421 first successful terminal tool call confirmed demo. Demo rechecked before each catalog request. At 15:59:14.927 and 15:59:35.461 the same account gate returned HTTP 200.
- tools/list {} returned HTTP 200. Catalog mode explicitly excludes current quotes with include_hidden true and no symbol argument. An exact visible-symbol request may include quotes and was omitted. Filtered locally by exact symbol equality. Catalog HTTP 200 at 15:59:15.037 and 15:59:35.545. Second projection included raw order and filling fields.

```json
{"jsonrpc":"2.0","method":"tools/call","params":{"name":"get_trading_account_info","arguments":{}},"id":2}
{"jsonrpc":"2.0","method":"tools/list","params":{},"id":3}
{"jsonrpc":"2.0","method":"tools/call","params":{"name":"get_marketwatch_symbols","arguments":{"include_hidden":true,"limit":1000}},"id":4}
```

| Check | Actual output, redacted | Status |
|---|---|---|
| Account and connection | type=demo, server=Afterprime-Ltd, margin_mode=hedging, state=synchronized, build=6410 | VERIFIED |
| Permissions | read_only=false, mcp_trade_allowed=false, experts_trade_allowed=true, experts_dll_allowed=true | VERIFIED |
| Trading-disabled fixture | MCP trading denied. Account is writable and terminal permits EA trading and DLLs. | BLOCKED |
| Exact alias | symbol=XAUUSD, selected=true, description=Gold vs US Dollar | VERIFIED |
| Instrument | currency_base=XAU, currency_profit=USD, currency_margin=USD, calculation_mode=cfd, contract_size=100.0 | VERIFIED |
| Precision | digits=2, point=0.01 | VERIFIED |
| Tick economics | tick_size=0.0, tick_value=0.0 returned. Usable positive size/value and separate profit/loss values DATA NOT AVAILABLE. No substitution from point. | NOT VERIFIED |
| Volume | volume_min=0.01, volume_max=100, volume_step=0.01 | VERIFIED |
| Constraints | trade_stops_level=0, trade_freeze_level=0 | VERIFIED |
| Raw broker modes | trade_mode=4, trade_exemode=2, trade_order_mode=127, trade_filling_mode=2, expiration_mode=15 | VERIFIED |
| Quote and trade sessions | DATA NOT AVAILABLE. Catalog lacks session fields. Tool discovery exposed no safe instrument schedule reader. Terminal session diagnostics concern connectivity. | NOT VERIFIED |

**Next unmet gate** — owner supplies redacted evidence of a trading-disabled, isolated Afterprime demo environment. Current permissions do not establish that posture. No setting changed.

This session issued zero trading or configuration commands. The connection was already synchronized when observed. No selection, subscription, history/sync request, coverage query, price/tick/bar inspection, export, compilation, staging, proof, AR03 collection or G7 access. No account-wide activity assertion. B1/B2 A+A and FD-01–04 B+A+A+A preserved. B3/B4 BLOCKED before RED, including exclusion, capture, deployment and oracle seal. AR03 collection and AR04 HOLD, WP01 PARTIALLY VERIFIED, WP02/G0 BLOCKED. Downloader and deferred OPS untouched. D01, owner merge, logical design FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED.

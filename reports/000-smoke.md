# 000 smoke test (raw output)
Date: 2026-12-27 (session after Antigravity restart). Status: steps 1-4 done, step 5 PENDING owner approval.

## 1. MCP tools (from schema dirs under ~/.gemini/antigravity/mcp)
metaeditor (23): build_project, compile_file, create_new_file, create_new_folder, delete_file, find_files_by_glob, find_files_by_name_keyword, format_source_code, get_time_information, get_workspace_info, list_directory, list_open_documents, open_file_in_editor, read_binary_file, read_file, read_file_by_lines, replace_text_in_file, search_regex, search_text, send_web_request, syntax_check, write_binary_file, write_file
metatrader: 100+ tools incl. account/history/chart/tester_*/alerts/services and trade_* (trade_send_market_order, trade_send_pending_order, trade_close_*, trade_modify_sl_tp, trade_delete_order: NEVER CALLED).

## 2. Account type (metatrader get_trading_account_info, excerpt)
server=Afterprime-Ltd, type="demo", margin_mode=hedging, currency=USD, terminal build=6410, mcp_trade_allowed=false, experts_trade_allowed=true
(login/name/balance omitted from this report on purpose)

## 3. Compile SmokeOk.mq5
Path used: <data>\MQL5\Scripts\EAX\smoke\SmokeOk.mq5
```
Compilation succeeded: 0 errors, 0 warnings found.
info: generating code
info: code generated
info: 0 errors, 0 warnings, 2272 ms elapsed, cpu='AVX2 + FMA3'
```
Note: relative path `MQL5\Scripts\EAX\smoke\SmokeOk.mq5` returned `Tool 'compile_file' file not found`; absolute path works. No shell copy/move used.

## 4. Compile SmokeFail.mq5 (expected failure)
```
Compilation failed: 2 errors, 0 warnings found.
error: '}' - semicolon expected, ...\MQL5\Scripts\EAX\smoke\SmokeFail.mq5(1:45)
error: unexpected end of program
```
Result: error with file and line reported as expected.

## 5. Strategy Tester run (VERIFIED: test finished, journal read; profit not judged)
Config: C:\...\MQL5\Profiles\Tester\eax-smoke.ini (new file). EA: Examples\MACD\MACD Sample.ex5, EURUSD (not in Market Watch; Market Watch had XAUUSD, XAGUSD, XTIUSD, NAS100, JPN225, USDJPY), M15, m1 ohlc, 2026-12-14 to 2026-12-18, deposit 1000 USD.
tester_run_backtest: ok=true, run_id=7723930958401841322, status="stopped", timed_out=false (18 s). tester_get_status: "tester stopped".
get_tester_journal 2026-12-27T17:30-17:59 (77 records) key lines:
```
Tester: "Examples\MACD\MACD Sample.ex5" X64
Tester: loaded file '...\MQL5\Profiles\Tester\eax-smoke.ini' with tester settings
Tester: EURUSD: preliminary downloading of M1 history completed in 0:00:07.078
Tester: EURUSD: history data begins from 2024.12.18 00:00
Core 1: 2026.12.17 15:59:40 CTrade::OrderSend: market sell 0.10 EURUSD tp: 1.06496 [done at 1.06993]   (tester-simulated deal)
Core 1: 2026.12.17 23:58:59 position closed due end of test at 1.07257
Core 1: final balance 973.60 USD
Core 1: EURUSD,M15: 22810 ticks, 384 bars generated. Environment synchronized in 0:00:01.258. Test passed in 0:00:00.298.
```
Journal ends the simulation on 2026.12.17 23:58:59 (to_date 2026-12-18 appears exclusive). Final balance is recorded only as a raw journal line, not evaluated.
Pass criterion (test finished + journal readable): MET.

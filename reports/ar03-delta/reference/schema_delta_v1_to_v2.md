# Shared Schema Delta (`A0V1` -> `A0V2`) — P-01-DELTA-01

Preserves original `a0_schema_v1.json` (`299e24a0...`) and archived `2c6fab5` logs unchanged.

| Record / Control | `A0V1` (Archived `2c6fab5`) | `A0V2` (Delta Remediation) | Finding Addressed |
| --- | --- | --- | --- |
| Frame prefix | `@A0V1\|` | `@A0V2\|` (prevents silent mixing of v1/v2 streams) | F-01 / F-07 |
| `HDR` | No explicit start/cutoff timestamps | Adds `START_HOST_MS` and `HARD_END_MS` | F-01 / F-06 |
| `BRK` | Emitted `QUANT_US=16000` fallback from rapid repeats | Records both `RAPID_N=128` + `SPACED_N` raw unexpanded `[RAW_OFF_MIN_US, RAW_OFF_MAX_US]`, `MIN_POS_STEP_MS`/`MAX_POS_STEP_MS`, explicit `CERT_QUANT_US=UNBOUNDED`, `CLOCK_OK` | F-02 |
| `REF` | Emitted nominal `POLL_UNC_US=100000` even on `SEQ=1` | Replaces with actual prior poll bracket `(PREV_POLL_HB_MS, PREV_POLL_HA_MS)` -> `[POLL_GAP_LOW_MS, POLL_GAP_HIGH_MS]` and `POLL_GAP_STATUS` (`UNAVAILABLE_NO_PREDECESSOR` on first observation; `OBSERVED_DETECTION_WINDOW` thereafter) | F-02 |
| `SLOT` | `miss_cnt` never incremented; late slots could log `OK` | Adds `ACTUAL_END_MS` (exact `(hb, ha)` bracket parity for `OK`/`QUIET`/`AMBIGUOUS_REPEAT`); prospective rule: `LATE_MS >= CADENCE_MS` MUST emit `STATUS=MISSED\|REF_SEQ=0` (no catch-up disguised as `OK`, no invented tick) | F-04 / F-07 |
| `SEAL` | Only `SLOT_COUNT`, `MISSED_SLOTS`, `AMBIG_REPEATS`; unchecked write | Exact partition `OK_SLOTS + QUIET_SLOTS + MISSED_SLOTS + AMBIG_REPEATS + HARD_STOP_SLOTS == SLOT_COUNT`, adds `HARD_END_MS` vs `STOP_HOST_MS`, adds `WRITE_FAILED` / `CLOCK_INVALID`, all writes+flushes checked | F-04 / F-06 |
| Isolation Guard | Substring heuristic (`eax`/`p01`/`disposable`) | Exact portable check (`TERMINAL_DATA_PATH == TERMINAL_PATH`), exact `\\eax-ar03-p01-disposable\\<ROLE>` suffix, exact `private\\AppData\\Roaming\\MetaQuotes\\Terminal\\Common` match, plus `!CONNECTED && !TRADE && !DLL` before any I/O | F-08 |
| Channel & Handshake | Fixed `ref_stream.frm`, overwrite allowed | Per-run exclusive path (`R_EXCLUSIVE_CREATE=true` rejects preexisting file), optional `R_START_GATE_FILE` wait before `SEQ=1` | F-01 / F-05 |

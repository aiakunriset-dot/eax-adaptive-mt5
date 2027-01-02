#property strict
#property service

// EAX-AR03-F4-A0-P01-DELTA-01 (R2) — Run-Bound F-05/F-02/F-04 Negative Fixture Emitter (A0V2).
// Preserves original baseline AR03RefObserverRed.mq5 untouched; uses fresh R_binding.mqh identity
// and exclusive per-run filenames to emit A0V2 negative-control fixtures for Codex native validation:
//   1) <RUN>_neg_faults.frm (dup/gap/stale-epoch/wrong-role/bad-crc/partial)
//   2) <RUN>_neg_prefix_and_trailing.frm (mutated consumed prefix breaking MASTER_CRC + trailing garbage after SEAL)
//   3) <RUN>_neg_late_ok.frm (Claude F-04/F-07 counterexample: 13.9s late slot falsely labeled STATUS=OK)

#include "R_binding.mqh"
#include "AR03A0FrameV2.mqh"

#define RNEG_TAG "AR03RefNegV2|"

bool NegValidRunId(const string run_id)
{
   if(StringLen(run_id) != 37 || StringFind(run_id, "P01D_") != 0) return false;
   for(int i = 5; i < 37; i++)
      if(StringFind("0123456789ABCDEF", StringSubstr(run_id, i, 1)) < 0) return false;
   return true;
}

bool WriteRawChecked(int fh, const string raw)
{
   uchar b[];
   int n = StringToCharArray(raw, b, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && b[n - 1] == 0) n--;
   int err = 0;
   return (n > 0) && A0V2WriteBytesChecked(fh, b, 0, n, err);
}

void OnStart()
{
   PrintFormat(RNEG_TAG + "BEGIN mode=SYNTH_V2_NEGATIVES run=%s epoch=%d", R_RUN_ID, R_EPOCH_ID);
   if(!NegValidRunId(R_RUN_ID) || R_EPOCH_ID <= 0)
   {
      PrintFormat(RNEG_TAG + "ABORT reason=invalid_bound_id run=%s epoch=%d", R_RUN_ID, R_EPOCH_ID);
      return;
   }
   string tag = "";
   if(!A0V2VerifyExactIsolation("R", tag))
   {
      PrintFormat(RNEG_TAG + "ABORT reason=isolation_guard_failed tag=%s", tag);
      return;
   }

   string p1 = "EAX_AR03_A0_R2S\\" + R_RUN_ID + "_neg_faults.frm";
   string p2 = "EAX_AR03_A0_R2S\\" + R_RUN_ID + "_neg_prefix_and_trailing.frm";
   string p3 = "EAX_AR03_A0_R2S\\" + R_RUN_ID + "_neg_late_ok.frm";
   if(FileIsExist(p1, FILE_COMMON) || FileIsExist(p2, FILE_COMMON) || FileIsExist(p3, FILE_COMMON))
   {
      PrintFormat(RNEG_TAG + "ABORT reason=preexisting_neg_file run=%s", R_RUN_ID);
      return;
   }

   ulong now_ms = GetTickCount64();
   ulong loc_us = GetMicrosecondCount();
   ulong end_ms = now_ms + 15000;
   int err = 0;
   int stale_ep = (R_EPOCH_ID > 1) ? (R_EPOCH_ID - 1) : 2;

   // --- Fixture 1: Protocol & framing negative cases ---
   int f1 = FileOpen(p1, FILE_COMMON | FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(f1 == INVALID_HANDLE) { Print(RNEG_TAG + "ABORT open1"); return; }
   uint c1 = (uint)0xFFFFFFFF;
   bool ok1 = true;
   ok1 = ok1 && A0V2WriteFramedChecked(f1, StringFormat("TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN=%s|EPOCH=%d|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=4|HARD_STOP_MS=15000|START_HOST_MS=%I64u|HARD_END_MS=%I64u|COMMON_ISO=%s", R_RUN_ID, R_EPOCH_ID, now_ms, end_ms, tag), c1, err);
   ok1 = ok1 && A0V2WriteFramedChecked(f1, StringFormat("TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=11|FLAGS=6|FEED_SEQ=1001", R_RUN_ID, R_EPOCH_ID, now_ms, loc_us, now_ms + 1), c1, err);
   ok1 = ok1 && A0V2WriteFramedChecked(f1, StringFormat("TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|PREV_POLL_HB_MS=%I64u|PREV_POLL_HA_MS=%I64u|POLL_GAP_LOW_MS=9|POLL_GAP_HIGH_MS=11|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW|SRV_MSC=1700000002000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=12|FLAGS=6|FEED_SEQ=1002", R_RUN_ID, R_EPOCH_ID, now_ms + 10, loc_us + 10000, now_ms + 11, now_ms, now_ms + 1), c1, err);
   ok1 = ok1 && A0V2WriteFramedChecked(f1, StringFormat("TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=3|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|PREV_POLL_HB_MS=%I64u|PREV_POLL_HA_MS=%I64u|POLL_GAP_LOW_MS=9|POLL_GAP_HIGH_MS=11|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW|SRV_MSC=1700000003000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=13|FLAGS=6|FEED_SEQ=1003", R_RUN_ID, R_EPOCH_ID, now_ms + 20, loc_us + 20000, now_ms + 21, now_ms, now_ms + 1), c1, err);
   ok1 = ok1 && A0V2WriteFramedChecked(f1, StringFormat("TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=2|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|PREV_POLL_HB_MS=%I64u|PREV_POLL_HA_MS=%I64u|POLL_GAP_LOW_MS=9|POLL_GAP_HIGH_MS=11|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW|SRV_MSC=1700000002000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=12|FLAGS=6|FEED_SEQ=1002", R_RUN_ID, stale_ep, now_ms + 30, loc_us + 30000, now_ms + 31, now_ms, now_ms + 1), c1, err);
   ok1 = ok1 && A0V2WriteFramedChecked(f1, StringFormat("TYPE=REF|ROLE=S|RUN=%s|EPOCH=%d|SEQ=2|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|PREV_POLL_HB_MS=%I64u|PREV_POLL_HA_MS=%I64u|POLL_GAP_LOW_MS=9|POLL_GAP_HIGH_MS=11|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW|SRV_MSC=1700000002000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=12|FLAGS=6|FEED_SEQ=1002", R_RUN_ID, R_EPOCH_ID, now_ms + 40, loc_us + 40000, now_ms + 41, now_ms, now_ms + 1), c1, err);
   ok1 = ok1 && WriteRawChecked(f1, StringFormat("@A0V2|TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=2|CRC=DEADBEEF\n", R_RUN_ID, R_EPOCH_ID));
   ok1 = ok1 && WriteRawChecked(f1, StringFormat("@A0V2|TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=2|PARTIAL", R_RUN_ID, R_EPOCH_ID));
   FileClose(f1);

   // --- Fixture 2: Mutated consumed prefix (breaks MASTER_CRC) + trailing bytes after SEAL ---
   int f2 = FileOpen(p2, FILE_COMMON | FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(f2 == INVALID_HANDLE) { Print(RNEG_TAG + "ABORT open2"); return; }
   uint c2 = (uint)0xFFFFFFFF;
   bool ok2 = true;
   string p_hdr = StringFormat("TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN=%s|EPOCH=%d|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=1|HARD_STOP_MS=15000|START_HOST_MS=%I64u|HARD_END_MS=%I64u|COMMON_ISO=%s", R_RUN_ID, R_EPOCH_ID, now_ms, end_ms, tag);
   string p_brk = StringFormat("TYPE=BRK|ROLE=R|RUN=%s|EPOCH=%d|BRK_ID=1|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=16|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=100|RAW_OFF_MAX_US=1200|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1", R_RUN_ID, R_EPOCH_ID);
   string p_ref_orig = StringFormat("TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=11|FLAGS=6|FEED_SEQ=1001", R_RUN_ID, R_EPOCH_ID, now_ms, loc_us, now_ms + 1);
   string p_ref_mut  = StringFormat("TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=99|FLAGS=6|FEED_SEQ=1001", R_RUN_ID, R_EPOCH_ID, now_ms, loc_us, now_ms + 1);
   string p_slot = StringFormat("TYPE=SLOT|ROLE=R|RUN=%s|EPOCH=%d|PROBE=1|SCHED_MS=%I64u|ACTUAL_MS=%I64u|ACTUAL_END_MS=%I64u|LATE_MS=0|STATUS=OK|REF_SEQ=1", R_RUN_ID, R_EPOCH_ID, now_ms, now_ms, now_ms + 1);
   uint orig_chain = (uint)0xFFFFFFFF;
   orig_chain = A0V2ChainCrc(orig_chain, p_hdr);
   orig_chain = A0V2ChainCrc(orig_chain, p_brk);
   orig_chain = A0V2ChainCrc(orig_chain, p_ref_orig);
   orig_chain = A0V2ChainCrc(orig_chain, p_slot);
   string p_seal = StringFormat("TYPE=SEAL|ROLE=R|RUN=%s|EPOCH=%d|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=1|REF_COUNT=1|SLOT_COUNT=1|OK_SLOTS=1|QUIET_SLOTS=0|MISSED_SLOTS=0|AMBIG_REPEATS=0|HARD_STOP_SLOTS=0|BRK_COUNT=1|HARD_END_MS=%I64u|STOP_HOST_MS=%I64u|MASTER_CRC=%08X", R_RUN_ID, R_EPOCH_ID, end_ms, now_ms + 5, (orig_chain ^ (uint)0xFFFFFFFF));
   ok2 = ok2 && A0V2WriteFramedChecked(f2, p_hdr, c2, err);
   ok2 = ok2 && A0V2WriteFramedChecked(f2, p_brk, c2, err);
   ok2 = ok2 && A0V2WriteFramedChecked(f2, p_ref_mut, c2, err);
   ok2 = ok2 && A0V2WriteFramedChecked(f2, p_slot, c2, err);
   ok2 = ok2 && A0V2WriteFramedChecked(f2, p_seal, c2, err);
   ok2 = ok2 && WriteRawChecked(f2, "TRAILING_GARBAGE_AFTER_SEAL\n");
   FileClose(f2);

   // --- Fixture 3: Claude F-04/F-07 counterexample (13.9s late slot falsely labeled STATUS=OK) ---
   int f3 = FileOpen(p3, FILE_COMMON | FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(f3 == INVALID_HANDLE) { Print(RNEG_TAG + "ABORT open3"); return; }
   uint c3 = (uint)0xFFFFFFFF;
   bool ok3 = true;
   ok3 = ok3 && A0V2WriteFramedChecked(f3, StringFormat("TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN=%s|EPOCH=%d|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=1|HARD_STOP_MS=15000|START_HOST_MS=%I64u|HARD_END_MS=%I64u|COMMON_ISO=%s", R_RUN_ID, R_EPOCH_ID, now_ms, end_ms, tag), c3, err);
   ok3 = ok3 && A0V2WriteFramedChecked(f3, StringFormat("TYPE=BRK|ROLE=R|RUN=%s|EPOCH=%d|BRK_ID=1|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=16|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=100|RAW_OFF_MAX_US=1200|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1", R_RUN_ID, R_EPOCH_ID), c3, err);
   ok3 = ok3 && A0V2WriteFramedChecked(f3, StringFormat("TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=11|FLAGS=6|FEED_SEQ=1001", R_RUN_ID, R_EPOCH_ID, now_ms + 13900, loc_us + 13900000, now_ms + 13901), c3, err);
   ok3 = ok3 && A0V2WriteFramedChecked(f3, StringFormat("TYPE=SLOT|ROLE=R|RUN=%s|EPOCH=%d|PROBE=1|SCHED_MS=%I64u|ACTUAL_MS=%I64u|ACTUAL_END_MS=%I64u|LATE_MS=13900|STATUS=OK|REF_SEQ=1", R_RUN_ID, R_EPOCH_ID, now_ms, now_ms + 13900, now_ms + 13901), c3, err);
   ok3 = ok3 && A0V2WriteFramedChecked(f3, StringFormat("TYPE=SEAL|ROLE=R|RUN=%s|EPOCH=%d|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=1|REF_COUNT=1|SLOT_COUNT=1|OK_SLOTS=1|QUIET_SLOTS=0|MISSED_SLOTS=0|AMBIG_REPEATS=0|HARD_STOP_SLOTS=0|BRK_COUNT=1|HARD_END_MS=%I64u|STOP_HOST_MS=%I64u|MASTER_CRC=%08X", R_RUN_ID, R_EPOCH_ID, end_ms, now_ms + 13905, (c3 ^ (uint)0xFFFFFFFF)), c3, err);
   FileClose(f3);

   PrintFormat(RNEG_TAG + "END run=%s ok1=%d ok2=%d ok3=%d common=%s", R_RUN_ID, (int)ok1, (int)ok2, (int)ok3, tag);
}

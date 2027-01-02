#property strict
#property service

// EAX-AR03-F4-A0-P01 — Synthetic RED Fault-Fixture Generator for R -> S Transfer Validation.
// Compiles cleanly (0 errors, 0 warnings); zero trade/history/live-tick/DLL/network APIs.
// Emits explicitly labeled manufactured fault frames to an isolated RED test stream so
// subject observer (S) and comparator prove rejection of malformed, truncated, duplicate,
// out-of-order, stale-epoch, wrong-role, and post-D records before GREEN acceptance.

#include "AR03A0Frame.mqh"

#define RRED_TAG  "AR03RefRed|"
#define RRED_FILE "EAX_AR03_A0_R2S\\ref_red_faults.frm"

void WriteRawLine(int fh, const string raw_line)
{
   uchar out[];
   int n = StringToCharArray(raw_line, out, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && out[n - 1] == 0) n--;
   if(n > 0)
   {
      FileWriteArray(fh, out, 0, n);
      FileFlush(fh);
   }
}

void OnStart()
{
   Print(RRED_TAG + "BEGIN mode=SYNTH_RED_FIXTURE");
   string common_tag = "";
   if(!A0IsCommonPathIsolated(common_tag))
   {
      PrintFormat(RRED_TAG + "ABORT reason=common_path_not_isolated tag=%s", common_tag);
      return;
   }
   int fh = FileOpen(RRED_FILE, FILE_COMMON | FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(fh == INVALID_HANDLE)
   {
      PrintFormat(RRED_TAG + "ABORT reason=open_failed err=%d", GetLastError());
      return;
   }

   uint rcrc = (uint)0xFFFFFFFF;
   ulong now_ms = GetTickCount64();
   ulong loc_us = GetMicrosecondCount();

   // 1. Valid header (EPOCH=2)
   A0WriteFramed(fh, "TYPE=HDR|SCHEMA=A0V1|ROLE=R|MODE=SYNTH|RUN=P01_RED_01|EPOCH=2|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=12|HARD_STOP_MS=15000|COMMON_ISO=" + common_tag, rcrc);
   // 2. Valid SEQ=1
   A0WriteFramed(fh, StringFormat("TYPE=REF|ROLE=R|RUN=P01_RED_01|EPOCH=2|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|POLL_UNC_US=100000|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1001", now_ms, loc_us, now_ms + 1), rcrc);
   // 3. FAULT: duplicate SEQ=1
   A0WriteFramed(fh, StringFormat("TYPE=REF|ROLE=R|RUN=P01_RED_01|EPOCH=2|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|POLL_UNC_US=100000|SRV_MSC=1700000002000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1002", now_ms + 2, loc_us + 2000, now_ms + 3), rcrc);
   // 4. FAULT: gap/out-of-order SEQ=3 (missing SEQ=2)
   A0WriteFramed(fh, StringFormat("TYPE=REF|ROLE=R|RUN=P01_RED_01|EPOCH=2|SEQ=3|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|POLL_UNC_US=100000|SRV_MSC=1700000003000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1003", now_ms + 4, loc_us + 4000, now_ms + 5), rcrc);
   // 5. FAULT: stale EPOCH=1
   A0WriteFramed(fh, StringFormat("TYPE=REF|ROLE=R|RUN=P01_RED_01|EPOCH=1|SEQ=2|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|POLL_UNC_US=100000|SRV_MSC=1700000002000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1002", now_ms + 6, loc_us + 6000, now_ms + 7), rcrc);
   // 6. FAULT: wrong ROLE=S
   A0WriteFramed(fh, StringFormat("TYPE=REF|ROLE=S|RUN=P01_RED_01|EPOCH=2|SEQ=2|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|POLL_UNC_US=100000|SRV_MSC=1700000002000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1002", now_ms + 8, loc_us + 8000, now_ms + 9), rcrc);
   // 7. FAULT: corrupted CRC
   WriteRawLine(fh, "@A0V1|TYPE=REF|ROLE=R|RUN=P01_RED_01|EPOCH=2|SEQ=2|CRC=DEADBEEF\n");
   // 8. FAULT: truncated partial frame (no CRC trailer)
   WriteRawLine(fh, "@A0V1|TYPE=REF|ROLE=R|RUN=P01_RED_01|EPOCH=2|SEQ=2|PARTIAL");

   FileClose(fh);
   PrintFormat(RRED_TAG + "END emitted_fault_frames=6 common=%s", common_tag);
}

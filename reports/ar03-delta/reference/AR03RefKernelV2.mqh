// EAX-AR03-F4-A0-P01-DELTA-01 — Shared Independent Reference Observer (R) Kernel (A0V2).
// Included by thin scenario wrapper services (zero UIA Inputs-tab dependency, pinned hashes).
// Addresses F-02 (raw spaced+rapid brackets, actual poll spacing, first-obs unavailable, no 16ms cert),
// F-04 (all writes/flushes checked, prospective missed-slot accounting, exact seal partition),
// F-05 (exclusive per-run channel, optional start handshake, real staged partial-append),
// F-06 (cooperative HARD_STOP cutoff distinct from wake/cleanup), and F-08 (exact path & posture guard).
// Strictly zero trade/order/history/chart/live-SymbolInfoTick/OnTick/DLL/network APIs.

#include "AR03A0FrameV2.mqh"

#define R_FAULT_NONE             0
#define R_FAULT_INJ_SEAL_WRITE   1
#define R_FAULT_INJ_LATE_MISS    2
#define R_FAULT_INJ_CLOCK_1H     3

#ifndef R_RUN_ID
#define R_RUN_ID           "P01D_SYNTH_GREEN_01"
#endif
#ifndef R_EPOCH_ID
#define R_EPOCH_ID         1
#endif
#ifndef R_MAX_PROBES
#define R_MAX_PROBES       12
#endif
#ifndef R_CADENCE_MS
#define R_CADENCE_MS       100
#endif
#ifndef R_HARD_STOP_MS
#define R_HARD_STOP_MS     15000
#endif
#ifndef R_SPACED_N
#define R_SPACED_N         8
#endif
#ifndef R_SPACED_SLEEP_MS
#define R_SPACED_SLEEP_MS  20
#endif
#ifndef R_SPLIT_PROBE
#define R_SPLIT_PROBE      0
#endif
#ifndef R_SPLIT_DELAY_MS
#define R_SPLIT_DELAY_MS   0
#endif
#ifndef R_FAULT_MODE
#define R_FAULT_MODE       R_FAULT_NONE
#endif
#ifndef R_MASTER_FILE
#define R_MASTER_FILE      "EAX_AR03_A0_R\\" + R_RUN_ID + "_master.frm"
#endif
#ifndef R_TRANSFER_FILE
#define R_TRANSFER_FILE    "EAX_AR03_A0_R2S\\" + R_RUN_ID + "_ref.frm"
#endif
#ifndef R_START_GATE_FILE
#define R_START_GATE_FILE  ""
#endif
#ifndef R_EXCLUSIVE_CREATE
#define R_EXCLUSIVE_CREATE true
#endif

bool RBuildSynthTickV2(const int probe, A0V2SynthTick &tick)
{
   // Deterministic manufactured synthetic tuples (shared P-01 fixture; NOT live broker feed).
   // Probe 5 repeats probe 4 tuple with unchanged feed_seq -> tests cache-reread non-renewal.
   // Probe 8 models a quiet slot with no tick.
   if(probe == 8) return false;
   int eff = (probe == 5) ? 4 : probe;
   A0V2DoubleBits b, a, l;
   b.x = 2500.00 + 0.05 * eff;
   a.x = b.x + 0.20;
   l.x = 0.0;
   tick.srv_msc  = 1700000000000 + (long)eff * 1000;
   tick.bid_u64  = b.u;
   tick.ask_u64  = a.u;
   tick.last_u64 = l.u;
   tick.vol      = 10 + (eff % 5);
   tick.flags    = 6;
   tick.feed_seq = 1000 + eff;
   return true;
}

bool RSameTupleV2(const A0V2SynthTick &a, const A0V2SynthTick &b)
{
   return (a.srv_msc == b.srv_msc
           && a.bid_u64 == b.bid_u64
           && a.ask_u64 == b.ask_u64
           && a.last_u64 == b.last_u64
           && a.vol == b.vol
           && a.flags == b.flags
           && a.feed_seq == b.feed_seq);
}

bool RWriteBoth(int fh_m, int fh_x, const string payload, uint &mcrc, uint &xcrc,
                bool inject_fail, string rec_kind)
{
   int em = 0, ex = 0;
   bool ok_m = A0V2WriteFramedChecked(fh_m, payload, mcrc, em, inject_fail);
   bool ok_x = ok_m && A0V2WriteFramedChecked(fh_x, payload, xcrc, ex, inject_fail);
   if(!ok_m || !ok_x)
   {
      string fcls = inject_fail ? "INJECTED" : "GENUINE";
      PrintFormat(R_TAG + "WRITE_FAIL class=%s kind=%s err_m=%d err_x=%d", fcls, rec_kind, em, ex);
      return false;
   }
   return true;
}

void OnStart()
{
   PrintFormat(R_TAG + "BEGIN schema=%s run=%s epoch=%d fault_mode=%d split_probe=%d",
               A0V2_SCHEMA_TAG, R_RUN_ID, R_EPOCH_ID, R_FAULT_MODE, R_SPLIT_PROBE);

   // 1. Validate A0 bounds fail-closed
   if(R_MAX_PROBES <= 0 || R_MAX_PROBES > A0V2_MAX_PROBES
      || R_HARD_STOP_MS <= 0 || R_HARD_STOP_MS > A0V2_MAX_DUR_MS
      || R_CADENCE_MS <= 0 || R_EPOCH_ID <= 0)
   {
      PrintFormat(R_TAG + "ABORT reason=invalid_bounds max_probes=%d hard_stop_ms=%d", R_MAX_PROBES, R_HARD_STOP_MS);
      return;
   }

   // 2. F-08: Exact canonical path + portable + offline/non-trading/DLL guard BEFORE ANY I/O
   string common_tag = "";
   if(!A0V2VerifyExactIsolation("R", common_tag))
   {
      PrintFormat(R_TAG + "ABORT reason=isolation_guard_failed tag=%s", common_tag);
      return;
   }

   // 3. F-01/F-05: Exclusive channel guard (reject preexisting master or transfer file)
   if(R_EXCLUSIVE_CREATE)
   {
      if(FileIsExist(R_MASTER_FILE) || FileIsExist(R_TRANSFER_FILE, FILE_COMMON))
      {
         PrintFormat(R_TAG + "ABORT reason=preexisting_channel_file run=%s", R_RUN_ID);
         return;
      }
   }

   // 4. Optional start-handshake wait for S start marker (bounded by R_HARD_STOP_MS)
   ulong gate_start = GetTickCount64();
   if(StringLen(R_START_GATE_FILE) > 0)
   {
      ulong gate_limit = gate_start + (ulong)R_HARD_STOP_MS;
      while(!FileIsExist(R_START_GATE_FILE, FILE_COMMON) && !IsStopped())
      {
         if(GetTickCount64() >= gate_limit)
         {
            PrintFormat(R_TAG + "ABORT reason=start_gate_timeout run=%s", R_RUN_ID);
            return;
         }
         Sleep(10);
      }
      if(IsStopped()) return;
   }

   // 5. Open private authoritative R master (no FILE_COMMON) and separate framed transfer stream
   int fh_m = FileOpen(R_MASTER_FILE, FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(fh_m == INVALID_HANDLE)
   {
      PrintFormat(R_TAG + "ABORT class=GENUINE reason=master_open_failed err=%d", GetLastError());
      return;
   }
   int fh_x = FileOpen(R_TRANSFER_FILE, FILE_COMMON | FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(fh_x == INVALID_HANDLE)
   {
      int err = GetLastError();
      FileClose(fh_m);
      PrintFormat(R_TAG + "ABORT class=GENUINE reason=transfer_open_failed err=%d", err);
      return;
   }

   uint mcrc = (uint)0xFFFFFFFF;
   uint xcrc = (uint)0xFFFFFFFF;

   // 6. F-02: Measure initial rapid (128) + spaced clock brackets FIRST so HDR anchors exact probe schedule & hard_end!
   A0V2BracketSummary brk0;
   bool b0_ok = A0V2MeasureClockBrackets(128, R_SPACED_N, R_SPACED_SLEEP_MS, brk0, 0, false, 0);

   ulong start_ms = GetTickCount64();
   ulong hard_end = start_ms + (ulong)R_HARD_STOP_MS;

   string hdr = StringFormat(
      "TYPE=HDR|SCHEMA=%s|ROLE=R|MODE=SYNTH|RUN=%s|EPOCH=%d|SYM=EAX_SYN_A0_70102|CADENCE_MS=%d|MAX_PROBES=%d|HARD_STOP_MS=%d|START_HOST_MS=%I64u|HARD_END_MS=%I64u|COMMON_ISO=%s",
      A0V2_SCHEMA_TAG, R_RUN_ID, R_EPOCH_ID, R_CADENCE_MS, R_MAX_PROBES, R_HARD_STOP_MS, start_ms, hard_end, common_tag);
   if(!RWriteBoth(fh_m, fh_x, hdr, mcrc, xcrc, false, "HDR"))
   {
      FileClose(fh_x); FileClose(fh_m);
      Print(R_TAG + "ABORT reason=hdr_write_failed");
      return;
   }

   string brk0_line = StringFormat(
      "TYPE=BRK|ROLE=R|RUN=%s|EPOCH=%d|BRK_ID=1|RAPID_N=%d|SPACED_N=%d|MIN_POS_STEP_MS=%I64u|MAX_POS_STEP_MS=%I64u|MAX_SPAN_MS=%I64u|REPEATS=%d|RAW_OFF_MIN_US=%I64d|RAW_OFF_MAX_US=%I64d|DIAG_DRIFT_US=%I64d|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=%d",
      R_RUN_ID, R_EPOCH_ID, brk0.rapid_n, brk0.spaced_n, brk0.min_pos_step_ms, brk0.max_pos_step_ms,
      brk0.max_span_ms, brk0.repeats, brk0.raw_off_min_us, brk0.raw_off_max_us, brk0.diag_drift_us, (int)b0_ok);
   if(!RWriteBoth(fh_m, fh_x, brk0_line, mcrc, xcrc, false, "BRK0") || !b0_ok)
   {
      FileClose(fh_x); FileClose(fh_m);
      PrintFormat(R_TAG + "ABORT reason=%s", b0_ok ? "brk0_write_failed" : "initial_clock_invalid");
      return;
   }

   ulong sched_origin = start_ms;
   ulong seq = 0, first_seq = 0;
   ulong slot_cnt = 0, ok_cnt = 0, quiet_cnt = 0, miss_cnt = 0, ambig_cnt = 0, hs_cnt = 0, brk_cnt = 1;
   bool  have_last_tick = false, have_prev_poll = false, write_failed = false, clock_failed = false;
   bool  partial_aborted = false;
   ulong prev_poll_hb = 0, prev_poll_ha = 0, prev_loc = 0;
   A0V2SynthTick last_tick;
   ZeroMemory(last_tick);
   string stop_reason = "COMPLETE";

   for(int probe = 1; probe <= R_MAX_PROBES && !IsStopped(); probe++)
   {
      ulong sched_ms = sched_origin + (ulong)(probe - 1) * (ulong)R_CADENCE_MS;

      ulong now_ms = GetTickCount64();
      while(now_ms < sched_ms && now_ms < hard_end && !IsStopped())
      {
         Sleep(10);
         now_ms = GetTickCount64();
      }
      // F-04 injected late-slot control: after reaching probe 6 sched_ms, sleep past full cadence window
      if(R_FAULT_MODE == R_FAULT_INJ_LATE_MISS && probe == 6 && now_ms < hard_end && !IsStopped())
      {
         PrintFormat(R_TAG + "FAULT class=INJECTED kind=LATE_SLOT_DELAY probe=%d delay_ms=%d", probe, R_CADENCE_MS + 35);
         Sleep(R_CADENCE_MS + 35);
      }
      if(IsStopped()) { stop_reason = "HARD_STOP"; break; }

      // Take actual poll bracket on common host clock BEFORE admission / lateness classification
      ulong hb = GetTickCount64();
      ulong loc = GetMicrosecondCount();
      ulong ha = GetTickCount64();
      if(ha < hb || (have_prev_poll && (hb < prev_poll_hb || loc <= prev_loc)))
      {
         clock_failed = true;
         stop_reason = "CLOCK_INVALID";
         break;
      }

      // F-06: Cooperative HARD_STOP cutoff BEFORE admitting any observation at/after hard_end
      if(ha >= hard_end)
      {
         stop_reason = "HARD_STOP";
         hs_cnt++;
         slot_cnt++;
         string hs = StringFormat(
            "TYPE=SLOT|ROLE=R|RUN=%s|EPOCH=%d|PROBE=%d|SCHED_MS=%I64u|ACTUAL_MS=%I64u|ACTUAL_END_MS=%I64u|LATE_MS=%I64d|STATUS=HARD_STOP|REF_SEQ=0",
            R_RUN_ID, R_EPOCH_ID, probe, sched_ms, ha, ha, (long)ha - (long)sched_ms);
         if(!RWriteBoth(fh_m, fh_x, hs, mcrc, xcrc, false, "SLOT_HS"))
         {
            write_failed = true;
            stop_reason = "WRITE_FAILED";
         }
         break;
      }

      long late_ms = (long)hb - (long)sched_ms;

      // F-04: Prospective missed-slot rule — lateness >= cadence MUST record MISSED, no invented tick!
      if(late_ms >= (long)R_CADENCE_MS)
      {
         miss_cnt++;
         slot_cnt++;
         string ms_line = StringFormat(
            "TYPE=SLOT|ROLE=R|RUN=%s|EPOCH=%d|PROBE=%d|SCHED_MS=%I64u|ACTUAL_MS=%I64u|ACTUAL_END_MS=%I64u|LATE_MS=%I64d|STATUS=MISSED|REF_SEQ=0",
            R_RUN_ID, R_EPOCH_ID, probe, sched_ms, hb, ha, late_ms);
         if(!RWriteBoth(fh_m, fh_x, ms_line, mcrc, xcrc, false, "SLOT_MISSED"))
         {
            write_failed = true;
            stop_reason = "WRITE_FAILED";
            break;
         }
         continue;
      }

      A0V2SynthTick tick;
      bool got_tick = RBuildSynthTickV2(probe, tick);
      string status = "OK";
      ulong  slot_ref_seq = 0;

      if(!got_tick)
      {
         status = "QUIET";
         quiet_cnt++;
      }
      else if(have_last_tick && RSameTupleV2(tick, last_tick))
      {
         status = "AMBIGUOUS_REPEAT";
         ambig_cnt++;
      }
      else
      {
         // F-02: Compute actual consecutive poll bracket spacing (detection window, NOT upstream age)
         ulong p_hb = have_prev_poll ? prev_poll_hb : 0;
         ulong p_ha = have_prev_poll ? prev_poll_ha : 0;
         long  gap_lo = -1;
         long  gap_hi = -1;
         string gap_status = "UNAVAILABLE_NO_PREDECESSOR";
         if(have_prev_poll)
         {
            gap_lo = (hb >= prev_poll_ha) ? (long)(hb - prev_poll_ha) : 0;
            gap_hi = (long)(ha - prev_poll_hb);
            gap_status = "OBSERVED_DETECTION_WINDOW";
         }

         seq++;
         if(first_seq == 0) first_seq = seq;
         slot_ref_seq = seq;
         last_tick = tick;
         have_last_tick = true;

         string ref_line = StringFormat(
            "TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=%I64u|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|PREV_POLL_HB_MS=%I64u|PREV_POLL_HA_MS=%I64u|POLL_GAP_LOW_MS=%I64d|POLL_GAP_HIGH_MS=%I64d|POLL_GAP_STATUS=%s|SRV_MSC=%I64d|BID_U64=%I64u|ASK_U64=%I64u|LAST_U64=%I64u|VOL=%I64d|FLAGS=%u|FEED_SEQ=%I64d",
            R_RUN_ID, R_EPOCH_ID, seq, hb, loc, ha, p_hb, p_ha, gap_lo, gap_hi, gap_status,
            tick.srv_msc, tick.bid_u64, tick.ask_u64, tick.last_u64, tick.vol, tick.flags, tick.feed_seq);

         if(R_SPLIT_PROBE > 0 && probe == R_SPLIT_PROBE)
         {
            // F-05: Real staged partial-append on transfer stream; private master gets complete frame only on commit
            int err_s = 0, part_b = 0;
            int sp = A0V2WriteSplitFramed(fh_x, ref_line, xcrc, R_SPLIT_DELAY_MS, hard_end, err_s, part_b);
            PrintFormat(R_TAG + "SPLIT_APPEND probe=%d seq=%I64u first_bytes=%d delay_ms=%d rc=%d err=%d",
                        probe, seq, part_b, R_SPLIT_DELAY_MS, sp, err_s);
            if(sp == 0)
            {
               // Cooperative hard stop triggered mid-partial-frame: rollback uncommitted seq, leave transfer incomplete & abort cleanly!
               seq--;
               if(seq == 0) first_seq = 0;
               partial_aborted = true;
               stop_reason = "HARD_STOP";
               break;
            }
            if(sp < 0)
            {
               seq--;
               if(seq == 0) first_seq = 0;
               write_failed = true;
               stop_reason = "WRITE_FAILED";
               break;
            }
            int em = 0;
            if(!A0V2WriteFramedChecked(fh_m, ref_line, mcrc, em, false))
            {
               seq--;
               if(seq == 0) first_seq = 0;
               write_failed = true;
               stop_reason = "WRITE_FAILED";
               break;
            }
         }
         else
         {
            if(!RWriteBoth(fh_m, fh_x, ref_line, mcrc, xcrc, false, "REF"))
            {
               seq--;
               if(seq == 0) first_seq = 0;
               write_failed = true;
               stop_reason = "WRITE_FAILED";
               break;
            }
         }
         ok_cnt++;
      }

      // Advance predecessor poll bracket for ALL executed polls (OK, QUIET, AMBIGUOUS_REPEAT)
      prev_poll_hb = hb;
      prev_poll_ha = ha;
      prev_loc = loc;
      have_prev_poll = true;

      slot_cnt++;
      string slot_line = StringFormat(
         "TYPE=SLOT|ROLE=R|RUN=%s|EPOCH=%d|PROBE=%d|SCHED_MS=%I64u|ACTUAL_MS=%I64u|ACTUAL_END_MS=%I64u|LATE_MS=%I64d|STATUS=%s|REF_SEQ=%I64u",
         R_RUN_ID, R_EPOCH_ID, probe, sched_ms, hb, ha, late_ms, status, slot_ref_seq);
      if(!RWriteBoth(fh_m, fh_x, slot_line, mcrc, xcrc, false, "SLOT"))
      {
         write_failed = true;
         stop_reason = "WRITE_FAILED";
         break;
      }
   }

   // If aborted mid-partial-append during cooperative hard stop, close without writing SEAL!
   if(partial_aborted)
   {
      FileClose(fh_x);
      FileClose(fh_m);
      PrintFormat(R_TAG + "END run=%s reason=PARTIAL_HARD_STOP refs=%I64u slots=%I64u hard_end=%I64u stop_host=%I64u",
                  R_RUN_ID, seq, slot_cnt, hard_end, GetTickCount64());
      return;
   }

   // 7. F-02: Closing rapid + spaced clock brackets (with optional injected +1h jump control)
   if(!write_failed && !clock_failed)
   {
      long inj_jump = (R_FAULT_MODE == R_FAULT_INJ_CLOCK_1H) ? 3600000 : 0;
      if(inj_jump != 0)
         PrintFormat(R_TAG + "FAULT class=INJECTED kind=CLOCK_JUMP_1H jump_ms=%I64d", inj_jump);
      A0V2BracketSummary brk1;
      bool b1_ok = A0V2MeasureClockBrackets(128, R_SPACED_N, R_SPACED_SLEEP_MS, brk1, brk0.diag_mid_us, true, inj_jump);
      brk_cnt++;
      string brk1_line = StringFormat(
         "TYPE=BRK|ROLE=R|RUN=%s|EPOCH=%d|BRK_ID=%I64u|RAPID_N=%d|SPACED_N=%d|MIN_POS_STEP_MS=%I64u|MAX_POS_STEP_MS=%I64u|MAX_SPAN_MS=%I64u|REPEATS=%d|RAW_OFF_MIN_US=%I64d|RAW_OFF_MAX_US=%I64d|DIAG_DRIFT_US=%I64d|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=%d",
         R_RUN_ID, R_EPOCH_ID, brk_cnt, brk1.rapid_n, brk1.spaced_n, brk1.min_pos_step_ms, brk1.max_pos_step_ms,
         brk1.max_span_ms, brk1.repeats, brk1.raw_off_min_us, brk1.raw_off_max_us, brk1.diag_drift_us, (int)b1_ok);
      if(!RWriteBoth(fh_m, fh_x, brk1_line, mcrc, xcrc, false, "BRK1"))
      {
         write_failed = true;
         stop_reason = "WRITE_FAILED";
      }
      else if(!b1_ok)
      {
         clock_failed = true;
         stop_reason = "CLOCK_INVALID";
      }
   }

   // 8. F-04: Checked SEAL write (NEVER REASON=COMPLETE if write_failed, clock_failed, or hard_stop!)
   if(!write_failed)
   {
      if(stop_reason == "COMPLETE" && (clock_failed || slot_cnt != (ulong)R_MAX_PROBES))
         stop_reason = clock_failed ? "CLOCK_INVALID" : "HARD_STOP";

      uint final_mcrc = (mcrc ^ (uint)0xFFFFFFFF);
      ulong stop_host_ms = GetTickCount64();
      string seal = StringFormat(
         "TYPE=SEAL|ROLE=R|RUN=%s|EPOCH=%d|REASON=%s|FIRST_SEQ=%I64u|LAST_SEQ=%I64u|REF_COUNT=%I64u|SLOT_COUNT=%I64u|OK_SLOTS=%I64u|QUIET_SLOTS=%I64u|MISSED_SLOTS=%I64u|AMBIG_REPEATS=%I64u|HARD_STOP_SLOTS=%I64u|BRK_COUNT=%I64u|HARD_END_MS=%I64u|STOP_HOST_MS=%I64u|MASTER_CRC=%08X",
         R_RUN_ID, R_EPOCH_ID, stop_reason, first_seq, seq, seq, slot_cnt, ok_cnt, quiet_cnt, miss_cnt,
         ambig_cnt, hs_cnt, brk_cnt, hard_end, stop_host_ms, final_mcrc);

      bool inj_seal_fail = (R_FAULT_MODE == R_FAULT_INJ_SEAL_WRITE);
      if(!RWriteBoth(fh_m, fh_x, seal, mcrc, xcrc, inj_seal_fail, "SEAL"))
      {
         write_failed = true;
         stop_reason = "WRITE_FAILED";
      }
   }

   FileClose(fh_x);
   FileClose(fh_m);

   PrintFormat(R_TAG + "END run=%s reason=%s refs=%I64u slots=%I64u ok=%I64u quiet=%I64u missed=%I64u ambig=%I64u hs=%I64u brks=%I64u hard_end=%I64u stop_host=%I64u master_crc=%08X common=%s",
               R_RUN_ID, stop_reason, seq, slot_cnt, ok_cnt, quiet_cnt, miss_cnt, ambig_cnt, hs_cnt, brk_cnt,
               hard_end, GetTickCount64(), (mcrc ^ (uint)0xFFFFFFFF), common_tag);
}

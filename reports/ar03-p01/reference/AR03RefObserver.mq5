#property strict
#property service

// EAX-AR03-F4-A0-P01 — Independent Reference Observer (R) — Antigravity Custody.
// Chart-free MQL5 Service (OnStart only; no OnTick).
// P-01 Synthetic-Only Build: ZERO live SymbolInfoTick, ZERO broker connections,
// ZERO trade/order/position APIs, ZERO history/tick-history APIs, ZERO DLLs.

#include "AR03A0Frame.mqh"

#define AR03_SYNTH_MODE 1
#define R_TAG           "AR03Ref|"
#define R_MASTER_FILE   "EAX_AR03_A0_R\\r_master.frm"
#define R_TRANSFER_FILE "EAX_AR03_A0_R2S\\ref_stream.frm"

input string InpRunId       = "P01_SYNTH_GREEN_01";
input int    InpEpochId     = 1;
input int    InpMaxProbes   = 12;     // Bounded synthetic probe count (must be <= 3600)
input int    InpCadenceMs   = 100;    // Synthetic pacing (future A0 live = 1000ms)
input int    InpHardStopMs  = 15000;  // Hard stop ceiling (must be <= 3600000)

bool RBuildSyntheticTick(const int probe, A0SynthTick &tick)
{
   // Deterministic manufactured tick sequence for P-01 testing only (no market data).
   // Probe 4 & 5 intentionally repeat exact tuple with unchanged feed_seq to test cache-reread guard.
   // Probe 8 intentionally models quiet/no-tick slot.
   if(probe == 8) return false;
   int eff = (probe == 5) ? 4 : probe;
   A0DoubleBits b, a, l;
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

bool RSameTuple(const A0SynthTick &a, const A0SynthTick &b)
{
   return (a.srv_msc == b.srv_msc
           && a.bid_u64 == b.bid_u64
           && a.ask_u64 == b.ask_u64
           && a.last_u64 == b.last_u64
           && a.vol == b.vol
           && a.flags == b.flags
           && a.feed_seq == b.feed_seq);
}

void OnStart()
{
   PrintFormat(R_TAG + "BEGIN run=%s epoch=%d mode=SYNTH", InpRunId, InpEpochId);

   // Enforce hard A0 bounds fail-closed
   if(InpMaxProbes <= 0 || InpMaxProbes > A0_MAX_PROBES
      || InpHardStopMs <= 0 || InpHardStopMs > A0_MAX_DUR_MS
      || InpCadenceMs <= 0 || InpEpochId <= 0)
   {
      PrintFormat(R_TAG + "ABORT reason=invalid_bounds max_probes=%d hard_stop_ms=%d", InpMaxProbes, InpHardStopMs);
      return;
   }

   // Verify FILE_COMMON path isolation before opening transfer stream
   string common_tag = "";
   if(!A0IsCommonPathIsolated(common_tag))
   {
      PrintFormat(R_TAG + "ABORT reason=common_path_not_isolated tag=%s", common_tag);
      return;
   }

   // Open private authoritative R master log (portable R root MQL5\Files ONLY; NO FILE_COMMON)
   int fh_master = FileOpen(R_MASTER_FILE, FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(fh_master == INVALID_HANDLE)
   {
      PrintFormat(R_TAG + "ABORT reason=master_open_failed err=%d", GetLastError());
      return;
   }

   // Open separate framed sequential transfer stream for S (read-only consumer) via isolated FILE_COMMON
   int fh_xfer = FileOpen(R_TRANSFER_FILE, FILE_COMMON | FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(fh_xfer == INVALID_HANDLE)
   {
      FileClose(fh_master);
      PrintFormat(R_TAG + "ABORT reason=transfer_open_failed err=%d", GetLastError());
      return;
   }

   uint master_crc = (uint)0xFFFFFFFF;
   uint xfer_crc   = (uint)0xFFFFFFFF;

   // 1. Emit HDR to both private master and transfer stream
   string hdr = StringFormat("TYPE=HDR|SCHEMA=%s|ROLE=R|MODE=SYNTH|RUN=%s|EPOCH=%d|SYM=EAX_SYN_A0_70102|CADENCE_MS=%d|MAX_PROBES=%d|HARD_STOP_MS=%d|COMMON_ISO=%s",
                             A0_SCHEMA_TAG, InpRunId, InpEpochId, InpCadenceMs, InpMaxProbes, InpHardStopMs, common_tag);
   if(!A0WriteFramed(fh_master, hdr, master_crc) || !A0WriteFramed(fh_xfer, hdr, xfer_crc))
   {
      FileClose(fh_xfer);
      FileClose(fh_master);
      PrintFormat(R_TAG + "ABORT reason=hdr_write_failed");
      return;
   }

   // 2. Measure initial 128-sample common-host clock brackets
   A0BracketSummary brk0;
   if(!A0MeasureClockBrackets(128, brk0, 0, false))
   {
      FileClose(fh_xfer);
      FileClose(fh_master);
      PrintFormat(R_TAG + "ABORT reason=initial_clock_bracket_failed");
      return;
   }
   long prev_mid_us = (brk0.off_low_us + brk0.off_high_us) / 2;
   string brk_line = StringFormat("TYPE=BRK|ROLE=R|RUN=%s|EPOCH=%d|BRK_ID=1|SAMPLES=%d|MIN_STEP_MS=%I64u|MAX_SPAN_MS=%I64u|REPEATS=%d|OFF_LOW_US=%I64d|OFF_HIGH_US=%I64d|QUANT_US=%I64d|DRIFT_US=%I64d",
                                  InpRunId, InpEpochId, brk0.samples, brk0.min_step_ms, brk0.max_span_ms, brk0.repeats,
                                  brk0.off_low_us, brk0.off_high_us, brk0.quant_us, brk0.drift_us);
   if(!A0WriteFramed(fh_master, brk_line, master_crc) || !A0WriteFramed(fh_xfer, brk_line, xfer_crc))
   {
      FileClose(fh_xfer);
      FileClose(fh_master);
      PrintFormat(R_TAG + "ABORT reason=brk_write_failed");
      return;
   }

   ulong start_ms   = GetTickCount64();
   ulong hard_end   = start_ms + (ulong)InpHardStopMs;
   ulong seq        = 0;
   ulong first_seq  = 0;
   ulong slot_cnt   = 0;
   ulong miss_cnt   = 0;
   ulong ambig_cnt  = 0;
   ulong brk_cnt    = 1;
   bool  have_last  = false;
   A0SynthTick last_tick;
   ZeroMemory(last_tick);
   string stop_reason = "COMPLETE";

   for(int probe = 1; probe <= InpMaxProbes && !IsStopped(); probe++)
   {
      ulong sched_ms = start_ms + (ulong)(probe - 1) * (ulong)InpCadenceMs;
      ulong now_ms   = GetTickCount64();
      while(now_ms < sched_ms && now_ms < hard_end && !IsStopped())
      {
         Sleep(10);
         now_ms = GetTickCount64();
      }
      if(now_ms >= hard_end)
      {
         stop_reason = "HARD_STOP";
         string hs = StringFormat("TYPE=SLOT|ROLE=R|RUN=%s|EPOCH=%d|PROBE=%d|SCHED_MS=%I64u|ACTUAL_MS=%I64u|LATE_MS=%I64d|STATUS=HARD_STOP|REF_SEQ=%I64u",
                                  InpRunId, InpEpochId, probe, sched_ms, now_ms, (long)now_ms - (long)sched_ms, seq);
         A0WriteFramed(fh_master, hs, master_crc);
         A0WriteFramed(fh_xfer, hs, xfer_crc);
         slot_cnt++;
         break;
      }

      long late_ms = (long)now_ms - (long)sched_ms;
      A0SynthTick tick;
      bool got_tick = RBuildSyntheticTick(probe, tick);
      string status = "OK";
      ulong  slot_ref_seq = 0;

      if(!got_tick)
      {
         status = "QUIET";
      }
      else if(have_last && RSameTuple(tick, last_tick))
      {
         // Never reset first_observed_poll timestamp on cached/ambiguous repeat!
         status = "AMBIGUOUS_REPEAT";
         ambig_cnt++;
      }
      else
      {
         ulong hb = GetTickCount64();
         ulong loc = GetMicrosecondCount();
         ulong ha = GetTickCount64();
         if(ha < hb)
         {
            stop_reason = "CLOCK_ERROR";
            break;
         }
         seq++;
         if(first_seq == 0) first_seq = seq;
         slot_ref_seq = seq;
         last_tick = tick;
         have_last = true;

         // Polling uncertainty conservatively bounded by cadence + bracket span
         ulong poll_unc_us = (ulong)InpCadenceMs * 1000 + (ha - hb) * 1000;
         string ref_line = StringFormat("TYPE=REF|ROLE=R|RUN=%s|EPOCH=%d|SEQ=%I64u|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=%I64u|LOC_US=%I64u|HOST_A_MS=%I64u|POLL_UNC_US=%I64u|SRV_MSC=%I64d|BID_U64=%I64u|ASK_U64=%I64u|LAST_U64=%I64u|VOL=%I64d|FLAGS=%u|FEED_SEQ=%I64d",
                                        InpRunId, InpEpochId, seq, hb, loc, ha, poll_unc_us,
                                        tick.srv_msc, tick.bid_u64, tick.ask_u64, tick.last_u64,
                                        tick.vol, tick.flags, tick.feed_seq);
         if(!A0WriteFramed(fh_master, ref_line, master_crc) || !A0WriteFramed(fh_xfer, ref_line, xfer_crc))
         {
            stop_reason = "WRITE_ERROR";
            break;
         }
      }

      string slot_line = StringFormat("TYPE=SLOT|ROLE=R|RUN=%s|EPOCH=%d|PROBE=%d|SCHED_MS=%I64u|ACTUAL_MS=%I64u|LATE_MS=%I64d|STATUS=%s|REF_SEQ=%I64u",
                                      InpRunId, InpEpochId, probe, sched_ms, now_ms, late_ms, status, slot_ref_seq);
      A0WriteFramed(fh_master, slot_line, master_crc);
      A0WriteFramed(fh_xfer, slot_line, xfer_crc);
      slot_cnt++;
   }

   // 3. Measure closing 128-sample clock brackets
   A0BracketSummary brk1;
   if(A0MeasureClockBrackets(128, brk1, prev_mid_us, true))
   {
      brk_cnt++;
      string brk_end = StringFormat("TYPE=BRK|ROLE=R|RUN=%s|EPOCH=%d|BRK_ID=%I64u|SAMPLES=%d|MIN_STEP_MS=%I64u|MAX_SPAN_MS=%I64u|REPEATS=%d|OFF_LOW_US=%I64d|OFF_HIGH_US=%I64d|QUANT_US=%I64d|DRIFT_US=%I64d",
                                    InpRunId, InpEpochId, brk_cnt, brk1.samples, brk1.min_step_ms, brk1.max_span_ms, brk1.repeats,
                                    brk1.off_low_us, brk1.off_high_us, brk1.quant_us, brk1.drift_us);
      A0WriteFramed(fh_master, brk_end, master_crc);
      A0WriteFramed(fh_xfer, brk_end, xfer_crc);
   }

   // 4. Emit final authoritative custody SEAL (master CRC over all preceding payloads)
   uint final_master_crc = (master_crc ^ (uint)0xFFFFFFFF);
   ulong stop_ms = GetTickCount64();
   string seal = StringFormat("TYPE=SEAL|ROLE=R|RUN=%s|EPOCH=%d|REASON=%s|FIRST_SEQ=%I64u|LAST_SEQ=%I64u|REF_COUNT=%I64u|SLOT_COUNT=%I64u|MISSED_SLOTS=%I64u|AMBIG_REPEATS=%I64u|BRK_COUNT=%I64u|STOP_HOST_MS=%I64u|MASTER_CRC=%08X",
                              InpRunId, InpEpochId, stop_reason, first_seq, seq, seq, slot_cnt, miss_cnt, ambig_cnt, brk_cnt, stop_ms, final_master_crc);
   A0WriteFramed(fh_master, seal, master_crc);
   A0WriteFramed(fh_xfer, seal, xfer_crc);

   FileClose(fh_xfer);
   FileClose(fh_master);

   PrintFormat(R_TAG + "END run=%s reason=%s refs=%I64u slots=%I64u ambig=%I64u brks=%I64u master_crc=%08X common=%s",
               InpRunId, stop_reason, seq, slot_cnt, ambig_cnt, brk_cnt, final_master_crc, common_tag);
}

// EAX-AR03-F4-A0-P01-DELTA-01 (R2 Completion) — Shared Independent Reference Observer (R) Kernel (A0V2).
// Preserves a0_schema_v2.json (25b5e23e...) and AR03A0FrameV2.mqh (d1bcc8d6...) BYTE-FOR-BYTE UNCHANGED.
// Completes Codex/AD/Owner #8314946291 gaps:
//   1) Run-bound R_binding.mqh identity enforcement (P01D_<32_HEX>, positive epoch, zero fixed-ID reuse)
//   2) Enabled & verified independent start gate (reads & CRC-verifies S's @A0V2|TYPE=GATE frame; enforces start_ms > gate_host_ms)
//   3) Raw spaced clock samples (8+8=16 raw (B, L, A) tuples written via checked framed I/O to private EAX_AR03_A0_R\<RUN>_clock_samples.frm + journal)
//   4) Complete SLOT & SEAL short-write (byte-seam half-frame) and destination-2 checked-write failure controls (INJECTED vs GENUINE clearly labeled)
// Strictly zero trade/order/history/chart/live-SymbolInfoTick/OnTick/DLL/network APIs.

#include "AR03A0FrameV2.mqh"

#define R_FAULT_NONE                 0
#define R_FAULT_INJ_SEAL_WRITE       1
#define R_FAULT_INJ_LATE_MISS        2
#define R_FAULT_INJ_CLOCK_1H         3
#define R_FAULT_INJ_SLOT_SHORT       4
#define R_FAULT_INJ_SLOT_FAIL        5
#define R_FAULT_INJ_SEAL_SHORT       6
#define R_FAULT_INJ_SEAL_DEST2_FAIL  7

#ifndef R_RUN_ID
#define R_RUN_ID           ""
#endif
#ifndef R_EPOCH_ID
#define R_EPOCH_ID         0
#endif
#ifndef R_START_GATE_FILE
#define R_START_GATE_FILE  ""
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
#ifndef R_GATE_WAIT_MS
#define R_GATE_WAIT_MS     15000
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
#ifndef R_CLOCK_FILE
#define R_CLOCK_FILE       "EAX_AR03_A0_R\\" + R_RUN_ID + "_clock_samples.frm"
#endif
#ifndef R_TRANSFER_FILE
#define R_TRANSFER_FILE    "EAX_AR03_A0_R2S\\" + R_RUN_ID + "_ref.frm"
#endif
#ifndef R_EXCLUSIVE_CREATE
#define R_EXCLUSIVE_CREATE true
#endif
#ifndef R_REQUIRE_BOUND_GATE
#define R_REQUIRE_BOUND_GATE true
#endif

struct RSpacedSample
{
   int   idx;
   ulong hb;
   ulong loc;
   ulong ha;
   ulong span;
   long  off_lo;
   long  off_hi;
};

bool RIsValidBoundRunId(const string run_id)
{
   if(StringLen(run_id) != 37 || StringFind(run_id, "P01D_") != 0) return false;
   for(int i = 5; i < 37; i++)
   {
      if(StringFind("0123456789ABCDEF", StringSubstr(run_id, i, 1)) < 0)
         return false;
   }
   return true;
}

bool RParsePositiveUlongStrict(const string raw, ulong &out_val)
{
   out_val = 0;
   int len = StringLen(raw);
   if(len <= 0 || len > 19) return false;
   ulong acc = 0;
   for(int i = 0; i < len; i++)
   {
      ushort ch = StringGetCharacter(raw, i);
      if(ch < '0' || ch > '9') return false;
      acc = acc * 10 + (ulong)(ch - '0');
   }
   if(acc == 0) return false;
   out_val = acc;
   return true;
}

// F-01/F-05: Wait boundedly for S's framed start gate and verify exact RUN, EPOCH, ROLE=S, CRC32, and HOST.
bool RWaitAndVerifyStartGate(const ulong timeout_ms, ulong &out_gate_host_ms)
{
   out_gate_host_ms = 0;
   string expected_gate = "EAX_AR03_A0_R2S\\" + R_RUN_ID + "_start.frm";
   if(R_START_GATE_FILE != expected_gate)
   {
      PrintFormat(R_TAG + "ABORT reason=invalid_start_gate_path got=%s", R_START_GATE_FILE);
      return false;
   }
   string expected_prefix = "TYPE=GATE|ROLE=S|RUN=" + R_RUN_ID + "|EPOCH=" + IntegerToString(R_EPOCH_ID) + "|HOST=";
   ulong deadline = GetTickCount64() + timeout_ms;
   while(GetTickCount64() < deadline && !IsStopped())
   {
      if(FileIsExist(R_START_GATE_FILE, FILE_COMMON))
      {
         int fg = FileOpen(R_START_GATE_FILE, FILE_COMMON | FILE_READ | FILE_BIN | FILE_SHARE_READ | FILE_SHARE_WRITE);
         if(fg != INVALID_HANDLE)
         {
            ulong sz = FileSize(fg);
            if(sz > 20 && sz <= (ulong)A0V2_MAX_FRAME_BYTES)
            {
               uchar buf[];
               uint got = FileReadArray(fg, buf, 0, (int)sz);
               FileClose(fg);
               if((ulong)got == sz && buf[(int)sz - 1] == 10)
               {
                  string line = CharArrayToString(buf, 0, (int)sz, CP_UTF8);
                  int n = StringLen(line);
                  if(n == (int)sz && n > 20)
                  {
                     string body = StringSubstr(line, 6, n - 20);
                     if(A0V2FrameLine(body) == line && StringFind(body, expected_prefix) == 0)
                     {
                        string host_str = StringSubstr(body, StringLen(expected_prefix));
                        ulong g_ms = 0;
                        if(RParsePositiveUlongStrict(host_str, g_ms))
                        {
                           out_gate_host_ms = g_ms;
                           PrintFormat(R_TAG + "GATE_VERIFIED run=%s epoch=%d gate_host=%I64u", R_RUN_ID, R_EPOCH_ID, g_ms);
                           return true;
                        }
                     }
                  }
                  PrintFormat(R_TAG + "ABORT reason=malformed_start_gate run=%s bytes=%I64u", R_RUN_ID, sz);
                  return false;
               }
            }
            else
            {
               FileClose(fg);
               if(sz > (ulong)A0V2_MAX_FRAME_BYTES)
               {
                  PrintFormat(R_TAG + "ABORT reason=oversize_start_gate bytes=%I64u", sz);
                  return false;
               }
            }
         }
      }
      Sleep(10);
   }
   PrintFormat(R_TAG + "ABORT reason=start_gate_timeout run=%s", R_RUN_ID);
   return false;
}

// F-02: Measure 128 rapid + R_SPACED_N spaced brackets AND capture every raw spaced (B, L, A) tuple.
// Uses identical math to A0V2MeasureClockBrackets; CERT_QUANT_US remains UNBOUNDED.
bool RMeasureClockBracketsRaw(const int rapid_n, const int spaced_n, const int spaced_sleep_ms,
                              A0V2BracketSummary &out, RSpacedSample &raw_spaced[], int &out_raw_cnt,
                              long prev_mid_us, bool has_prev, long inject_jump_ms = 0)
{
   out.rapid_n = rapid_n;
   out.spaced_n = spaced_n;
   out.min_pos_step_ms = 0;
   out.max_pos_step_ms = 0;
   out.max_span_ms = 0;
   out.repeats = 0;
   out.raw_off_min_us = 0;
   out.raw_off_max_us = 0;
   out.diag_mid_us = 0;
   out.diag_drift_us = 0;
   out.clock_ok = false;
   out_raw_cnt = 0;
   if(rapid_n < 16 || spaced_n < 0 || spaced_n > 32) return false;
   ArrayResize(raw_spaced, spaced_n);

   ulong prev_hb = 0, prev_loc = 0;
   bool  have_step = false, inited = false;
   long  min_lo = 0, max_hi = 0;
   int   total = rapid_n + spaced_n;

   for(int i = 0; i < total; i++)
   {
      if(i >= rapid_n && spaced_sleep_ms > 0)
         Sleep(spaced_sleep_ms);

      ulong hb = GetTickCount64();
      ulong loc = GetMicrosecondCount();
      ulong ha = GetTickCount64();

      if(inject_jump_ms != 0 && i == total - 1)
      {
         long shifted_b = (long)hb + inject_jump_ms;
         long shifted_a = (long)ha + inject_jump_ms;
         if(shifted_b < 0 || shifted_a < 0) return false;
         hb = (ulong)shifted_b;
         ha = (ulong)shifted_a;
      }

      if(ha < hb) return false;
      ulong span = ha - hb;
      if(span > out.max_span_ms) out.max_span_ms = span;

      if(i > 0)
      {
         if(loc < prev_loc) return false;
         if(hb < prev_hb) return false;
         if(i < rapid_n)
         {
            if(hb == prev_hb) out.repeats++;
         }
         if(hb > prev_hb)
         {
            ulong step = hb - prev_hb;
            if(!have_step || step < out.min_pos_step_ms) out.min_pos_step_ms = step;
            if(!have_step || step > out.max_pos_step_ms) out.max_pos_step_ms = step;
            have_step = true;
         }
      }
      prev_hb = hb;
      prev_loc = loc;

      long lo = (long)hb * 1000 - (long)loc;
      long hi = (long)ha * 1000 - (long)loc;
      if(!inited)
      {
         min_lo = lo;
         max_hi = hi;
         inited = true;
      }
      else
      {
         if(lo < min_lo) min_lo = lo;
         if(hi > max_hi) max_hi = hi;
      }

      if(i >= rapid_n)
      {
         int s_idx = i - rapid_n;
         raw_spaced[s_idx].idx    = s_idx;
         raw_spaced[s_idx].hb     = hb;
         raw_spaced[s_idx].loc    = loc;
         raw_spaced[s_idx].ha     = ha;
         raw_spaced[s_idx].span   = span;
         raw_spaced[s_idx].off_lo = lo;
         raw_spaced[s_idx].off_hi = hi;
         out_raw_cnt = s_idx + 1;
      }
   }

   if(!inited || min_lo > max_hi) return false;
   out.raw_off_min_us = min_lo;
   out.raw_off_max_us = max_hi;
   out.diag_mid_us = min_lo + (max_hi - min_lo) / 2;
   out.diag_drift_us = has_prev ? (out.diag_mid_us - prev_mid_us) : 0;

   long spread_us = out.raw_off_max_us - out.raw_off_min_us;
   if(spread_us > A0V2_MAX_DRIFT_US || MathAbs(out.diag_drift_us) > A0V2_MAX_DRIFT_US)
      return false;

   out.clock_ok = true;
   return true;
}

bool REmitRawSpacedSamples(int fh_clk, uint &ccrc, ulong brk_id, const RSpacedSample &raw_spaced[], int cnt)
{
   for(int i = 0; i < cnt; i++)
   {
      string rec = StringFormat(
         "TYPE=STEP|ROLE=R|RUN=%s|EPOCH=%d|BRK_ID=%I64u|I=%d|B=%I64u|L=%I64u|A=%I64u",
         R_RUN_ID, R_EPOCH_ID, brk_id, raw_spaced[i].idx, raw_spaced[i].hb, raw_spaced[i].loc, raw_spaced[i].ha);
      int ec = 0;
      if(!A0V2WriteFramedChecked(fh_clk, rec, ccrc, ec, false))
      {
         PrintFormat(R_TAG + "WRITE_FAIL class=GENUINE kind=RAW_STEP brk_id=%I64u i=%d err=%d", brk_id, i, ec);
         return false;
      }
      PrintFormat(R_TAG + "RAW_STEP brk_id=%I64u i=%d B=%I64u L=%I64u A=%I64u span=%I64u off_lo=%I64d off_hi=%I64d",
                  brk_id, raw_spaced[i].idx, raw_spaced[i].hb, raw_spaced[i].loc, raw_spaced[i].ha,
                  raw_spaced[i].span, raw_spaced[i].off_lo, raw_spaced[i].off_hi);
   }
   return true;
}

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

// F-04: Byte-seam short-write fault control (writes exact half-frame n/2 to transfer stream via A0V2WriteBytesChecked,
// leaves master unsealed/uncommitted, logs exact actual vs expected bytes and INJECTED vs GENUINE class, returns false).
bool RInjectShortWriteAtSeam(int fh_x, const string payload, const string rec_kind, const int probe)
{
   string line = A0V2FrameLine(payload);
   uchar buf[];
   int n = StringToCharArray(line, buf, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && buf[n - 1] == 0) n--;
   int half = n / 2;
   int err = 0;
   bool ok = (half > 0) && A0V2WriteBytesChecked(fh_x, buf, 0, half, err);
   PrintFormat(R_TAG + "SHORT_WRITE class=%s kind=%s probe=%d actual=%d expected=%d err=%d",
               ok ? "INJECTED" : "GENUINE", rec_kind, probe, ok ? half : 0, n, err);
   return false;
}

// F-04: Destination-2 checked-write failure control (writes complete frame to private master fh_m,
// then drives the real A0V2WriteBytesChecked(INVALID_HANDLE, ...) error path on transfer destination -> err=5004).
bool RInjectDest2WriteFailure(int fh_m, const string payload, uint &mcrc, const string rec_kind, const int probe)
{
   int em = 0;
   if(!A0V2WriteFramedChecked(fh_m, payload, mcrc, em, false))
   {
      PrintFormat(R_TAG + "WRITE_FAIL class=GENUINE kind=%s probe=%d dest=MASTER err=%d", rec_kind, probe, em);
      return false;
   }
   string line = A0V2FrameLine(payload);
   uchar buf[];
   int n = StringToCharArray(line, buf, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && buf[n - 1] == 0) n--;
   int ex = 0;
   bool ok_x = A0V2WriteBytesChecked(INVALID_HANDLE, buf, 0, n, ex);
   PrintFormat(R_TAG + "WRITE_FAIL class=INJECTED kind=%s probe=%d dest=TRANSFER ok=%d err=%d",
               rec_kind, probe, (int)ok_x, ex);
   return false;
}

void OnStart()
{
   PrintFormat(R_TAG + "BEGIN schema=%s run=%s epoch=%d fault_mode=%d split_probe=%d",
               A0V2_SCHEMA_TAG, R_RUN_ID, R_EPOCH_ID, R_FAULT_MODE, R_SPLIT_PROBE);

   // 1. Validate A0 bounds and unique bound run identity fail-closed
   if(R_MAX_PROBES <= 0 || R_MAX_PROBES > A0V2_MAX_PROBES
      || R_HARD_STOP_MS <= 0 || R_HARD_STOP_MS > A0V2_MAX_DUR_MS
      || R_CADENCE_MS <= 0 || R_EPOCH_ID <= 0)
   {
      PrintFormat(R_TAG + "ABORT reason=invalid_bounds max_probes=%d hard_stop_ms=%d", R_MAX_PROBES, R_HARD_STOP_MS);
      return;
   }
   if(R_REQUIRE_BOUND_GATE && !RIsValidBoundRunId(R_RUN_ID))
   {
      PrintFormat(R_TAG + "ABORT reason=invalid_bound_run_id run=%s", R_RUN_ID);
      return;
   }

   // 2. F-08: Exact canonical path + portable + offline/non-trading/DLL guard BEFORE ANY I/O
   string common_tag = "";
   if(!A0V2VerifyExactIsolation("R", common_tag))
   {
      PrintFormat(R_TAG + "ABORT reason=isolation_guard_failed tag=%s", common_tag);
      return;
   }

   // 3. F-01/F-05: Exclusive channel guard (reject preexisting master, clock sidecar, or transfer file)
   if(R_EXCLUSIVE_CREATE)
   {
      if(FileIsExist(R_MASTER_FILE) || FileIsExist(R_CLOCK_FILE) || FileIsExist(R_TRANSFER_FILE, FILE_COMMON))
      {
         PrintFormat(R_TAG + "ABORT reason=preexisting_channel_file run=%s", R_RUN_ID);
         return;
      }
   }

   // 4. F-01/F-05: Mandatory enabled start-gate verification (bounded by R_GATE_WAIT_MS)
   ulong gate_host_ms = 0;
   if(R_REQUIRE_BOUND_GATE)
   {
      if(!RWaitAndVerifyStartGate((ulong)R_GATE_WAIT_MS, gate_host_ms))
         return;
   }
   else if(StringLen(R_START_GATE_FILE) > 0)
   {
      if(!RWaitAndVerifyStartGate((ulong)R_GATE_WAIT_MS, gate_host_ms))
         return;
   }

   // 5. Open private authoritative R master, private raw clock-samples sidecar, and separate framed transfer stream
   int fh_m = FileOpen(R_MASTER_FILE, FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(fh_m == INVALID_HANDLE)
   {
      PrintFormat(R_TAG + "ABORT class=GENUINE reason=master_open_failed err=%d", GetLastError());
      return;
   }
   int fh_clk = FileOpen(R_CLOCK_FILE, FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(fh_clk == INVALID_HANDLE)
   {
      int err = GetLastError();
      FileClose(fh_m);
      PrintFormat(R_TAG + "ABORT class=GENUINE reason=clock_sidecar_open_failed err=%d", err);
      return;
   }
   int fh_x = FileOpen(R_TRANSFER_FILE, FILE_COMMON | FILE_WRITE | FILE_BIN | FILE_SHARE_READ);
   if(fh_x == INVALID_HANDLE)
   {
      int err = GetLastError();
      FileClose(fh_clk);
      FileClose(fh_m);
      PrintFormat(R_TAG + "ABORT class=GENUINE reason=transfer_open_failed err=%d", err);
      return;
   }

   uint mcrc = (uint)0xFFFFFFFF;
   uint xcrc = (uint)0xFFFFFFFF;
   uint ccrc = (uint)0xFFFFFFFF;
   int  total_raw_spaced = 0;

   // 6. F-02: Measure initial rapid (128) + spaced (8) clock brackets & record raw spaced samples
   A0V2BracketSummary brk0;
   RSpacedSample raw0[];
   int raw0_cnt = 0;
   bool b0_ok = RMeasureClockBracketsRaw(128, R_SPACED_N, R_SPACED_SLEEP_MS, brk0, raw0, raw0_cnt, 0, false, 0);

   if(!REmitRawSpacedSamples(fh_clk, ccrc, 1, raw0, raw0_cnt))
   {
      FileClose(fh_x); FileClose(fh_clk); FileClose(fh_m);
      Print(R_TAG + "ABORT reason=raw_step0_write_failed");
      return;
   }
   total_raw_spaced += raw0_cnt;

   // Enforce strict chronology rstart > gate_host_ms (matches SubjectDelta.mq5 & delta.py)
   ulong start_ms = GetTickCount64();
   while(gate_host_ms > 0 && start_ms <= gate_host_ms && !IsStopped())
   {
      Sleep(10);
      start_ms = GetTickCount64();
   }
   ulong hard_end = start_ms + (ulong)R_HARD_STOP_MS;

   string hdr = StringFormat(
      "TYPE=HDR|SCHEMA=%s|ROLE=R|MODE=SYNTH|RUN=%s|EPOCH=%d|SYM=EAX_SYN_A0_70102|CADENCE_MS=%d|MAX_PROBES=%d|HARD_STOP_MS=%d|START_HOST_MS=%I64u|HARD_END_MS=%I64u|COMMON_ISO=%s",
      A0V2_SCHEMA_TAG, R_RUN_ID, R_EPOCH_ID, R_CADENCE_MS, R_MAX_PROBES, R_HARD_STOP_MS, start_ms, hard_end, common_tag);
   if(!RWriteBoth(fh_m, fh_x, hdr, mcrc, xcrc, false, "HDR"))
   {
      FileClose(fh_x); FileClose(fh_clk); FileClose(fh_m);
      Print(R_TAG + "ABORT reason=hdr_write_failed");
      return;
   }

   string brk0_line = StringFormat(
      "TYPE=BRK|ROLE=R|RUN=%s|EPOCH=%d|BRK_ID=1|RAPID_N=%d|SPACED_N=%d|MIN_POS_STEP_MS=%I64u|MAX_POS_STEP_MS=%I64u|MAX_SPAN_MS=%I64u|REPEATS=%d|RAW_OFF_MIN_US=%I64d|RAW_OFF_MAX_US=%I64d|DIAG_DRIFT_US=%I64d|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=%d",
      R_RUN_ID, R_EPOCH_ID, brk0.rapid_n, brk0.spaced_n, brk0.min_pos_step_ms, brk0.max_pos_step_ms,
      brk0.max_span_ms, brk0.repeats, brk0.raw_off_min_us, brk0.raw_off_max_us, brk0.diag_drift_us, (int)b0_ok);
   if(!RWriteBoth(fh_m, fh_x, brk0_line, mcrc, xcrc, false, "BRK0") || !b0_ok)
   {
      FileClose(fh_x); FileClose(fh_clk); FileClose(fh_m);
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
         // F-02: Actual consecutive poll bracket spacing (detection window, NOT upstream age)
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
            int err_s = 0, part_b = 0;
            int sp = A0V2WriteSplitFramed(fh_x, ref_line, xcrc, R_SPLIT_DELAY_MS, hard_end, err_s, part_b);
            PrintFormat(R_TAG + "SPLIT_APPEND probe=%d seq=%I64u first_bytes=%d delay_ms=%d rc=%d err=%d",
                        probe, seq, part_b, R_SPLIT_DELAY_MS, sp, err_s);
            if(sp == 0)
            {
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

      // F-04: Explicit SLOT byte-seam short-write and dest-2 write-failure controls (probe 2)
      if(R_FAULT_MODE == R_FAULT_INJ_SLOT_SHORT && probe == 2)
      {
         RInjectShortWriteAtSeam(fh_x, slot_line, "SLOT", probe);
         write_failed = true;
         stop_reason = "WRITE_FAILED";
         break;
      }
      if(R_FAULT_MODE == R_FAULT_INJ_SLOT_FAIL && probe == 2)
      {
         RInjectDest2WriteFailure(fh_m, slot_line, mcrc, "SLOT", probe);
         write_failed = true;
         stop_reason = "WRITE_FAILED";
         break;
      }

      if(!RWriteBoth(fh_m, fh_x, slot_line, mcrc, xcrc, false, "SLOT"))
      {
         write_failed = true;
         stop_reason = "WRITE_FAILED";
         break;
      }
   }

   // If aborted mid-partial-append during cooperative hard stop, seal raw clock sidecar & close without transfer SEAL!
   if(partial_aborted)
   {
      int ecs = 0;
      string csum_p = StringFormat(
         "TYPE=STEP_SUMMARY|ROLE=R|RUN=%s|EPOCH=%d|BRK_COUNT=%I64u|RAW_SPACED_COUNT=%d|CERT_QUANT_US=UNBOUNDED|MASTER_CRC=%08X",
         R_RUN_ID, R_EPOCH_ID, brk_cnt, total_raw_spaced, (ccrc ^ (uint)0xFFFFFFFF));
      A0V2WriteFramedChecked(fh_clk, csum_p, ccrc, ecs, false);
      FileClose(fh_x);
      FileClose(fh_clk);
      FileClose(fh_m);
      PrintFormat(R_TAG + "END run=%s reason=PARTIAL_HARD_STOP refs=%I64u slots=%I64u raw_spaced=%d hard_end=%I64u stop_host=%I64u",
                  R_RUN_ID, seq, slot_cnt, total_raw_spaced, hard_end, GetTickCount64());
      return;
   }

   // 7. F-02: Closing rapid + spaced clock brackets & raw spaced samples (with optional injected +1h jump control)
   if(!write_failed && !clock_failed)
   {
      long inj_jump = (R_FAULT_MODE == R_FAULT_INJ_CLOCK_1H) ? 3600000 : 0;
      if(inj_jump != 0)
         PrintFormat(R_TAG + "FAULT class=INJECTED kind=CLOCK_JUMP_1H jump_ms=%I64d", inj_jump);
      A0V2BracketSummary brk1;
      RSpacedSample raw1[];
      int raw1_cnt = 0;
      bool b1_ok = RMeasureClockBracketsRaw(128, R_SPACED_N, R_SPACED_SLEEP_MS, brk1, raw1, raw1_cnt, brk0.diag_mid_us, true, inj_jump);
      brk_cnt++;
      if(!REmitRawSpacedSamples(fh_clk, ccrc, brk_cnt, raw1, raw1_cnt))
      {
         write_failed = true;
         stop_reason = "WRITE_FAILED";
      }
      else
      {
         total_raw_spaced += raw1_cnt;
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

      if(R_FAULT_MODE == R_FAULT_INJ_SEAL_SHORT)
      {
         RInjectShortWriteAtSeam(fh_x, seal, "SEAL", 0);
         write_failed = true;
         stop_reason = "WRITE_FAILED";
      }
      else if(R_FAULT_MODE == R_FAULT_INJ_SEAL_DEST2_FAIL)
      {
         RInjectDest2WriteFailure(fh_m, seal, mcrc, "SEAL", 0);
         write_failed = true;
         stop_reason = "WRITE_FAILED";
      }
      else
      {
         bool inj_seal_fail = (R_FAULT_MODE == R_FAULT_INJ_SEAL_WRITE);
         if(!RWriteBoth(fh_m, fh_x, seal, mcrc, xcrc, inj_seal_fail, "SEAL"))
         {
            write_failed = true;
            stop_reason = "WRITE_FAILED";
         }
      }
   }

   // Seal private raw clock-samples sidecar cleanly
   int ecs2 = 0;
   string csum = StringFormat(
      "TYPE=STEP_SUMMARY|ROLE=R|RUN=%s|EPOCH=%d|BRK_COUNT=%I64u|RAW_SPACED_COUNT=%d|CERT_QUANT_US=UNBOUNDED|MASTER_CRC=%08X",
      R_RUN_ID, R_EPOCH_ID, brk_cnt, total_raw_spaced, (ccrc ^ (uint)0xFFFFFFFF));
   A0V2WriteFramedChecked(fh_clk, csum, ccrc, ecs2, false);

   FileClose(fh_x);
   FileClose(fh_clk);
   FileClose(fh_m);

   PrintFormat(R_TAG + "END run=%s reason=%s refs=%I64u slots=%I64u ok=%I64u quiet=%I64u missed=%I64u ambig=%I64u hs=%I64u brks=%I64u raw_spaced=%d gate_host=%I64u hard_end=%I64u stop_host=%I64u master_crc=%08X common=%s",
               R_RUN_ID, stop_reason, seq, slot_cnt, ok_cnt, quiet_cnt, miss_cnt, ambig_cnt, hs_cnt, brk_cnt,
               total_raw_spaced, gate_host_ms, hard_end, GetTickCount64(), (mcrc ^ (uint)0xFFFFFFFF), common_tag);
}

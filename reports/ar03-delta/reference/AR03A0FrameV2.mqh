// EAX-AR03-F4-A0-P01-DELTA-01 — Pure native MQL5 A0V2 framing, IEEE-802.3 CRC32,
// exact isolation/posture guard (F-08), checked write/flush I/O (F-04), and raw spaced+rapid
// common-host clock bracket measurement without fabricated bounds (F-02).
// Strictly zero trade APIs, zero history/tick-history/chart APIs, zero SymbolInfoTick,
// zero DLL imports, zero network/socket APIs.

#ifndef __AR03_A0_FRAME_V2_MQH__
#define __AR03_A0_FRAME_V2_MQH__

#define A0V2_SCHEMA_TAG      "A0V2"
#define A0V2_FRAME_PREFIX    "@A0V2|"
#define A0V2_MAX_PROBES      3600
#define A0V2_MAX_DUR_MS      3600000
#define A0V2_MAX_FRAME_BYTES 768
#define A0V2_MAX_DRIFT_US    5000000   // 5s diagnostic discontinuity threshold (catches +1h jump)

union A0V2DoubleBits
{
   double x;
   ulong  u;
};

struct A0V2BracketSummary
{
   int   rapid_n;
   int   spaced_n;
   ulong min_pos_step_ms;
   ulong max_pos_step_ms;
   ulong max_span_ms;
   int   repeats;
   long  raw_off_min_us;
   long  raw_off_max_us;
   long  diag_mid_us;
   long  diag_drift_us;
   bool  clock_ok;
};

struct A0V2SynthTick
{
   long  srv_msc;
   ulong bid_u64;
   ulong ask_u64;
   ulong last_u64;
   long  vol;
   uint  flags;
   long  feed_seq;
};

uint A0V2Crc32Update(uint crc, const uchar &buf[], int len)
{
   for(int i = 0; i < len; i++)
   {
      crc ^= (uint)buf[i];
      for(int b = 0; b < 8; b++)
      {
         if((crc & 1) != 0)
            crc = (crc >> 1) ^ (uint)0xEDB88320;
         else
            crc = (crc >> 1);
      }
   }
   return crc;
}

uint A0V2Crc32String(const string payload)
{
   uchar bytes[];
   int n = StringToCharArray(payload, bytes, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && bytes[n - 1] == 0) n--;
   uint crc = (uint)0xFFFFFFFF;
   if(n > 0) crc = A0V2Crc32Update(crc, bytes, n);
   return (crc ^ (uint)0xFFFFFFFF);
}

uint A0V2ChainCrc(uint running_crc, const string payload)
{
   uchar bytes[];
   int n = StringToCharArray(payload + "\n", bytes, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && bytes[n - 1] == 0) n--;
   if(n > 0) running_crc = A0V2Crc32Update(running_crc, bytes, n);
   return running_crc;
}

string A0V2FrameLine(const string payload)
{
   uint crc = A0V2Crc32String(payload);
   return StringFormat("%s%s|CRC=%08X\n", A0V2_FRAME_PREFIX, payload, crc);
}

// F-04: Checked binary write + checked FileFlush (flushes MQL5 buffer to OS cache only;
// NOT crash-durability proof). Distinguishes genuine I/O errors from explicit test injection.
bool A0V2WriteBytesChecked(int fh, const uchar &buf[], int offset, int count, int &out_err)
{
   out_err = 0;
   if(fh == INVALID_HANDLE || count <= 0 || offset < 0 || offset + count > ArraySize(buf))
   {
      out_err = 5004;
      return false;
   }
   ResetLastError();
   uint wrote = FileWriteArray(fh, buf, offset, count);
   int err_w = GetLastError();
   if((int)wrote != count || err_w != 0)
   {
      out_err = (err_w != 0) ? err_w : 5015;
      return false;
   }
   ResetLastError();
   FileFlush(fh);
   int err_f = GetLastError();
   if(err_f != 0)
   {
      out_err = err_f;
      return false;
   }
   return true;
}

bool A0V2WriteFramedChecked(int fh, const string payload, uint &running_crc, int &out_err, bool inject_fail = false)
{
   out_err = 0;
   if(inject_fail)
   {
      out_err = 99001; // Sentinel code for explicitly labeled FAULT_CLASS=INJECTED write failure
      return false;
   }
   string line = A0V2FrameLine(payload);
   uchar out[];
   int n = StringToCharArray(line, out, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && out[n - 1] == 0) n--;
   if(n <= 0 || n > A0V2_MAX_FRAME_BYTES)
   {
      out_err = 5008;
      return false;
   }
   if(!A0V2WriteBytesChecked(fh, out, 0, n, out_err))
      return false;
   running_crc = A0V2ChainCrc(running_crc, payload);
   return true;
}

// F-05: Staged partial-append helper (writes first half + flush, sleeps delay_ms, optionally
// stops before remainder if hard_end is reached, otherwise writes remainder + flush).
// Returns: 1 = full frame committed, 0 = stopped mid-frame at hard_end (no credit!), -1 = write error.
int A0V2WriteSplitFramed(int fh, const string payload, uint &running_crc, int delay_ms,
                         ulong hard_end_ms, int &out_err, int &first_part_bytes)
{
   out_err = 0;
   first_part_bytes = 0;
   string line = A0V2FrameLine(payload);
   uchar out[];
   int n = StringToCharArray(line, out, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && out[n - 1] == 0) n--;
   if(n < 24 || n > A0V2_MAX_FRAME_BYTES) { out_err = 5008; return -1; }

   int half = n / 2;
   first_part_bytes = half;
   if(!A0V2WriteBytesChecked(fh, out, 0, half, out_err)) return -1;

   ulong wait_until = GetTickCount64() + (ulong)delay_ms;
   while(GetTickCount64() < wait_until && !IsStopped())
   {
      if(hard_end_ms > 0 && GetTickCount64() >= hard_end_ms)
         return 0; // Cooperative hard stop during active partial stream: remainder NOT written!
      Sleep(10);
   }
   if(IsStopped() || (hard_end_ms > 0 && GetTickCount64() >= hard_end_ms))
      return 0;

   if(!A0V2WriteBytesChecked(fh, out, half, n - half, out_err)) return -1;
   running_crc = A0V2ChainCrc(running_crc, payload);
   return 1;
}

// F-02: Measure 128 rapid back-to-back brackets PLUS spaced brackets (spaced_n * spaced_sleep_ms).
// Records raw unexpanded offset interval [hb*1000 - loc, ha*1000 - loc]; NEVER fabricates a
// certified host quantization bound (no 16ms fallback certification). Fails closed on backward
// tick/microsecond regression or diagnostic drift exceeding A0V2_MAX_DRIFT_US.
bool A0V2MeasureClockBrackets(const int rapid_n, const int spaced_n, const int spaced_sleep_ms,
                              A0V2BracketSummary &out, long prev_mid_us, bool has_prev,
                              long inject_jump_ms = 0)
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
   if(rapid_n < 16 || spaced_n < 0) return false;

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

      // Explicit injected discontinuity test seam (F-02 +1h jump control; labeled INJECTED by caller)
      if(inject_jump_ms != 0 && i == total - 1)
      {
         long shifted_b = (long)hb + inject_jump_ms;
         long shifted_a = (long)ha + inject_jump_ms;
         if(shifted_b < 0 || shifted_a < 0) return false;
         hb = (ulong)shifted_b;
         ha = (ulong)shifted_a;
      }

      if(ha < hb) return false; // Inverted host bracket
      ulong span = ha - hb;
      if(span > out.max_span_ms) out.max_span_ms = span;

      if(i > 0)
      {
         if(loc < prev_loc) return false; // Intra-process monotonic microsecond regression
         if(hb < prev_hb) return false;   // Backward host tick jump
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
   }

   if(!inited || min_lo > max_hi) return false;
   out.raw_off_min_us = min_lo;
   out.raw_off_max_us = max_hi;
   out.diag_mid_us = min_lo + (max_hi - min_lo) / 2;
   out.diag_drift_us = has_prev ? (out.diag_mid_us - prev_mid_us) : 0;

   // Detect excessive offset spread or inter-bracket drift (+1h discontinuity fails closed!)
   long spread_us = out.raw_off_max_us - out.raw_off_min_us;
   if(spread_us > A0V2_MAX_DRIFT_US || MathAbs(out.diag_drift_us) > A0V2_MAX_DRIFT_US)
      return false;

   out.clock_ok = true;
   return true;
}

// F-08: Exact canonical portable path + exact dedicated FILE_COMMON path + full offline/non-trading/DLL guard.
// Replaces the earlier loose substring heuristic. Aligns with Codex Guard.mqh exact root contract.
bool A0V2VerifyExactIsolation(const string role, string &common_tag)
{
   common_tag = "BLOCKED";
   if(role != "R" && role != "S") return false;

   string data_path = TerminalInfoString(TERMINAL_DATA_PATH);
   string term_path = TerminalInfoString(TERMINAL_PATH);
   string comm_path = TerminalInfoString(TERMINAL_COMMONDATA_PATH);

   bool portable_ok = (StringLen(data_path) > 0 && data_path == term_path);
   string suffix = "\\eax-ar03-p01-disposable\\" + role;
   int k = StringLen(data_path) - StringLen(suffix);

   string low_data = data_path;
   string low_suf  = suffix;
   StringToLower(low_data);
   StringToLower(low_suf);
   bool suffix_ok = (k > 0 && StringSubstr(low_data, k) == low_suf);

   bool common_ok = false;
   if(suffix_ok)
   {
      string expected_common = StringSubstr(data_path, 0, StringLen(data_path) - StringLen(role))
                               + "private\\AppData\\Roaming\\MetaQuotes\\Terminal\\Common";
      string low_comm = comm_path;
      string low_exp  = expected_common;
      StringToLower(low_comm);
      StringToLower(low_exp);
      common_ok = (low_comm == low_exp);
      if(common_ok)
         common_tag = StringFormat("EXACT_%08X", A0V2Crc32String(low_comm));
   }

   bool offline_ok  = !TerminalInfoInteger(TERMINAL_CONNECTED);
   bool nontrade_ok = (!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) && !MQLInfoInteger(MQL_TRADE_ALLOWED));
   bool nodll_ok    = (!TerminalInfoInteger(TERMINAL_DLLS_ALLOWED) && !MQLInfoInteger(MQL_DLLS_ALLOWED));

   PrintFormat("A0V2|GUARD role=%s portable=%d suffix=%d common_exact=%d offline=%d nontrade=%d nodll=%d tag=%s",
               role, (int)portable_ok, (int)suffix_ok, (int)common_ok,
               (int)offline_ok, (int)nontrade_ok, (int)nodll_ok, common_tag);

   return (portable_ok && suffix_ok && common_ok && offline_ok && nontrade_ok && nodll_ok);
}

#endif // __AR03_A0_FRAME_V2_MQH__

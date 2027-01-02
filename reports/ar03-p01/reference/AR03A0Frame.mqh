// EAX-AR03-F4-A0-P01 — Pure native MQL5 framing, IEEE-802.3 CRC32, and clock-bracket helper.
// Strictly zero trade APIs, zero history/tick-history/chart APIs, zero SymbolInfoTick,
// zero DLL imports, zero network/socket APIs.

#ifndef __AR03_A0_FRAME_MQH__
#define __AR03_A0_FRAME_MQH__

#define A0_SCHEMA_TAG   "A0V1"
#define A0_FRAME_PREFIX "@A0V1|"
#define A0_MAX_PROBES   3600
#define A0_MAX_DUR_MS   3600000

union A0DoubleBits
{
   double x;
   ulong  u;
};

struct A0BracketSummary
{
   int   samples;
   ulong min_step_ms;
   ulong max_span_ms;
   int   repeats;
   long  off_low_us;
   long  off_high_us;
   long  quant_us;
   long  drift_us;
   bool  valid;
};

struct A0SynthTick
{
   long   srv_msc;
   ulong  bid_u64;
   ulong  ask_u64;
   ulong  last_u64;
   long   vol;
   uint   flags;
   long   feed_seq;
};

uint A0Crc32Update(uint crc, const uchar &buf[], int len)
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

uint A0Crc32String(const string payload)
{
   uchar bytes[];
   int n = StringToCharArray(payload, bytes, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && bytes[n - 1] == 0) n--;
   uint crc = (uint)0xFFFFFFFF;
   if(n > 0) crc = A0Crc32Update(crc, bytes, n);
   return (crc ^ (uint)0xFFFFFFFF);
}

uint A0ChainCrc(uint running_crc, const string payload)
{
   uchar bytes[];
   int n = StringToCharArray(payload + "\n", bytes, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && bytes[n - 1] == 0) n--;
   if(n > 0) running_crc = A0Crc32Update(running_crc, bytes, n);
   return running_crc;
}

string A0FrameLine(const string payload)
{
   uint crc = A0Crc32String(payload);
   return StringFormat("%s%s|CRC=%08X\n", A0_FRAME_PREFIX, payload, crc);
}

bool A0WriteFramed(int fh, const string payload, uint &running_crc)
{
   if(fh == INVALID_HANDLE) return false;
   string line = A0FrameLine(payload);
   uchar out[];
   int n = StringToCharArray(line, out, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && out[n - 1] == 0) n--;
   if(n <= 0) return false;
   uint wrote = FileWriteArray(fh, out, 0, n);
   if((int)wrote != n) return false;
   FileFlush(fh);
   running_crc = A0ChainCrc(running_crc, payload);
   return true;
}

// Measures 128 back-to-back native common-host GetTickCount64() brackets around GetMicrosecondCount().
// Purely local monotonic OS timing; zero broker or wall-clock assumptions.
bool A0MeasureClockBrackets(const int sample_count, A0BracketSummary &out, long prev_mid_us, bool has_prev)
{
   out.samples = sample_count;
   out.min_step_ms = 0;
   out.max_span_ms = 0;
   out.repeats = 0;
   out.off_low_us = 0;
   out.off_high_us = 0;
   out.quant_us = 0;
   out.drift_us = 0;
   out.valid = false;
   if(sample_count < 16) return false;

   ulong prev_hb = 0;
   bool  have_step = false;
   long  min_lo = 0, max_hi = 0;
   bool  inited = false;

   for(int i = 0; i < sample_count; i++)
   {
      ulong hb = GetTickCount64();
      ulong loc = GetMicrosecondCount();
      ulong ha = GetTickCount64();
      if(ha < hb) return false; // Monotonicity violation invalidates bracket

      ulong span = ha - hb;
      if(span > out.max_span_ms) out.max_span_ms = span;

      if(i > 0)
      {
         if(hb == prev_hb)
            out.repeats++;
         else if(hb > prev_hb)
         {
            ulong step = hb - prev_hb;
            if(!have_step || step < out.min_step_ms)
            {
               out.min_step_ms = step;
               have_step = true;
            }
         }
         else
            return false; // Backward host tick jump
      }
      prev_hb = hb;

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

   // Conservative quantization expansion: if a positive tick step was observed use it, else default 16ms OS tick quantum.
   long quant_ms = have_step ? (long)out.min_step_ms : 16;
   out.quant_us = quant_ms * 1000;
   out.off_low_us = min_lo - out.quant_us;
   out.off_high_us = max_hi + out.quant_us;
   if(out.off_low_us > out.off_high_us) return false;

   long mid_us = (out.off_low_us + out.off_high_us) / 2;
   out.drift_us = has_prev ? (mid_us - prev_mid_us) : 0;
   out.valid = true;
   return true;
}

// Verify TERMINAL_COMMONDATA_PATH is strictly isolated from default active user AppData\Roaming\MetaQuotes\Terminal\Common.
// In P-01 disposable portable runs, redirected APPDATA must place Common inside the isolated disposable root.
bool A0IsCommonPathIsolated(string &common_tag)
{
   string data_path = TerminalInfoString(TERMINAL_DATA_PATH);
   string comm_path = TerminalInfoString(TERMINAL_COMMONDATA_PATH);
   if(StringLen(data_path) == 0 || StringLen(comm_path) == 0)
   {
      common_tag = "UNAVAILABLE";
      return false;
   }
   string low_comm = comm_path;
   StringToLower(low_comm);
   // Unconditionally reject active user default Roaming\MetaQuotes\Terminal\Common store
   bool is_active_roaming_common = (StringFind(low_comm, "\\appdata\\roaming\\metaquotes\\terminal\\common") >= 0
                                    && StringFind(low_comm, "disposable") < 0
                                    && StringFind(low_comm, "ar03") < 0
                                    && StringFind(low_comm, "p01") < 0);
   bool looks_isolated = (StringFind(low_comm, "disposable") >= 0
                          || StringFind(low_comm, "ar03") >= 0
                          || StringFind(low_comm, "a0") >= 0
                          || StringFind(low_comm, "p01") >= 0
                          || StringFind(low_comm, "eax") >= 0);
   if(is_active_roaming_common || !looks_isolated)
   {
      common_tag = "BLOCKED_NON_ISOLATED";
      return false;
   }
   common_tag = StringFormat("ISOLATED_%08X", A0Crc32String(low_comm));
   return true;
}

#endif // __AR03_A0_FRAME_MQH__

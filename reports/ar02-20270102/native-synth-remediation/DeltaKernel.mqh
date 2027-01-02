// Isolated native AR02 subject kernel (GREEN + discriminating F-01..F-06 mutants).
// Uses real MT5 native handles (iCustom/iMACD), IndicatorParameters, CopyRates,
// BarsCalculated, CopyBuffer, IndicatorRelease on manufactured custom symbol only.
// No trading, no market data, no production EA includes, no reference bypass.

#include "Manufactured.mqh"

#define PA "\\Indicators\\EAX_AR02\\v1.00\\3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6\\TPV_PinProviderA"
#define PB "\\Indicators\\EAX_AR02\\v2.00\\c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9\\TPV_PinProviderB"
#define PJ "\\Indicators\\EAX_AR02\\v1.02\\66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6\\JackJill(bar)_MTF"
#define PMISSING "\\Indicators\\EAX_AR02\\v0.00\\0000000000000000000000000000000000000000000000000000000000000000\\NonExistentAR02"

#define SUB_LEDGER_DEFAULT_CAP 64

enum SubProvider
{
   PROV_A    = 0,
   PROV_B    = 1,
   PROV_J20  = 2,
   PROV_J205 = 3,
   PROV_MACD = 4
};

enum SubFault
{
   INJ_NONE       = 0,
   INJ_INIT_FAIL  = 1,
   INJ_NOT_READY  = 2,
   INJ_SHORT_COPY = 3,
   INJ_WRONG_BAR  = 4,
   INJ_BAD_MARKER = 5
};

union SubBits { double x; ulong u; };

struct SubSample
{
   bool            complete;
   int             generation;
   int             tf_index;
   int             provider;
   int             tf_min;
   int             shift;
   int             bufA;
   int             bufB;
   int             dir;
   int             bars_calc;
   int             copyA;
   int             copyB;
   ENUM_TIMEFRAMES tf;
   datetime        open;
   datetime        close;
   double          valA;
   double          valB;
   ulong           bitsA;
   ulong           bitsB;
   string          identity;
};

struct SubConsumed
{
   int             instance_id;
   string          symbol;
   int             slot;
   ENUM_TIMEFRAMES tf;
   datetime        open;
};

struct SubHandleEntry
{
   int    handle;
   string key;
   int    tf_min;
   int    owners;
   bool   live;
};

// Global run telemetry
int      g_failures         = 0;
int      g_checks           = 0;
int      g_rows_emitted     = 0;
int      g_claims_acquired  = 0;
int      g_claims_retired   = 0;
int      g_native_created   = 0;
int      g_kept             = 0;
int      g_released         = 0;
int      g_acks             = 0;
int      g_rejected_acks    = 0;
SubFault g_inj_fault        = INJ_NONE;
int      g_inj_tf_idx       = -1;

SubHandleEntry g_reg[];

int SubSide(double v) { return (v > 0.0) ? 1 : ((v < 0.0) ? -1 : 0); }
bool SubFinite(double v) { return MathIsValidNumber(v) && v != EMPTY_VALUE; }

int SubMinWarmup(SubProvider p)
{
   if(p == PROV_A || p == PROV_B) return 7;
   if(p == PROV_MACD) return 35;
   return 82;
}

int SubBaseBuf(SubProvider p) { return (p == PROV_J20 || p == PROV_J205) ? 2 : 0; }

string SubBuildIdentity(SubProvider p, double param_d, int param_i, ENUM_TIMEFRAMES last_tf)
{
   SubBits db;
   db.x = param_d;
   int last_min = PeriodSeconds(last_tf) / 60;
   if(p == PROV_A)
      return StringFormat("A|v1.00|3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6|int:%d|sym:%s|tf:1,5,%d", param_i, SYN, last_min);
   if(p == PROV_B)
      return StringFormat("B|v2.00|c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9|int:%d|double:%I64u|sym:%s|tf:1,5,%d", param_i, db.u, SYN, last_min);
   if(p == PROV_MACD)
      return StringFormat("MACD|native|12,26,9,CLOSE|sym:%s|tf:1,5,%d", SYN, last_min);
   return StringFormat("J|v1.02|66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6|cur|close|double:%I64u|int:%d|bool:0|sym:%s|tf:1,5,%d", db.u, param_i, SYN, last_min);
}

bool SubVerifyParams(int h, SubProvider p, double param_d, int param_i, string run_lbl, int phase, int slot, int tf_min, bool emit_log)
{
   ENUM_INDICATOR kind = IND_CUSTOM;
   MqlParam v[];
   int n = IndicatorParameters(h, kind, v);
   int k = (n > 0 && v[0].type == TYPE_STRING) ? 1 : 0;
   if(emit_log)
      PrintFormat(SUB_TAG + "PARAM run=%s phase=%d slot=%d tf=%d p=%d kind=%d count=%d offset=%d",
                  run_lbl, phase, slot, tf_min, (int)p, (int)kind, n, k);
   if(p == PROV_MACD)
      return (kind == IND_MACD && n == 4 && v[0].integer_value == 12 && v[1].integer_value == 26
              && v[2].integer_value == 9 && v[3].integer_value == PRICE_CLOSE);
   if(kind != IND_CUSTOM || n <= k || v[k].type != TYPE_INT) return false;
   if(p == PROV_A)
      return (n == 2 && v[k].integer_value == param_i);
   if(p == PROV_B)
      return (n == 3 && v[k].integer_value == param_i && v[k + 1].type == TYPE_DOUBLE && v[k + 1].double_value == param_d);
   return (n == 17 && v[k].integer_value == PERIOD_CURRENT && v[k + 1].type == TYPE_INT
           && v[k + 1].integer_value == PRICE_CLOSE && v[k + 2].type == TYPE_DOUBLE
           && v[k + 2].double_value == param_d && v[k + 3].type == TYPE_INT
           && v[k + 3].integer_value == param_i && v[k + 4].type == TYPE_BOOL
           && v[k + 4].integer_value == 0);
}

int SubCreateNative(SubProvider p, double param_d, int param_i, ENUM_TIMEFRAMES tf)
{
   ResetLastError();
   if(p == PROV_A) return iCustom(SYN, tf, PA, param_i);
   if(p == PROV_B) return iCustom(SYN, tf, PB, param_i, param_d);
   if(p == PROV_MACD) return iMACD(SYN, tf, 12, 26, 9, PRICE_CLOSE);
   return iCustom(SYN, tf, PJ, PERIOD_CURRENT, PRICE_CLOSE, param_d, param_i, false);
}

int SubRegFindLive(string key, int tf_min)
{
   int n = ArraySize(g_reg);
   for(int i = 0; i < n; i++)
      if(g_reg[i].live && g_reg[i].tf_min == tf_min && g_reg[i].key == key)
         return i;
   return -1;
}

int SubRegFindHandle(int handle)
{
   int n = ArraySize(g_reg);
   for(int i = n - 1; i >= 0; i--)
      if(g_reg[i].live && g_reg[i].handle == handle)
         return i;
   return -1;
}

int SubRegLiveCount()
{
   int cnt = 0;
   int n = ArraySize(g_reg);
   for(int i = 0; i < n; i++)
      if(g_reg[i].live || g_reg[i].owners > 0) cnt++;
   return cnt;
}

int SubAcquireClaim(string id_key, SubProvider p, double param_d, int param_i, ENUM_TIMEFRAMES tf,
                    string run_lbl, int phase, int slot, int gen, string reason)
{
   int tf_min = PeriodSeconds(tf) / 60;
   int idx = SubRegFindLive(id_key, tf_min);
   if(idx >= 0)
   {
      g_reg[idx].owners++;
      g_claims_acquired++;
      int h = g_reg[idx].handle;
      PrintFormat(SUB_TAG + "HANDLE run=%s phase=%d slot=%d tf=%d p=%d gen=%d handle=%d owners=%d reason=reuse_%s",
                  run_lbl, phase, slot, tf_min, (int)p, gen, h, g_reg[idx].owners, reason);
      return h;
   }
   int h = SubCreateNative(p, param_d, param_i, tf);
   if(h == INVALID_HANDLE) return INVALID_HANDLE;
   if(!SubVerifyParams(h, p, param_d, param_i, run_lbl, phase, slot, tf_min, true))
   {
      IndicatorRelease(h);
      return INVALID_HANDLE;
   }
   int n = ArraySize(g_reg);
   if(ArrayResize(g_reg, n + 1) != n + 1)
   {
      IndicatorRelease(h);
      return INVALID_HANDLE;
   }
   g_reg[n].handle = h;
   g_reg[n].key = id_key;
   g_reg[n].tf_min = tf_min;
   g_reg[n].owners = 1;
   g_reg[n].live = true;
   g_native_created++;
   g_claims_acquired++;
   PrintFormat(SUB_TAG + "HANDLE run=%s phase=%d slot=%d tf=%d p=%d gen=%d handle=%d owners=1 reason=new_%s",
               run_lbl, phase, slot, tf_min, (int)p, gen, h, reason);
   return h;
}

void SubReleaseClaim(string run_lbl, int phase, int slot, int tf_min, int gen, int handle, string reason)
{
   if(handle == INVALID_HANDLE) return;
   g_claims_retired++;
   int idx = SubRegFindHandle(handle);
   if(idx < 0)
   {
      g_rejected_acks++;
      PrintFormat(SUB_TAG + "RELEASE run=%s phase=%d slot=%d tf=%d gen=%d handle=%d owners=-1 ack=0 reason=missing_%s",
                  run_lbl, phase, slot, tf_min, gen, handle, reason);
      return;
   }
   g_reg[idx].owners--;
   int rem = g_reg[idx].owners;
   if(rem > 0 && SUB_MUTANT != 6)
   {
      g_kept++;
      PrintFormat(SUB_TAG + "KEEP run=%s phase=%d slot=%d tf=%d gen=%d handle=%d owners=%d reason=%s",
                  run_lbl, phase, slot, tf_min, gen, handle, rem, reason);
      return;
   }
   bool ack = IndicatorRelease(handle);
   if(rem <= 0) g_reg[idx].live = false;
   g_released++;
   if(ack) g_acks++; else g_rejected_acks++;
   PrintFormat(SUB_TAG + "RELEASE run=%s phase=%d slot=%d tf=%d gen=%d handle=%d owners=%d ack=%d reason=%s",
               run_lbl, phase, slot, tf_min, gen, handle, rem, (int)ack, reason);
}

bool SubLoadRates(int phase_last, ENUM_TIMEFRAMES tf, MqlRates &r[])
{
   int w = PeriodSeconds(tf) / 60;
   int n = phase_last / w + 1;
   int got = 0;
   for(int t = 0; t < 100 && !IsStopped(); t++)
   {
      got = CopyRates(SYN, tf, 0, n + 1, r);
      if(got == n && SeriesInfoInteger(SYN, tf, SERIES_SYNCHRONIZED)) break;
      Sleep(50);
   }
   if(got != n || !SeriesInfoInteger(SYN, tf, SERIES_SYNCHRONIZED) || Bars(SYN, tf) != n)
      return false;
   for(int j = 0; j < n; j++)
   {
      if(r[j].time != epoch + 60 * w * j) return false;
      if(r[j].close != close_units(MathMin(phase_last, (j + 1) * w - 1)) / 100.0) return false;
   }
   return true;
}

bool SubValidateBuffers(SubProvider p, double x0, double y0, int &dir_out)
{
   if(!SubFinite(x0) || !SubFinite(y0)) return false;
   if(p == PROV_A)
   {
      dir_out = SubSide(x0);
      if(SUB_MUTANT == 4) return true;
      return (x0 == (double)dir_out && y0 == 1001.05);
   }
   if(p == PROV_B)
   {
      dir_out = SubSide(x0);
      if(SUB_MUTANT == 4) return true;
      return (x0 == (double)dir_out && y0 == 2002.050025);
   }
   if(p == PROV_J20 || p == PROV_J205)
   {
      dir_out = SubSide(x0);
      if(SUB_MUTANT == 4) return true;
      return (y0 == (double)dir_out);
   }
   dir_out = (x0 > y0) ? 1 : ((x0 < y0) ? -1 : 0);
   return true;
}

bool SubProbeHandle(int h, SubProvider p, ENUM_TIMEFRAMES tf, int tf_idx, int phase_last, int cut_min,
                    int gen, string id_key, SubSample &out, bool allow_inject)
{
   out.complete = false;
   int w = PeriodSeconds(tf) / 60;
   int n = phase_last / w + 1;
   MqlRates r[];
   if(!SubLoadRates(phase_last, tf, r)) return false;

   if(cut_min < w || cut_min > phase_last) return false;
   int idx = cut_min / w - 1;
   int shift = n - 1 - idx;
   datetime exp_open = (datetime)(epoch + (long)(cut_min / w * w) * 60 - (long)w * 60);
   datetime exp_close = (datetime)(epoch + (long)(cut_min / w * w) * 60);
   if(idx + 1 < SubMinWarmup(p) || shift < 1 || r[idx].time != exp_open || r[idx + 1].time != exp_close)
      return false;

   int b = SubBaseBuf(p);
   double x[1], y[1];
   int nx = -1, ny = -1, bc = -1, err = 0;
   for(int t = 0; t < 100 && !IsStopped(); t++)
   {
      ResetLastError();
      nx = CopyBuffer(h, b, shift, 1, x);
      ny = CopyBuffer(h, b + 1, shift, 1, y);
      bc = BarsCalculated(h);
      err = GetLastError();
      if(nx == 1 && ny == 1 && bc == n) break;
      if(err == 4807) break;
      Sleep(50);
   }

   SubFault f = (allow_inject && tf_idx == g_inj_tf_idx) ? g_inj_fault : INJ_NONE;
   datetime obs_open = r[idx].time;
   if(f == INJ_NOT_READY) bc = 0;
   if(f == INJ_SHORT_COPY) nx = 0;
   if(f == INJ_WRONG_BAR) obs_open = (datetime)((long)exp_open - (long)w * 60);
   if(f == INJ_BAD_MARKER) y[0] = -999.0;

   if(f != INJ_NONE)
   {
      bool ok_bypass = (SUB_MUTANT == 4);
      PrintFormat(SUB_TAG + "FAULT class=INJECTED kind=%d tf=%d call=ProbeHandle handle=%d err=%d bc=%d copied=%d obs_open=%I64d exp_open=%I64d valA=%.6f valB=%.6f rejected=%d",
                  (int)f, w, h, err, bc, nx, (long)obs_open, (long)exp_open, x[0], y[0], (int)(!ok_bypass));
      if(!ok_bypass) return false;
   }

   if(SUB_MUTANT != 4)
   {
      if(nx != 1 || ny != 1 || bc != n) return false;
      if(obs_open != exp_open) return false;
   }
   int dir = 0;
   if(!SubValidateBuffers(p, x[0], y[0], dir)) return false;

   SubBits ba, bb;
   ba.x = x[0];
   bb.x = y[0];
   out.complete = true;
   out.generation = gen;
   out.tf_index = tf_idx;
   out.provider = (int)p;
   out.tf_min = w;
   out.shift = shift;
   out.bufA = b;
   out.bufB = b + 1;
   out.dir = dir;
   out.bars_calc = bc;
   out.copyA = nx;
   out.copyB = ny;
   out.tf = tf;
   out.open = obs_open;
   out.close = exp_close;
   out.valA = x[0];
   out.valB = y[0];
   out.bitsA = ba.u;
   out.bitsB = bb.u;
   out.identity = id_key;
   return true;
}

class NativeBinding
{
private:
   SubConsumed m_ledger[];
   int         m_ledger_cap;

   // Private internal delivery: sole public delivery path is Entry() per F-01.
   bool DeliverInternal(const SubSample &s, bool fresh)
   {
      if((SUB_MUTANT != 3 && !m_authorized) || !fresh || !Accept(s) || s.dir == 0)
         return false;
      int n = ArraySize(m_ledger);
      for(int i = 0; i < n; i++)
      {
         if(m_ledger[i].instance_id == m_instance_id && m_ledger[i].symbol == SYN
            && m_ledger[i].slot == m_slot && m_ledger[i].tf == s.tf && m_ledger[i].open == s.open)
            return false;
      }
      // F-05 bounded signed-grid capacity guard: fail closed on capacity loss.
      if(n >= m_ledger_cap)
      {
         m_authorized = false;
         return false;
      }
      if(ArrayResize(m_ledger, n + 1) != n + 1)
      {
         m_authorized = false;
         return false;
      }
      m_ledger[n].instance_id = m_instance_id;
      m_ledger[n].symbol = SYN;
      m_ledger[n].slot = m_slot;
      m_ledger[n].tf = s.tf;
      m_ledger[n].open = s.open;
      return true;
   }

public:
   int             m_instance_id;
   int             m_slot;
   int             m_generation;
   int             m_handles[3];
   ENUM_TIMEFRAMES m_frames[3];
   datetime        m_baseline[3];
   bool            m_bound;
   bool            m_authorized;
   SubProvider     m_provider;
   double          m_param_d;
   int             m_param_i;
   string          m_identity;
private:
   int             m_phase_last;
   int             m_cutoff_min;
public:
   int Cutoff() const { return m_cutoff_min; }
   bool Advance(int cut)
   {
      if(!m_bound || cut < m_cutoff_min || cut > m_phase_last) return false;
      m_cutoff_min = cut;
      return true;
   }

   void Reset(int inst_id, int slot_id, int cap = SUB_LEDGER_DEFAULT_CAP)
   {
      m_instance_id = inst_id;
      m_slot = slot_id;
      m_generation = 0;
      m_bound = false;
      m_authorized = false;
      m_provider = PROV_MACD;
      m_param_d = 0.0;
      m_param_i = 0;
      m_identity = "";
      m_phase_last = 0;
      m_cutoff_min = 0;
      m_ledger_cap = cap;
      ArrayFree(m_ledger);
      for(int i = 0; i < 3; i++)
      {
         m_handles[i] = INVALID_HANDLE;
         m_frames[i] = PERIOD_M1;
         m_baseline[i] = 0;
      }
   }

   int LedgerSize() const { return ArraySize(m_ledger); }

   void Drop(string run_lbl, int phase)
   {
      m_authorized = false;
      m_bound = false;
      m_identity = "";
      for(int i = 0; i < 3; i++)
      {
         int h = m_handles[i];
         m_handles[i] = INVALID_HANDLE;
         if(h != INVALID_HANDLE)
            SubReleaseClaim(run_lbl, phase, m_slot, PeriodSeconds(m_frames[i]) / 60, m_generation, h, "drop");
      }
   }

   bool Configure(SubProvider next_p, double next_d, int next_i, ENUM_TIMEFRAMES last_tf,
                  string run_lbl, int phase_last, int cut_min)
   {
      bool valid = (last_tf != PERIOD_M1 && last_tf != PERIOD_M5 && PeriodSeconds(last_tf) > 0);
      if(next_p == PROV_J20 || next_p == PROV_J205)
         valid = valid && MathIsValidNumber(next_d) && next_d >= 2.0 && next_i >= 2;
      else if(next_p == PROV_A || next_p == PROV_B)
         valid = valid && next_i >= 1;

      m_authorized = false;
      if(!valid || cut_min < m_cutoff_min || cut_min > phase_last || phase_last > FINAL) return false;

      string key = SubBuildIdentity(next_p, next_d, next_i, last_tf);

      // F-02: Same-config reconfirm MUST re-probe every active handle, params, and causal readiness.
      if(m_bound && m_identity == key)
      {
         if(SUB_MUTANT == 2)
         {
            m_authorized = true;
            return true;
         }
         for(int i = 0; i < 3; i++)
         {
            int w = PeriodSeconds(m_frames[i]) / 60;
            SubSample probe;
            if(m_handles[i] == INVALID_HANDLE
               || !SubVerifyParams(m_handles[i], m_provider, m_param_d, m_param_i, run_lbl, phase_last, m_slot, w, false)
               || !SubProbeHandle(m_handles[i], m_provider, m_frames[i], i, phase_last, cut_min, m_generation, m_identity, probe, true))
            {
               PrintFormat(SUB_TAG + "ABORT run=%s phase=%d slot=%d gen=%d tf_index=%d fault=%d class=INJECTED",
                           run_lbl, phase_last, m_slot, m_generation, i, (int)g_inj_fault);
               return false;
            }
         }
         m_phase_last = phase_last;
         m_cutoff_min = cut_min;
         m_authorized = true;
         return true;
      }

      ENUM_TIMEFRAMES req[3];
      req[0] = PERIOD_M1;
      req[1] = PERIOD_M5;
      req[2] = last_tf;
      int pending[3] = { INVALID_HANDLE, INVALID_HANDLE, INVALID_HANDLE };

      for(int i = 0; i < 3; i++)
      {
         int w = PeriodSeconds(req[i]) / 60;
         if(g_inj_fault == INJ_INIT_FAIL && i == g_inj_tf_idx)
         {
            PrintFormat(SUB_TAG + "FAULT class=INJECTED kind=%d tf=%d call=AcquireClaim handle=-1 err=0 bc=0 copied=0 obs_open=0 exp_open=0 valA=0.000000 valB=0.000000 rejected=1",
                        (int)INJ_INIT_FAIL, w);
            pending[i] = INVALID_HANDLE;
         }
         else
         {
            pending[i] = SubAcquireClaim(key, next_p, next_d, next_i, req[i], run_lbl, phase_last, m_slot, m_generation + 1, "cand");
         }

         SubSample probe;
         bool ready = (pending[i] != INVALID_HANDLE)
                      && SubProbeHandle(pending[i], next_p, req[i], i, phase_last, cut_min, m_generation + 1, key, probe, true);

         // F-04 MUTANT=5: premature partial publish before all-TF commit barrier on replacement.
         if(SUB_MUTANT == 5 && m_bound && ready && i == 0)
         {
            m_handles[0] = pending[0];
            m_provider = next_p;
            m_identity = key;
         }

         if(!ready)
         {
            for(int j = 0; j <= i; j++)
            {
               if(pending[j] != INVALID_HANDLE)
                  SubReleaseClaim(run_lbl, phase_last, m_slot, PeriodSeconds(req[j]) / 60, m_generation, pending[j], "abort");
            }
            PrintFormat(SUB_TAG + "ABORT run=%s phase=%d slot=%d gen=%d tf_index=%d fault=%d class=INJECTED",
                        run_lbl, phase_last, m_slot, m_generation, i, (int)g_inj_fault);
            return false;
         }
      }

      // Atomic all-TF commit barrier
      int old[3];
      ENUM_TIMEFRAMES old_tf[3];
      for(int i = 0; i < 3; i++)
      {
         old[i] = m_handles[i];
         old_tf[i] = m_frames[i];
         m_handles[i] = pending[i];
         m_frames[i] = req[i];
         int sec = PeriodSeconds(m_frames[i]);
         m_baseline[i] = (datetime)(epoch + (long)cut_min * 60 / sec * sec - sec);
      }
      int old_gen = m_generation;
      if(SUB_MUTANT == 8) ArrayFree(m_ledger);
      m_phase_last = phase_last;
      m_cutoff_min = cut_min;
      m_generation++;
      m_provider = next_p;
      m_param_d = next_d;
      m_param_i = next_i;
      m_identity = key;
      m_bound = true;
      m_authorized = true;
      PrintFormat(SUB_TAG + "COMMIT run=%s phase=%d slot=%d gen=%d p=%d h0=%d h1=%d h2=%d",
                  run_lbl, phase_last, m_slot, m_generation, (int)m_provider, m_handles[0], m_handles[1], m_handles[2]);
      for(int i = 0; i < 3; i++)
      {
         if(old[i] != INVALID_HANDLE)
            SubReleaseClaim(run_lbl, phase_last, m_slot, PeriodSeconds(old_tf[i]) / 60, old_gen, old[i], "retire_old");
      }
      return true;
   }

   bool ReadClosedBar(int tf_idx, int phase_last, int cut_min, SubSample &out)
   {
      if(!m_bound || tf_idx < 0 || tf_idx >= 3 || m_handles[tf_idx] == INVALID_HANDLE)
         return false;
      return SubProbeHandle(m_handles[tf_idx], m_provider, m_frames[tf_idx], tf_idx,
                            phase_last, cut_min, m_generation, m_identity, out, false);
   }

   bool Accept(const SubSample &s) const
   {
      if(!m_bound || !s.complete || s.tf_index < 0 || s.tf_index >= 3) return false;
      if(s.tf != m_frames[s.tf_index] || s.identity != m_identity || s.generation != m_generation) return false;
      if(s.open <= 0 || s.close != s.open + PeriodSeconds(s.tf)) return false;
      datetime cut_dt = (datetime)(epoch + (long)m_cutoff_min * 60);
      int seconds = PeriodSeconds(s.tf);
      if(s.close > cut_dt || (SUB_MUTANT != 7 &&
         s.close != epoch + (cut_dt-epoch)/seconds*seconds)) return false;
      int exp_dir = 0;
      if(!SubValidateBuffers(m_provider, s.valA, s.valB, exp_dir) || s.dir != exp_dir) return false;
      return true;
   }

   // F-01: SOLE public delivery path (enforces strict baseline > check).
   bool Entry(const SubSample &s, bool fresh)
   {
      if(!Accept(s)) return false;
      if(SUB_MUTANT != 1 && s.open <= m_baseline[s.tf_index]) return false;
      return DeliverInternal(s, fresh);
   }

#ifdef LEDGER_TEST
   // F-01: Isolated ledger test seam strictly for duplicate-suppression isolation tests.
   bool TestSeamDeliver(const SubSample &s, bool fresh)
   {
      return DeliverInternal(s, fresh);
   }
#endif
};

void SubCheck(string id, bool pass)
{
   g_checks++;
   if(!pass) g_failures++;
   PrintFormat(SUB_TAG + "CHECK %s ok=%d", id, (int)pass);
}

void EmitRow(const SubSample &s, int phase_last, int cut_min)
{
   PrintFormat(SUB_TAG + "ROW %s %d %d %d %d %I64d %I64d %d %d %d %I64u %I64u %d %d %d %d",
               SYN, phase_last, cut_min, s.provider, s.tf_min,
               (long)s.open, (long)s.close, s.shift, s.bufA, s.bufB,
               s.bitsA, s.bitsB, s.dir, s.bars_calc, s.copyA, s.copyB);
   g_rows_emitted++;
}

bool EnsureFixtureReady(int target_phase)
{
   bool custom = false;
   if(!SymbolExist(SYN, custom))
   {
      if(!CreateFixture()) return false;
      if(!PutRows(0, PREFIX)) return false;
      if(target_phase == FINAL)
         if(!PutRows(PREFIX + 1, FINAL)) return false;
      return true;
   }
   if(!custom || !SymbolSelect(SYN, true)) return false;
   MqlRates r[];
   return SubLoadRates(target_phase, PERIOD_M1, r);
}

bool Capture90OracleRows()
{
   NativeBinding subj;
   subj.Reset(10, 10, 128);
   for(int ph_idx = 0; ph_idx < 2; ph_idx++)
   {
      int phase_last = (ph_idx == 0) ? PREFIX : FINAL;
      if(ph_idx == 0)
      {
         if(!CreateFixture() || !PutRows(0, PREFIX)) return false;
      }
      else
      {
         if(!PutRows(PREFIX + 1, FINAL)) return false;
      }
      // Capture through stateful 3-TF NativeBinding across all 5 providers
      SubSample captured[3][5][5]; // [tf_idx][provider][cut_idx]
      int cut_count = (phase_last - PREFIX) / 15 + 1;
      for(int p = 0; p < 5; p++)
      {
         SubProvider prov = (SubProvider)p;
         double pd = (p == 1) ? 0.25 : ((p == 2) ? 20.0 : ((p == 3) ? 20.5 : 0.0));
         int pi = (p < 2) ? 5 : ((p == 4) ? 0 : 81);
         if(!subj.Configure(prov, pd, pi, PERIOD_M15, "oracle90", phase_last, PREFIX))
         {
            subj.Drop("oracle90", phase_last);
            return false;
         }
         for(int tfi = 0; tfi < 3; tfi++)
         {
            for(int ci = 0; ci < cut_count; ci++)
            {
               int cut_min = PREFIX + ci * 15;
               if(!subj.ReadClosedBar(tfi, phase_last, cut_min, captured[tfi][p][ci]))
               {
                  subj.Drop("oracle90", phase_last);
                  return false;
               }
            }
         }
      }
      // Emit in canonical comparator order: (phase, tf, provider, cut)
      for(int tfi = 0; tfi < 3; tfi++)
         for(int p = 0; p < 5; p++)
            for(int ci = 0; ci < cut_count; ci++)
               EmitRow(captured[tfi][p][ci], phase_last, PREFIX + ci * 15);
   }
   subj.Drop("oracle90", FINAL);
   return (g_rows_emitted == 90);
}

void RunGenuineFaultProbes()
{
   // 1. Genuine missing provider EX5 (never executes an unpinned binary)
   ResetLastError();
   int h_miss = iCustom(SYN, PERIOD_M1, PMISSING, 5);
   int err_miss = GetLastError();
   PrintFormat(SUB_TAG + "FAULT class=GENUINE kind=MISSING_PROVIDER tf=1 call=iCustom handle=%d err=%d bc=-1 copied=-1 obs_open=0 exp_open=0 valA=0.000000 valB=0.000000 rejected=%d",
               h_miss, err_miss, (int)(h_miss == INVALID_HANDLE));
   SubCheck("F03_genuine_missing_provider", h_miss == INVALID_HANDLE && err_miss != 0);

   // 2. Genuine built-in iMACD invalid OnInit parameter (fast_ema_period=0)
   ResetLastError();
   int h_init = iMACD(SYN, PERIOD_M1, 0, 26, 9, PRICE_CLOSE);
   int err_init = GetLastError();
   PrintFormat(SUB_TAG + "FAULT class=GENUINE kind=ONINIT_BUILTIN tf=1 call=iMACD_fast0 handle=%d err=%d bc=-1 copied=-1 obs_open=0 exp_open=0 valA=0.000000 valB=0.000000 rejected=%d",
               h_init, err_init, (int)(h_init == INVALID_HANDLE));
   SubCheck("F03_genuine_oninit_builtin", h_init == INVALID_HANDLE && err_init != 0);

   // 3. Genuine CopyBuffer short/error on real pinned A handle (invalid buffer & out-of-range shift)
   int hA = SubAcquireClaim("F03_A_PROBE", PROV_A, 0.0, 5, PERIOD_M1, "f03", FINAL, 9, 1, "f03_a");
   SubSample sA;
   bool a_ok = (hA != INVALID_HANDLE) && SubProbeHandle(hA, PROV_A, PERIOD_M1, 0, FINAL, 1485, 1, "F03_A_PROBE", sA, false);
   double tmp[1];
   ResetLastError();
   int c_bad_buf = CopyBuffer(hA, 99, 16, 1, tmp);
   int e_bad_buf = GetLastError();
   PrintFormat(SUB_TAG + "FAULT class=GENUINE kind=COPYBUFFER_BAD_BUF tf=1 call=CopyBuffer99 handle=%d err=%d bc=%d copied=%d obs_open=%I64d exp_open=%I64d valA=0.000000 valB=0.000000 rejected=%d",
               hA, e_bad_buf, sA.bars_calc, c_bad_buf, (long)sA.open, (long)sA.open, (int)(c_bad_buf != 1));
   ResetLastError();
   int c_oor = CopyBuffer(hA, 0, 2000, 1, tmp);
   int e_oor = GetLastError();
   PrintFormat(SUB_TAG + "FAULT class=GENUINE kind=COPYBUFFER_SHORT_OOR tf=1 call=CopyBuffer2000 handle=%d err=%d bc=%d copied=%d obs_open=%I64d exp_open=%I64d valA=0.000000 valB=0.000000 rejected=%d",
               hA, e_oor, sA.bars_calc, c_oor, (long)sA.open, (long)sA.open, (int)(c_oor != 1));
   SubCheck("F03_genuine_copybuffer_short", a_ok && c_bad_buf == -1 && c_oor == -1 && e_bad_buf != 0 && e_oor != 0);

   // 4. Controlled adjacent timestamp from real CopyRates adjacent bar
   MqlRates r[];
   bool rates_ok = SubLoadRates(FINAL, PERIOD_M1, r);
   datetime exp_open = (datetime)(epoch + (long)1485 * 60 - 60);
   datetime adj_open = rates_ok ? r[1485 - 2].time : 0;
   bool wrong_bar_rejected = (adj_open != exp_open);
   PrintFormat(SUB_TAG + "FAULT class=CONTROLLED kind=WRONG_CLOSED_BAR tf=1 call=CopyRates_adj handle=%d err=0 bc=%d copied=1 obs_open=%I64d exp_open=%I64d valA=%.6f valB=%.6f rejected=%d",
               hA, sA.bars_calc, (long)adj_open, (long)exp_open, sA.valA, sA.valB, (int)wrong_bar_rejected);
   SubCheck("F03_controlled_wrong_closed_bar", rates_ok && wrong_bar_rejected);

   // 5. Controlled wrong marker using real pinned B (2002.050025) validated against A contract (1001.05)
   int hB = SubAcquireClaim("F03_B_PROBE", PROV_B, 0.25, 5, PERIOD_M1, "f03", FINAL, 9, 1, "f03_b");
   SubSample sB;
   bool b_ok = (hB != INVALID_HANDLE) && SubProbeHandle(hB, PROV_B, PERIOD_M1, 0, FINAL, 1485, 1, "F03_B_PROBE", sB, false);
   int dummy_dir = 0;
   bool marker_rejected = !SubValidateBuffers(PROV_A, sB.valA, sB.valB, dummy_dir);
   PrintFormat(SUB_TAG + "FAULT class=CONTROLLED kind=WRONG_MARKER tf=1 call=ValidateB_as_A handle=%d err=0 bc=%d copied=1 obs_open=%I64d exp_open=%I64d valA=%.6f valB=%.6f rejected=%d",
               hB, sB.bars_calc, (long)sB.open, (long)sB.open, sB.valA, sB.valB, (int)marker_rejected);
   SubCheck("F03_controlled_wrong_marker", b_ok && marker_rejected);

   // 6. Genuine initial BarsCalculated probe immediately after native iCustom(J20, M15)
   int hJ = SubAcquireClaim("F03_J_PROBE", PROV_J20, 20.0, 81, PERIOD_M15, "f03", FINAL, 9, 1, "f03_j");
   int bc0 = (hJ != INVALID_HANDLE) ? BarsCalculated(hJ) : -2;
   PrintFormat(SUB_TAG + "FAULT class=GENUINE kind=BARS_CALC_INITIAL_PROBE tf=15 call=BarsCalculated_t0 handle=%d err=%d bc=%d copied=0 obs_open=0 exp_open=0 valA=0.000000 valB=0.000000 rejected=%d",
               hJ, GetLastError(), bc0, (int)(bc0 < 101));
   SubCheck("F03_genuine_bc_probe_logged", hJ != INVALID_HANDLE);

   SubReleaseClaim("f03", FINAL, 9, 1, 1, hA, "f03_done");
   SubReleaseClaim("f03", FINAL, 9, 1, 1, hB, "f03_done");
   SubReleaseClaim("f03", FINAL, 9, 15, 1, hJ, "f03_done");
}

void RunRegressionSuite()
{
   NativeBinding e, peer;
   e.Reset(1, 1, SUB_LEDGER_DEFAULT_CAP);
   peer.Reset(1, 2, SUB_LEDGER_DEFAULT_CAP);

   // Setup peer & active on real native MACD (shared live handles in registry -> owners=2)
   SubCheck("setup_peer_macd", peer.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "reg", FINAL, 1470));
   SubCheck("setup_active_macd", e.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "reg", FINAL, 1470));

   // --- F-01: Sole public Entry path, pre-baseline, equal-baseline, post-baseline once, restart/reinit ---
   SubSample bar1455, bar1470, bar1485, bar1500;
   bool r1455 = e.ReadClosedBar(0, FINAL, 1455, bar1455);
   bool r1470 = e.ReadClosedBar(0, FINAL, 1470, bar1470);
   bool r1485 = e.ReadClosedBar(0, FINAL, 1485, bar1485);
   int l0 = e.LedgerSize();
   SubCheck("F01_pre_baseline_rejected", r1455 && !e.Entry(bar1455, true) && e.LedgerSize() == l0);
   int l1 = e.LedgerSize();
   SubCheck("F01_equal_baseline_rejected", r1470 && e.Accept(bar1470) && !e.Entry(bar1470, true) && e.LedgerSize() == l1);
   int l2 = e.LedgerSize();
   SubCheck("F01_post_baseline_once", r1485 && e.Advance(1485) && e.Entry(bar1485, true) && !e.Entry(bar1485, true) && e.LedgerSize() == l2 + 1);

   NativeBinding restarted;
   restarted.Reset(2, 3, SUB_LEDGER_DEFAULT_CAP);
   bool rcfg = restarted.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "reinit", FINAL, 1485);
   SubSample r_pre, r_eq, r_next;
   bool rp1 = restarted.ReadClosedBar(0, FINAL, 1470, r_pre);
   bool rp2 = restarted.ReadClosedBar(0, FINAL, 1485, r_eq);
   bool rp3 = restarted.ReadClosedBar(0, FINAL, 1500, r_next);
   bool restart_ok = rcfg && rp1 && rp2 && rp3
                     && !restarted.Entry(r_pre, true)
                     && restarted.Accept(r_eq) && !restarted.Entry(r_eq, true)
                     && restarted.LedgerSize() == 0
                     && restarted.Advance(1500) && restarted.Entry(r_next, true)
                     && !restarted.Entry(r_next, true);
   SubCheck("F01_reinit_baseline", restart_ok);
   restarted.Drop("reinit", FINAL);

   // --- F-02: Failed replacement preserves active & peer, blocks delivery; reconfirm re-probes ---
   int old_gen = e.m_generation;
   int old_h0 = e.m_handles[0];
   SubSample prior, peer_obs;
   bool p_ok = peer.Advance(1485) && e.ReadClosedBar(0, FINAL, 1485, prior) && peer.ReadClosedBar(0, FINAL, 1485, peer_obs);
   bool f02_abort_ok = p_ok;
   for(int ti = 0; ti < 3; ti++)
   {
      g_inj_fault = INJ_NOT_READY;
      g_inj_tf_idx = ti;
      bool chg = e.Configure(PROV_J20, 20.0, 81, PERIOD_M15, "f02", FINAL, 1485);
      if(chg || e.m_generation != old_gen || e.m_handles[0] != old_h0
         || !e.Accept(prior) || !peer.Accept(peer_obs) || e.Entry(bar1485, true))
         f02_abort_ok = false;
   }
   SubCheck("F02_failed_replace_preserves", f02_abort_ok);

   // Reconfirm while active TF1 (M5) is unready -> MUST block and keep authorized=false
   g_inj_fault = INJ_NOT_READY;
   g_inj_tf_idx = 1;
   bool bad_reconf = e.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "f02", FINAL, 1485);
   SubCheck("F02_reconfirm_unready_blocks", !bad_reconf && !e.m_authorized && e.m_generation == old_gen && e.m_handles[0] == old_h0);

   // Clear fault -> same-config reconfirm re-probes all 3 active handles and restores without gen churn
   g_inj_fault = INJ_NONE;
   g_inj_tf_idx = -1;
   bool good_reconf = e.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "f02", FINAL, 1485);
   SubCheck("F02_reconfirm_reprobe_restores", good_reconf && e.m_authorized && e.m_generation == old_gen && e.m_handles[0] == old_h0 && e.Accept(prior));

   // --- F-03: Genuine native fault probes + injected 5x3 fault matrix ---
   RunGenuineFaultProbes();

   bool inj_matrix_ok = true;
   for(int f = INJ_INIT_FAIL; f <= INJ_BAD_MARKER; f++)
   {
      for(int ti = 0; ti < 3; ti++)
      {
         g_inj_fault = (SubFault)f;
         g_inj_tf_idx = ti;
         bool chg = e.Configure(PROV_J20, 20.0, 81, PERIOD_M15, "f03inj", FINAL, 1485);
         if(chg || e.m_generation != old_gen || e.m_handles[0] != old_h0 || !e.Accept(prior) || !peer.Accept(peer_obs))
            inj_matrix_ok = false;
      }
   }
   g_inj_fault = INJ_NONE;
   g_inj_tf_idx = -1;
   SubCheck("F03_injected_fault_matrix", inj_matrix_ok);

   // --- F-04: Static invalid request denies fresh unused post-baseline key; commit barrier atomicity ---
   bool reconf_f04 = e.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "f04", FINAL, 1485);
   bool inv_p = !e.Configure(PROV_J20, 1.0, 81, PERIOD_M15, "f04", FINAL, 1485);
   bool inv_tf = !e.Configure(PROV_J20, 20.0, 81, PERIOD_M5, "f04", FINAL, 1485);
   bool r1500 = e.Advance(1500) && e.ReadClosedBar(0, FINAL, 1500, bar1500);
   int l_before_f04 = e.LedgerSize();
   bool denied_before = !e.Entry(bar1500, true);
   int ledger_before = e.LedgerSize();
   bool reconf_after = e.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "f04", FINAL, 1500);
   // Baseline stays at 1470 (unchanged by reconfirm) so cut=1500 is post-baseline and unused.
   bool delivered_after = e.Entry(bar1500, true) && !e.Entry(bar1500, true);
   SubCheck("F04_invalid_static_denies_fresh",
            reconf_f04 && inv_p && inv_tf && r1500 && denied_before && ledger_before == l_before_f04 && reconf_after && delivered_after);

   // Commit barrier atomicity: fail at tf_index=1 after tf_index=0 succeeded -> m_handles[0] must stay untouched!
   int pre_barrier_h0 = e.m_handles[0];
   int pre_barrier_gen = e.m_generation;
   g_inj_fault = INJ_INIT_FAIL;
   g_inj_tf_idx = 1;
   bool barrier_chg = e.Configure(PROV_J20, 20.0, 81, PERIOD_M15, "f04bar", FINAL, 1500);
   g_inj_fault = INJ_NONE;
   g_inj_tf_idx = -1;
   SubCheck("F04_commit_barrier_atomic",
            !barrier_chg && e.m_handles[0] == pre_barrier_h0 && e.m_generation == pre_barrier_gen && e.m_provider == PROV_MACD);
   // Clean reconfirm after barrier test
   e.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "f04bar", FINAL, 1500);

   // --- F-05: Ownership guard (peer still reads real MT5 CopyBuffer), typed J20->J20.5, A->B->A ledger, capacity fail-closed ---
   bool sw_j20 = e.Configure(PROV_J20, 20.0, 81, PERIOD_M15, "f05", FINAL, 1500);
   SubSample peer_live_read, j20_s;
   bool peer_still_reads = peer.Advance(1500) && peer.ReadClosedBar(0, FINAL, 1500, peer_live_read) && peer.Accept(peer_live_read);
   bool j20_reads = e.ReadClosedBar(0, FINAL, 1500, j20_s) && e.Accept(j20_s);
   SubCheck("F05_ownership_peer_reads", sw_j20 && peer_still_reads && j20_reads);

   int gen_j20 = e.m_generation;
   string id_j20 = e.m_identity;
   bool sw_j205 = e.Configure(PROV_J205, 20.5, 81, PERIOD_M15, "f05", FINAL, 1500);
   SubSample j205_s;
   bool j205_reads = e.ReadClosedBar(0, FINAL, 1500, j205_s) && e.Accept(j205_s);
   SubCheck("F05_typed_change_j20_to_j205",
            sw_j205 && j205_reads && e.m_generation == gen_j20 + 1 && e.m_identity != id_j20
            && !e.Accept(j20_s) && j205_s.bitsA != j20_s.bitsA);

   // Return to MACD (MACD -> J20 -> J20.5 -> MACD): cut=1500 M1 already consumed by e!
   bool sw_back = e.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "f05", FINAL, 1500);
   SubSample back_s;
   bool back_read = e.ReadClosedBar(0, FINAL, 1500, back_s) && e.Accept(back_s);
#ifdef LEDGER_TEST
   SubCheck("F05_ledger_aba_no_renew", sw_back && back_read && !e.TestSeamDeliver(back_s, true));

   // Direction/value flip on same consumed key never renews
   SubSample flipped = back_s;
   flipped.dir = -back_s.dir;
   flipped.valA = (flipped.dir > 0) ? 1.0 : -1.0;
   flipped.valB = 0.0;
   SubCheck("F05_ledger_dir_change_no_renew", e.Accept(flipped) && !e.TestSeamDeliver(flipped, true));

   // Independent slot (peer) and independent TF (e M5) each deliver once
   SubSample e_m5;
   bool m5_ok = e.ReadClosedBar(1, FINAL, 1500, e_m5);
   SubCheck("F05_ledger_slot_tf_independent",
            peer.Entry(peer_live_read, true) && !peer.Entry(peer_live_read, true)
            && m5_ok && e.TestSeamDeliver(e_m5, true) && !e.TestSeamDeliver(e_m5, true));

#else
   SubCheck("return_macd",sw_back && back_read);
#endif
   // Bounded ledger capacity fail-closed & recovery via reinit + trusted re-probe
   NativeBinding cap_b;
   cap_b.Reset(3, 4, 2);
   bool c_init = cap_b.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "cap", FINAL, 1470);
   SubSample c0, c1, c2;
   bool cr0 = cap_b.Advance(1485) && cap_b.ReadClosedBar(0, FINAL, 1485, c0);
   bool cr1 = cap_b.ReadClosedBar(1, FINAL, 1485, c1);
   bool cr2 = cap_b.ReadClosedBar(2, FINAL, 1485, c2);
   bool d0 = cap_b.Entry(c0, true);
   bool d1 = cap_b.Entry(c1, true);
   bool d2_blocked = !cap_b.Entry(c2, true) && !cap_b.m_authorized;
   // Recovery requires explicit reinit baseline + trusted reprobe
   cap_b.Drop("cap", FINAL);
   cap_b.Reset(4, 4, 4);
   bool c_rec = cap_b.Configure(PROV_MACD, 20.0, 81, PERIOD_M15, "caprec", FINAL, 1485);
   SubSample c_after;
   bool cr_after = cap_b.Advance(1500) && cap_b.ReadClosedBar(0, FINAL, 1500, c_after) && cap_b.Entry(c_after, true);
   SubCheck("F05_ledger_capacity_fail_closed",
            c_init && cr0 && cr1 && cr2 && d0 && d1 && d2_blocked && c_rec && cr_after);
   cap_b.Drop("caprec", FINAL);

   // Final cleanup of active & peer bindings
   e.Drop("reg", FINAL);
   peer.Drop("reg", FINAL);

   SubCheck("logical_and_native_balance",
            g_claims_acquired == g_claims_retired
            && g_claims_retired == g_kept + g_released
            && g_native_created == g_released
            && g_released == g_acks
            && g_rejected_acks == 0
            && SubRegLiveCount() == 0);
}

#include "DeltaChecks.mqh"

void OnStart()
{
   PrintFormat(SUB_TAG + "BEGIN mode=%s symbol=%s mutant=%d capture90=%d",
               SUB_MODE_NAME, SYN, SUB_MUTANT, SUB_CAPTURE_90);
   if(SUB_CAPTURE_90 == 1)
   {
      bool ok90 = Capture90OracleRows();
      SubCheck("oracle90_capture_complete", ok90);
      if(!ok90)
      {
         PrintFormat(SUB_TAG + "END mode=%s rows=%d checks=%d failures=%d acquired=%d kept=%d released=%d acks=%d rejected_acks=%d",
                     SUB_MODE_NAME, g_rows_emitted, g_checks, g_failures,
                     g_claims_acquired, g_kept, g_released, g_acks, g_rejected_acks);
         return;
      }
   }
   else
   {
      if(!EnsureFixtureReady(FINAL))
      {
         SubCheck("fixture_ready", false);
         PrintFormat(SUB_TAG + "END mode=%s rows=%d checks=%d failures=%d acquired=%d kept=%d released=%d acks=%d rejected_acks=%d",
                     SUB_MODE_NAME, g_rows_emitted, g_checks, g_failures,
                     g_claims_acquired, g_kept, g_released, g_acks, g_rejected_acks);
         return;
      }
   }
#ifdef SEAM_NEGATIVE
   NativeBinding ordinary;
   SubSample sample;
   Print(ordinary.TestSeamDeliver(sample,true));
#endif
#ifdef RESTART_B
   RestartCase(false);
#else
   RunRegressionSuite();
   if(SUB_CAPTURE_90==1 || SUB_MUTANT==7)
   {
      CheckFreshness(1500);
      CheckFreshness(1499);
      RestartCase(true);
   }
#endif
   PrintFormat(SUB_TAG + "END mode=%s rows=%d checks=%d failures=%d acquired=%d kept=%d released=%d acks=%d rejected_acks=%d",
               SUB_MODE_NAME, g_rows_emitted, g_checks, g_failures,
               g_claims_acquired, g_kept, g_released, g_acks, g_rejected_acks);
}

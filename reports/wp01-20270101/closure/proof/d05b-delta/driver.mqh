Binding e,r,peer;

// RED adapter reproduces the old unguarded interpretation of separate
// per-frame consumers. It exposes the same surface to the targeted cases.
int Eligible(const Observation &es[],int en,const Observation &rs[],int rn,
             bool connected,bool synchronized,bool causal,int epoch,const Proof &f,const Proof &g)
{
   if(en<1||rn<1)return 0;
   int direction=es[0].direction;
   for(int i=0;i<en;i++)if(!e.Consume(es[i])||es[i].direction!=direction)return 0;
   for(int i=0;i<rn;i++)if(!r.Consume(rs[i])||!rs[i].permission)return 0;
   return direction;
}

#include "cases.mqh"

bool Snapshot(Binding &b,Observation &samples[],string label)
{
   double raw[3],signal[3];
   for(int i=0;i<b.count;i++)
      if(!b.Read(i,samples[i],raw[i],signal[i]))return false;
   for(int i=0;i<b.count;i++)
   {
      Observation o=samples[i];
      ENUM_TIMEFRAMES tf=b.Frame(i);
      PrintFormat(TAG+"SAMPLE %s g=%d tf=%d open=%I64d close=%I64d cutoff=%I64d main=%.16g signal=%.16g dir=%d perm=%d history_first=%I64d bars=%d shift=%d",
         label,o.generation,(int)tf,(long)o.source,(long)o.close,(long)o.at,raw[i],signal[i],o.direction,o.permission,
         SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE),BarsCalculated(b.handles[i]),iBarShift(_Symbol,tf,o.source,true));
   }
   return true;
}

int stage=0,attempts=0;
void Finish()
{
   e.Drop();r.Drop();peer.Drop();
   Check("R03","logical_ownership_balanced",owned==0&&created==released&&release_attempts+kept==released);
   PrintFormat(TAG+"END failures=%d stage=%d attempts_release=%d acks=%d rejects=%d kept=%d created=%d released=%d owned=%d",
      failures,stage,release_attempts,api_ok,api_fail,kept,created,released,owned);
   stage=99;ExpertRemove();
}

int OnInit()
{
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO)return INIT_FAILED;
   tester=(bool)MQLInfoInteger(MQL_TESTER);
   PrintFormat(TAG+"INIT build=%d tester=%d proof_only=1",(int)TerminalInfoInteger(TERMINAL_BUILD),tester);
   e.Reset(0);r.Reset(1);peer.Reset(2);
   if(!e.Configure(RSI,3,14,PERIOD_M15)||!r.Configure(ADX,3,14,PERIOD_M15))return INIT_FAILED;
   if(!tester&&!EventSetTimer(1))return INIT_FAILED;
   return INIT_SUCCEEDED;
}

void Step()
{
   if(stage==99||(tester&&TimeCurrent()<=cutoff))return;
   if(++attempts>26){Check("PROOF","timeout",false);Finish();return;}
   Observation es[3],rs[3],ps[3];
   if(stage==0)
   {
      if(!Snapshot(e,es,"rsi14")||!Snapshot(r,rs,"adx14"))return;
      TestEligibility(es,rs);
      int generation=r.generation,handle=r.handles[0];
      TestIdentity(es[0]);
      Check("R03","r1_unchanged_after_e1_rebind",r.generation==generation&&r.handles[0]==handle&&r.Consume(rs[0]));
      Check("R05","rsi_and_adx_native_three_frames",es[2].complete&&rs[2].complete);
      Check("R03","create_independent_same_binding",e.Configure(MACD,1,14,PERIOD_M15)&&peer.Configure(MACD,1,14,PERIOD_M15));
      stage=1;
      return;
   }
   if(!Snapshot(peer,ps,"peer_before"))return;
   PrintFormat(TAG+"SHARED native_equal=%d first=%d peer=%d",e.handles[0]==peer.handles[0],e.handles[0],peer.handles[0]);
   if(e.handles[0]!=peer.handles[0])
   {
      e.Drop();
      e.handles[0]=peer.handles[0];
      created++;owned++;
      Print(TAG+"SHARED injected_existing_native_alias=1");
   }
   TestShared(ps[0]);
   stage=2;Finish();
}

void OnTick(){if(tester)Step();}
void OnTimer(){Step();}
void OnDeinit(const int reason){EventKillTimer();e.Drop();r.Drop();peer.Drop();}

#property strict
#define TAG "D05DeltaRed2|"
#define STALE_MUTANT false
#define RED false
enum Provider { MACD=0, RSI=1, ADX=2 };
const datetime cutoff=D'2026.12.16 10:16';
const ENUM_TIMEFRAMES frames[3]={PERIOD_M1,PERIOD_M5,PERIOD_M15};
struct Proof { int epoch,generation; long quote,attested_quote; bool verified; };
bool Gate(bool connected,bool synchronized,bool causal,int epoch,int gen,const Proof &p)
{
   if(RED)return connected && synchronized && causal;
   return connected && synchronized && causal && p.verified && p.epoch==epoch
      && p.generation==gen && p.quote>0 && p.quote==p.attested_quote;
}
struct Observation
{
   int slot, provider, generation, frame, count, direction;
   bool complete, permission;
   ENUM_TIMEFRAMES tf;
   string key;
   datetime source, close, at;
};
int release_attempts=0,kept=0;
int failures=0,owned=0,peak=0,created=0,released=0,api_ok=0,api_fail=0;
ulong read_us=0, bind_us=0;
int reads=0, binds=0;
int mem_start=0;
bool tester=false;
void Check(string id,string label,bool ok)
{
   if(!ok)failures++;
   PrintFormat(TAG+"CHECK %s %s ok=%d",id,label,ok);
}
bool Finite(double x){return MathIsValidNumber(x) && x!=EMPTY_VALUE;}
bool BufferValid(int p,int n,double x)
{
   return n==1 && Finite(x) && (p==MACD || (x>=0 && x<=100));
}
int Side(double a,double b){return a>b?1:(a<b?-1:0);}
bool Permit(double x){return x>25.0;}
int DirectionalAnd(int n,int a,int b,int c)
{
   return ((n<2||a==b) && (n<3||a==c))?a:0;
}
void Release(int h)
{
   release_attempts++;
   if(IndicatorRelease(h))api_ok++;else api_fail++;
   --owned;++released;
}
class Binding
{
public:
   int slot,provider,count,generation,handles[3];
   bool valid;
   int period;
   ENUM_TIMEFRAMES last_tf;
   ENUM_TIMEFRAMES Frame(int i){return i==2?last_tf:frames[i];}
   string Key(){return StringFormat("%d|native-builtin-v1|%s|int:%d|last:%d",provider,_Symbol,period,(int)last_tf);}
   bool Configure(int p,int n,int requested,ENUM_TIMEFRAMES last,int fail_index=-1)
   {
      period=requested;last_tf=last;
      return Bind(p,n,fail_index);
   }
   void Reset(int s)
   {
      slot=s;provider=-1;count=0;generation=0;valid=false;
      for(int i=0;i<3;i++)handles[i]=INVALID_HANDLE;
   }
   void Drop()
   {
      valid=false;provider=-1;count=0;
      for(int i=0;i<3;i++)
      {
         int id=handles[i];handles[i]=INVALID_HANDLE;
         if(id!=INVALID_HANDLE)Release(id);
      }
   }
   bool Bind(int p,int n,int fail_index=-1)
   {
      if(valid && provider==p && count==n && fail_index<0)return true;
      ulong start=GetMicrosecondCount();
      generation++;Drop();
      if(n<1||n>3||(slot==0&&p!=MACD&&p!=RSI)||(slot==1&&p!=ADX)||(slot==2&&p!=MACD))return false;
      int pending[3]={INVALID_HANDLE,INVALID_HANDLE,INVALID_HANDLE};
      bool complete=true;
      for(int i=0;i<n;i++)
      {
         if(i==fail_index){complete=false;break;}
         if(p==MACD)pending[i]=iMACD(_Symbol,Frame(i),12,26,9,PRICE_CLOSE);
         if(p==RSI)pending[i]=iRSI(_Symbol,Frame(i),period,PRICE_CLOSE);
         if(p==ADX)pending[i]=iADX(_Symbol,Frame(i),period);
         if(pending[i]==INVALID_HANDLE){complete=false;break;}
         owned++;created++;if(owned>peak)peak=owned;
      }
      if(complete)
      {
         for(int i=0;i<n;i++)handles[i]=pending[i];
         provider=p;count=n;valid=true;
      }
      else for(int i=0;i<n;i++)if(pending[i]!=INVALID_HANDLE)Release(pending[i]);
      bind_us+=GetMicrosecondCount()-start;binds++;
      PrintFormat(TAG+"BIND slot=%d requested=%d active=%d count=%d g=%d valid=%d owned=%d",
         slot,p,provider,count,generation,valid,owned);
      return valid;
   }
   bool Consume(const Observation &o)
   {
      return valid && o.complete && o.slot==slot && o.provider==provider
         && (STALE_MUTANT||o.generation==generation) && o.count==count
         && o.frame>=0 && o.frame<count && o.at==cutoff && o.source>0 && o.close<=o.at;
   }
   bool Read(int i,Observation &out,double &main,double &signal)
   {
      out.complete=false;
      if(!valid||i<0||i>=count)return false;
      ulong start=GetMicrosecondCount();
      int g=generation,h=handles[i],p=provider;
      ENUM_TIMEFRAMES tf=Frame(i);
      MqlRates rates[];
      CopyRates(_Symbol,tf,0,37,rates);
      if(!SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
      int shift=iBarShift(_Symbol,tf,cutoff-1,false);
      if(shift<0)return false;
      datetime source=iTime(_Symbol,tf,shift);
      int seconds=PeriodSeconds(tf);
      if(source>0 && source+seconds>cutoff)source=iTime(_Symbol,tf,++shift);
      datetime first=(datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE);
      int warmup=p==MACD?35:p==ADX?2*period:period+1;
      int bars=BarsCalculated(h);
      if(source<=0||source+seconds>cutoff||shift<1||bars-shift<warmup||first<=0)return false;
      double a[1]={EMPTY_VALUE},b[1]={EMPTY_VALUE};
      int copied=CopyBuffer(h,0,shift,1,a);
      if(!BufferValid(p,copied,a[0]))return false;
      if(p==MACD)
      {
         copied=CopyBuffer(h,1,shift,1,b);
         if(!BufferValid(p,copied,b[0]))return false;
      }
      if(!valid || generation!=g || iTime(_Symbol,tf,shift)!=source
         || (datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE)!=first
         || !SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
      out.tf=tf;out.key=Key();out.slot=slot;out.provider=p;out.generation=g;out.frame=i;out.count=count;
      out.source=source;out.close=source+seconds;out.at=cutoff;
      out.direction=p==ADX?0:Side(a[0],p==RSI?50.0:b[0]);
      out.permission=p==ADX&&Permit(a[0]);out.complete=true;
      main=a[0];signal=p==MACD?b[0]:0;
      read_us+=GetMicrosecondCount()-start;reads++;
      return true;
   }
};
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

// Bounded assertions for the existing native D05-B fixture.
void CopyObservations(const Observation &source[],Observation &target[])
{
   for(int i=0;i<ArraySize(source);i++)target[i]=source[i];
}

void TestEligibility(Observation &es[],Observation &rs[])
{
   // Native values are logged by Snapshot. Only the state transforms below
   // are injected, so the truth table does not depend on market direction.
   Proof f;
   f.verified=false;f.epoch=2;f.generation=e.generation;
   f.quote=f.attested_quote=(long)cutoff*1000;
   Proof g=f;g.generation=r.generation;
   Check("R02","native_without_attestation",Eligible(es,3,rs,3,true,true,true,2,f,g)==0);
   for(int i=0;i<3;i++){es[i].direction=1;rs[i].permission=true;}
   Check("R02","controlled_unattested_positive_inputs",Eligible(es,3,rs,3,true,true,true,2,f,g)==0);
   f.verified=true;g.verified=true;
   Check("R04","unanimous_buy_permission_all_three",Eligible(es,3,rs,3,true,true,true,2,f,g)==1);
   Check("R02","disconnect",Eligible(es,3,rs,3,false,true,true,2,f,g)==0);
   Check("R02","unsynchronized",Eligible(es,3,rs,3,true,false,true,2,f,g)==0);
   Check("R02","causal_data_required",Eligible(es,3,rs,3,true,true,false,2,f,g)==0);
   Check("R02","old_epoch",Eligible(es,3,rs,3,true,true,true,3,f,g)==0);
   Proof wrong=f;
   wrong.generation--;
   Check("R02","old_generation",Eligible(es,3,rs,3,true,true,true,2,wrong,g)==0);
   wrong=f;wrong.attested_quote--;
   Check("R02","wrong_attested_quote",Eligible(es,3,rs,3,true,true,true,2,wrong,g)==0);
   Check("R04","missing_directional_frame",Eligible(es,2,rs,3,true,true,true,2,f,g)==0);
   Check("R04","missing_permission_frame",Eligible(es,3,rs,2,true,true,true,2,f,g)==0);
   Observation altered[3];CopyObservations(es,altered);
   altered[2]=es[1];
   Check("R04","duplicate_frame",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].tf=PERIOD_M30;
   Check("R01","wrong_tf_identity",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].key+=":wrong";
   Check("R01","wrong_typed_identity",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].generation--;
   Check("R01","old_observation_generation",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].at--;
   Check("R04","mixed_cutoff",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].source-=PeriodSeconds(altered[2].tf);altered[2].close-=PeriodSeconds(altered[2].tf);
   Check("R06","prior_bar_gap",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].direction=0;
   Check("R04","direction_none",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2].direction=-1;
   Check("R04","direction_disagreement",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   for(int i=0;i<3;i++)es[i].direction=-1;
   rs[2].permission=false;
   Check("R04","r1_blocks",Eligible(es,3,rs,3,true,true,true,2,f,g)==0);
   rs[2].permission=true;rs[2].complete=false;
   Check("R04","r1_unvalidated_recovery_blocks",Eligible(es,3,rs,3,true,true,true,2,f,g)==0);
   rs[2].complete=true;
   Check("R04","unanimous_sell_r1_revalidated",Eligible(es,3,rs,3,true,true,true,2,f,g)==-1);
}

void TestIdentity(const Observation &old)
{
   int generation=e.generation;
   int first=e.handles[0];
   Check("R01","identical_config_noop",e.Configure(RSI,3,14,PERIOD_M15)&&e.generation==generation&&e.handles[0]==first);
   Check("R01","period_only_rebind",e.Configure(RSI,3,21,PERIOD_M15)&&e.generation==generation+1&&!e.Consume(old));
   generation=e.generation;
   Check("R01","tf_only_rebind",e.Configure(RSI,3,21,PERIOD_M30)&&e.generation==generation+1&&!e.Consume(old));
   Check("R01","restored_but_old_observation_rejected",e.Configure(RSI,3,14,PERIOD_M15)&&!e.Consume(old));
}

void TestShared(const Observation &peer_before)
{
   int generation=peer.generation,h=peer.handles[0];
   int api_before=release_attempts;
   e.Drop();
   Check("R03","drop_keeps_peer_alias",release_attempts==api_before&&peer.handles[0]==h);
   Check("R03","forced_tf2_rollback",!e.Configure(MACD,2,14,PERIOD_M15,1)&&!e.valid&&e.handles[0]==INVALID_HANDLE);
   Check("R03","rollback_keeps_peer_alias",release_attempts==api_before&&peer.handles[0]==h);
   Observation after;double raw,signal;
   bool read=peer.Read(0,after,raw,signal);
   Check("R03","peer_reads_after_drop_and_rollback",read&&peer.Consume(after)&&peer.generation==generation
      && after.source==peer_before.source&&after.direction==peer_before.direction);
}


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

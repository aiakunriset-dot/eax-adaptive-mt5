#property strict
#define TAG "D05BReady|"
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
   datetime source, close, at;
};
int failures=0,owned=0,peak=0,created=0,released=0,api_ok=0,api_fail=0;
ulong read_us=0, bind_us=0;
int reads=0, binds=0;
int readiness_logs=0;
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
   if(IndicatorRelease(h))api_ok++;else api_fail++;
   --owned;++released;
}
class Binding
{
public:
   int slot,provider,count,generation,handles[3];
   bool valid;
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
      if(n<1||n>3||(slot==0&&p!=MACD&&p!=RSI)||(slot==1&&p!=ADX))return false;
      int pending[3]={INVALID_HANDLE,INVALID_HANDLE,INVALID_HANDLE};
      bool complete=true;
      for(int i=0;i<n;i++)
      {
         if(i==fail_index){complete=false;break;}
         if(p==MACD)pending[i]=iMACD(_Symbol,frames[i],12,26,9,PRICE_CLOSE);
         if(p==RSI)pending[i]=iRSI(_Symbol,frames[i],14,PRICE_CLOSE);
         if(p==ADX)pending[i]=iADX(_Symbol,frames[i],14);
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
      ENUM_TIMEFRAMES tf=frames[i];
      MqlRates rates[];
      CopyRates(_Symbol,tf,0,37,rates);
      if(!SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
      int shift=iBarShift(_Symbol,tf,cutoff-1,false);
      if(shift<0)return false;
      datetime source=iTime(_Symbol,tf,shift);
      int seconds=PeriodSeconds(tf);
      if(source>0 && source+seconds>cutoff)source=iTime(_Symbol,tf,++shift);
      datetime first=(datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE);
      int warmup=p==MACD?35:p==ADX?28:15;
      if(source<=0||source+seconds>cutoff||shift<1||first<=0)return false;
      double a[1]={EMPTY_VALUE},b[1]={EMPTY_VALUE};
      // Requesting the buffer can trigger lazy calculation after a tester rebind.
      ResetLastError();
      int copied=CopyBuffer(h,0,shift,1,a);
      int err=GetLastError(),bars=BarsCalculated(h);
      if(!BufferValid(p,copied,a[0])||bars-shift<warmup)
      {
         if(readiness_logs<6)
         {
            readiness_logs++;
            PrintFormat(TAG+"WAIT slot=%d p=%d tf=%d shift=%d copied=%d bars=%d error=%d",
               slot,p,(int)tf,shift,copied,bars,err);
         }
         return false;
      }
      if(p==MACD)
      {
         copied=CopyBuffer(h,1,shift,1,b);
         if(!BufferValid(p,copied,b[0]))return false;
      }
      if(!valid || generation!=g || iTime(_Symbol,tf,shift)!=source
         || (datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE)!=first
         || !SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
      out.slot=slot;out.provider=p;out.generation=g;out.frame=i;out.count=count;
      out.source=source;out.close=source+seconds;out.at=cutoff;
      out.direction=p==ADX?0:Side(a[0],p==RSI?50.0:b[0]);
      out.permission=p==ADX&&Permit(a[0]);out.complete=true;
      main=a[0];signal=p==MACD?b[0]:0;
      read_us+=GetMicrosecondCount()-start;reads++;
      return true;
   }
};
Binding e,r;
Observation macd_original,adx_original,restored;
int adx_handles[3], e_handles[3];
int stage=0,attempts=0;
void Finish()
{
   e.Drop();r.Drop();
   Check("N11","logical_handle_balance",owned==0&&created==released&&api_ok+api_fail==released);
   if(!tester)Check("N11","chart_release_acks",api_fail==0);
   PrintFormat(TAG+"RESOURCE created=%d released=%d peak=%d remaining=%d acks=%d rejects=%d binds=%d bind_us=%I64u reads=%d read_us=%I64u mql_mb_start=%d mql_mb_end=%d",
      created,released,peak,owned,api_ok,api_fail,binds,bind_us,reads,read_us,mem_start,MQLInfoInteger(MQL_MEMORY_USED));
   PrintFormat(TAG+"END failures=%d stage=%d",failures,stage);
   stage=99;ExpertRemove();
}
bool Capture(Binding &b,string label,Observation &first)
{
   Observation samples[3];
   double raw[3],signal[3];
   if(!b.valid)return false;
   for(int i=0;i<b.count;i++)if(!b.Read(i,samples[i],raw[i],signal[i]))return false;
   first=samples[0];
   int dirs[3]={0,0,0};
   bool pass=true,consumed=true;
   for(int i=0;i<b.count;i++)
   {
      Observation s=samples[i];
      consumed=consumed&&b.Consume(s);dirs[i]=s.direction;pass=pass&&s.permission;
      PrintFormat(TAG+"SAMPLE %s slot=%d provider=%d g=%d tf=%d open=%I64d close=%I64d cutoff=%I64d main=%.16g signal=%.16g dir=%d perm=%d",
         label,s.slot,s.provider,s.generation,(int)frames[i],(long)s.source,(long)s.close,(long)s.at,raw[i],signal[i],s.direction,s.permission);
   }
   Check("N04",label+"_consumer",consumed);
   PrintFormat(TAG+"AGG %s n=%d dir=%d permit=%d",label,b.count,DirectionalAnd(b.count,dirs[0],dirs[1],dirs[2]),pass);
   return true;
}
bool SameHandles(Binding &b,const int &ids[])
{
   for(int i=0;i<3;i++)if(b.handles[i]!=ids[i])return false;
   return true;
}
int OnInit()
{
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO)return INIT_FAILED;
   tester=(bool)MQLInfoInteger(MQL_TESTER);
   PrintFormat(TAG+"INIT build=%d tester=%d",(int)TerminalInfoInteger(TERMINAL_BUILD),tester);
   mem_start=MQLInfoInteger(MQL_MEMORY_USED);
   e.Reset(0);r.Reset(1);
   Check("N02","rsi_boundary",Side(49,50)==-1&&Side(50,50)==0&&Side(51,50)==1);
   Check("N03","adx_boundary",!Permit(24)&&!Permit(25)&&Permit(26));
   Check("N08","short_empty_invalid",!BufferValid(RSI,0,50)&&!BufferValid(RSI,1,EMPTY_VALUE)
      && !BufferValid(ADX,1,101)&&!BufferValid(RSI,1,-1));
   Check("N09","unanimity",DirectionalAnd(3,1,1,1)==1&&DirectionalAnd(3,1,-1,1)==0&&DirectionalAnd(1,-1,0,0)==-1);
   Proof p;p.verified=false;p.epoch=1;p.generation=1;p.quote=1000;p.attested_quote=1000;
   Check("N12","freshness_unverified_blocks",!Gate(true,true,true,1,1,p));
   if(!e.Bind(MACD,3)||!r.Bind(ADX,3))return INIT_FAILED;
   Check("N01","native_reference_start",e.provider==MACD&&e.generation==1);
   for(int i=0;i<3;i++)adx_handles[i]=r.handles[i];
   if(!tester && !EventSetTimer(1))return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void Step()
{
   if(stage==99 || (tester && TimeCurrent()<=cutoff))return;
   if(++attempts>30){Check("N09","timeout",false);Finish();return;}
   if(stage==0)
   {
      if(!Capture(e,"macd_initial",macd_original)||!Capture(r,"adx_initial",adx_original))return;
      Observation wrong=macd_original;wrong.at--;
      Check("N04","wrong_slot_cutoff_block",!r.Consume(macd_original)&&!e.Consume(wrong));
      Check("N05","switch_rsi",e.Bind(RSI,2)&&e.generation==2&&!e.Consume(macd_original));
      Check("N06","r_unchanged_after_rsi",r.generation==1&&r.Consume(adx_original)&&SameHandles(r,adx_handles));
      stage=1;return;
   }
   if(stage==1)
   {
      Observation obs;
      if(!Capture(e,"rsi",obs))return;
      Check("N02","rsi_native",obs.provider==RSI&&e.Consume(obs));
      Check("N05","switch_macd",e.Bind(MACD,3)&&e.generation==3);
      Check("N05","same_provider_old_generation_block",!e.Consume(macd_original));
      Check("N06","r_unchanged_after_macd",r.generation==1&&r.Consume(adx_original)&&SameHandles(r,adx_handles));
      stage=2;return;
   }
   if(stage==2)
   {
      Observation obs;
      if(!Capture(e,"macd_restored",restored)||!Capture(r,"adx_preserved",obs))return;
      Check("N03","adx_native",obs.provider==ADX&&r.Consume(obs));
      for(int i=0;i<3;i++)e_handles[i]=e.handles[i];
      int prior_create=created;
      Check("N08","tmp_tf2_rollback",!r.Bind(ADX,3,1)&&r.generation==2&&!r.valid&&owned==3
            && created==prior_create+1&&!r.Consume(adx_original));
      Check("N07","e_unchanged_after_r_fail",e.generation==3&&e.Consume(restored)&&SameHandles(e,e_handles));
      Check("N07","r_recover_one",r.Bind(ADX,1)&&r.generation==3&&!r.Consume(adx_original));
      stage=3;return;
   }
   if(stage==3)
   {
      Observation obs;
      if(!Capture(r,"adx_recovered",obs))return;
      Check("N07","e_unchanged_after_r_recover",e.generation==3&&e.Consume(restored)&&SameHandles(e,e_handles));
      Check("N09","native_cardinality",obs.count==1&&restored.count==3);
      Finish();
   }
}
void OnTick(){if(tester)Step();}
void OnTimer(){Step();}
void OnDeinit(const int reason){EventKillTimer();e.Drop();r.Drop();}

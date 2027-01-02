#property strict
#define TAG "D05Reference|"
#define RED false
#define INVALID_DIRECTION 2
// Technical fixture values only.
input int Fast=12, Slow=26, Signal=9, ActiveTF=3;
input ENUM_TIMEFRAMES TF1=PERIOD_M1, TF2=PERIOD_M5, TF3=PERIOD_M15;
input ENUM_APPLIED_PRICE Price=PRICE_CLOSE;
const datetime cutoff=D'2026.12.16 10:16';
const datetime later=D'2026.12.16 10:46';
int failures=0, generation=0, active=0, fast_live=0, handles[3];
ENUM_TIMEFRAMES frames[3];
bool valid=false;
struct Observation {
   int generation,shift,bars,direction;
   ENUM_TIMEFRAMES tf;
   datetime open,close,cutoff,first;
   double main,signal;
};
struct Proof { int epoch,generation; long quote,attested_quote; bool verified; };

bool Gate(bool connected,bool synchronized,bool causal,int epoch,int gen,const Proof &p)
{
   if(RED)return connected && synchronized && causal;
   return connected && synchronized && causal && p.verified && p.epoch==epoch
      && p.generation==gen && p.quote>0 && p.quote==p.attested_quote;
}
bool Causal(long quote,double bid,double ask,datetime end,long evaluation)
{
   return end>0 && quote>=(long)end*1000 && quote<=evaluation
      && MathIsValidNumber(bid) && MathIsValidNumber(ask) && bid>0 && ask>=bid;
}
bool Warm(int bars,int shift,int need) {return shift>=1 && bars>=shift && bars-shift>=need;}
bool Usable(int main_count,int signal_count,double main,double signal)
{
   return main_count==1 && signal_count==1 && MathIsValidNumber(main)
      && MathIsValidNumber(signal) && main!=EMPTY_VALUE && signal!=EMPTY_VALUE;
}
int Side(double a,double b){return a>b?1:(a<b?-1:0);}
int And(int count,int a,int b,int c)
{
   if(count<1 || count>3 || a==INVALID_DIRECTION || (count>1 && b==INVALID_DIRECTION)
      || (count>2 && c==INVALID_DIRECTION))return INVALID_DIRECTION;
   return ((count<2 || a==b) && (count<3 || a==c))?a:0;
}
void Drop()
{
   valid=false;
   for(int i=0;i<3;i++){if(handles[i]!=INVALID_HANDLE)IndicatorRelease(handles[i]);handles[i]=INVALID_HANDLE;}
}
bool Bind(int count,int fast)
{
   if(valid && active==count && fast_live==fast)return true;
   ++generation;Drop();active=0;
   if(count<1 || count>3 || fast<=0 || Slow<=fast || Signal<=0 || Slow>INT_MAX-Signal)return false;
   int temp[3]={INVALID_HANDLE,INVALID_HANDLE,INVALID_HANDLE};
   for(int i=0;i<count;i++)
   {
      if(frames[i]==PERIOD_CURRENT || PeriodSeconds(frames[i])<=0)break;
      bool duplicate=false;
      for(int k=0;k<i;k++)if(frames[k]==frames[i])duplicate=true;
      if(duplicate)break;
      temp[i]=iMACD(_Symbol,frames[i],fast,Slow,Signal,Price);
      if(temp[i]==INVALID_HANDLE)break;
   }
   for(int i=0;i<count;i++)if(temp[i]==INVALID_HANDLE)
   {
      for(int k=0;k<count;k++)if(temp[k]!=INVALID_HANDLE)IndicatorRelease(temp[k]);
      return false;
   }
   for(int i=0;i<count;i++)handles[i]=temp[i];
   fast_live=fast;active=count;valid=true;
   PrintFormat(TAG+"BIND count=%d fast=%d generation=%d",active,fast_live,generation);
   return true;
}
bool Read(int frame,datetime at,Observation &out)
{
   out.direction=INVALID_DIRECTION;
   if(!valid || frame<0 || frame>=active || at<=0)return false;
   int g=generation,h=handles[frame];
   ENUM_TIMEFRAMES tf=frames[frame];
   int seconds=PeriodSeconds(tf);
   MqlRates warmup[];
   CopyRates(_Symbol,tf,0,Slow+Signal+2,warmup);
   if(!SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
   int shift=iBarShift(_Symbol,tf,at-1,false);
   if(shift<0)return false;
   datetime t=iTime(_Symbol,tf,shift);
   if(t>0 && t+seconds>at)t=iTime(_Symbol,tf,++shift);
   datetime first=(datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE);
   int bars=BarsCalculated(h);
   if(!Warm(bars,shift,Slow+Signal) || t<=0 || first<=0 || t+seconds>at)return false;
   double m[1]={EMPTY_VALUE},s[1]={EMPTY_VALUE};
   int cm=CopyBuffer(h,0,shift,1,m),cs=CopyBuffer(h,1,shift,1,s);
   if(!Usable(cm,cs,m[0],s[0]) || !valid || g!=generation || iTime(_Symbol,tf,shift)!=t
      || (datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE)!=first
      || !SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
   out.generation=g;out.shift=shift;out.bars=bars;out.tf=tf;out.open=t;out.close=t+seconds;
   out.cutoff=at;out.first=first;out.main=m[0];out.signal=s[0];out.direction=Side(m[0],s[0]);
   return true;
}
bool Consume(const Observation &o,int frame,datetime at)
{
   return valid && o.generation==generation && frame>=0 && frame<active && o.tf==frames[frame]
      && o.direction!=INVALID_DIRECTION && o.cutoff==at && o.open>0 && o.close<=at;
}
void Case(string name,bool actual,bool want,bool print=true)
{
   if(actual!=want) failures++;
   if(print || actual!=want) PrintFormat(TAG+"CHECK %s got=%d expected=%d",name,actual,want);
}
void FreshCases()
{
   // Synthetic arrival evidence. Units are ms in one fixture clock domain.
   Proof p; p.epoch=1;p.generation=7;p.quote=1000;p.attested_quote=1000;p.verified=true;
   Case("certified",Gate(true,true,true,1,7,p),true);
   Case("same_tick_certified",Gate(true,true,true,1,7,p),true);
   p.verified=false;
   Case("frozen",Gate(true,true,true,1,7,p),false);
   p.quote=1100;
   Case("delayed_advances",Gate(true,true,true,1,7,p),false);
   p.verified=true;
   Case("backlog_wrong_attested_tick",Gate(true,true,true,1,7,p),false);
   Case("disconnect",Gate(false,true,true,1,7,p),false);
   p.quote=1000;
   Case("disconnect_with_prior_valid_proof",Gate(false,true,true,1,7,p),false);
   Case("reconnect_reject_old_epoch",Gate(true,true,true,2,7,p),false);
   p.epoch=2;p.quote=1200;p.attested_quote=1200;
   Case("reconnect_certified",Gate(true,true,true,2,7,p),true);
   Case("reinit_reject_old_epoch",Gate(true,true,true,3,7,p),false);
   p.epoch=3;
   Case("reinit_certified",Gate(true,true,true,3,7,p),true);
   Case("reload_reject_old_generation",Gate(true,true,true,3,8,p),false);
   Case("not_synchronized",Gate(true,false,true,3,7,p),false);
   Case("noncausal",Gate(true,true,false,3,7,p),false);
   Case("quote_at_close",Causal(1000,1.0,1.1,1,1000),true);
   Case("quote_before_close",Causal(999,1.0,1.1,1,1000),false);
   Case("quote_from_future",Causal(1001,1.0,1.1,1,1000),false);
   Case("crossed_quote",Causal(1000,1.1,1.0,1,1000),false);
   Case("zero_bid",Causal(1000,0.0,1.0,1,1000),false);
   Case("warmup_boundary",Warm(40,1,40),false);
   Case("warmup_exact",Warm(41,1,40),true);
   Case("short_copy",Usable(0,1,0,0),false);
   Case("empty_buffer",Usable(1,1,EMPTY_VALUE,0),false);
   Case("valid_equal_none",Usable(1,1,0,0)&&Side(0,0)==0,true);
   Case("valid_buy",Side(1,0)==1,true);
   Case("valid_sell",Side(0,1)==-1,true);
   Case("mtf_buy",And(3,1,1,1)==1,true);
   Case("mtf_sell",And(2,-1,-1,1)==-1,true);
   Case("mtf_disagree",And(2,1,-1,1)==0,true);
   Case("mtf_none",And(3,1,1,0)==0,true);
   Case("mtf_invalid",And(3,1,1,INVALID_DIRECTION)==INVALID_DIRECTION,true);
}
void Emit(string tag,int n,const Observation &o)
{
   PrintFormat(TAG+"SAMPLE %s frame=%d tf=%d open=%I64d close=%I64d cutoff=%I64d shift=%d history_first=%I64d bars=%d main=%.16g signal=%.16g dir=%d gen=%d",
     tag,n,(int)o.tf,(long)o.open,(long)o.close,(long)o.cutoff,o.shift,(long)o.first,o.bars,o.main,o.signal,o.direction,o.generation);
}
bool Equal(const Observation &a,const Observation &b)
{
   return a.open==b.open && a.close==b.close && a.tf==b.tf && a.direction==b.direction
      && MathAbs(a.main-b.main)<=1e-12 && MathAbs(a.signal-b.signal)<=1e-12;
}

Observation prefix[3];
int stage=0, attempts=0;
int OnInit()
{
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO)return INIT_FAILED;
   for(int i=0;i<3;i++)handles[i]=INVALID_HANDLE;
   frames[0]=TF1;frames[1]=TF2;frames[2]=TF3;
   PrintFormat(TAG+"INIT build=%d tester=%d",(int)TerminalInfoInteger(TERMINAL_BUILD),MQLInfoInteger(MQL_TESTER));
   FreshCases();
   if(!Bind(ActiveTF,Fast))return INIT_FAILED;
   if(!MQLInfoInteger(MQL_TESTER) && !EventSetTimer(1))return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void Finish()
{
   PrintFormat(TAG+"END failures=%d stage=%d",failures,stage);
   stage=99;ExpertRemove();
}
void Step()
{
   if(stage==99)return;
   bool tester=(bool)MQLInfoInteger(MQL_TESTER);
   datetime now=TimeCurrent();
   if(tester && (now<=cutoff || (stage==1 && now<later)))return;
   if(++attempts>25){Case("native_timeout",false,true);Finish();return;}
   if(stage==0)
   {
      for(int i=0;i<active;i++)if(!Read(i,cutoff,prefix[i]))return;
      int dirs[3]={0,0,0}; datetime newest=0;
      for(int i=0;i<active;i++)
      {
         Case("closed_consumable",Consume(prefix[i],i,cutoff),true);
         Emit("initial",i,prefix[i]);dirs[i]=prefix[i].direction;
         if(prefix[i].close>newest)newest=prefix[i].close;
      }
      PrintFormat(TAG+"AND count=%d direction=%d",active,And(active,dirs[0],dirs[1],dirs[2]));
      MqlTick tick={};
      bool got=SymbolInfoTick(_Symbol,tick);
      bool connected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED), sync=SymbolIsSynchronized(_Symbol);
      long eval=(long)TimeTradeServer()*1000;
      Proof p; p.epoch=1;p.generation=generation;p.quote=tick.time_msc;p.attested_quote=0;p.verified=false;
      bool causal=got && Causal(tick.time_msc,tick.bid,tick.ask,newest,eval);
      bool verdict=Gate(connected,sync,causal,1,generation,p);
      PrintFormat(TAG+"CLOCK tester=%d now=%I64d estimated_server=%I64d quote=%I64d connected=%d sync=%d causal=%d attested=0 gate=%d",
         tester,(long)now,eval,tick.time_msc,connected,sync,causal,verdict);
      Case("operational_unattested_blocks",verdict,false);
      stage=1;return;
   }
   if(stage==1)
   {
      Observation reread[3];
      for(int i=0;i<active;i++)if(!Read(i,cutoff,reread[i]))return;
      for(int i=0;i<active;i++)
      {
         Emit("reread",i,reread[i]);
         Case("repaint_same_closed_value",Equal(prefix[i],reread[i]),true);
      }
      int g=generation;
      Case("identical_reload",Bind(ActiveTF,Fast) && generation==g,true);
      Case("invalid_reload",!Bind(0,Fast) && !valid && generation==g+1 && !Consume(prefix[0],0,cutoff),true);
      Case("reload_one",Bind(1,Fast) && generation==g+2,true);
      stage=2;return;
   }
   if(stage==2)
   {
      Observation one;
      if(!Read(0,cutoff,one))return;
      Emit("one",0,one);
      Case("one_fresh_and_old_block",Consume(one,0,cutoff) && !Consume(prefix[0],0,cutoff),true);
      Case("reload_two",Bind(2,Fast),true);stage=3;return;
   }
   if(stage==3)
   {
      Observation a,b;
      if(!Read(0,cutoff,a) || !Read(1,cutoff,b))return;
      Emit("two",0,a);Emit("two",1,b);
      Case("two_fresh",Consume(a,0,cutoff) && Consume(b,1,cutoff),true);
      PrintFormat(TAG+"AND count=2 direction=%d",And(2,a.direction,b.direction,0));
      Finish();
   }
}
void OnTick(){if(MQLInfoInteger(MQL_TESTER))Step();}
void OnTimer(){Step();}
void OnDeinit(const int reason){EventKillTimer();Drop();}

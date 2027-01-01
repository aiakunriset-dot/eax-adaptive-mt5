#property strict
#property tester_indicator "EAX_D05C_20270101\\JackJill(bar)_MTF.ex5"
#define TAG "D05CDeltaProof|"
#define MODE 0
#define JACK_PATH "EAX_D05C_20270101\\JackJill(bar)_MTF"
#define JACK_ID "66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6"

enum Provider { MACD, JACK };
const datetime cutoff=D'2026.12.16 10:16:00';
const double tolerance=1e-10;
int failures=0,stage=0,steps=0,created=0,released=0,kept=0,acks=0,rejected=0,waits=0;
bool tester=false;

struct Sample
{
   bool complete;
   int generation, index, direction;
   ENUM_TIMEFRAMES tf;
   datetime open,close;
   double a,b;
   string identity;
};

bool DecisionFresh(bool connected,bool sync,bool causal,bool attested,
   int epoch,int evidence_epoch,long current_quote,long attested_quote)
{
   return connected&&sync&&causal&&attested&&epoch==evidence_epoch&&current_quote>0
      &&(MODE==2||current_quote==attested_quote);
}

bool NativeValue(double value){return MathIsValidNumber(value)&&value!=EMPTY_VALUE;}
bool WarmEnough(int bars,int shift,int minimum){return shift>=1&&bars-shift>=minimum;}
int Side(double value){return value>0.0?1:(value<0.0?-1:0);}

bool BufferDirection(Provider provider,double a,double b,int &direction)
{
   if(!NativeValue(a)||!NativeValue(b))return false;
   if(provider==MACD)
   {
      direction=a>b?1:(a<b?-1:0);
      return true;
   }
   if(provider!=JACK)return false;
   direction=Side(a);
   return b==direction;
}
int CreateJack(ENUM_TIMEFRAMES tf,double period,int rms)
{
   return iCustom(_Symbol,tf,JACK_PATH,PERIOD_CURRENT,PRICE_CLOSE,period,rms,false);
}
union DoubleBits { double value; ulong bits; };

bool PeerOwns(int slot,int handle);
void Release(int slot,int handle)
{
   released++;
   if(MODE!=6&&PeerOwns(slot,handle))
   {
      kept++;
      PrintFormat(TAG+"KEEP slot=%d handle=%d",slot,handle);
      return;
   }
   bool ack=IndicatorRelease(handle);
   if(ack)acks++;else rejected++;
   PrintFormat(TAG+"RELEASE slot=%d handle=%d ack=%d",slot,handle,ack);
}

class Binding
{
public:
   int slot,generation,handles[3],rms;
   ENUM_TIMEFRAMES frames[3];
   bool bound;
   Provider provider;
   string identity;
   datetime delivered[3];
   void Reset(int id)
   {
      slot=id;generation=0;bound=false;
      for(int i=0;i<3;i++){handles[i]=INVALID_HANDLE;delivered[i]=0;}
   }
   void Drop()
   {
      bound=false;
      identity="";
      for(int i=0;i<3;i++)
      {
         int handle=handles[i];handles[i]=INVALID_HANDLE;delivered[i]=0;
         if(handle!=INVALID_HANDLE)Release(slot,handle);
      }
   }
   bool Configure(Provider next,double period,int next_rms,ENUM_TIMEFRAMES last,int fault=-1)
   {
      bool valid=last!=PERIOD_M1&&last!=PERIOD_M5&&PeriodSeconds(last)>0
         &&(next==MACD||(next==JACK&&MathIsValidNumber(period)&&period>=2&&next_rms>=2));
      if(MODE!=1&&!valid)return false;
      DoubleBits p;p.value=period;
      string key=next==MACD?"native-iMACD|int:12|int:26|int:9|price:1":
         JACK_PATH+"|v1.02|"+JACK_ID+StringFormat("|enum:0|enum:1|double:%I64u|int:%d|bool:0|source-default-tail",p.bits,next_rms);
      key+=StringFormat("|symbol:%s|tf:1,5,%d",_Symbol,(int)last);
      if(bound&&identity==key&&fault<0)return true;
      generation++;
      Drop();
      if(!valid)return false;
      ENUM_TIMEFRAMES requested[3]={PERIOD_M1,PERIOD_M5,last};
      int pending[3]={INVALID_HANDLE,INVALID_HANDLE,INVALID_HANDLE};
      for(int i=0;i<3;i++)
      {
         if(i!=fault)
         {
            pending[i]=next==JACK?CreateJack(requested[i],period,next_rms):
               iMACD(_Symbol,requested[i],12,26,9,PRICE_CLOSE);
         }
         if(pending[i]==INVALID_HANDLE)
         {
            for(int j=0;j<i;j++)Release(slot,pending[j]);
            PrintFormat(TAG+"ABORT slot=%d g=%d failed_tf=%d",slot,generation,i);
            return false;
         }
         created++;
         PrintFormat(TAG+"HANDLE slot=%d provider=%d g=%d tf=%d id=%d",slot,next,generation,(int)requested[i],pending[i]);
      }
      for(int i=0;i<3;i++){handles[i]=pending[i];frames[i]=requested[i];}
      provider=next;identity=key;rms=next_rms;bound=true;
      return true;
   }
   bool Accept(const Sample &s)
   {
      if(!bound||!s.complete||s.index<0||s.index>=3
         ||s.tf!=frames[s.index]||s.identity!=identity||s.open<=0
         ||s.close!=s.open+PeriodSeconds(s.tf)||s.close>cutoff)return false;
      int expected_direction;
      if(!BufferDirection(provider,s.a,s.b,expected_direction)||s.direction!=expected_direction)return false;
      return (MODE==3||s.generation==generation)
         &&(MODE==5||s.close==(datetime)((long)cutoff/PeriodSeconds(s.tf)*PeriodSeconds(s.tf)));
   }
   bool Deliver(const Sample &s,bool fresh)
   {
      if(!fresh||!Accept(s)||s.direction==0||(MODE!=4&&delivered[s.index]==s.open))return false;
      delivered[s.index]=s.open;
      return true;
   }
   bool Read(int index,Sample &s,string label)
   {
      s.complete=false;
      if(!bound||index<0||index>=3)return false;
      int handle=handles[index],g=generation;
      ENUM_TIMEFRAMES tf=frames[index];
      int duration=PeriodSeconds(tf);
      MqlRates rates[];
      CopyRates(_Symbol,tf,0,3,rates);
      if(!SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
      datetime expected=(datetime)((long)cutoff/duration*duration-duration);
      int shift=iBarShift(_Symbol,tf,expected,true);
      if(shift<1||iTime(_Symbol,tf,shift)!=expected)return false;
      double a[1]={EMPTY_VALUE},b[1]={EMPTY_VALUE};
      ResetLastError();
      int copied_a=CopyBuffer(handle,provider==JACK?2:0,shift,1,a);
      int error_a=GetLastError();
      ResetLastError();
      int copied_b=CopyBuffer(handle,provider==JACK?3:1,shift,1,b);
      int error_b=GetLastError(),bars=BarsCalculated(handle);
      int warmup=provider==JACK?rms+1:35;
      if(copied_a!=1||copied_b!=1||!NativeValue(a[0])||!NativeValue(b[0])||!WarmEnough(bars,shift,warmup))
      {
         if(waits++<12)PrintFormat(TAG+"WAIT provider=%d tf=%d shift=%d a=%d err_a=%d b=%d err_b=%d bars=%d warmup=%d",
            provider,(int)tf,shift,copied_a,error_a,copied_b,error_b,bars,warmup);
         return false;
      }
      if(!bound||g!=generation||iTime(_Symbol,tf,shift)!=expected)return false;
      int direction;
      if(!BufferDirection(provider,a[0],b[0],direction))return false;
      s.generation=g;s.index=index;s.tf=tf;s.open=expected;s.close=expected+duration;
      s.a=a[0];s.b=b[0];s.direction=direction;s.identity=identity;s.complete=true;
      if(label!="")PrintFormat(TAG+"SAMPLE %s g=%d tf=%d open=%I64d close=%I64d cutoff=%I64d a=%.16g b=%.16g dir=%d first=%I64d bars=%d shift=%d now=%I64d",
         label,g,(int)tf,(long)s.open,(long)s.close,(long)cutoff,s.a,s.b,s.direction,
         SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE),bars,shift,(long)TimeCurrent());
      return Accept(s);
   }
};

Binding e,peer;
Sample native[3],prefix[3],late[3],before_failure;
bool PeerOwns(int slot,int handle)
{
   for(int i=0;i<3;i++)
      if((slot!=e.slot&&e.handles[i]==handle)||(slot!=peer.slot&&peer.handles[i]==handle))return true;
   return false;
}

void Check(string id,bool pass)
{
   if(!pass)failures++;
   PrintFormat(TAG+"CHECK %s ok=%d",id,pass);
}

void GuardCases(const Sample &s)
{
   Sample changed=s;
   changed.generation--;
   Check("stale_generation",!e.Accept(changed));
   changed=s;changed.tf=PERIOD_H1;
   Check("wrong_tf",!e.Accept(changed));
   changed=s;changed.identity+=":old";
   Check("wrong_identity",!e.Accept(changed));
   changed=s;changed.close-=PeriodSeconds(changed.tf);changed.open-=PeriodSeconds(changed.tf);
   Check("old_source_gap",!e.Accept(changed));
   changed=s;changed.close+=PeriodSeconds(changed.tf);changed.open+=PeriodSeconds(changed.tf);
   Check("forming_source",!e.Accept(changed));
   changed=s;changed.complete=false;
   Check("incomplete",!e.Accept(changed));
   changed=s;changed.a=EMPTY_VALUE;
   Check("empty_buffer",!e.Accept(changed));
   Check("freshness_positive_fixture",DecisionFresh(true,true,true,true,5,5,1000,1000));
   Check("freshness_unattested",!DecisionFresh(true,true,true,false,5,5,1000,1000));
   Check("freshness_advanced_quote",!DecisionFresh(true,true,true,true,5,5,1001,1000));
   Check("freshness_old_epoch",!DecisionFresh(true,true,true,true,5,4,1000,1000));
   Check("freshness_disconnected",!DecisionFresh(false,true,true,true,5,5,1000,1000));
   Check("freshness_unsync",!DecisionFresh(true,false,true,true,5,5,1000,1000));
   Check("freshness_noncausal",!DecisionFresh(true,true,false,true,5,5,1000,1000));
   bool fresh=DecisionFresh(true,true,true,true,5,5,1000,1000);
   bool changed_quote=DecisionFresh(true,true,true,true,5,5,1001,1000);
   Check("changed_quote_no_delivery",!e.Deliver(s,changed_quote));
   if(MODE!=2)
   {
      Check("first_signal",e.Deliver(s,fresh));
      Check("duplicate_signal",!e.Deliver(s,fresh));
   }
}

void InvalidStaticCases(const Sample &original)
{
   int generation=e.generation;
   int handle=e.handles[0];
   Check("invalid_period_preserved",!e.Configure(JACK,1.0,81,PERIOD_M15)
      &&e.generation==generation&&e.handles[0]==handle&&e.Accept(original));
   Check("invalid_rms_preserved",!e.Configure(JACK,20.0,1,PERIOD_M15)
      &&e.generation==generation&&e.handles[0]==handle&&e.Accept(original));
   Check("duplicate_tf_preserved",!e.Configure(JACK,20.0,81,PERIOD_M5)
      &&e.generation==generation&&e.handles[0]==handle&&e.Accept(original));
}


// Inputs below are fixture controls; identity, bar, generation and slot come from native Read.
Sample DirectionSample(const Sample &native_sample,int direction)
{
   Sample out=native_sample;
   out.direction=direction;
   out.a=(double)direction;
   out.b=e.provider==JACK?(double)direction:0.0;
   return out;
}

void RejectDirection(string label,const Sample &sample)
{
   datetime previous=e.delivered[sample.index];
   bool accepted=e.Accept(sample);
   bool delivered=e.Deliver(sample,true);
   Check(label,!accepted&&!delivered&&e.delivered[sample.index]==previous);
   // Isolate this negative control so a RED failure cannot mask the next scenario.
   e.delivered[sample.index]=previous;
}

void DirectionCases(string label,const Sample &buy_context,const Sample &sell_context)
{
   Sample buy=DirectionSample(buy_context,1);
   Sample sell=DirectionSample(sell_context,-1);
   Sample none=DirectionSample(buy_context,0);
   Check(label+"buy_accept",e.Accept(buy));
   Check(label+"sell_accept",e.Accept(sell));
   datetime previous=e.delivered[none.index];
   Check(label+"none_accept_no_delivery",e.Accept(none)&&!e.Deliver(none,true)&&e.delivered[none.index]==previous);
   Sample bad=buy;bad.direction=2;
   RejectDirection(label+"high_direction",bad);
   bad=sell;bad.direction=-2;
   RejectDirection(label+"low_direction",bad);
   bad=buy;bad.direction=-1;
   RejectDirection(label+"buy_mismatch",bad);
   bad=sell;bad.direction=1;
   RejectDirection(label+"sell_mismatch",bad);
   bad=none;bad.direction=1;
   RejectDirection(label+"none_mismatch",bad);
   bad=buy;bad.b=2.0;
   RejectDirection(label+"buffer_mismatch",bad);
   bad=buy;bad.a=EMPTY_VALUE;
   RejectDirection(label+"invalid_value",bad);
   bad=buy;bad.complete=false;
   RejectDirection(label+"incomplete",bad);
   bad=buy;bad.direction=2;
   previous=e.delivered[buy.index];
   bool invalid_delivered=e.Deliver(bad,true);
   bool state_preserved=e.delivered[buy.index]==previous;
   bool buy_delivered=e.Deliver(buy,true);
   bool duplicate=e.Deliver(buy,true);
   Check(label+"invalid_preserves_first_delivery",!invalid_delivered&&state_preserved&&buy_delivered&&!duplicate);
   Check(label+"sell_delivery",e.Deliver(sell,true)&&!e.Deliver(sell,true));
}

bool Snapshot(Binding &binding,Sample &out[],string label)
{
   for(int i=0;i<3;i++)if(!binding.Read(i,out[i],""))return false;
   for(int i=0;i<3;i++)if(!binding.Read(i,out[i],label))return false;
   return true;
}
bool Same(const Sample &a,const Sample &b)
{
   return a.tf==b.tf&&a.open==b.open&&a.close==b.close&&a.direction==b.direction
      &&MathAbs(a.a-b.a)<=tolerance&&MathAbs(a.b-b.b)<=tolerance;
}

void FailureCases()
{
   if(tester){Print(TAG+"HOST native_load_failures=chart_only");return;}
   ResetLastError();
   string missing_path=StringFormat("EAX_D05C_20270101\\IntentionallyMissing_%s",_Symbol);
   int missing=iCustom(_Symbol,PERIOD_M1,missing_path);
   int error=GetLastError();
   Check("missing_indicator",missing==INVALID_HANDLE);
   PrintFormat(TAG+"MISSING handle=%d error=%d",missing,error);
   if(missing!=INVALID_HANDLE)IndicatorRelease(missing);
   ResetLastError();
   int bad=CreateJack(PERIOD_M1,1.0,81);
   int create_error=GetLastError(),copied=-1,bars=-1;
   if(bad!=INVALID_HANDLE)
   {
      double values[1];
      copied=CopyBuffer(bad,2,1,1,values);
      bars=BarsCalculated(bad);
      IndicatorRelease(bad);
   }
   PrintFormat(TAG+"INVALID_INIT handle=%d create_error=%d copied=%d bars=%d",bad,create_error,copied,bars);
   Check("failed_initialization_no_data",bad==INVALID_HANDLE||(copied!=1&&bars<=0));
}

int TypedInputs(int handle,double period)
{
   ENUM_INDICATOR kind=IND_CUSTOM;
   MqlParam params[];
   ResetLastError();
   int n=IndicatorParameters(handle,kind,params);
   if(n<0)
   {
      PrintFormat(TAG+"PARAM_UNAVAILABLE tester=%d error=%d expected_period=%.17g",tester,GetLastError(),period);
      return -1;
   }
   int first=(n>0&&params[0].type==TYPE_STRING)?1:0;
   PrintFormat(TAG+"PARAMS count=%d kind=%d first=%d",n,(int)kind,first);
   if(n<first+5||kind!=IND_CUSTOM)return 0;
   for(int i=first;i<first+5;i++)
      PrintFormat(TAG+"PARAM index=%d type=%s integer=%I64d double=%.17g",
         i-first,EnumToString(params[i].type),params[i].integer_value,params[i].double_value);
   bool exact=params[first].type==TYPE_INT&&params[first].integer_value==PERIOD_CURRENT
      &&params[first+1].type==TYPE_INT&&params[first+1].integer_value==PRICE_CLOSE
      &&params[first+2].type==TYPE_DOUBLE&&params[first+2].double_value==period
      &&params[first+3].type==TYPE_INT&&params[first+3].integer_value==81
      &&params[first+4].type==TYPE_BOOL&&params[first+4].integer_value==0;
   return exact?1:0;
}

void Finish()
{
   e.Drop();peer.Drop();
   Check("release_balance",created==released&&released==kept+acks+rejected);
   PrintFormat(TAG+"END failures=%d stage=%d created=%d released=%d kept=%d ack=%d rejected=%d",
      failures,stage,created,released,kept,acks,rejected);
   stage=99;ExpertRemove();
}
int OnInit()
{
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO)return INIT_FAILED;
   tester=(bool)MQLInfoInteger(MQL_TESTER);
   e.Reset(0);peer.Reset(1);
   PrintFormat(TAG+"INIT tester=%d build=%d source_ex5=%s",tester,(int)TerminalInfoInteger(TERMINAL_BUILD),JACK_ID);
   if(!e.Configure(MACD,20.0,81,PERIOD_M15)||!peer.Configure(MACD,20.0,81,PERIOD_M15))return INIT_FAILED;
   if(!tester&&!EventSetTimer(1))return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void Step()
{
   if(stage==99||(tester&&TimeCurrent()<=cutoff))return;
   if(++steps>140){Check("timeout",false);Finish();return;}
   Sample current[3],other;
   if(stage==0)
   {
      if(!Snapshot(e,native,"native_before"))return;
      DirectionCases("ar01_macd_",native[1],native[2]);
      Check("native_shared_handles",e.handles[0]==peer.handles[0]);
      InvalidStaticCases(native[0]);
      Check("native_to_custom",e.Configure(JACK,20.0,81,PERIOD_M15));
      Check("old_native_block",!e.Accept(native[0]));
      Check("peer_after_custom_bind",peer.Read(0,other,"")&&Same(native[0],other));
      stage=1;return;
   }
   if(stage==1)
   {
      if(!Snapshot(e,prefix,"jack_early"))return;
      DirectionCases("ar01_jack_",prefix[1],prefix[2]);
      Check("warmup_boundary",!WarmEnough(82,1,82)&&WarmEnough(83,1,82)&&!WarmEnough(83,0,82));
      int metadata=TypedInputs(e.handles[0],20.0);
      if(!tester||metadata>=0)Check("custom_native_parameter_metadata",metadata==1);
      MqlTick tick;ZeroMemory(tick);
      bool has_tick=SymbolInfoTick(_Symbol,tick);
      bool attested=DecisionFresh((bool)TerminalInfoInteger(TERMINAL_CONNECTED),
         SymbolIsSynchronized(_Symbol),has_tick&&tick.time>=prefix[0].close,false,1,1,tick.time_msc,0);
      Check("native_unattested_no_delivery",!e.Deliver(prefix[0],attested));
      GuardCases(prefix[0]);
      FailureCases();
      int g=e.generation;
      Check("same_config_no_op",e.Configure(JACK,20.0,81,PERIOD_M15)&&e.generation==g);
      stage=2;return;
   }
   if(stage==2)
   {
      if(tester&&TimeCurrent()<cutoff+20*60)return;
      if(!Snapshot(e,late,"jack_late"))return;
      Check("prefix_closed_samples_stable",Same(prefix[0],late[0])&&Same(prefix[1],late[1])&&Same(prefix[2],late[2]));
      Sample planted=late[0];planted.a+=1e-5;
      Check("detect_planted_closed_bar_revision",!Same(prefix[0],planted));
      int g=e.generation;
      Check("typed_input_rebind",e.Configure(JACK,20.5,81,PERIOD_M15)&&e.generation==g+1&&!e.Accept(prefix[0]));
      stage=3;return;
   }
   if(stage==3)
   {
      if(!Snapshot(e,current,"jack_period_change"))return;
      int metadata=TypedInputs(e.handles[0],20.5);
      if(!tester||metadata>=0)Check("changed_native_parameter_metadata",metadata==1);
      before_failure=current[0];
      int guard_before=kept,peer_generation=peer.generation,peer_handle=peer.handles[0];
      Check("partial_rebind_fail_closed",!e.Configure(MACD,20.0,81,PERIOD_M15,1)&&!e.bound
         &&e.handles[0]==INVALID_HANDLE&&!e.Accept(before_failure));
      Check("rollback_shared_handle_kept",kept==guard_before+1);
      Check("peer_after_rollback",peer.generation==peer_generation&&peer.handles[0]==peer_handle
         &&peer.Read(0,other,"")&&Same(native[0],other));
      Check("custom_to_native",e.Configure(MACD,20.0,81,PERIOD_M15));
      stage=4;return;
   }
   if(!Snapshot(e,current,"native_after"))return;
   Check("native_regression",Same(native[0],current[0])&&Same(native[1],current[1])&&Same(native[2],current[2]));
   Check("old_native_rejected_after_restore",!e.Accept(native[0]));
   Check("old_custom_rejected_after_restore",!e.Accept(before_failure));
   Finish();
}
void OnTick(){if(tester)Step();}
void OnTimer(){Step();}
void OnDeinit(const int reason){EventKillTimer();e.Drop();peer.Drop();}

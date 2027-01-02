#property strict
#property version "1.00"
#property tester_indicator "EAX_TPV\\TPV_PinProviderA.ex5"
#property tester_indicator "EAX_TPV\\TPV_PinProviderB.ex5"
// Isolated F1/F2 native proof. Eligibility is a counter, never an order.
#define TAG "R3TempRed|"

#define A_VERSION "v1.00"
#define A_HASH "3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6"
#define B_VERSION "v2.00"
#define B_HASH "c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9"
#define MUTANT true
union DoubleIdentity { double value; ulong bits; };
struct Observation {int stamp;string key;double value;double signature;int count;datetime source_end;datetime cutoff;bool complete;};

int failures=0;
void Check(bool value,string label){if(!value){failures++;PrintFormat(TAG+"FAIL %s",label);}}
bool PeerOwns(int slot,int handle);
class Binding
{
public:
   int slot,handles[3],provider,generation,owned,created,released,forced_tf,eligibility_count,requested_period;
   bool binding_valid,observed;
   string binding_key,requested_version,requested_hash;
   double requested_shift;
   ENUM_TIMEFRAMES frames[3];
   void Reset()
   {
      generation=owned=created=released=eligibility_count=0;
      provider=forced_tf=-1;binding_valid=false;observed=false;binding_key="";
      for(int i=0;i<3;i++)handles[i]=INVALID_HANDLE;
   }
   void Drop()
   {
      binding_valid=false;
      for(int i=0;i<3;i++){if(handles[i]!=INVALID_HANDLE)ReleaseHandle(handles[i]);handles[i]=INVALID_HANDLE;}
   }
   bool Configure(int which,int period,ENUM_TIMEFRAMES last,double shift,string version,string digest)
   {
      requested_period=period;requested_shift=shift;requested_version=version;requested_hash=digest;
      frames[0]=PERIOD_M3;frames[1]=PERIOD_M5;frames[2]=last;
      return Bind(which);
   }

int Params(int which,MqlParam &p[])
{
   p[0].type=TYPE_STRING;
   p[0].string_value=which==0?"EAX_TPV\\TPV_PinProviderA":"EAX_TPV\\TPV_PinProviderB";
   p[1].type=TYPE_INT;p[1].integer_value=requested_period;
   if(which==0)return 2;
   p[2].type=TYPE_DOUBLE;p[2].double_value=requested_shift;
   return 3;
}
string KeyFor(int which)
{
   MqlParam p[3];
   int count=Params(which,p);
   string key=p[0].string_value+"|"+requested_version+"|"+requested_hash
      +StringFormat("|int:%I64d",p[1].integer_value);
   if(count==3)
   {
      DoubleIdentity identity;
      identity.value=p[2].double_value;
      key+=StringFormat("|double:%I64u",identity.bits);
   }
   return key+StringFormat("|TF:%d,%d,%d",(int)frames[0],(int)frames[1],(int)frames[2]);
}
int CreateHandle(string symbol,ENUM_TIMEFRAMES tf,ENUM_INDICATOR kind,int n,const MqlParam &p[])
{
   if(forced_tf>=0 && tf==frames[forced_tf]){PrintFormat(TAG+"INJECT creation_failure_tf=%d",forced_tf+1);return INVALID_HANDLE;}
   int handle=IndicatorCreate(symbol,tf,kind,n,p);
   if(handle!=INVALID_HANDLE){owned++;created++;}
   return handle;
}
bool ReleaseHandle(int handle)
{
   if(handle==INVALID_HANDLE)return false;
   owned--;released++;
   if(PeerOwns(slot,handle)){PrintFormat(TAG+"KEEP slot=%d id=%d",slot,handle);return true;}
   bool ok=IndicatorRelease(handle);Check(ok,"release_ack"); PrintFormat(TAG+"DROP id=%d ok=%d",handle,ok); return ok;
}
void Controls(){} // Legacy callback deliberately omitted; no unrelated old predicate controls.
bool Bind(int which)
{
   string requested_key=KeyFor(which);
   bool same=binding_valid && provider==which && binding_key==requested_key;
   for(int i=0;i<3;i++)if(handles[i]==INVALID_HANDLE)same=false;
   if(same)return true;

   generation++;
   binding_valid=false;observed=false;provider=-1;binding_key="";
   for(int i=0;i<3;i++)
   {
      int old=handles[i];handles[i]=INVALID_HANDLE;
      if(old!=INVALID_HANDLE)ReleaseHandle(old);
   }
   int temporary[3];
   for(int i=0;i<3;i++)temporary[i]=INVALID_HANDLE;
   for(int i=0;i<3;i++)
   {
      MqlParam p[3];
      int count=Params(which,p);
      temporary[i]=CreateHandle(_Symbol,frames[i],IND_CUSTOM,count,p);
      if(temporary[i]!=INVALID_HANDLE)
         PrintFormat(TAG+"CREATE slot=%d p=%d tf=%d id=%d",slot,which,i+1,temporary[i]);
      if(temporary[i]==INVALID_HANDLE)
      {
         for(int k=0;k<3;k++)if(temporary[k]!=INVALID_HANDLE){PrintFormat(TAG+"TEMP slot=%d tf=%d id=%d peer=%d",slot,k+1,temporary[k],PeerOwns(slot,temporary[k]));
            if(MUTANT)PrintFormat(TAG+"MUTANT temp release ok=%d",IndicatorRelease(temporary[k]));
            if(MUTANT){owned--;released++;}else ReleaseHandle(temporary[k]);
            temporary[k]=INVALID_HANDLE;}
         PrintFormat(TAG+"BIND_ABORT requested=%d generation=%d valid=%d owned=%d",which,generation,binding_valid,owned);
         return false;
      }
   }
   for(int i=0;i<3;i++){handles[i]=temporary[i];temporary[i]=INVALID_HANDLE;}
   provider=which;binding_key=requested_key;binding_valid=true;
   PrintFormat(TAG+"BIND_COMMIT provider=%d generation=%d valid=%d owned=%d",provider,generation,binding_valid,owned);
   return true;
}

bool BindingValid()
{
#ifndef BASELINE_MODE
   if(!binding_valid||binding_key!=KeyFor(provider))return false;
#endif
   if(provider<0)return false;
   for(int i=0;i<3;i++)if(handles[i]==INVALID_HANDLE)return false;
   return true;
}
string CurrentKey()
{
#ifdef BASELINE_MODE
   return KeyFor(provider);
#else
   return binding_key;
#endif
}
bool ReadObservation(int index,Observation &out)
{
   out.complete=false;
   if(index<0||index>=3||handles[index]==INVALID_HANDLE)return false;
#ifndef BASELINE_MODE
   if(!BindingValid())return false;
#endif
   int read_stamp=generation;
   string read_key=CurrentKey();
   int read_handle=handles[index];
   datetime cutoff=D'2026.12.15 12:17';
   int shift=iBarShift(_Symbol,frames[index],cutoff-1,false);
   if(shift<0)return false;
   datetime source=iTime(_Symbol,frames[index],shift);
   if(source+PeriodSeconds(frames[index])>cutoff){shift++;source=iTime(_Symbol,frames[index],shift);}
   if(source<=0||shift<1)return false;
   double value[1],signature[1];
   int count=CopyBuffer(read_handle,0,shift,1,value);
   if(count!=1||CopyBuffer(read_handle,1,shift,1,signature)!=1)return false;
#ifndef BASELINE_MODE
   if(!BindingValid()||generation!=read_stamp||CurrentKey()!=read_key)return false;
#endif
   out.stamp=read_stamp;out.key=read_key;out.value=value[0];out.signature=signature[0];out.count=count;
   out.source_end=source+PeriodSeconds(frames[index]);out.cutoff=cutoff;out.complete=true;
   PrintFormat(TAG+"READ tf=%d stamp=%d provider=%d value=%.0f signature=%.8f",index+1,out.stamp,provider,out.value,out.signature);
   return true;
}
bool Consume(const Observation &observation)
{
   bool allowed=BindingValid() && observation.stamp==generation && observation.key==CurrentKey()
      && observation.complete && observation.count==1 && MathIsValidNumber(observation.value)
      && observation.value!=EMPTY_VALUE && (observation.value==-1||observation.value==0||observation.value==1)
      && observation.source_end>0 && observation.source_end<=observation.cutoff;
   if(allowed)eligibility_count++;
   return allowed;
}


};
// WP01 R2. Template body after the R1 binding and observation functions.
Binding e,x;
bool PeerOwns(int slot,int handle)
{
   for(int i=0;i<3;i++)
      if((slot==0 ? x.handles[i] : e.handles[i])==handle)return true;
   return false;
}
Observation prior;
int stage=0,ticks=0;
int peer_ids[3];
bool Full(Binding &slot,double expected)
{
   for(int i=0;i<3;i++)
   {
      Observation r;
      if(!slot.ReadObservation(i,r))return false;
      Check(MathAbs(r.signature-expected)<1e-7,"buffer_signature");
      if(!slot.Consume(r)){Check(false,"fresh_consume");return false;}
   }
   return true;
}
void Change(string label,double shift,string version,string digest)
{
   int before=e.generation,n=e.eligibility_count,creates=e.created;
   Check(e.Configure(1,5,PERIOD_M15,shift,version,digest),"bind_"+label);
   bool stale=e.Consume(prior);
   PrintFormat(TAG+"C2 %s shift=%.2f version=%s hash=%s g=%d->%d creates=%d stale=%d delta=%d",
      label,shift,version,digest,before,e.generation,e.created-creates,stale,e.eligibility_count-n);
   Check(e.generation==before+1 && e.created-creates==3,"identity_"+label);
   Check(!stale && e.eligibility_count==n,"stale_"+label);
}
void Finish()
{
   e.Drop();x.Drop();
   Check(e.owned==0 && x.owned==0 && e.created==e.released && x.created==x.released,"cleanup");
   PrintFormat(TAG+"END failures=%d E=%d/%d X=%d/%d",failures,e.created,e.released,x.created,x.released);
   stage=99;ExpertRemove();
}
int OnInit()
{
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO)return INIT_FAILED;
   e.Reset();x.Reset();e.slot=0;x.slot=1;
   PrintFormat(TAG+"INIT build=%d tester=%d",(int)TerminalInfoInteger(TERMINAL_BUILD),MQLInfoInteger(MQL_TESTER));
   if(!e.Configure(0,5,PERIOD_M15,0.25,A_VERSION,A_HASH) ||
      !x.Configure(1,5,PERIOD_M15,0.25,B_VERSION,B_HASH) || !EventSetTimer(1))return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void OnTimer()
{
   if(stage==99)return;
   if(++ticks>35){Check(false,"timeout_waiting_for_complete_read");Finish();return;}
   if(stage==0)
   {
      if(!Full(e,1001.05)||!Full(x,2002.050025)||!e.ReadObservation(0,prior))return;
      for(int i=0;i<3;i++)peer_ids[i]=x.handles[i];
      e.forced_tf=1;
      Check(!e.Configure(1,5,PERIOD_M15,0.25,B_VERSION,B_HASH),"inject_tf2");
      e.forced_tf=-1;
      int n=e.eligibility_count;
      Observation invalid;
      bool readable=e.ReadObservation(0,invalid),stale=e.Consume(prior);
      PrintFormat(TAG+"C1 abort g=%d owned=%d readable=%d stale=%d peerTF1=%d",e.generation,e.owned,readable,stale,peer_ids[0]);
      Check(e.generation==2 && !e.BindingValid() && e.owned==0 && !readable && !stale && e.eligibility_count==n,"failed_e1");
      stage=1;return;
   }
   if(stage==1)
   {
      if(!Full(x,2002.050025))return;
      for(int i=0;i<3;i++)Check(x.handles[i]==peer_ids[i],"x1_pointer");
      Check(x.generation==1 && x.owned==3 && x.released==0,"x1_generation_and_ownership");
      Print(TAG+"C1 X1 read and consumed 3/3 g=1");
      if(MUTANT){Finish();return;}
      x.Drop();
      Check(e.Configure(1,5,PERIOD_M15,0.25,B_VERSION,B_HASH),"restore_b");
      stage=2;return;
   }
   if(stage==2)
   {
      if(!Full(e,2002.050025)||!e.ReadObservation(0,prior))return;
      Change("TYPE_DOUBLE",0.50,B_VERSION,B_HASH);stage=3;return;
   }
   if(stage==3)
   {
      if(!Full(e,2002.050050)||!e.ReadObservation(0,prior))return;
      Change("version_token_only",0.50,B_VERSION+"-fixture",B_HASH);stage=4;return;
   }
   if(stage==4)
   {
      if(!Full(e,2002.050050)||!e.ReadObservation(0,prior))return;
      Change("hash_token_only",0.50,B_VERSION+"-fixture",A_HASH);stage=5;return;
   }
   if(stage==5)
   {
      if(!Full(e,2002.050050))return;
      Print(TAG+"C2 fresh read and consume 3/3 after hash token change");
      Finish();
   }
}
void OnDeinit(const int reason){EventKillTimer();e.Drop();x.Drop();}

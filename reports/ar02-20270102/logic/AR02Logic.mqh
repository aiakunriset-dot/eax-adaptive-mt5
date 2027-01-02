#define MODE 0
#define JACK_PATH "EAX_D05C_20270101\\JackJill(bar)_MTF"
#define JACK_ID "66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6"

enum Provider { MACD, JACK };
datetime cutoff=D'2026.12.16 10:16:00';
int failures=0,stage=0,steps=0,created=0,released=0,kept=0,acks=0,rejected=0,waits=0;
struct Sample
{
   bool complete;
   int generation, index, direction;
   ENUM_TIMEFRAMES tf;
   datetime open,close;
   double a,b;
   string identity;
};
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
int nextHandle=100;
enum Fault { OK_DATA, INIT_FAIL, NOT_READY, SHORT_COPY, WRONG_BAR, BAD_MARKER };
Fault injected=OK_DATA;
int badIndex=-1,aliasHandle[3]={-1,-1,-1};
int AcquireSynthetic(int i)
{
   if(i==badIndex && injected==INIT_FAIL)return INVALID_HANDLE;
   return aliasHandle[i]>=0 ? aliasHandle[i] : ++nextHandle;
}
bool Ready(int i,ENUM_TIMEFRAMES tf)
{
   Fault f=i==badIndex ? injected : OK_DATA;
   int seconds=PeriodSeconds(tf);
   datetime expected=(datetime)((long)cutoff/seconds*seconds-seconds);
   datetime observed=f==WRONG_BAR ? expected-seconds : expected;
   int calculated=f==NOT_READY ? 0 : 1;
   int copied=f==SHORT_COPY ? 0 : 1;
   return calculated>0 && copied==1 && observed==expected && f!=BAD_MARKER;
}
union DoubleBits { double value; ulong bits; };
struct Consumed { ENUM_TIMEFRAMES tf; datetime open; };
bool Owned(int handle);
void Release(int slot,int handle,bool shared)
{
   released++;
   if(shared || Owned(handle))
   {
      kept++;
      PrintFormat(TAG+"KEEP slot=%d handle=%d",slot,handle);
      return;
   }
   bool ack=handle!=INVALID_HANDLE;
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
   // One Binding per logical slot for this single-symbol fixture instance.
   Consumed ledger[];
   bool authorized;
   datetime baseline[3];
   void Reset(int id)
   {
      slot=id;generation=0;bound=false;authorized=false;
      ArrayFree(ledger);
      for(int i=0;i<3;i++){handles[i]=INVALID_HANDLE;baseline[i]=0;}
   }
   void Retire(int &batch[])
   {
      for(int i=0;i<3;i++)
      {
         int h=batch[i];batch[i]=INVALID_HANDLE;
         if(h==INVALID_HANDLE)continue;
         bool shared=false;
         for(int j=i+1;j<3;j++)if(batch[j]==h)shared=true;
         Release(slot,h,shared);
      }
   }
   void Drop()
   {
      authorized=false;bound=false;identity="";
      Retire(handles);
   }
   bool Configure(Provider next,double period,int next_rms,ENUM_TIMEFRAMES last,int fault=-1)
   {
      bool valid=last!=PERIOD_M1&&last!=PERIOD_M5&&PeriodSeconds(last)>0
         &&(next==MACD||(next==JACK&&MathIsValidNumber(period)&&period>=2&&next_rms>=2));
      authorized=false;
      if(!valid)return false;
      DoubleBits p;p.value=period;
      string key=next==MACD?"native-iMACD|int:12|int:26|int:9|price:1":
         JACK_PATH+"|v1.02|"+JACK_ID+StringFormat("|enum:0|enum:1|double:%I64u|int:%d|bool:0|source-default-tail",p.bits,next_rms);
      key+=StringFormat("|symbol:%s|tf:1,5,%d","XAUUSD",(int)last);
      if(bound&&identity==key&&fault<0){authorized=true;return true;}
      ENUM_TIMEFRAMES requested[3]={PERIOD_M1,PERIOD_M5,last};
      int pending[3]={INVALID_HANDLE,INVALID_HANDLE,INVALID_HANDLE};
      for(int i=0;i<3;i++)
      {
         if(i!=fault)pending[i]=AcquireSynthetic(i);
         if(pending[i]!=INVALID_HANDLE)created++;
         if(pending[i]==INVALID_HANDLE || !Ready(i,requested[i]))
         {
            Retire(pending);
            PrintFormat(TAG+"ABORT slot=%d g=%d tf_index=%d fault=%d",slot,generation,i,injected);
            return false;
         }
      }
      int old[3];
      for(int i=0;i<3;i++)
      {
         old[i]=handles[i];handles[i]=pending[i];frames[i]=requested[i];
         int sec=PeriodSeconds(frames[i]);
         baseline[i]=(datetime)((long)cutoff/sec*sec-sec);
      }
      generation++;
      if(MUTANT==3)ArrayFree(ledger);
      provider=next;identity=key;rms=next_rms;bound=true;authorized=true;
      Retire(old);
      return true;
   }
   bool Accept(const Sample &s)
   {
      if(!bound||!s.complete||s.index<0||s.index>=3
         ||s.tf!=frames[s.index]||(MUTANT!=1&&s.identity!=identity)||s.open<=0
         ||s.close!=s.open+PeriodSeconds(s.tf)||s.close>cutoff)return false;
      int expected_direction;
      if(!BufferDirection(provider,s.a,s.b,expected_direction)||s.direction!=expected_direction)return false;
      return (MUTANT==2||s.generation==generation)
         &&(MODE==5||s.close==(datetime)((long)cutoff/PeriodSeconds(s.tf)*PeriodSeconds(s.tf)));
   }
   bool Deliver(const Sample &s,bool fresh)
   {
      if(!authorized||!fresh||!Accept(s)||s.direction==0)return false;
      int n=ArraySize(ledger);
      for(int i=0;i<n;i++)
         if(ledger[i].tf==s.tf&&ledger[i].open==s.open)return false;
      if(ArrayResize(ledger,n+1)!=n+1)return false;
      ledger[n].tf=s.tf;ledger[n].open=s.open;
      return true;
   }
   // Consumer tests call Deliver directly to isolate duplicate suppression.
   bool Entry(const Sample &s,bool fresh)
   {
      return Accept(s)&&s.open>baseline[s.index]&&Deliver(s,fresh);
   }
};

Binding e,peer;
bool Owned(int handle)
{
   for(int i=0;i<3;i++)
      if(e.handles[i]==handle||peer.handles[i]==handle)return true;
   return false;
}

void Check(string id,bool pass)
{
   if(!pass)failures++;
   PrintFormat(TAG+"CHECK %s ok=%d",id,pass);
}

// Only synthetic events. A and B are the two original provider labels.
void EventFor(Binding &binding,Sample &out,int index=0)
{
   out.complete=true;
   out.index=index;
   out.tf=binding.frames[index];
   out.generation=binding.generation;
   out.identity=binding.identity;
   int sec=PeriodSeconds(out.tf);
   out.close=(datetime)((long)cutoff/sec*sec);
   out.open=out.close-sec;
   out.direction=1;
   out.a=1.0;
   out.b=binding.provider==JACK?1.0:0.0;
}

void Regression(const Sample &prior,const Sample &stale)
{
   Sample wrong;
   EventFor(peer,wrong,2);
   wrong.identity+=":wrong";
   Check("identity_only",!peer.Deliver(wrong,true));
   Check("generation_only",!peer.Deliver(stale,true));
   int g=e.generation,h=e.handles[0];
   Check("static_period",!e.Configure(JACK,1,81,PERIOD_M15)&&e.Accept(prior));
   Check("static_duplicate_tf",!e.Configure(JACK,20,81,PERIOD_M5)&&e.Accept(prior));
   Sample now;
   EventFor(peer,now);
   for(int f=INIT_FAIL;f<=BAD_MARKER;f++)
      for(int i=0;i<3;i++)
      {
         injected=(Fault)f;badIndex=i;
         int start=created-released;
         bool changed=e.Configure(JACK,20,81,PERIOD_M15);
         Check(StringFormat("abort_%d_tf%d",f,i),!changed&&e.generation==g&&e.handles[0]==h
            &&e.Accept(prior)&&!e.Deliver(prior,true)&&peer.Accept(now)&&created-released==start);
      }
   injected=OK_DATA;badIndex=-1;
   int k=kept;
   aliasHandle[0]=h;aliasHandle[1]=peer.handles[1];
   Check("abort_alias",!e.Configure(JACK,20,81,PERIOD_M15,2)&&kept==k+2&&e.Accept(prior)&&peer.Accept(now));
   aliasHandle[0]=nextHandle+1;aliasHandle[1]=nextHandle+1;
   nextHandle++;
   k=kept;
   int a=acks;
   Check("abort_candidate_alias",!e.Configure(JACK,20,81,PERIOD_M15,2)&&kept==k+1&&acks==a+1);
   ArrayInitialize(aliasHandle,-1);
   Check("reconfirm",e.Configure(MACD,20,81,PERIOD_M15)&&e.generation==g&&e.handles[0]==h);
   Sample bad=prior;
   bad.direction=-1;
   Check("invalid",!e.Deliver(bad,true));
   bad.direction=0;bad.a=0.0;
   Check("none",e.Accept(bad)&&!e.Deliver(bad,true));
   Check("stale_freshness",!e.Deliver(prior,false));
   Check("independent_slot",ArraySize(e.ledger)==0&&e.Deliver(prior,true));
   Sample five;
   cutoff+=240; // M5 closes four minutes after M1 at this same open
   EventFor(e,five,1);
   Check("independent_tf",five.open==prior.open&&e.Deliver(five,true)&&!e.Deliver(five,true));
   cutoff-=240;
   aliasHandle[0]=h;aliasHandle[1]=peer.handles[1];aliasHandle[2]=e.handles[2];
   k=kept;
   Check("commit_alias",e.Configure(JACK,20,81,PERIOD_M15)&&e.generation==g+1&&kept==k+2
      &&!e.Accept(prior)&&peer.Accept(now));
   ArrayInitialize(aliasHandle,-1);
   Sample opposite;
   EventFor(e,opposite);
   opposite.direction=-1;opposite.a=-1;opposite.b=-1;
   Check("provider_direction_replay",e.Accept(opposite)&&!e.Deliver(opposite,true));
   k=kept;
   Check("typed_change",e.Configure(JACK,20.5,81,PERIOD_M15)&&e.generation==g+2
      &&!e.Accept(opposite)&&kept==k+1&&peer.Accept(now));
   Sample first;
   EventFor(e,first);
   Check("commit_baseline",!e.Entry(first,true));
   cutoff+=60;
   Sample next;
   EventFor(e,next);
   Check("new_bar_once",e.Entry(next,true)&&!e.Entry(next,true));
   Check("old_causal_replay",!e.Deliver(first,true));
   cutoff-=60; // isolate ledger rejection even if the old event is again causal
   Check("old_consumed_key",e.Accept(first)&&!e.Deliver(first,true));
   e.Drop();
   Check("drop_peer",!e.Accept(first)&&peer.Accept(now));
}

void OnStart()
{
   Print(TAG+"BEGIN synthetic lifecycle GREEN");
   e.Reset(1);
   peer.Reset(2);
   Check("peer_setup",peer.Configure(MACD,20.0,81,PERIOD_M15));
   Check("active_setup",e.Configure(MACD,20.0,81,PERIOD_M15));
   Sample prior,other;
   EventFor(e,prior);
   EventFor(peer,other);
   Check("B1_precondition",e.Accept(prior)&&peer.Accept(other));
   int oldGen=e.generation,oldHandle=e.handles[0];
   bool switched=e.Configure(JACK,20.0,81,PERIOD_M15,1);
   PrintFormat(TAG+"B1 switched=%d bound=%d gen=%d->%d handle=%d->%d accepts=%d",
               switched,e.bound,oldGen,e.generation,oldHandle,e.handles[0],e.Accept(prior));
   Check("B1_fault_injected",!switched);
   Check("B1_preserve",e.bound&&e.generation==oldGen&&e.handles[0]==oldHandle&&e.Accept(prior));
   Check("B1_peer",peer.Accept(other));
   Check("failed_request_blocked",!e.Deliver(prior,true));
   Check("noop_restore",e.Configure(MACD,20.0,81,PERIOD_M15)&&e.generation==oldGen);
   Check("baseline",!e.Entry(prior,true)&&ArraySize(e.ledger)==0);
   Sample stale;
   EventFor(peer,stale,1);

   // Use peer's independent slot for B2 so B1 failure cannot mask B2.
   Check("B2_first",peer.Deliver(other,true));
   Check("B2_immediate_duplicate",!peer.Deliver(other,true));
   int initial=peer.generation;
   Check("B2_switch",peer.Configure(JACK,20.0,81,PERIOD_M15));
   Check("B2_return",peer.Configure(MACD,20.0,81,PERIOD_M15));
   Sample again;
   EventFor(peer,again);
   bool eligible=peer.Accept(again);
   Check("B2_precondition",eligible&&again.identity==other.identity&&again.generation==initial+2
         &&again.tf==other.tf&&again.open==other.open&&again.direction==1);
   bool duplicate=peer.Deliver(again,true);
   PrintFormat(TAG+"B2 open=%I64d gen=%d->%d identity_match=%d accepts=%d second_delivery=%d",
               (long)again.open,initial,again.generation,again.identity==other.identity,eligible,duplicate);
   Check("B2_replay",!duplicate);
   Regression(prior,stale);
   e.Drop();
   peer.Drop();
   Check("logical_balance",created==released&&released==acks+kept&&rejected==0);
   PrintFormat(TAG+"END failures=%d created=%d released=%d kept=%d synthetic_acks=%d",
               failures,created,released,kept,acks);
}

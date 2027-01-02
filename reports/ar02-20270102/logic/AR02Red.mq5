#property strict
#property service
#define TAG "AR02Red|"
#define MODE 0
#define JACK_PATH "EAX_D05C_20270101\\JackJill(bar)_MTF"
#define JACK_ID "66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6"

enum Provider { MACD, JACK };
const datetime cutoff=D'2026.12.16 10:16:00';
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
int AcquireSynthetic(){return ++nextHandle;}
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
      key+=StringFormat("|symbol:%s|tf:1,5,%d","XAUUSD",(int)last);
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
            pending[i]=AcquireSynthetic();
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
};

Binding e,peer;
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

// Only synthetic events. A and B are the two original provider labels.
void EventFor(Binding &binding,Sample &out)
{
   out.complete=true;
   out.index=0;
   out.tf=binding.frames[0];
   out.generation=binding.generation;
   out.identity=binding.identity;
   out.close=cutoff;
   out.open=cutoff-PeriodSeconds(out.tf);
   out.direction=1;
   out.a=1.0;
   out.b=binding.provider==JACK?1.0:0.0;
}

void OnStart()
{
   Print(TAG+"BEGIN synthetic lifecycle RED");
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
   e.Drop();
   peer.Drop();
   Check("logical_balance",created==released&&released==acks+kept&&rejected==0);
   PrintFormat(TAG+"END failures=%d created=%d released=%d kept=%d synthetic_acks=%d",
               failures,created,released,kept,acks);
}

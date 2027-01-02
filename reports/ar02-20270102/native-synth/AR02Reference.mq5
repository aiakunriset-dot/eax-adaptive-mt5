#property strict
#property service
// Independent operator only. No subject includes, handles, selectors or logs.
#include "Manufactured.mqh"
#define PA "\\Indicators\\EAX_AR02\\v1.00\\3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6\\TPV_PinProviderA"
#define PB "\\Indicators\\EAX_AR02\\v2.00\\c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9\\TPV_PinProviderB"
#define PJ "\\Indicators\\EAX_AR02\\v1.02\\66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6\\JackJill(bar)_MTF"
union Bits {double x;ulong u;};
int emitted=0;
bool Types(int h,int provider)
{
   ENUM_INDICATOR kind=IND_CUSTOM;
   MqlParam v[];
   int n=IndicatorParameters(h,kind,v);
   int k=n>0&&v[0].type==TYPE_STRING?1:0;
   PrintFormat("REF|PARAM p=%d kind=%d count=%d offset=%d",provider,(int)kind,n,k);
   if(provider==4)
      return kind==IND_MACD&&n==4&&v[0].integer_value==12&&v[1].integer_value==26
         &&v[2].integer_value==9&&v[3].integer_value==PRICE_CLOSE;
   if(kind!=IND_CUSTOM||n<=k||v[k].type!=TYPE_INT)return false;
   if(provider==0)return v[k].integer_value==5;
   if(provider==1)return n>=k+2&&v[k].integer_value==5&&v[k+1].type==TYPE_DOUBLE&&v[k+1].double_value==0.25;
   return n>=k+5&&v[k].integer_value==PERIOD_CURRENT&&v[k+1].type==TYPE_INT
      &&v[k+1].integer_value==PRICE_CLOSE&&v[k+2].type==TYPE_DOUBLE
      &&v[k+2].double_value==(provider==2?20.0:20.5)&&v[k+3].type==TYPE_INT
      &&v[k+3].integer_value==81&&v[k+4].type==TYPE_BOOL&&v[k+4].integer_value==0;
}
int Direct(ENUM_TIMEFRAMES tf,int p)
{
   if(p==0)return iCustom(SYN,tf,PA,5);
   if(p==1)return iCustom(SYN,tf,PB,5,0.25);
   if(p==4)return iMACD(SYN,tf,12,26,9,PRICE_CLOSE);
   return iCustom(SYN,tf,PJ,PERIOD_CURRENT,PRICE_CLOSE,p==2?20.0:20.5,81,false);
}
bool ReadDirect(int h,int p,ENUM_TIMEFRAMES tf,int phase,const MqlRates &r[])
{
   int w=PeriodSeconds(tf)/60,n=ArraySize(r);
   int b=(p==2||p==3)?2:0;
   if(!Types(h,p))return false;
   for(int cut=1440;cut<=phase;cut+=15)
   {
      int idx=cut/w-1,shift=n-1-idx;
      if(idx+1<82||shift<1||r[idx].time+60*w!=epoch+cut*60)return false;
      double x[1],y[1];
      int nx=-1,ny=-1,bc=-1;
      for(int t=0;t<100&&!IsStopped();t++)
      {
         ResetLastError();
         nx=CopyBuffer(h,b,shift,1,x);
         ny=CopyBuffer(h,b+1,shift,1,y);
         bc=BarsCalculated(h);
         if(nx==1&&ny==1&&bc==n)break;
         Sleep(50);
      }
      if(nx!=1||ny!=1||bc!=n)
      {
         PrintFormat("REF|UNREADY p=%d tf=%d bc=%d nx=%d ny=%d err=%d",p,w,bc,nx,ny,GetLastError());
         return false;
      }
      if(!MathIsValidNumber(x[0])||!MathIsValidNumber(y[0])||x[0]==EMPTY_VALUE||y[0]==EMPTY_VALUE)return false;
      int dir=0;
      if(p<2)
      {
         double delta=r[idx].close-r[idx-5].close;
         dir=(delta>0?1:delta<0?-1:0)*(p==0?1:-1);
         double marker=p==0?1001.0+5*0.01:2002.0+5*0.01+0.25*0.0001;
         if(x[0]!=dir||y[0]!=marker)return false;
      }
      else
      {
         double other=p==4?y[0]:0.0;
         dir=x[0]>other?1:x[0]<other?-1:0;
         if(p!=4&&y[0]!=dir)return false;
      }
      Bits u,v;u.x=x[0];v.x=y[0];
      PrintFormat("REF|ROW %s %d %d %d %d %I64d %I64d %d %d %d %I64u %I64u %d %d %d %d",
         SYN,phase,cut,p,w,(long)r[idx].time,(long)r[idx+1].time,shift,b,b+1,u.u,v.u,dir,bc,nx,ny);
      emitted++;
   }
   return true;
}
bool Capture(int last,ENUM_TIMEFRAMES tf)
{
   int w=PeriodSeconds(tf)/60,n=last/w+1;
   MqlRates r[];
   int got=0;
   for(int i=0;i<100&&!IsStopped();i++)
   {
      got=CopyRates(SYN,tf,0,n+1,r);
      if(got==n&&SeriesInfoInteger(SYN,tf,SERIES_SYNCHRONIZED))break;
      Sleep(50);
   }
   if(got!=n||!SeriesInfoInteger(SYN,tf,SERIES_SYNCHRONIZED)||Bars(SYN,tf)!=n)return false;
   for(int j=0;j<n;j++)
      if(r[j].time!=epoch+60*w*j||r[j].close!=close_units(MathMin(last,(j+1)*w-1))/100.0)return false;
   for(int p=0;p<5;p++)
   {
      ResetLastError();
      int h=Direct(tf,p);
      PrintFormat("REF|ACQUIRE phase=%d tf=%d p=%d handle=%d err=%d",last,w,p,h,GetLastError());
      if(h==INVALID_HANDLE)return false;
      bool good=ReadDirect(h,p,tf,last,r);
      bool ack=IndicatorRelease(h);
      PrintFormat("REF|RELEASE phase=%d tf=%d p=%d handle=%d ack=%d",last,w,p,h,ack);
      if(!good||!ack)return false;
   }
   return true;
}
void OnStart()
{
   Print("REF|BEGIN ",SYN);
   if(!CreateFixture()) {Print("REF|CREATE_FAILED ",GetLastError());return;}
   for(int phase=0;phase<2;phase++)
   {
      int last=phase==0?PREFIX:FINAL;
      if(!PutRows(phase==0?0:PREFIX+1,last)||!Capture(last,PERIOD_M1)
         ||!Capture(last,PERIOD_M5)||!Capture(last,PERIOD_M15))
      {
         PrintFormat("REF|ABORT phase=%d rows=%d err=%d",last,emitted,GetLastError());
         return;
      }
   }
   PrintFormat("REF|END rows=%d",emitted);
}

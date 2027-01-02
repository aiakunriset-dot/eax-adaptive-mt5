#property service
#property strict
#include "Manufactured.mqh"

bool Grid(int last,ENUM_TIMEFRAMES tf)
{
   const int width=PeriodSeconds(tf)/60;
   int count=last/width+1;
   MqlRates rows[];
   int n=0;
   for(int attempt=0;attempt<100&&!IsStopped();attempt++)
   {
      ResetLastError();
      n=CopyRates(SYN,tf,0,count+1,rows);
      if(n==count && SeriesInfoInteger(SYN,tf,SERIES_SYNCHRONIZED)
         && rows[n-1].time==epoch+last*60)break;
      Sleep(50);
   }
   long sync=SeriesInfoInteger(SYN,tf,SERIES_SYNCHRONIZED);
   PrintFormat("FIX|GRID last=%d tf=%d copied=%d sync=%d err=%d",last,width,n,(int)sync,GetLastError());
   if(n!=count||!sync||n-1<82||Bars(SYN,tf)!=count)return false;
   for(int k=0;k<count;k++)
   {
      int start=k*width,end=MathMin(start+width-1,last);
      MqlRates v;
      Manufacture(start,v);
      double high=v.high,low=v.low,op=v.open;
      long ticks=0;
      for(int i=start;i<=end;i++)
      {
         Manufacture(i,v);
         high=MathMax(high,v.high);low=MathMin(low,v.low);
         ticks+=v.tick_volume;
      }
      if(rows[k].time!=epoch+start*60 || rows[k].open!=op || rows[k].high!=high
         || rows[k].low!=low || rows[k].close!=v.close || rows[k].tick_volume!=ticks
         || rows[k].spread!=2 || rows[k].real_volume!=0)
      {
         PrintFormat("FIX|MISMATCH tf=%d row=%d time=%I64d O=%.17g H=%.17g L=%.17g C=%.17g ticks=%I64d spread=%d",
            width,k,(long)rows[k].time,rows[k].open,rows[k].high,rows[k].low,rows[k].close,rows[k].tick_volume,rows[k].spread);
         return false;
      }
   }
   PrintFormat("FIX|PASS last=%d tf=%d first=%I64d closed=%d last_closed=%I64d context=%I64d",
      last,width,(long)rows[0].time,n-1,(long)rows[n-2].time,(long)rows[n-1].time);
   return true;
}
void OnStart()
{
   Print("FIX|BEGIN ",SYN);
   if(!CreateFixture()){Print("FIX|CREATE_FAILED ",GetLastError());return;}
   Print("FIX|PROPERTIES custom=1 digits=2 point=0.01 step=0.01 contract=1 trade=disabled sessions=7x24");
   if(!PutRows(0,PREFIX))return;
   for(int phase=0;phase<2;phase++)
   {
      int last=phase==0?PREFIX:FINAL;
      if(phase==1&&!PutRows(PREFIX+1,FINAL))return;
      if(!Grid(last,PERIOD_M1)||!Grid(last,PERIOD_M5)||!Grid(last,PERIOD_M15))return;
   }
   Print("FIX|END grids=6");
}

// Manufactured series only. No broker symbol or origin.
#define SYN "EAX_SYN_AR02_70102"
const datetime epoch=D'2001.01.01 00:00:00';
const int PREFIX=1440,FINAL=1500;
int close_units(int i)
{
   return 10000+3*(i%137)-2*(i%67)+((i*17+3)%23);
}
void Manufacture(int i,MqlRates &bar)
{
   int o=i==0?10000:close_units(i-1),c=close_units(i);
   bar.time=epoch+60*i;
   bar.open=o/100.0;bar.close=c/100.0;
   bar.high=(MathMax(o,c)+3)/100.0;
   bar.low=(MathMin(o,c)-2)/100.0;
   bar.tick_volume=10+i%7;bar.real_volume=0;bar.spread=2;
}
bool CreateFixture()
{
   bool custom=false;
   if(SymbolExist(SYN,custom))return false;
   ResetLastError();
   if(!CustomSymbolCreate(SYN,"EAX",NULL))return false;
   if(!CustomSymbolSetInteger(SYN,SYMBOL_DIGITS,2)
      ||!CustomSymbolSetDouble(SYN,SYMBOL_TRADE_TICK_SIZE,0.01)
      ||!CustomSymbolSetDouble(SYN,SYMBOL_TRADE_CONTRACT_SIZE,1.0)
      ||!CustomSymbolSetInteger(SYN,SYMBOL_TRADE_MODE,SYMBOL_TRADE_MODE_DISABLED)
      ||!CustomSymbolSetInteger(SYN,SYMBOL_SPREAD,2)
      ||!CustomSymbolSetInteger(SYN,SYMBOL_SPREAD_FLOAT,false))return false;
   for(int day=0;day<7;day++)
      if(!CustomSymbolSetSessionQuote(SYN,(ENUM_DAY_OF_WEEK)day,0,0,86400))return false;
   if(!SymbolExist(SYN,custom)||!custom||!SymbolSelect(SYN,true))return false;
   for(int day=0;day<7;day++)
   {
      datetime a,b;
      if(!SymbolInfoSessionQuote(SYN,(ENUM_DAY_OF_WEEK)day,0,a,b)||a!=0||b!=86400)return false;
   }
   return SymbolInfoInteger(SYN,SYMBOL_CUSTOM)==1 && SymbolInfoInteger(SYN,SYMBOL_DIGITS)==2
      && SymbolInfoDouble(SYN,SYMBOL_POINT)==0.01 && SymbolInfoDouble(SYN,SYMBOL_TRADE_TICK_SIZE)==0.01
      && SymbolInfoDouble(SYN,SYMBOL_TRADE_CONTRACT_SIZE)==1.0
      && SymbolInfoInteger(SYN,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED;
}
bool PutRows(int first,int last)
{
   MqlRates rows[];
   int n=last-first+1;
   if(ArrayResize(rows,n)!=n)return false;
   for(int i=0;i<n;i++)Manufacture(first+i,rows[i]);
   ResetLastError();
   int wrote=CustomRatesReplace(SYN,rows[0].time,rows[n-1].time,rows);
   PrintFormat("FIX|WRITE first=%d last=%d count=%d error=%d",first,last,wrote,GetLastError());
   return wrote==n;
}

#property service
#property strict
#include "Guard.mqh"
void OnStart(){
   string p=TerminalInfoString(TERMINAL_DATA_PATH);
   string role=StringSubstr(p,StringLen(p)-1);
   bool ok=Isolated(role);
   int f=FileOpen("path.txt",FILE_WRITE|FILE_UNICODE|FILE_TXT);
   if(f!=INVALID_HANDLE){
      FileWrite(f,TerminalInfoString(TERMINAL_COMMONDATA_PATH));
      FileWrite(f,p);
      FileWrite(f,(int)ok,(int)TerminalInfoInteger(TERMINAL_TRADE_ALLOWED),(int)TerminalInfoInteger(TERMINAL_DLLS_ALLOWED));
      FileClose(f);
   }
}

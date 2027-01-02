// Fail before FILE_COMMON access. The launcher checks absolute roots and reparse points.
bool Isolated(string role)
{
   string path=TerminalInfoString(TERMINAL_DATA_PATH);
   string suffix="\\eax-ar03-p01-disposable\\"+role;
   int k=StringLen(path)-StringLen(suffix);
   string common=TerminalInfoString(TERMINAL_COMMONDATA_PATH);
   bool ok=k>0 && StringSubstr(path,k)==suffix && TerminalInfoString(TERMINAL_PATH)==path &&
      common==StringSubstr(path,0,StringLen(path)-1)+"private\\AppData\\Roaming\\MetaQuotes\\Terminal\\Common";
   bool off= !TerminalInfoInteger(TERMINAL_CONNECTED) && !TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)
      && !MQLInfoInteger(MQL_TRADE_ALLOWED) && !TerminalInfoInteger(TERMINAL_DLLS_ALLOWED)
      && !MQLInfoInteger(MQL_DLLS_ALLOWED);
   PrintFormat("P01|GUARD role=%s path=%d offline=%d",role,ok,off);
   return ok && off;
}

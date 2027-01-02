#property service
#property strict

#include "SnapshotHarness3.mqh"
void OnStart(){
  if(!A0V2VerifyExactIsolation("S",tag))return;
  stream="EAX_AR03_A0_R2S\\"+S_RUN_ID+"_ref.frm";
  string v="";
  ResetLastError();
  bool ok=Snapshot(v);
  PrintFormat("S_DIAG|whole ok=%d len=%d cache=%d sublen=%d err=%d",ok,StringLen(v),StringLen(cache),StringLen(StringSubstr(v,0,0)),GetLastError());
  cache=StringSubstr(v,0,10);
  bool valid=Snapshot(v);
  PrintFormat("S_DIAG|valid_prefix ok=%d",valid);
  cache="CHANGED";
  bool bad=Snapshot(v);
  PrintFormat("S_DIAG|changed_prefix ok=%d",bad);
  cache="";
  stream="EAX_AR03_A0_R2S\\diag-empty.frm";
  ResetLastError();
  bool empty=Snapshot(v);
  PrintFormat("S_DIAG|empty ok=%d len=%d err=%d",empty,StringLen(v),GetLastError());
}

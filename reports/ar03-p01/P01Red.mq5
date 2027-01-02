#property service
#property strict
#include "Guard.mqh"
// Deliberately weak prefix-only parser. No eligibility path.
void OnStart()
{
   if(!Isolated("S")) return;
   int f=FileOpen("EAX_AR03_A0_R2S\\ref_red_faults.frm",FILE_COMMON|FILE_BIN|FILE_READ|FILE_SHARE_READ|FILE_SHARE_WRITE);
   if(f==INVALID_HANDLE) return;
   uchar bytes[];
   uint n=FileReadArray(f,bytes,0,8192);
   FileClose(f);
   string lines[];
   int count=StringSplit(CharArrayToString(bytes,0,(int)n,CP_UTF8),10,lines);
   int admitted=0;
   for(int i=0;i<count;i++)
      if(StringFind(lines[i],"@A0V1|TYPE=REF|")==0) admitted++;
   PrintFormat("P01|RED frames=%d refs_admitted=%d expected=1 eligibility=0",count,admitted);
}

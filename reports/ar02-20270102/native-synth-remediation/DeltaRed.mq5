#property strict
#property service
#define SUB_TAG "DeltaRed|"
#define SUB_MODE_NAME "RED"
#define SUB_MUTANT 0
#define SUB_CAPTURE_90 0
#define OnStart ArchivedMain
#include "AR02SubjectKernel.mqh"
#undef OnStart
void OnStart()
{
   NativeBinding e;
   e.Reset(1,1);
   SubSample old,now,back;
   bool ok=EnsureFixtureReady(FINAL) && e.Configure(PROV_MACD,20.0,81,PERIOD_M15,"red",FINAL,1470)
      && e.ReadClosedBar(0,FINAL,1485,old) && e.Accept(old) && old.dir!=0
      && old.open>e.m_baseline[0] && e.LedgerSize()==0
      && e.Configure(PROV_MACD,20.0,81,PERIOD_M15,"red",FINAL,1500)
      && e.ReadClosedBar(0,FINAL,1500,now) && e.Accept(now) && now.dir!=0
      && old.identity==now.identity && old.generation==now.generation;
   PrintFormat("DeltaRed|ready=%d old=%I64d current=%I64d baseline=%I64d dir=%d gen=%d cut=%d ledger=%d",
      ok,old.open,now.open,e.m_baseline[0],old.dir,old.generation,e.m_cutoff_min,e.LedgerSize());
   if(ok)
   {
      bool accepted=e.Accept(old);
      bool delivered=e.Entry(old,true);
      PrintFormat("DeltaRed|stale_accepted=%d delivered=%d ledger=%d",accepted,delivered,e.LedgerSize());
      bool read=e.ReadClosedBar(0,FINAL,1485,back);
      PrintFormat("DeltaRed|reverse=%d cut=%d",read,e.m_cutoff_min);
   }
   e.Drop("red",FINAL);
   Print("DeltaRed|END");
}

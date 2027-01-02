// External decision times on the manufactured grid only.
void CheckFreshness(int cut)
{
   NativeBinding e;
   e.Reset(1,1);
   bool init=e.Configure(PROV_MACD,20.0,81,PERIOD_M15,"reg",FINAL,1470);
   SubSample stale[3],latest[3],back,bad;
   bool cached=init && e.Advance(1485);
   for(int j=0;j<3;j++)
      if(!e.ReadClosedBar(j,FINAL,1485,stale[j]) || !e.Accept(stale[j]) || stale[j].dir==0) cached=false;
   bool advanced=e.Configure(PROV_MACD,20.0,81,PERIOD_M15,"reg",FINAL,cut);
   SubCheck(StringFormat("cache_%d",cut),cached && advanced && e.LedgerSize()==0);
   for(int j=0;j<3;j++)
   {
      int w=(j==0?1:(j==1?5:15));
      int end=cut-cut%w;
      string key=StringFormat("_%d_m%d",cut,w);
      bool current=e.ReadClosedBar(j,FINAL,cut,latest[j]) && latest[j].dir!=0
         && latest[j].close==epoch+end*60 && latest[j].open==epoch+(end-w)*60 && e.Accept(latest[j]);
      SubCheck("latest"+key,current);
      if(!current) continue;
      int n=e.LedgerSize();
      // At cut 1499 M15 still ends at 1485. Use the preceding bar for the freshness check.
      SubSample old=stale[j];
      bool earlier=true;
      if(end==1485) earlier=e.ReadClosedBar(j,FINAL,1470,old);
      bool denied=!e.Accept(old) && !e.Entry(old,true);
      SubCheck("stale"+key,earlier && denied && n==e.LedgerSize());
      bool reverse=e.ReadClosedBar(j,FINAL,end-w,back);
      SubCheck("reverse"+key,reverse && e.Cutoff()==cut && !e.Accept(back) && !e.Entry(back,true));
      bad=latest[j]; bad.open+=w*60; bad.close+=w*60;
      SubCheck("future"+key,!e.Accept(bad) && !e.Entry(bad,true));
      bad=latest[j]; bad.generation++;
      bool invalid=!e.Entry(bad,true);
      bad=latest[j]; bad.dir=2;
      SubCheck("invalid"+key,invalid && !e.Entry(bad,true) && !e.Entry(latest[j],false) && e.LedgerSize()==n);
      bool once=e.Entry(latest[j],true);
      SubCheck("once"+key,once && !e.Entry(latest[j],true) && e.LedgerSize()==n+1);
   }
   SubCheck(StringFormat("monotonic_%d",cut),!e.Advance(cut-1) && !e.Advance(FINAL+1)
      && !e.Configure(PROV_MACD,20.0,81,PERIOD_M15,"reg",FINAL,1470)
      && e.Cutoff()==cut && !e.m_authorized);
   e.Drop("reg",FINAL);
}

void RestartCase(bool first)
{
   NativeBinding e;
   e.Reset(1,1);
   int start=first?1470:1485;
   SubSample pre,eq,next;
   bool init=e.Configure(PROV_MACD,20.0,81,PERIOD_M15,"reg",FINAL,start) && e.LedgerSize()==0;
   bool read=init && e.ReadClosedBar(0,FINAL,start-15,pre) && e.ReadClosedBar(0,FINAL,start,eq)
       && e.Accept(eq) && eq.dir!=0 && eq.open==e.m_baseline[0];
   bool before=read && !e.Entry(pre,true);
   bool equal=read && e.Entry(eq,true);
   PrintFormat(SUB_TAG+"START cut=%d slot=1 tf=1 open=%I64d gen=%d dir=%d equal=%d ledger=%d",
               start,eq.open,e.m_generation,eq.dir,equal,e.LedgerSize());
   SubCheck("baseline_unused",before && !equal && e.LedgerSize()==0);
   bool got=e.Advance(start+15) && e.ReadClosedBar(0,FINAL,start+15,next) && e.Entry(next,true);
   bool dup=e.Entry(next,true);
   PrintFormat(SUB_TAG+"NEXT cut=%d slot=1 tf=1 open=%I64d dir=%d delivered=%d duplicate=%d ledger=%d",
               start+15,next.open,next.dir,got,dup,e.LedgerSize());
   SubCheck("next_once",got && !dup && e.LedgerSize()==1);
   e.Drop("reg",FINAL);
}

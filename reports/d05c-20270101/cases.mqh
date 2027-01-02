void Check(string id,bool pass)
{
   if(!pass)failures++;
   PrintFormat(TAG+"CHECK %s ok=%d",id,pass);
}

void GuardCases(const Sample &s)
{
   Sample changed=s;
   changed.generation--;
   Check("stale_generation",!e.Accept(changed));
   changed=s;changed.tf=PERIOD_H1;
   Check("wrong_tf",!e.Accept(changed));
   changed=s;changed.identity+=":old";
   Check("wrong_identity",!e.Accept(changed));
   changed=s;changed.close-=PeriodSeconds(changed.tf);changed.open-=PeriodSeconds(changed.tf);
   Check("old_source_gap",!e.Accept(changed));
   changed=s;changed.close+=PeriodSeconds(changed.tf);changed.open+=PeriodSeconds(changed.tf);
   Check("forming_source",!e.Accept(changed));
   changed=s;changed.complete=false;
   Check("incomplete",!e.Accept(changed));
   changed=s;changed.a=EMPTY_VALUE;
   Check("empty_buffer",!e.Accept(changed));
   Check("freshness_positive_fixture",DecisionFresh(true,true,true,true,5,5,1000,1000));
   Check("freshness_unattested",!DecisionFresh(true,true,true,false,5,5,1000,1000));
   Check("freshness_advanced_quote",!DecisionFresh(true,true,true,true,5,5,1001,1000));
   Check("freshness_old_epoch",!DecisionFresh(true,true,true,true,5,4,1000,1000));
   Check("freshness_disconnected",!DecisionFresh(false,true,true,true,5,5,1000,1000));
   Check("freshness_unsync",!DecisionFresh(true,false,true,true,5,5,1000,1000));
   Check("freshness_noncausal",!DecisionFresh(true,true,false,true,5,5,1000,1000));
   bool fresh=DecisionFresh(true,true,true,true,5,5,1000,1000);
   bool changed_quote=DecisionFresh(true,true,true,true,5,5,1001,1000);
   Check("changed_quote_no_delivery",!e.Deliver(s,changed_quote));
   if(MODE!=2)
   {
      Check("first_signal",e.Deliver(s,fresh));
      Check("duplicate_signal",!e.Deliver(s,fresh));
   }
}

void InvalidStaticCases(const Sample &original)
{
   int generation=e.generation;
   int handle=e.handles[0];
   Check("invalid_period_preserved",!e.Configure(JACK,1.0,81,PERIOD_M15)
      &&e.generation==generation&&e.handles[0]==handle&&e.Accept(original));
   Check("invalid_rms_preserved",!e.Configure(JACK,20.0,1,PERIOD_M15)
      &&e.generation==generation&&e.handles[0]==handle&&e.Accept(original));
   Check("duplicate_tf_preserved",!e.Configure(JACK,20.0,81,PERIOD_M5)
      &&e.generation==generation&&e.handles[0]==handle&&e.Accept(original));
}

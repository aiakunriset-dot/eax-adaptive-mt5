void Case(string name,bool actual,bool want,bool print=true)
{
   if(actual!=want) failures++;
   if(print || actual!=want) PrintFormat(TAG+"CHECK %s got=%d expected=%d",name,actual,want);
}
void FreshCases()
{
   // Synthetic arrival evidence. Units are ms in one fixture clock domain.
   Proof p; p.epoch=1;p.generation=7;p.quote=1000;p.attested_quote=1000;p.verified=true;
   Case("certified",Gate(true,true,true,1,7,p),true);
   Case("same_tick_certified",Gate(true,true,true,1,7,p),true);
   p.verified=false;
   Case("frozen",Gate(true,true,true,1,7,p),false);
   p.quote=1100;
   Case("delayed_advances",Gate(true,true,true,1,7,p),false);
   p.verified=true;
   Case("backlog_wrong_attested_tick",Gate(true,true,true,1,7,p),false);
   Case("disconnect",Gate(false,true,true,1,7,p),false);
   p.quote=1000;
   Case("disconnect_with_prior_valid_proof",Gate(false,true,true,1,7,p),false);
   Case("reconnect_reject_old_epoch",Gate(true,true,true,2,7,p),false);
   p.epoch=2;p.quote=1200;p.attested_quote=1200;
   Case("reconnect_certified",Gate(true,true,true,2,7,p),true);
   Case("reinit_reject_old_epoch",Gate(true,true,true,3,7,p),false);
   p.epoch=3;
   Case("reinit_certified",Gate(true,true,true,3,7,p),true);
   Case("reload_reject_old_generation",Gate(true,true,true,3,8,p),false);
   Case("not_synchronized",Gate(true,false,true,3,7,p),false);
   Case("noncausal",Gate(true,true,false,3,7,p),false);
   Case("quote_at_close",Causal(1000,1.0,1.1,1,1000),true);
   Case("quote_before_close",Causal(999,1.0,1.1,1,1000),false);
   Case("quote_from_future",Causal(1001,1.0,1.1,1,1000),false);
   Case("crossed_quote",Causal(1000,1.1,1.0,1,1000),false);
   Case("zero_bid",Causal(1000,0.0,1.0,1,1000),false);
   Case("warmup_boundary",Warm(40,1,40),false);
   Case("warmup_exact",Warm(41,1,40),true);
   Case("short_copy",Usable(0,1,0,0),false);
   Case("empty_buffer",Usable(1,1,EMPTY_VALUE,0),false);
   Case("valid_equal_none",Usable(1,1,0,0)&&Side(0,0)==0,true);
   Case("valid_buy",Side(1,0)==1,true);
   Case("valid_sell",Side(0,1)==-1,true);
   Case("mtf_buy",And(3,1,1,1)==1,true);
   Case("mtf_sell",And(2,-1,-1,1)==-1,true);
   Case("mtf_disagree",And(2,1,-1,1)==0,true);
   Case("mtf_none",And(3,1,1,0)==0,true);
   Case("mtf_invalid",And(3,1,1,INVALID_DIRECTION)==INVALID_DIRECTION,true);
}
void Emit(string tag,int n,const Observation &o)
{
   PrintFormat(TAG+"SAMPLE %s frame=%d tf=%d open=%I64d close=%I64d cutoff=%I64d shift=%d history_first=%I64d bars=%d main=%.16g signal=%.16g dir=%d gen=%d",
     tag,n,(int)o.tf,(long)o.open,(long)o.close,(long)o.cutoff,o.shift,(long)o.first,o.bars,o.main,o.signal,o.direction,o.generation);
}
bool Equal(const Observation &a,const Observation &b)
{
   return a.open==b.open && a.close==b.close && a.tf==b.tf && a.direction==b.direction
      && MathAbs(a.main-b.main)<=1e-12 && MathAbs(a.signal-b.signal)<=1e-12;
}

// Bounded assertions for the existing native D05-B fixture.
void CopyObservations(const Observation &source[],Observation &target[])
{
   for(int i=0;i<ArraySize(source);i++)target[i]=source[i];
}

void TestEligibility(Observation &es[],Observation &rs[])
{
   // Native values are logged by Snapshot. Only the state transforms below
   // are injected, so the truth table does not depend on market direction.
   Proof f;
   f.verified=false;f.epoch=2;f.generation=e.generation;
   f.quote=f.attested_quote=(long)cutoff*1000;
   Proof g=f;g.generation=r.generation;
   Check("R02","native_without_attestation",Eligible(es,3,rs,3,true,true,true,2,f,g)==0);
   for(int i=0;i<3;i++){es[i].direction=1;rs[i].permission=true;}
   Check("R02","controlled_unattested_positive_inputs",Eligible(es,3,rs,3,true,true,true,2,f,g)==0);
   f.verified=true;g.verified=true;
   Check("R04","unanimous_buy_permission_all_three",Eligible(es,3,rs,3,true,true,true,2,f,g)==1);
   Check("R02","disconnect",Eligible(es,3,rs,3,false,true,true,2,f,g)==0);
   Check("R02","unsynchronized",Eligible(es,3,rs,3,true,false,true,2,f,g)==0);
   Check("R02","causal_data_required",Eligible(es,3,rs,3,true,true,false,2,f,g)==0);
   Check("R02","old_epoch",Eligible(es,3,rs,3,true,true,true,3,f,g)==0);
   Proof wrong=f;
   wrong.generation--;
   Check("R02","old_generation",Eligible(es,3,rs,3,true,true,true,2,wrong,g)==0);
   wrong=f;wrong.attested_quote--;
   Check("R02","wrong_attested_quote",Eligible(es,3,rs,3,true,true,true,2,wrong,g)==0);
   Check("R04","missing_directional_frame",Eligible(es,2,rs,3,true,true,true,2,f,g)==0);
   Check("R04","missing_permission_frame",Eligible(es,3,rs,2,true,true,true,2,f,g)==0);
   Observation altered[3];CopyObservations(es,altered);
   altered[2]=es[1];
   Check("R04","duplicate_frame",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].tf=PERIOD_M30;
   Check("R01","wrong_tf_identity",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].key+=":wrong";
   Check("R01","wrong_typed_identity",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].generation--;
   Check("R01","old_observation_generation",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].at--;
   Check("R04","mixed_cutoff",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].source-=PeriodSeconds(altered[2].tf);altered[2].close-=PeriodSeconds(altered[2].tf);
   Check("R06","prior_bar_gap",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2]=es[2];altered[2].direction=0;
   Check("R04","direction_none",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   altered[2].direction=-1;
   Check("R04","direction_disagreement",Eligible(altered,3,rs,3,true,true,true,2,f,g)==0);
   for(int i=0;i<3;i++)es[i].direction=-1;
   rs[2].permission=false;
   Check("R04","r1_blocks",Eligible(es,3,rs,3,true,true,true,2,f,g)==0);
   rs[2].permission=true;rs[2].complete=false;
   Check("R04","r1_unvalidated_recovery_blocks",Eligible(es,3,rs,3,true,true,true,2,f,g)==0);
   rs[2].complete=true;
   Check("R04","unanimous_sell_r1_revalidated",Eligible(es,3,rs,3,true,true,true,2,f,g)==-1);
}

void TestIdentity(const Observation &old)
{
   int generation=e.generation;
   int first=e.handles[0];
   Check("R01","identical_config_noop",e.Configure(RSI,3,14,PERIOD_M15)&&e.generation==generation&&e.handles[0]==first);
   Check("R01","period_only_rebind",e.Configure(RSI,3,21,PERIOD_M15)&&e.generation==generation+1&&!e.Consume(old));
   generation=e.generation;
   Check("R01","tf_only_rebind",e.Configure(RSI,3,21,PERIOD_M30)&&e.generation==generation+1&&!e.Consume(old));
   Check("R01","restored_but_old_observation_rejected",e.Configure(RSI,3,14,PERIOD_M15)&&!e.Consume(old));
}

void TestShared(const Observation &peer_before)
{
   int generation=peer.generation,h=peer.handles[0];
   int api_before=release_attempts;
   e.Drop();
   Check("R03","drop_keeps_peer_alias",release_attempts==api_before&&peer.handles[0]==h);
   Check("R03","forced_tf2_rollback",!e.Configure(MACD,2,14,PERIOD_M15,1)&&!e.valid&&e.handles[0]==INVALID_HANDLE);
   Check("R03","rollback_keeps_peer_alias",release_attempts==api_before&&peer.handles[0]==h);
   Observation after;double raw,signal;
   bool read=peer.Read(0,after,raw,signal);
   Check("R03","peer_reads_after_drop_and_rollback",read&&peer.Consume(after)&&peer.generation==generation
      && after.source==peer_before.source&&after.direction==peer_before.direction);
}

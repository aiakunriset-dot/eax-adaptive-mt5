// Inputs below are fixture controls; identity, bar, generation and slot come from native Read.
Sample DirectionSample(const Sample &native_sample,int direction)
{
   Sample out=native_sample;
   out.direction=direction;
   out.a=(double)direction;
   out.b=e.provider==JACK?(double)direction:0.0;
   return out;
}

void RejectDirection(string label,const Sample &sample)
{
   datetime previous=e.delivered[sample.index];
   bool accepted=e.Accept(sample);
   bool delivered=e.Deliver(sample,true);
   Check(label,!accepted&&!delivered&&e.delivered[sample.index]==previous);
   // Isolate this negative control so a RED failure cannot mask the next scenario.
   e.delivered[sample.index]=previous;
}

void DirectionCases(string label,const Sample &buy_context,const Sample &sell_context)
{
   Sample buy=DirectionSample(buy_context,1);
   Sample sell=DirectionSample(sell_context,-1);
   Sample none=DirectionSample(buy_context,0);
   Check(label+"buy_accept",e.Accept(buy));
   Check(label+"sell_accept",e.Accept(sell));
   datetime previous=e.delivered[none.index];
   Check(label+"none_accept_no_delivery",e.Accept(none)&&!e.Deliver(none,true)&&e.delivered[none.index]==previous);
   Sample bad=buy;bad.direction=2;
   RejectDirection(label+"high_direction",bad);
   bad=sell;bad.direction=-2;
   RejectDirection(label+"low_direction",bad);
   bad=buy;bad.direction=-1;
   RejectDirection(label+"buy_mismatch",bad);
   bad=sell;bad.direction=1;
   RejectDirection(label+"sell_mismatch",bad);
   bad=none;bad.direction=1;
   RejectDirection(label+"none_mismatch",bad);
   bad=buy;bad.b=2.0;
   RejectDirection(label+"buffer_mismatch",bad);
   bad=buy;bad.a=EMPTY_VALUE;
   RejectDirection(label+"invalid_value",bad);
   bad=buy;bad.complete=false;
   RejectDirection(label+"incomplete",bad);
   bad=buy;bad.direction=2;
   previous=e.delivered[buy.index];
   bool invalid_delivered=e.Deliver(bad,true);
   bool state_preserved=e.delivered[buy.index]==previous;
   bool buy_delivered=e.Deliver(buy,true);
   bool duplicate=e.Deliver(buy,true);
   Check(label+"invalid_preserves_first_delivery",!invalid_delivered&&state_preserved&&buy_delivered&&!duplicate);
   Check(label+"sell_delivery",e.Deliver(sell,true)&&!e.Deliver(sell,true));
}

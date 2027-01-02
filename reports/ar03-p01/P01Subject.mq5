#property strict
#property service
#include "Guard.mqh"
#include "AR03A0Frame.mqh"
#define CHANNEL "EAX_AR03_A0_R2S\\"
#define ID "|ROLE=R|RUN=P01_SYNTH_GREEN_01|EPOCH=1"
#define IDRED "|ROLE=R|RUN=P01_RED_01|EPOCH=2"
#define CAP 16384
#define LIMIT 768
int logfd=INVALID_HANDLE, failed=0, tests=0;
string tag;
ulong stopAt=0;
void Note(string s){FileWriteString(logfd,s+"\n");FileFlush(logfd);}
void Check(string name,bool ok)
{
   tests++;
   if(!ok) failed++;
   Note(StringFormat("CHECK %s %d",name,ok));
}
bool Decode(string line,string &body)
{
   int n=StringLen(line);
   if(n<21 || n>LIMIT || StringFind(line,A0_FRAME_PREFIX)!=0) return false;
   for(int i=0;i<n-1;i++)
   {
      ushort c=StringGetCharacter(line,i);
      if(c<33 || c>126) return false;
   }
   body=StringSubstr(line,6,n-20);
   return A0FrameLine(body)==line;
}
bool Number(string token,string key,long &v,bool sign=false)
{
   if(StringFind(token,key+"=")!=0) return false;
   string raw=StringSubstr(token,StringLen(key)+1);
   v=StringToInteger(raw);
   return (sign || v>=0) && (string)v==raw;
}
bool Header(string s,bool red=false)
{
   string prefix=red?"|ROLE=R|MODE=SYNTH|RUN=P01_RED_01|EPOCH=2":"|ROLE=R|MODE=SYNTH|RUN=P01_SYNTH_GREEN_01|EPOCH=1";
   return s=="TYPE=HDR|SCHEMA=A0V1"+prefix+"|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=12|HARD_STOP_MS=15000|COMMON_ISO="+tag;
}
bool ClockFields(string s,int id,long &mid)
{
   string a[];
   long step,span,rep,lo,hi,q,dr;
   if(StringSplit(s,'|',a)!=13 || StringFind(s,"TYPE=BRK"+ID+"|BRK_ID="+(string)id+"|SAMPLES=128|")!=0
      || !Number(a[6],"MIN_STEP_MS",step) || !Number(a[7],"MAX_SPAN_MS",span)
      || !Number(a[8],"REPEATS",rep) || !Number(a[9],"OFF_LOW_US",lo,true)
      || !Number(a[10],"OFF_HIGH_US",hi,true) || !Number(a[11],"QUANT_US",q)
      || !Number(a[12],"DRIFT_US",dr,true) || rep>127 || lo>hi || span>15000 || step>15000
      || (step==0)!=(rep==127) || q!=(step==0?16000:step*1000)) return false;
   long m=lo+(hi-lo)/2;
   if(dr!=(id==1?0:m-mid)) return false;
   mid=m;
   return true;
}
bool Seq(string s,int seq,bool red=false)
{
   return StringFind(s,"TYPE=REF"+(red?IDRED:ID)+"|SEQ="+(string)seq+"|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|")==0;
}
string Tuple(int p)
{
   A0DoubleBits b,a;
   b.x=2500.0+0.05*p;
   a.x=b.x+0.20;
   return StringFormat("|SRV_MSC=%I64d|BID_U64=%I64u|ASK_U64=%I64u|LAST_U64=0|VOL=%d|FLAGS=6|FEED_SEQ=%d",
      1700000000000+(long)p*1000,b.u,a.u,10+p%5,1000+p);
}
bool Ref(string s,int seq,int p,long &rb,long &ra,long &loc)
{
   string a[];
   long unc;
   if(!Seq(s,seq) || StringSplit(s,'|',a)!=18 || !Number(a[7],"HOST_B_MS",rb)
      || !Number(a[8],"LOC_US",loc) || !Number(a[9],"HOST_A_MS",ra)
      || !Number(a[10],"POLL_UNC_US",unc) || rb>ra || ra-rb>15000
      || unc!=100000+(ra-rb)*1000) return false;
   string tuple=Tuple(p);
   return StringSubstr(s,StringLen(s)-StringLen(tuple))==tuple;
}
bool Slot(string s,int p,int seq,long &start,long &last)
{
   string a[];
   long sched,actual,late;
   string status=p==5?"AMBIGUOUS_REPEAT":(p==8?"QUIET":"OK");
   int link=(p==5 || p==8)?0:seq;
   if(StringSplit(s,'|',a)!=10 || StringFind(s,"TYPE=SLOT"+ID+"|PROBE="+(string)p+"|")!=0
      || !Number(a[5],"SCHED_MS",sched) || !Number(a[6],"ACTUAL_MS",actual)
      || !Number(a[7],"LATE_MS",late) || actual<sched || actual-sched!=late
      || a[8]!="STATUS="+status || a[9]!="REF_SEQ="+(string)link) return false;
   if(p==1) start=sched;
   if(sched!=start+(p-1)*100 || actual>=start+15000 || actual<last) return false;
   last=actual;
   return true;
}
bool Seal(string s,long start,long last,uint running)
{
   string a[];
   long finish;
   return StringSplit(s,'|',a)==14 && Number(a[12],"STOP_HOST_MS",finish)
      && finish>=last && finish<start+15000 &&
      s=="TYPE=SEAL"+ID+"|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=10|REF_COUNT=10|SLOT_COUNT=12|MISSED_SLOTS=0|AMBIG_REPEATS=1|BRK_COUNT=2|STOP_HOST_MS="
      +(string)finish+StringFormat("|MASTER_CRC=%08X",running^(uint)0xFFFFFFFF);
}
bool Available(long r,long eb,long ea,long decision,long stored,bool present)
{
   return present && r>=0 && r<=eb && eb<=ea && ea<=decision && stored==ea;
}
bool Bounded(bool observedStep,bool independentBound){return observedStep && independentBound;}
// Supplement rapid samples with an empirical host resolution trace. No upper error bound implied.
bool SampleSteps()
{
   ulong prev=0;
   for(int i=0;i<128;i++)
   {
      ulong h=GetTickCount64(), l=GetMicrosecondCount(), a=GetTickCount64();
      if(h<prev || a<h || a>=stopAt || IsStopped()) return false;
      Note(StringFormat("STEP i=%d b=%I64u local=%I64u a=%I64u",i,h,l,a));
      prev=a;
      Sleep(1);
   }
   return true;
}
bool Bracket(int id,long &mid)
{
   A0BracketSummary b;
   if(!A0MeasureClockBrackets(128,b,mid,id>1)) return false;
   mid=(b.off_low_us+b.off_high_us)/2;
   Note(StringFormat("BRK id=%d samples=128 step=%I64u span=%I64u repeats=%d lo=%I64d hi=%I64d quant=%I64d drift=%I64d bounded=%d",
        id,b.min_step_ms,b.max_span_ms,b.repeats,b.off_low_us,b.off_high_us,b.quant_us,b.drift_us,Bounded(b.min_step_ms>0,false)));
   return true;
}
int OpenRead(string file)
{
   return FileOpen(CHANNEL+file,FILE_READ|FILE_BIN|FILE_COMMON|FILE_SHARE_READ|FILE_SHARE_WRITE);
}
string Change(string s,string orig,string replacement)
{
   if(StringReplace(s,orig,replacement)!=1) return "";
   return s;
}
void Controls()
{
   int f=OpenRead("ref_red_faults.frm");
   if(f==INVALID_HANDLE){Check("red_open",false);return;}
   uchar buf[];
   int n=(int)FileReadArray(f,buf,0,8192);
   FileClose(f);
   string a[],body;
   int count=StringSplit(CharArrayToString(buf,0,n,CP_UTF8),10,a);
   Check("red_count",count==8);
   if(count!=8) return;
   Check("red_header",Decode(a[0]+"\n",body) && Header(body,true));
   Check("red_first_prefix",Decode(a[1]+"\n",body) && Seq(body,1,true));
   string cases[4]={"duplicate","gap","old_epoch","role"};
   for(int i=2;i<=5;i++) Check(cases[i-2],Decode(a[i]+"\n",body) && !Seq(body,2,true));
   Check("crc",!Decode(a[6]+"\n",body));
   Check("partial",!Decode(a[7],body));
   Check("missing",!Available(1,2,3,4,3,false));
   Check("late",!Available(1,2,4,3,4,true));
   Check("backdate",!Available(3,1,2,4,2,true));
   Check("cache_renewal",!Available(1,2,4,5,3,true));
   Check("inverted",!Available(1,3,2,5,2,true));
   Check("uncertainty",!Bounded(true,false) && !Bounded(false,true));
   Check("prospective",Available(1,2,3,4,3,true));
}

// A single bounded transaction. No offline join can set these timestamps.
int frames=0,refs=0,slots=0,parts=0;
uint chain=0xFFFFFFFF;
long rmid=0,startR=0,lastSlot=0,lastR=0,lastLoc=-1;
bool pending=false;
string expected[13];
bool Consume(string line)
{
   string s;
   if(!Decode(line,s)) return false;
   if(frames==0)
   {
      if(!Header(s)) return false;
      Check("wrong_run",!Header(Change(s,"GREEN_01","GREEN_02")));
      Check("unknown_field",!Header(s+"|OTHER=1"));
      Check("unknown_schema",!Header(Change(s,"A0V1","A0V2")));
      string scratch;
      Check("truncated",!Decode(StringSubstr(line,0,StringLen(line)-1),scratch));
   }
   else if(frames==1 || frames==24)
   {
      if(!ClockFields(s,frames==1?1:2,rmid)) return false;
   }
   else if(frames==25)
   {
      if(refs!=10 || slots!=12 || pending || !Seal(s,startR,lastSlot,chain)) return false;
      Check("seal_count",!Seal(Change(s,"SLOT_COUNT=12","SLOT_COUNT=11"),startR,lastSlot,chain));
      Check("chain",!Seal(s,startR,lastSlot,chain^1));
      Check("hard_limit",!Seal(s,startR-15000,lastSlot,chain));
      frames++;
      return true;
   }
   else if(frames>25) return false;
   else
   {
      int p=slots+1;
      if(p>12) return false;
      if(!pending && p!=5 && p!=8)
      {
         long rb,ra,rl;
         if(!Ref(s,refs+1,p,rb,ra,rl) || rb<lastR || rl<=lastLoc || StringFind(s,expected[p])<0) return false;
         // E encloses publication of the complete matched record to the shadow reader.
         long eb=(long)GetTickCount64();
         long el=(long)GetMicrosecondCount();
         lastR=ra; lastLoc=rl; refs++; pending=true;
         long ea=(long)GetTickCount64();
         // A separate decision probe must be strictly later in host ticks.
         while(GetTickCount64()<stopAt && (long)GetTickCount64()<=ea && !IsStopped()) Sleep(1);
         long decision=(long)GetTickCount64();
         if(decision<=ea || IsStopped()) return false;
         if(!Available(ra,eb,ea,decision,ea,true) || (ulong)decision>=stopAt) return false;
         Note(StringFormat("RECEIPT seq=%d p=%d rb=%I64d ra=%I64d eb=%I64d el=%I64d ea=%I64d d=%I64d eligible=0",refs,p,rb,ra,eb,el,ea,decision));
         if(p==1)
         {
            long b,a,l;
            Check("flags_domain",!Ref(Change(s,"FLAGS=6","FLAGS=9"),1,1,b,a,l));
            Check("out_of_order",!Ref(s,3,1,b,a,l));
            Check("tuple",!Ref(Change(s,"FEED_SEQ=1001","FEED_SEQ=1002"),1,1,b,a,l));
            Check("bad_clock",!Ref(Change(s,"HOST_B_MS="+(string)rb,"HOST_B_MS="+(string)(ra+1)),1,1,b,a,l));
            Check("bad_type",!Ref(Change(s,"VOL=11","VOL=11x"),1,1,b,a,l));
         }
      }
      else
      {
         if(!Slot(s,p,refs,startR,lastSlot) || (pending && (lastR<lastSlot || lastR>=startR+15000))) return false;
         if(p==1)
         {
            long st=startR,ls=lastSlot;
            Check("missing_slot",!Slot(s,2,refs,st,ls));
            Check("status_domain",!Slot(Change(s,"STATUS=OK","STATUS=OTHER"),1,refs,st,ls));
         }
         pending=false; slots++;
      }
   }
   chain=A0ChainCrc(chain,s);
   frames++;
   return true;
}
bool Observe()
{
   string tail="";
   int pos=0;
   ulong prior=0;
   bool split=false;
   while(!IsStopped() && GetTickCount64()<stopAt)
   {
      int f=OpenRead("ref_stream.frm");
      if(f==INVALID_HANDLE){Sleep(10);continue;}
      ulong size=FileSize(f);
      if(size<prior || size>CAP || !FileSeek(f,pos,SEEK_SET)){FileClose(f);return false;}
      prior=size;
      uchar bytes[];
      // Withhold the final 13 bytes of the first incomplete stream snapshot.
      // Close and reopen the reader with a bounded tail while R is appending.
      int until=(int)size;
      if(!split && size>200 && size<4000)
      {
         until-=13;
         split=true;
      }
      while(pos<until)
      {
         int want=MathMin(37,until-pos);
         if((int)FileReadArray(f,bytes,0,want)!=want){FileClose(f);return false;}
         pos+=want;
         for(int i=0;i<want;i++)
         {
            if(bytes[i]!=10 && (bytes[i]<33 || bytes[i]>126)){FileClose(f);return false;}
            tail+=CharToString(bytes[i]);
            if(StringLen(tail)>LIMIT || GetTickCount64()>=stopAt){FileClose(f);return false;}
            if(bytes[i]==10)
            {
               if(!Consume(tail)){FileClose(f);return false;}
               tail="";
            }
         }
         if(tail!="") parts++;
      }
      FileClose(f);
      Note(StringFormat("POLL host=%I64u bytes=%d frames=%d partial=%d",GetTickCount64(),pos,frames,StringLen(tail)));
      if(frames==26) return tail=="" && parts>0 && split && GetTickCount64()<stopAt;
      Sleep(10);
   }
   return false;
}
void OnStart()
{
   if(!Isolated("S") || !A0IsCommonPathIsolated(tag)) return;
#ifdef DEADLINE_TEST
   string output="stop.txt";
#else
   string output="subject.txt";
#endif
   logfd=FileOpen(output,FILE_WRITE|FILE_BIN|FILE_ANSI);
   if(logfd==INVALID_HANDLE) return;
   ulong began=GetTickCount64();
   long mid=0;
   Check("clock_start",Bracket(1,mid));
   Controls();
#ifdef DEADLINE_TEST
   stopAt=began+400;
   bool got=Observe();
   Check("deadline",!got && GetTickCount64()>=stopAt && frames==0);
#else
   stopAt=began+15000;
   Check("step_trace",SampleSteps());
   // Independent local manufacture. S records first observation, never R-derived time.
   for(int i=1;i<=12;i++)
   {
      if(i==5 || i==8) continue;
      ulong sb=GetTickCount64(),sl=GetMicrosecondCount();
      expected[i]=Tuple(i);
      ulong sa=GetTickCount64();
      Note(StringFormat("SYNTH p=%d sb=%I64u sl=%I64u sa=%I64u",i,sb,sl,sa)+expected[i]);
   }
   bool got=Observe();
   Check("complete",got);
#endif
   ulong ended=GetTickCount64();
   Check("clock_end",Bracket(2,mid));
   string summary=StringFormat("END start=%I64u limit=%I64u end=%I64u tests=%d failed=%d frames=%d refs=%d slots=%d fragments=%d eligible=0",
      began,stopAt,ended,tests,failed,frames,refs,slots,parts);
   Note(summary);
   FileClose(logfd);
   Print("P01|",summary);
}

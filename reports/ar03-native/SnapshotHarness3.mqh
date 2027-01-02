#property strict
#property service
// Synthetic P01 only. Compile with a fresh S_binding.mqh paired by the launcher.
#include "S_binding.mqh"
#include "AR03A0FrameV2.mqh"

enum Fault { S_NONE,S_FAIL_E,S_SHORT_E,S_FAIL_POLL,S_FAIL_END,S_RENEW,S_CLOCK_RESET,S_CLOCK_JUMP,S_STALE,S_WRONG };
#ifndef S_FAULT
#define S_FAULT S_NONE
#endif
#define CAP 16384
int fd=INVALID_HANDLE,frames=0,refs=0,slots=0,reads=0,parts=0;
uint traceCRC=0xFFFFFFFF,chain=0xFFFFFFFF;
string tag,stream,sid,rid,cache="",tail="";
long began,gate,limit,rstart,cutoff,prevB,prevA,lastSlot,lastLocal=-1,mid;
long seenHost,seenLocal=-1,subjectOffset,snapshotHost,lastB,lastA;
bool published[11],decided[11],pending=false,sealed=false,splitSeen=false;
int closedRefs=0;

long Host(){return (long)GetTickCount64();}
long LocalUs(){return (long)GetMicrosecondCount();}
bool Fresh()
{
   long h=Host();
   return !IsStopped() && h>=seenHost && h<limit && (cutoff==0 || h<cutoff);
}
bool ValidClock(long b,long l,long a)
{
   if(seenLocal<0) subjectOffset=b*1000-l;
   if(b<seenHost || a<b || l<=seenLocal || a>=limit ||
      MathAbs(b*1000-l-subjectOffset)>5000000 || MathAbs(a*1000-l-subjectOffset)>5000000) return false;
   seenHost=a; seenLocal=l;
   return true;
}
bool Emit(string kind,string fields)
{
   int err=0;
   string body="TYPE="+kind+sid+fields;
   if(kind=="E" && S_FAULT==S_SHORT_E)
   {
      uchar buf[];
      int n=StringToCharArray(A0V2FrameLine(body),buf,0,WHOLE_ARRAY,CP_UTF8)-1;
      bool ok=n>1 && A0V2WriteBytesChecked(fd,buf,0,n/2,err);
      PrintFormat("S|SHORT_E class=%s actual=%d expected=%d err=%d",ok?"INJECTED":"GENUINE",ok?n/2:0,n,err);
      return false;
   }
   bool inject=(kind=="E" && S_FAULT==S_FAIL_E) || (kind=="POLL" && S_FAULT==S_FAIL_POLL)
              || (kind=="END" && S_FAULT==S_FAIL_END);
   if(A0V2WriteFramedChecked(fd,body,traceCRC,err,inject)) return true;
   PrintFormat("S|WRITE_FAIL kind=%s class=%s err=%d",kind,inject?"INJECTED":"GENUINE",err);
   return false;
}
bool Begin()
{
   began=Host(); limit=began+15000; seenHost=began;
   if(!Emit("START",StringFormat("|HOST=%I64d|LIMIT=%I64d|COMMON_ISO=%s",began,limit,tag))) return false;
   for(int i=0;i<8;i++)
   {
      long b=Host(),l=LocalUs(),a=Host();
      if(!ValidClock(b,l,a) || !Emit("STEP",StringFormat("|I=%d|B=%I64d|L=%I64d|A=%I64d",i,b,l,a))) return false;
      Sleep(20);
   }
   gate=Host();
   if(gate<seenHost || !Fresh() || FileIsExist(stream,FILE_COMMON) || FileIsExist(S_START_GATE_FILE,FILE_COMMON)) return false;
   string stamp="|HOST="+(string)gate;
   if(!Emit("GATE",stamp)) return false;
   // Only the distinct start marker is writable. R is dispatched after launcher readback.
   int marker=FileOpen(S_START_GATE_FILE,FILE_BIN|FILE_WRITE|FILE_COMMON);
   if(marker==INVALID_HANDLE) return false;
   int err=0;
   uint crc=0xFFFFFFFF;
   bool ok=A0V2WriteFramedChecked(marker,"TYPE=GATE"+sid+stamp,crc,err);
   FileClose(marker);
   if(!ok) PrintFormat("S|GATE_FAIL class=GENUINE err=%d",err);
   seenHost=gate;
   return ok;
}
bool Event(string kind,int seq)
{
   long h=Host(),l=LocalUs();
   if(kind=="COMMIT" && S_FAULT==S_CLOCK_RESET) l=0;
   if(kind=="COMMIT" && S_FAULT==S_CLOCK_JUMP) h+=3600000;
   if(!ValidClock(h,l,h) || h>=cutoff || !Fresh()) return false;
   return Emit(kind,StringFormat("|SEQ=%d|HOST=%I64d|LOCAL=%I64d|ELIGIBLE=0",seq,h,l));
}
bool Publish(int seq)
{
   if(seq<1 || seq>10) return false;
   if(published[seq] || decided[seq] || seq!=closedRefs+1 || !Fresh()) return false;
   if(!Event("E",seq)) return false;
   published[seq]=true;
   if(!Event("COMMIT",seq)) return false;
   if(!Fresh() || !published[seq] || decided[seq] || !Event("D",seq)) return false;
   decided[seq]=true;
   closedRefs++;
   return true;
}
bool Number(string token,string key,long &v)
{
   string raw=StringSubstr(token,StringLen(key)+1);
   v=StringToInteger(raw);
   return token==key+"="+(string)v;
}
string Tuple(int p)
{
   A0V2DoubleBits b,a;
   b.x=2500.0+0.05*p;
   a.x=b.x+0.20;
   return StringFormat("|SRV_MSC=%I64d|BID_U64=%I64u|ASK_U64=%I64u|LAST_U64=0|VOL=%d|FLAGS=6|FEED_SEQ=%d",
      1700000000000+(long)p*1000,b.u,a.u,10+p%5,1000+p);
}
bool Header(string body)
{
   string f[];
   if(StringSplit(body,'|',f)!=13 || !Number(f[10],"START_HOST_MS",rstart)
      || !Number(f[11],"HARD_END_MS",cutoff) || rstart<=gate || rstart>snapshotHost ||
      cutoff!=rstart+S_HARD_STOP_MS) return false;
   lastSlot=rstart;
   string expect="TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH"+StringSubstr(rid,7)+
      "|SYM=EAX_SYN_A0_70102|CADENCE_MS="+(string)S_CADENCE_MS+"|MAX_PROBES="+(string)S_MAX_PROBES+
      "|HARD_STOP_MS="+(string)S_HARD_STOP_MS+
      "|START_HOST_MS="+(string)rstart+"|HARD_END_MS="+(string)cutoff+"|COMMON_ISO="+tag;
   return body==expect && Fresh();
}
bool Bracket(string body,int id)
{
   string f[];
   long small,big,span,rep,lo,hi,drift;
   if(StringSplit(body,'|',f)!=16 ||
      StringFind(body,"TYPE=BRK"+rid+"|BRK_ID="+(string)id+"|RAPID_N=128|SPACED_N=8|")!=0 ||
      !Number(f[7],"MIN_POS_STEP_MS",small) || !Number(f[8],"MAX_POS_STEP_MS",big) ||
      !Number(f[9],"MAX_SPAN_MS",span) || !Number(f[10],"REPEATS",rep) ||
      !Number(f[11],"RAW_OFF_MIN_US",lo) || !Number(f[12],"RAW_OFF_MAX_US",hi) ||
      !Number(f[13],"DIAG_DRIFT_US",drift) || f[14]!="CERT_QUANT_US=UNBOUNDED" || f[15]!="CLOCK_OK=1" ||
      small<0 || big<small || big>15000 || span<0 || span>15000 || rep<0 || rep>127 ||
      lo<0 || hi<lo || hi-lo>5000000 || MathAbs(drift)>5000000) return false;
   long center=lo+(hi-lo)/2;
   if(drift!=(id==1?0:center-mid)) return false;
   mid=center;
   return true;
}
bool Reference(string body,int p,long due)
{
   string f[];
   long b,l,a;
   if(StringSplit(body,'|',f)!=22 || !Number(f[7],"HOST_B_MS",b) || !Number(f[8],"LOC_US",l)
      || !Number(f[9],"HOST_A_MS",a) || b<lastSlot || b<due || b-due>=S_CADENCE_MS ||
      a<b || a>snapshotHost || a>=cutoff || l<=lastLocal ||
      MathAbs(b*1000-l-mid)>5000000 || MathAbs(a*1000-l-mid)>5000000) return false;
   string expect="TYPE=REF"+rid+"|SEQ="+(string)(refs+1)+"|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL"+
      StringFormat("|HOST_B_MS=%I64d|LOC_US=%I64d|HOST_A_MS=%I64d|PREV_POLL_HB_MS=%I64d|PREV_POLL_HA_MS=%I64d",
         b,l,a,prevB,prevA)+StringFormat("|POLL_GAP_LOW_MS=%I64d|POLL_GAP_HIGH_MS=%I64d|POLL_GAP_STATUS=%s",
         refs==0?-1:b-prevA,refs==0?-1:a-prevB,refs==0?"UNAVAILABLE_NO_PREDECESSOR":"OBSERVED_DETECTION_WINDOW")+Tuple(p);
   if(body!=expect || !Publish(refs+1)) return false;
   lastB=b; lastA=a; lastLocal=l;
   refs++; pending=true;
   if(S_FAULT==S_RENEW)
   {
      if(Publish(refs)) return false;
      PrintFormat("S|RENEW_REJECTED seq=%d",refs);
   }
   return true;
}

bool Slot(string body,int p,long due,string status)
{
   string f[];
   long b,a;
   if(StringSplit(body,'|',f)!=11 || !Number(f[6],"ACTUAL_MS",b) || !Number(f[7],"ACTUAL_END_MS",a)
      || b<lastSlot || b<due || a<b || a>snapshotHost || a>=cutoff ||
      (b-due>=S_CADENCE_MS)!=(status=="MISSED") || (pending && (b!=lastB || a!=lastA))) return false;
   string expect="TYPE=SLOT"+rid+
      StringFormat("|PROBE=%d|SCHED_MS=%I64d|ACTUAL_MS=%I64d|ACTUAL_END_MS=%I64d|LATE_MS=%I64d|STATUS=%s|REF_SEQ=%d",
         p,due,b,a,b-due,status,pending?refs:0);
   if(body!=expect) return false;
   if(status!="MISSED"){prevB=b; prevA=a;}
   lastSlot=a; pending=false; slots++;
   return true;
}
bool Seal(string body)
{
   string f[];
   long finish;
   if(S_MAX_PROBES!=12 || StringSplit(body,'|',f)!=17 || !Number(f[15],"STOP_HOST_MS",finish) || finish<lastSlot
      || finish>snapshotHost || finish>=cutoff || pending || refs!=10-S_MISS || closedRefs!=refs ||
      (S_CADENCE_MS==250 && !splitSeen)) return false;
   return body=="TYPE=SEAL"+rid+StringFormat("|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=%d|REF_COUNT=%d|SLOT_COUNT=12|OK_SLOTS=%d|QUIET_SLOTS=1|MISSED_SLOTS=%d",
       refs,refs,refs,S_MISS)+StringFormat("|AMBIG_REPEATS=1|HARD_STOP_SLOTS=0|BRK_COUNT=2|HARD_END_MS=%I64d|STOP_HOST_MS=%I64d|MASTER_CRC=%08X",
       cutoff,finish,chain^(uint)0xFFFFFFFF);
}
bool Consume(string line)
{
   int n=StringLen(line);
   if(n<=20 || n>768 || !Fresh() || sealed) return false;
   string body=StringSubstr(line,6,n-20);
   if(A0V2FrameLine(body)!=line) return false;
   if(frames==0)
   {
      if(!Header(body)) return false;
   }
   else if(frames==1)
   {
      if(!Bracket(body,1)) return false;
   }
   else if(slots<S_MAX_PROBES && slots<12)
   {
      int p=slots+1;
      long due=rstart+(p-1)*S_CADENCE_MS;
      string status=p==5?"AMBIGUOUS_REPEAT":p==8?"QUIET":(S_MISS==1 && p==6)?"MISSED":"OK";
      if(status=="OK" && !pending)
      {
         if(!Reference(body,p,due)) return false;
      }
      else if(!Slot(body,p,due,status)) return false;
   }
   else if(frames==2+refs+slots)
   {
      if(!Bracket(body,2)) return false;
   }
   else
   {
      if(!Seal(body)) return false;
      sealed=true;
   }
   chain=A0V2ChainCrc(chain,body);
   frames++;
   return true;
}
// Compare every observed byte, including an incomplete tail, on each bounded reopen.
bool Snapshot(string &snapshot)
{
   int file=FileOpen(stream,FILE_COMMON|FILE_READ|FILE_BIN|FILE_SHARE_READ|FILE_SHARE_WRITE);
   if(file==INVALID_HANDLE) return false;
   ulong size=FileSize(file);
   uchar buf[];
   bool ok=size<=(ulong)CAP && size>=(ulong)StringLen(cache);
   if(ok && size>0) ok=(ulong)FileReadArray(file,buf,0,(int)size)==size;
   FileClose(file);
   if(!ok) return false;
   for(int i=0;i<(int)size;i++)
      if(buf[i]!=10 && (buf[i]<33 || buf[i]>126)) return false;
   snapshot=size==0?"":CharArrayToString(buf,0,(int)size,CP_UTF8);
   return StringLen(snapshot)==(int)size && (StringLen(cache)==0 || StringSubstr(snapshot,0,StringLen(cache))==cache);
}
bool Observe()
{
   while(Fresh() && reads<2048)
   {
      if(reads==0 && !FileIsExist(stream,FILE_COMMON)){Sleep(10);continue;}
      string snapshot;
      if(!Snapshot(snapshot)) return false;
      snapshotHost=Host();
      if(snapshotHost<seenHost || !Fresh()) return false;
      seenHost=snapshotHost;
      reads++;
      if(!Emit("READ",StringFormat("|N=%d|HOST=%I64d|BYTES=%d|PREFIX=%08X",reads,snapshotHost,
               StringLen(snapshot),A0V2Crc32String(snapshot)))) return false;
      for(int j=StringLen(cache);j<StringLen(snapshot);j++)
      {
         tail+=StringSubstr(snapshot,j,1);
         if(StringLen(tail)>768 || sealed) return false;
         if(StringGetCharacter(snapshot,j)==10)
         {
            if(!Consume(tail)) return false;
            tail="";
         }
      }
      cache=snapshot;
      if(tail!="")
      {
         parts++;
         if(refs==2 && !pending && StringFind(tail,"@A0V2|TYPE=REF"+rid+"|SEQ=3|")==0) splitSeen=true;
      }
      long polled=Host();
      if(polled<seenHost || !Fresh() || !Emit("POLL",StringFormat("|N=%d|FRAMES=%d|TAIL=%d|HOST=%I64d",
         reads,frames,StringLen(tail),polled))) return false;
      seenHost=polled;
      if(sealed) return tail=="" && Snapshot(snapshot) && snapshot==cache && Fresh();
      Sleep(10);
   }
   return false;
}
void UnusedStart()
{
   if(!A0V2VerifyExactIsolation("S",tag)) return;
   if(S_START_GATE_FILE!="EAX_AR03_A0_R2S\\"+S_RUN_ID+"_start.frm") return;
   if(S_EPOCH_ID<=0 || StringLen(S_RUN_ID)!=37 || StringFind(S_RUN_ID,"P01D_")!=0) return;
   for(int i=5;i<37;i++) if(StringFind("0123456789ABCDEF",StringSubstr(S_RUN_ID,i,1))<0) return;
   string run=S_RUN_ID;
   int epoch=S_EPOCH_ID;
   if(S_FAULT==S_STALE) epoch--;
   if(S_FAULT==S_WRONG) run+="X";
   sid="|ROLE=S|RUN="+S_RUN_ID+"|EPOCH="+(string)S_EPOCH_ID;
   rid="|ROLE=R|RUN="+run+"|EPOCH="+(string)epoch;
   stream="EAX_AR03_A0_R2S\\"+S_RUN_ID+"_ref.frm";
   string logname=S_RUN_ID+"_subject.frm";
   if(FileIsExist(stream,FILE_COMMON) || FileIsExist(S_START_GATE_FILE,FILE_COMMON) || FileIsExist(logname))
   {
      Print("S|BLOCK preexisting channel");
      return;
   }
   fd=FileOpen(logname,FILE_BIN|FILE_WRITE);
   if(fd==INVALID_HANDLE) return;
   bool ok=Begin() && Observe() && Fresh();
   if(ok) ok=Emit("END",StringFormat("|HOST=%I64d|READS=%d|FRAMES=%d|REFS=%d|SLOTS=%d|FRAGMENTS=%d|ELIGIBLE=0",
                   Host(),reads,frames,refs,slots,parts));
   FileClose(fd);
   PrintFormat("S|result=%s run=%s fault=%d D_count=%d eligible=0",ok?"SEALED":"BLOCK",run,(int)S_FAULT,closedRefs);
}

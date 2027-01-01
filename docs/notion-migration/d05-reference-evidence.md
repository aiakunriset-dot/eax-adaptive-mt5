# Source snapshots — D05 and WP01 reference proofs

Original source markup. Historical evidence not re-executed. Attachments are referenced only.

## 20270101 · Codex · D05 iMACD Proof & F4 Evidence · WP02 Preparation · HOLD

Source: https://app.notion.com/p/448fe767ef7a81099cbdccf68e1cce42

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a81099cbdccf68e1cce42 as of 2027-01-01T08:21:56.300Z:
<page url="https://app.notion.com/p/448fe767ef7a81099cbdccf68e1cce42">
<ancestor-path></ancestor-path>
<properties>
{"title":"20270101 · Codex · D05 iMACD Proof & F4 Evidence · WP02 Preparation · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>ENTRY\_ID</b> EAX-D05-WP02-20270101-01

<b>TIMESTAMP\_WIB</b> 2027-01-01 15:20:24 WIB

<b>AGENT</b> Codex

<b>MODEL</b> gpt-6.2-sol

<b>PROJECT</b> EAX Adaptive MT5

<b>SESSION\_ID</b> UNKNOWN

<b>BASE\_CONTEXT\_ID</b> MDR-20270101-02 · WP01 C1–C3 448fe767ef7a81c5a5b4ca152e1a129f

<b>REPOSITORY\_HEAD</b> proof/wp01-targeted-closure @ e93606b4246f9cb6187226ef2091c39830563a7b = origin/main

<b>OWNER\_STATUS</b> LOGICAL DESIGN FROZEN · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED

<b>PHASE</b> D05/F4 isolated non-trading proof and WP02 preparation

<b>TASK</b> SOP-EAX-20270101-01 ACK · iMACD E1 Directional STATE · freshness gate · dossier · evidence

<b>OWNER\_REQUEST</b> Proof native iMACD E1 closed-bar MTF 1–3 and freshness handling. Prepare research dossier. Publish source and logs in Markdown.

<b>APPROVED\_DECISIONS</b> MDR-20270101-02 governs proof and preparation. Reference PIN production selection remains OPEN. Protection obligations are independent under MDR.

<b>PROPOSALS</b> Pre-register candidates and metric methodology only after an explicit development-only data manifest and G0 audit. Establish lawful independent broker clock/feed observations before certifying ongoing freshness.

<b>FACTS</b> EURUSD M1 chart and EURUSD M1 Strategy Tester, terminal build 6410. Fixture iMACD 12/26/9 PRICE\_CLOSE. Configurable 1–3 TF, M1/M5/M15 exercised. Closed-bar cutoff 2026-12-16 10:16 server time. Buffer 0 Main and 1 Signal, exact count and finite values. Same closed timestamp, source and generation validated around buffer reads. Minimum count slow+signal is a fixture warmup floor. Numerical parity tolerance 1e-12 applies only to evidence comparison.

Chart/tester samples returned SELL/SELL/BUY and 3-TF AND NONE. 2-TF M1/M5 AND SELL. Warmup, short buffer, EMPTY\_VALUE, equal valid NONE, invalid-vs-NONE, timestamp and source generation controls passed. Identical bind preserved g1. Invalid count activated g2 invalid, with prior observation rejected. 1-TF and 2-TF reloads produced g3 and g4. Tester replay reads at 10:17 and 10:46 returned the same closed-bar values at advancing shifts 2→31, 1→7 and 1→3. Chart–tester comparison matched timestamps/direction in 3/3 TF. Highest numeric delta 7.37e-18. Replay and chart histories have different reported first timestamps.

Freshness gate is Connected AND Synchronized AND ValidCausalData AND FreshnessVerified. The positive cases model a current attestation bound to quote, connection epoch and generation. The negative cases inject frozen/unverified, advancing delayed, wrong-attestation backlog, disconnect, stale proof after reconnect/reinitialization and stale generation. They test gate behavior using synthetic input. Chart quote was 1798761469786 ms and the client-estimated server time was 1798798728000 ms. Connected, synchronized and causal flags could all be true while broker freshness was unverified. Main path recorded BLOCK in chart and tester. This snapshot cannot identify the cause of quote age.

WP02 candidate preparation covers MACD, Donchian Breakout, RSI and Kaufman Efficiency Ratio. Dossier follows RC-06/07 and T/H finality. Zero research trials.

<b>FINDINGS</b> D05 scoped iMACD reference VERIFIED on the selected cutoff. Repaint evidence bounded to reread and replay of that sample. F4 decision logic VERIFIED with synthetic inputs. Broker freshness, live reconnect/reinit and full truncated-history prefix invariance remain unverified. WP02 PREPARATION ONLY.

<b>CHANGES</b> Proof files and WP02 draft in isolated proof worktree. Existing native MCP client reused. WP01 remediation artifacts preserved. No changes to production, main, orders, production inputs or readiness.

<b>VERIFICATION</b> python -B run\_[native.py](http://native.py) D05Red chart followed by D05Reference chart and tester. RED yielded seven expected failures. Reference chart and tester had zero failed assertions. Both compiled fixtures had 0 errors and 0 warnings and both isolated charts closed by ID. Tester run 7725750839857097387, 644 bars, 2550 generated ticks, 0 deals/trades. python -B verify\_[d05.py](http://d05.py) returned 0. Source SHA256 and EX5 identity verified locally. Logs below.

<b>EVIDENCE</b> Inline source, evaluator, hashes and 183 native journal records below. Local evidence under reports/wp01-20270101/closure/proof/d05.

<b>OPEN\_ISSUES</b> Operational attestation producer and calibrated broker provenance absent. Additional replay cutoffs, independently truncated history, live feed interruption evidence and independent review pending. D05 production selection OPEN. WP02 prerequisites include data audit and approved preregistration.

<b>NEXT\_ACTION</b> Review scoped technical evidence and obtain development-only data plus suitable broker clock/feed observation evidence.

<b>SYNC\_STATUS</b> Publication pending readback. Handoff records receipt.

## Source terkompilasi · [D05Reference.mq](http://D05Reference.mq)5

```c++
#property strict
#define TAG "D05Reference|"
#define RED false
#define INVALID_DIRECTION 2
// Technical fixture values only.
input int Fast=12, Slow=26, Signal=9, ActiveTF=3;
input ENUM_TIMEFRAMES TF1=PERIOD_M1, TF2=PERIOD_M5, TF3=PERIOD_M15;
input ENUM_APPLIED_PRICE Price=PRICE_CLOSE;
const datetime cutoff=D'2026.12.16 10:16';
const datetime later=D'2026.12.16 10:46';
int failures=0, generation=0, active=0, fast_live=0, handles[3];
ENUM_TIMEFRAMES frames[3];
bool valid=false;
struct Observation {
   int generation,shift,bars,direction;
   ENUM_TIMEFRAMES tf;
   datetime open,close,cutoff,first;
   double main,signal;
};
struct Proof { int epoch,generation; long quote,attested_quote; bool verified; };

bool Gate(bool connected,bool synchronized,bool causal,int epoch,int gen,const Proof &p)
{
   if(RED)return connected && synchronized && causal;
   return connected && synchronized && causal && p.verified && p.epoch==epoch
      && p.generation==gen && p.quote>0 && p.quote==p.attested_quote;
}
bool Causal(long quote,double bid,double ask,datetime end,long evaluation)
{
   return end>0 && quote>=(long)end*1000 && quote<=evaluation
      && MathIsValidNumber(bid) && MathIsValidNumber(ask) && bid>0 && ask>=bid;
}
bool Warm(int bars,int shift,int need) {return shift>=1 && bars>=shift && bars-shift>=need;}
bool Usable(int main_count,int signal_count,double main,double signal)
{
   return main_count==1 && signal_count==1 && MathIsValidNumber(main)
      && MathIsValidNumber(signal) && main!=EMPTY_VALUE && signal!=EMPTY_VALUE;
}
int Side(double a,double b){return a>b?1:(a<b?-1:0);}
int And(int count,int a,int b,int c)
{
   if(count<1 || count>3 || a==INVALID_DIRECTION || (count>1 && b==INVALID_DIRECTION)
      || (count>2 && c==INVALID_DIRECTION))return INVALID_DIRECTION;
   return ((count<2 || a==b) && (count<3 || a==c))?a:0;
}
void Drop()
{
   valid=false;
   for(int i=0;i<3;i++){if(handles[i]!=INVALID_HANDLE)IndicatorRelease(handles[i]);handles[i]=INVALID_HANDLE;}
}
bool Bind(int count,int fast)
{
   if(valid && active==count && fast_live==fast)return true;
   ++generation;Drop();active=0;
   if(count<1 || count>3 || fast<=0 || Slow<=fast || Signal<=0 || Slow>INT_MAX-Signal)return false;
   int temp[3]={INVALID_HANDLE,INVALID_HANDLE,INVALID_HANDLE};
   for(int i=0;i<count;i++)
   {
      if(frames[i]==PERIOD_CURRENT || PeriodSeconds(frames[i])<=0)break;
      bool duplicate=false;
      for(int k=0;k<i;k++)if(frames[k]==frames[i])duplicate=true;
      if(duplicate)break;
      temp[i]=iMACD(_Symbol,frames[i],fast,Slow,Signal,Price);
      if(temp[i]==INVALID_HANDLE)break;
   }
   for(int i=0;i<count;i++)if(temp[i]==INVALID_HANDLE)
   {
      for(int k=0;k<count;k++)if(temp[k]!=INVALID_HANDLE)IndicatorRelease(temp[k]);
      return false;
   }
   for(int i=0;i<count;i++)handles[i]=temp[i];
   fast_live=fast;active=count;valid=true;
   PrintFormat(TAG+"BIND count=%d fast=%d generation=%d",active,fast_live,generation);
   return true;
}
bool Read(int frame,datetime at,Observation &out)
{
   out.direction=INVALID_DIRECTION;
   if(!valid || frame<0 || frame>=active || at<=0)return false;
   int g=generation,h=handles[frame];
   ENUM_TIMEFRAMES tf=frames[frame];
   int seconds=PeriodSeconds(tf);
   MqlRates warmup[];
   CopyRates(_Symbol,tf,0,Slow+Signal+2,warmup);
   if(!SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
   int shift=iBarShift(_Symbol,tf,at-1,false);
   if(shift<0)return false;
   datetime t=iTime(_Symbol,tf,shift);
   if(t>0 && t+seconds>at)t=iTime(_Symbol,tf,++shift);
   datetime first=(datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE);
   int bars=BarsCalculated(h);
   if(!Warm(bars,shift,Slow+Signal) || t<=0 || first<=0 || t+seconds>at)return false;
   double m[1]={EMPTY_VALUE},s[1]={EMPTY_VALUE};
   int cm=CopyBuffer(h,0,shift,1,m),cs=CopyBuffer(h,1,shift,1,s);
   if(!Usable(cm,cs,m[0],s[0]) || !valid || g!=generation || iTime(_Symbol,tf,shift)!=t
      || (datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE)!=first
      || !SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
   out.generation=g;out.shift=shift;out.bars=bars;out.tf=tf;out.open=t;out.close=t+seconds;
   out.cutoff=at;out.first=first;out.main=m[0];out.signal=s[0];out.direction=Side(m[0],s[0]);
   return true;
}
bool Consume(const Observation &o,int frame,datetime at)
{
   return valid && o.generation==generation && frame>=0 && frame<active && o.tf==frames[frame]
      && o.direction!=INVALID_DIRECTION && o.cutoff==at && o.open>0 && o.close<=at;
}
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

Observation prefix[3];
int stage=0, attempts=0;
int OnInit()
{
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO)return INIT_FAILED;
   for(int i=0;i<3;i++)handles[i]=INVALID_HANDLE;
   frames[0]=TF1;frames[1]=TF2;frames[2]=TF3;
   PrintFormat(TAG+"INIT build=%d tester=%d",(int)TerminalInfoInteger(TERMINAL_BUILD),MQLInfoInteger(MQL_TESTER));
   FreshCases();
   if(!Bind(ActiveTF,Fast))return INIT_FAILED;
   if(!MQLInfoInteger(MQL_TESTER) && !EventSetTimer(1))return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void Finish()
{
   PrintFormat(TAG+"END failures=%d stage=%d",failures,stage);
   stage=99;ExpertRemove();
}
void Step()
{
   if(stage==99)return;
   bool tester=(bool)MQLInfoInteger(MQL_TESTER);
   datetime now=TimeCurrent();
   if(tester && (now<=cutoff || (stage==1 && now<later)))return;
   if(++attempts>25){Case("native_timeout",false,true);Finish();return;}
   if(stage==0)
   {
      for(int i=0;i<active;i++)if(!Read(i,cutoff,prefix[i]))return;
      int dirs[3]={0,0,0}; datetime newest=0;
      for(int i=0;i<active;i++)
      {
         Case("closed_consumable",Consume(prefix[i],i,cutoff),true);
         Emit("initial",i,prefix[i]);dirs[i]=prefix[i].direction;
         if(prefix[i].close>newest)newest=prefix[i].close;
      }
      PrintFormat(TAG+"AND count=%d direction=%d",active,And(active,dirs[0],dirs[1],dirs[2]));
      MqlTick tick={};
      bool got=SymbolInfoTick(_Symbol,tick);
      bool connected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED), sync=SymbolIsSynchronized(_Symbol);
      long eval=(long)TimeTradeServer()*1000;
      Proof p; p.epoch=1;p.generation=generation;p.quote=tick.time_msc;p.attested_quote=0;p.verified=false;
      bool causal=got && Causal(tick.time_msc,tick.bid,tick.ask,newest,eval);
      bool verdict=Gate(connected,sync,causal,1,generation,p);
      PrintFormat(TAG+"CLOCK tester=%d now=%I64d estimated_server=%I64d quote=%I64d connected=%d sync=%d causal=%d attested=0 gate=%d",
         tester,(long)now,eval,tick.time_msc,connected,sync,causal,verdict);
      Case("operational_unattested_blocks",verdict,false);
      stage=1;return;
   }
   if(stage==1)
   {
      Observation reread[3];
      for(int i=0;i<active;i++)if(!Read(i,cutoff,reread[i]))return;
      for(int i=0;i<active;i++)
      {
         Emit("reread",i,reread[i]);
         Case("repaint_same_closed_value",Equal(prefix[i],reread[i]),true);
      }
      int g=generation;
      Case("identical_reload",Bind(ActiveTF,Fast) && generation==g,true);
      Case("invalid_reload",!Bind(0,Fast) && !valid && generation==g+1 && !Consume(prefix[0],0,cutoff),true);
      Case("reload_one",Bind(1,Fast) && generation==g+2,true);
      stage=2;return;
   }
   if(stage==2)
   {
      Observation one;
      if(!Read(0,cutoff,one))return;
      Emit("one",0,one);
      Case("one_fresh_and_old_block",Consume(one,0,cutoff) && !Consume(prefix[0],0,cutoff),true);
      Case("reload_two",Bind(2,Fast),true);stage=3;return;
   }
   if(stage==3)
   {
      Observation a,b;
      if(!Read(0,cutoff,a) || !Read(1,cutoff,b))return;
      Emit("two",0,a);Emit("two",1,b);
      Case("two_fresh",Consume(a,0,cutoff) && Consume(b,1,cutoff),true);
      PrintFormat(TAG+"AND count=2 direction=%d",And(2,a.direction,b.direction,0));
      Finish();
   }
}
void OnTick(){if(MQLInfoInteger(MQL_TESTER))Step();}
void OnTimer(){Step();}
void OnDeinit(const int reason){EventKillTimer();Drop();}
```

Kontrol negatif menggunakan dua perubahan berikut. Pada RED, fungsi Gate hanya memeriksa connected, synchronized, dan causal.

```diff
- #define TAG "D05Reference|"
+ #define TAG "D05Red|"
- #define RED false
+ #define RED true
```

## Hasil evaluator

```javascript
D05Red-chart 61 END failures=7 stage=3
D05Reference-chart 61 END failures=0 stage=3
D05Reference-tester 61 END failures=0 stage=3
D05Red closed chart 141557353221044 binary 4c48f3d4fb0e5b62e61a8a2c141bf20dca3e310a3c645b406eae6bedaf294060
D05Reference closed chart 141557816946200 binary ca3dadea7fa8141e00dda2ef8de144db677e0055388f94e5b39b46213b5d81e4
Tester {'run_id': '7725750839857097387', 'generated_bars': 644, 'generated_ticks': 2550, 'symbol': 'EURUSD', 'initial_deposit': 10000.0, 'withdrawal': 0.0, 'profit': 0.0, 'deals': 0, 'trades': 0}
same closed sample 1 {'main': Decimal('0E-19'), 'signal': Decimal('0E-19')} history_first 1709078400 1709078400
same closed sample 5 {'main': Decimal('0E-18'), 'signal': Decimal('0E-20')} history_first 1709078400 1709078400
same closed sample 15 {'main': Decimal('0E-19'), 'signal': Decimal('0E-19')} history_first 1709078400 1709078400
same closed sample 1 {'main': Decimal('0E-19'), 'signal': Decimal('0E-19')} history_first 1735776000 1735776000
same closed sample 5 {'main': Decimal('0E-18'), 'signal': Decimal('0E-19')} history_first 1735776000 1735776000
same closed sample 15 {'main': Decimal('0E-19'), 'signal': Decimal('0E-19')} history_first 1735776000 1735776000
chart vs tester 1 {'main': Decimal('0E-19'), 'signal': Decimal('5.2E-18')} history_first 1709078400 1735776000
chart vs tester 5 {'main': Decimal('0E-18'), 'signal': Decimal('7.37E-18')} history_first 1709078400 1735776000
chart vs tester 15 {'main': Decimal('0E-19'), 'signal': Decimal('1.3E-18')} history_first 1709078400 1735776000
D05 scoped native checks and parity verified. Operating broker freshness: NOT VERIFIED.
```

## Source evaluator · verify\_[d05.py](http://d05.py)

```py
"""Check native journals without rerunning any fixture."""
import hashlib
import json
from pathlib import Path
import re
from decimal import Decimal

base=Path(__file__).resolve().parent
def load(name):
    return json.loads((base/'logs'/name).read_bytes())
def trace(name):
    j=load(name+'-journal.json')
    assert not j['truncated'] and len(j['records'])==j['records_count']
    t=[r['message'].split('|',1)[1] for r in j['records']]
    assert sum(s.startswith('END ') for s in t)==1
    print(name,len(t),next(s for s in t if s.startswith('END ')))
    return t
def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()
red=trace('D05Red-chart')
chart=trace('D05Reference-chart')
tester=trace('D05Reference-tester')
failed={'frozen','delayed_advances','backlog_wrong_attested_tick','reconnect_reject_old_epoch',
        'reinit_reject_old_epoch','reload_reject_old_generation','operational_unattested_blocks'}
assert {s.split()[1] for s in red if s.startswith('CHECK ') and 'got=1 expected=0' in s}==failed
assert 'END failures=7 stage=3' in red
ref=(base/'D05Reference.mq5').read_text()
assert (base/'D05Red.mq5').read_text()==ref.replace('D05Reference|','D05Red|').replace('#define RED false','#define RED true')
for n in ('D05Red','D05Reference'):
    ch=load(n+'-chart-chart.json')
    closed=load(n+'-chart-closed.json')
    assert closed=={'ok':True,'chart_id':ch['chart_id']} and ch['account_type']=='demo'
    assert 'Compilation succeeded: 0 errors, 0 warnings' in load(n+'-chart-compile.json')['content'][0]['text']
    h=load(n+'-chart-hashes.json')
    assert h['local']==sha(base/(n+'.mq5'))
    print(n,'closed chart',closed['chart_id'],'binary',h['ex5'])
assert load('D05Reference-chart-hashes.json')==load('D05Reference-tester-hashes.json')
report=load('D05Reference-tester-report.json')
assert report['trades']==report['deals']==0 and report['generated_ticks']>0
print('Tester',report)
required={'certified','same_tick_certified','frozen','delayed_advances','backlog_wrong_attested_tick',
    'disconnect','disconnect_with_prior_valid_proof','reconnect_reject_old_epoch','reconnect_certified',
    'reinit_reject_old_epoch','reinit_certified','reload_reject_old_generation','noncausal','not_synchronized',
    'quote_at_close','quote_before_close','quote_from_future','crossed_quote','zero_bid',
    'warmup_boundary','warmup_exact','short_copy','empty_buffer','valid_equal_none','valid_buy','valid_sell',
    'mtf_buy','mtf_sell','mtf_disagree','mtf_none','mtf_invalid','identical_reload','invalid_reload',
    'reload_one','one_fresh_and_old_block','reload_two','two_fresh','operational_unattested_blocks'}
def samples(t,label):
    rows=[dict(field.split('=',1) for field in s.split()[2:]) for s in t if s.startswith('SAMPLE '+label+' ')]
    for r in rows:
        assert int(r['shift'])>0 and int(r['open'])<int(r['close'])<=int(r['cutoff'])
        assert int(r['bars'])-int(r['shift'])>=35
        d=Decimal(r['main'])-Decimal(r['signal'])
        assert int(r['dir'])==(1 if d>0 else -1 if d<0 else 0)
    return rows
def pair(a,b,label):
    assert len(a)==len(b)==3
    for x,y in zip(a,b):
        assert all(x[k]==y[k] for k in ('frame','tf','open','close','cutoff','dir'))
        diffs={k:abs(Decimal(x[k])-Decimal(y[k])) for k in ('main','signal')}
        print(label,x['tf'],diffs,'history_first',x['history_first'],y['history_first'])
        for val in diffs.values():assert val<=Decimal('1e-12')
for t in (chart,tester):
    assert 'END failures=0 stage=3' in t
    checks=[s.split() for s in t if s.startswith('CHECK ')]
    assert required <= {s[1] for s in checks}
    assert all(s[2][4:]==s[3][9:] for s in checks)
    assert all(any(s.startswith(f'BIND count={n} ') for s in t) for n in (1,2,3))
    assert len(samples(t,'one'))==1 and len(samples(t,'two'))==2
    pair(samples(t,'initial'),samples(t,'reread'),'same closed sample')
pair(samples(chart,'initial'),samples(tester,'initial'),'chart vs tester')
print('D05 scoped native checks and parity verified. Operating broker freshness: NOT VERIFIED.')
```

## D05Red-chart · journal

61 baris · truncated=false.

```json
{
  "local": "14fea7c01867908f5c54abe82fb80217af285ad094c6f1be5d8de463194dd895",
  "mq5": "14fea7c01867908f5c54abe82fb80217af285ad094c6f1be5d8de463194dd895",
  "ex5": "4c48f3d4fb0e5b62e61a8a2c141bf20dca3e310a3c645b406eae6bedaf294060"
}
```

```javascript
2027.01.01 15:18:01.339 D05Red|INIT build=6410 tester=0
2027.01.01 15:18:01.339 D05Red|CHECK certified got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK same_tick_certified got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK frozen got=1 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK delayed_advances got=1 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK backlog_wrong_attested_tick got=1 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK disconnect got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK disconnect_with_prior_valid_proof got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK reconnect_reject_old_epoch got=1 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK reconnect_certified got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK reinit_reject_old_epoch got=1 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK reinit_certified got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK reload_reject_old_generation got=1 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK not_synchronized got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK noncausal got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK quote_at_close got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK quote_before_close got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK quote_from_future got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK crossed_quote got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK zero_bid got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK warmup_boundary got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK warmup_exact got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK short_copy got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK empty_buffer got=0 expected=0
2027.01.01 15:18:01.339 D05Red|CHECK valid_equal_none got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK valid_buy got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK valid_sell got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK mtf_buy got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK mtf_sell got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK mtf_disagree got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK mtf_none got=1 expected=1
2027.01.01 15:18:01.339 D05Red|CHECK mtf_invalid got=1 expected=1
2027.01.01 15:18:01.340 D05Red|BIND count=3 fast=12 generation=1
2027.01.01 15:18:02.340 D05Red|CHECK closed_consumable got=1 expected=1
2027.01.01 15:18:02.340 D05Red|SAMPLE initial frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=15074 history_first=1709078400 bars=735776 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 gen=1
2027.01.01 15:18:02.340 D05Red|CHECK closed_consumable got=1 expected=1
2027.01.01 15:18:02.340 D05Red|SAMPLE initial frame=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 shift=3035 history_first=1709078400 bars=150629 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 gen=1
2027.01.01 15:18:02.340 D05Red|CHECK closed_consumable got=1 expected=1
2027.01.01 15:18:02.340 D05Red|SAMPLE initial frame=2 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 shift=1015 history_first=1709078400 bars=52947 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 gen=1
2027.01.01 15:18:02.340 D05Red|AND count=3 direction=0
2027.01.01 15:18:02.340 D05Red|CLOCK tester=0 now=1798761599 estimated_server=1798798682000 quote=1798761469786 connected=1 sync=1 causal=1 attested=0 gate=1
2027.01.01 15:18:02.340 D05Red|CHECK operational_unattested_blocks got=1 expected=0
2027.01.01 15:18:03.340 D05Red|SAMPLE reread frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=15074 history_first=1709078400 bars=735776 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 gen=1
2027.01.01 15:18:03.340 D05Red|CHECK repaint_same_closed_value got=1 expected=1
2027.01.01 15:18:03.340 D05Red|SAMPLE reread frame=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 shift=3035 history_first=1709078400 bars=150629 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 gen=1
2027.01.01 15:18:03.340 D05Red|CHECK repaint_same_closed_value got=1 expected=1
2027.01.01 15:18:03.340 D05Red|SAMPLE reread frame=2 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 shift=1015 history_first=1709078400 bars=52947 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 gen=1
2027.01.01 15:18:03.340 D05Red|CHECK repaint_same_closed_value got=1 expected=1
2027.01.01 15:18:03.340 D05Red|CHECK identical_reload got=1 expected=1
2027.01.01 15:18:03.340 D05Red|CHECK invalid_reload got=1 expected=1
2027.01.01 15:18:03.340 D05Red|BIND count=1 fast=12 generation=3
2027.01.01 15:18:03.340 D05Red|CHECK reload_one got=1 expected=1
2027.01.01 15:18:04.362 D05Red|SAMPLE one frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=15074 history_first=1709078400 bars=735776 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 gen=3
2027.01.01 15:18:04.362 D05Red|CHECK one_fresh_and_old_block got=1 expected=1
2027.01.01 15:18:04.362 D05Red|BIND count=2 fast=12 generation=4
2027.01.01 15:18:04.362 D05Red|CHECK reload_two got=1 expected=1
2027.01.01 15:18:05.332 D05Red|SAMPLE two frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=15074 history_first=1709078400 bars=735776 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 gen=4
2027.01.01 15:18:05.332 D05Red|SAMPLE two frame=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 shift=3035 history_first=1709078400 bars=150629 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 gen=4
2027.01.01 15:18:05.332 D05Red|CHECK two_fresh got=1 expected=1
2027.01.01 15:18:05.332 D05Red|AND count=2 direction=-1
2027.01.01 15:18:05.332 D05Red|END failures=7 stage=3
```

## D05Reference-chart · journal

61 baris · truncated=false.

```json
{
  "local": "07604877190b0f385a9d278854e61ceb546548fa78d5288e93b7de74b4478263",
  "mq5": "07604877190b0f385a9d278854e61ceb546548fa78d5288e93b7de74b4478263",
  "ex5": "ca3dadea7fa8141e00dda2ef8de144db677e0055388f94e5b39b46213b5d81e4"
}
```

```javascript
2027.01.01 15:18:47.723 D05Reference|INIT build=6410 tester=0
2027.01.01 15:18:47.723 D05Reference|CHECK certified got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK same_tick_certified got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK frozen got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK delayed_advances got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK backlog_wrong_attested_tick got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK disconnect got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK disconnect_with_prior_valid_proof got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK reconnect_reject_old_epoch got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK reconnect_certified got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK reinit_reject_old_epoch got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK reinit_certified got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK reload_reject_old_generation got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK not_synchronized got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK noncausal got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK quote_at_close got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK quote_before_close got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK quote_from_future got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK crossed_quote got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK zero_bid got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK warmup_boundary got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK warmup_exact got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK short_copy got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK empty_buffer got=0 expected=0
2027.01.01 15:18:47.723 D05Reference|CHECK valid_equal_none got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK valid_buy got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK valid_sell got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK mtf_buy got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK mtf_sell got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK mtf_disagree got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK mtf_none got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|CHECK mtf_invalid got=1 expected=1
2027.01.01 15:18:47.723 D05Reference|BIND count=3 fast=12 generation=1
2027.01.01 15:18:48.725 D05Reference|CHECK closed_consumable got=1 expected=1
2027.01.01 15:18:48.725 D05Reference|SAMPLE initial frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=15074 history_first=1709078400 bars=735776 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 gen=1
2027.01.01 15:18:48.725 D05Reference|CHECK closed_consumable got=1 expected=1
2027.01.01 15:18:48.725 D05Reference|SAMPLE initial frame=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 shift=3035 history_first=1709078400 bars=150629 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 gen=1
2027.01.01 15:18:48.725 D05Reference|CHECK closed_consumable got=1 expected=1
2027.01.01 15:18:48.725 D05Reference|SAMPLE initial frame=2 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 shift=1015 history_first=1709078400 bars=52947 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 gen=1
2027.01.01 15:18:48.725 D05Reference|AND count=3 direction=0
2027.01.01 15:18:48.725 D05Reference|CLOCK tester=0 now=1798761599 estimated_server=1798798728000 quote=1798761469786 connected=1 sync=1 causal=1 attested=0 gate=0
2027.01.01 15:18:48.725 D05Reference|CHECK operational_unattested_blocks got=0 expected=0
2027.01.01 15:18:49.725 D05Reference|SAMPLE reread frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=15074 history_first=1709078400 bars=735776 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 gen=1
2027.01.01 15:18:49.725 D05Reference|CHECK repaint_same_closed_value got=1 expected=1
2027.01.01 15:18:49.725 D05Reference|SAMPLE reread frame=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 shift=3035 history_first=1709078400 bars=150629 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 gen=1
2027.01.01 15:18:49.725 D05Reference|CHECK repaint_same_closed_value got=1 expected=1
2027.01.01 15:18:49.725 D05Reference|SAMPLE reread frame=2 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 shift=1015 history_first=1709078400 bars=52947 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 gen=1
2027.01.01 15:18:49.725 D05Reference|CHECK repaint_same_closed_value got=1 expected=1
2027.01.01 15:18:49.725 D05Reference|CHECK identical_reload got=1 expected=1
2027.01.01 15:18:49.725 D05Reference|CHECK invalid_reload got=1 expected=1
2027.01.01 15:18:49.725 D05Reference|BIND count=1 fast=12 generation=3
2027.01.01 15:18:49.725 D05Reference|CHECK reload_one got=1 expected=1
2027.01.01 15:18:50.725 D05Reference|SAMPLE one frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=15074 history_first=1709078400 bars=735776 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 gen=3
2027.01.01 15:18:50.725 D05Reference|CHECK one_fresh_and_old_block got=1 expected=1
2027.01.01 15:18:50.725 D05Reference|BIND count=2 fast=12 generation=4
2027.01.01 15:18:50.725 D05Reference|CHECK reload_two got=1 expected=1
2027.01.01 15:18:51.726 D05Reference|SAMPLE two frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=15074 history_first=1709078400 bars=735776 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 gen=4
2027.01.01 15:18:51.726 D05Reference|SAMPLE two frame=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 shift=3035 history_first=1709078400 bars=150629 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 gen=4
2027.01.01 15:18:51.726 D05Reference|CHECK two_fresh got=1 expected=1
2027.01.01 15:18:51.726 D05Reference|AND count=2 direction=-1
2027.01.01 15:18:51.726 D05Reference|END failures=0 stage=3
```

## D05Reference-tester · journal

61 baris · truncated=false.

```json
{
  "local": "07604877190b0f385a9d278854e61ceb546548fa78d5288e93b7de74b4478263",
  "mq5": "07604877190b0f385a9d278854e61ceb546548fa78d5288e93b7de74b4478263",
  "ex5": "ca3dadea7fa8141e00dda2ef8de144db677e0055388f94e5b39b46213b5d81e4"
}
```

```javascript
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|INIT build=6410 tester=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK certified got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK same_tick_certified got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK frozen got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK delayed_advances got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK backlog_wrong_attested_tick got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK disconnect got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK disconnect_with_prior_valid_proof got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK reconnect_reject_old_epoch got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK reconnect_certified got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK reinit_reject_old_epoch got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK reinit_certified got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK reload_reject_old_generation got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK not_synchronized got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK noncausal got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK quote_at_close got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK quote_before_close got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK quote_from_future got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK crossed_quote got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK zero_bid got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK warmup_boundary got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK warmup_exact got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK short_copy got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK empty_buffer got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK valid_equal_none got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK valid_buy got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK valid_sell got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK mtf_buy got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK mtf_sell got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK mtf_disagree got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK mtf_none got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|CHECK mtf_invalid got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 00:00:00   D05Reference|BIND count=3 fast=12 generation=1
2027.01.01 15:19:03.651 2026.12.16 10:17:00   D05Reference|CHECK closed_consumable got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:17:00   D05Reference|SAMPLE initial frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=2 history_first=1735776000 bars=716340 main=-0.0002414878460972325 signal=-0.0001598185190884846 dir=-1 gen=1
2027.01.01 15:19:03.651 2026.12.16 10:17:00   D05Reference|CHECK closed_consumable got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:17:00   D05Reference|SAMPLE initial frame=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 shift=1 history_first=1735776000 bars=143721 main=-0.000134478660577253 signal=-1.91071612528009e-05 dir=-1 gen=1
2027.01.01 15:19:03.651 2026.12.16 10:17:00   D05Reference|CHECK closed_consumable got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:17:00   D05Reference|SAMPLE initial frame=2 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 shift=1 history_first=1735776000 bars=48140 main=-0.0004042595796063253 signal=-0.0004220730296783264 dir=1 gen=1
2027.01.01 15:19:03.651 2026.12.16 10:17:00   D05Reference|AND count=3 direction=0
2027.01.01 15:19:03.651 2026.12.16 10:17:00   D05Reference|CLOCK tester=1 now=1797416220 estimated_server=1797416220000 quote=1797416220000 connected=1 sync=1 causal=1 attested=0 gate=0
2027.01.01 15:19:03.651 2026.12.16 10:17:00   D05Reference|CHECK operational_unattested_blocks got=0 expected=0
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|SAMPLE reread frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=31 history_first=1735776000 bars=716953 main=-0.0002414878460972325 signal=-0.0001598185190884846 dir=-1 gen=1
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|CHECK repaint_same_closed_value got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|SAMPLE reread frame=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 shift=7 history_first=1735776000 bars=143844 main=-0.000134478660577253 signal=-1.91071612528009e-05 dir=-1 gen=1
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|CHECK repaint_same_closed_value got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|SAMPLE reread frame=2 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 shift=3 history_first=1735776000 bars=48182 main=-0.0004042595796063253 signal=-0.0004220730296783264 dir=1 gen=1
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|CHECK repaint_same_closed_value got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|CHECK identical_reload got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|CHECK invalid_reload got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|BIND count=1 fast=12 generation=3
2027.01.01 15:19:03.651 2026.12.16 10:46:00   D05Reference|CHECK reload_one got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:47:00   D05Reference|SAMPLE one frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=32 history_first=1735776000 bars=716982 main=-0.0002414878460972325 signal=-0.0001598185190884846 dir=-1 gen=3
2027.01.01 15:19:03.651 2026.12.16 10:47:00   D05Reference|CHECK one_fresh_and_old_block got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:47:00   D05Reference|BIND count=2 fast=12 generation=4
2027.01.01 15:19:03.651 2026.12.16 10:47:00   D05Reference|CHECK reload_two got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:48:00   D05Reference|SAMPLE two frame=0 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 shift=33 history_first=1735776000 bars=716983 main=-0.0002414878460972325 signal=-0.0001598185190884846 dir=-1 gen=4
2027.01.01 15:19:03.651 2026.12.16 10:48:00   D05Reference|SAMPLE two frame=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 shift=7 history_first=1735776000 bars=143850 main=-0.000134478660577253 signal=-1.91071612528009e-05 dir=-1 gen=4
2027.01.01 15:19:03.651 2026.12.16 10:48:00   D05Reference|CHECK two_fresh got=1 expected=1
2027.01.01 15:19:03.651 2026.12.16 10:48:00   D05Reference|AND count=2 direction=-1
2027.01.01 15:19:03.651 2026.12.16 10:48:00   D05Reference|END failures=0 stage=3
```

## Strategy Tester · report

```json
{
  "run_id": "7725750839857097387",
  "generated_bars": 644,
  "generated_ticks": 2550,
  "symbol": "EURUSD",
  "initial_deposit": 10000.0,
  "withdrawal": 0.0,
  "profit": 0.0,
  "deals": 0,
  "trades": 0
}
```

## Referensi API

[iMACD](https://www.mql5.com/en/docs/indicators/imacd) · [CopyBuffer](https://www.mql5.com/en/docs/series/copybuffer) · [TimeTradeServer](https://www.mql5.com/en/docs/dateandtime/timetradeserver)

<page url="https://app.notion.com/p/448fe767ef7a81d5abb2c6f644ba520d">
WP02 Edge Dossier · Persiapan · MDR-20270101-02
</page>

## Verifikasi publikasi

SYNCED. Source native, evaluator dan 183 baris journal cocok saat dibaca kembali dari Notion. WP02 Edge Dossier dan handoff sudah diperiksa.
</content>
</page>
---

## 20270101 · Codex · D05-B Native PIN Interchangeability · VERIFIED scoped · HOLD

Source: https://app.notion.com/p/448fe767ef7a81c18213d87aafec2ec6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a81c18213d87aafec2ec6 as of 2027-01-01T10:00:33.304Z:
<page url="https://app.notion.com/p/448fe767ef7a81c18213d87aafec2ec6">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · Codex · D05-B Native PIN Interchangeability · VERIFIED scoped · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>ENTRY\_ID</b> EAX-D05-B-NATIVE-20270101-02

<b>TIMESTAMP\_WIB</b> 2027-01-01 17:00:04 WIB

<b>AGENT</b> Codex

<b>MODEL</b> gpt-6.2-sol

<b>PROJECT</b> EAX Adaptive MT5

<b>SESSION\_ID</b> UNKNOWN

<b>BASE\_CONTEXT\_ID</b> MDR-20270101-02 · TS-03 · D05 historical proof 448fe767ef7a81099cbdccf68e1cce42 · D05-B inspection 448fe767ef7a81b9bc9edea51d105f7a

<b>REPOSITORY\_HEAD</b> proof/wp01-targeted-closure @ e93606b4246f9cb6187226ef2091c39830563a7b = origin/main

<b>OWNER\_STATUS</b> Logical Design FROZEN · Development HOLD · G7 SEALED · NOT READY / DISARMED

<b>PHASE</b> Isolated non-trading technical proof

<b>TASK</b> Native built-ins E1 MACD/RSI and R1 ADX · 12 scoped acceptance cases · SOP-EAX-20270101-01 ACK

<b>OWNER\_REQUEST</b> Use native built-in standard configurations. Demonstrate MACD→RSI→MACD on one consumer, E1/R1 isolation, RED/GREEN, parity/resources and evidence publication.

<b>APPROVED\_DECISIONS</b> Existing F4 and HOLD apply. Owner directed native built-ins and fixture defaults. No production selection or ABI freeze.

<b>PROPOSALS</b> Independent review of this bounded fixture. Evaluate additional symbols, cutoffs and operating feed provenance only under separate applicable scope.

<b>FACTS</b> N01–N12 VERIFIED for the bounded fixture. Matrix derived from TS-03 and the requested scenarios following the owner’s direction to use built-in standard configurations. MACD 12/26/9 PRICE\_CLOSE. iRSI 14 PRICE\_CLOSE with fixture center 50. iADX 14 MAIN\_LINE with fixture PASS >25, equality DENY. No third-party source or binary. EURUSD cutoff Dec 16 2026 10:16 server time, MT5 build 6410.

E1 g1 MACD (three TF)→g2 RSI (two TF)→g3 MACD (three TF), same consumer for both providers. RED bypassed generation validation and failed N05 only. R1 remained ADX g1 with the same handles and usable evidence throughout E1 switches. Injected R1 TF2 failure after creating a temporary TF1 handle reverted R1 to invalid g2, then ADX recovered with one TF at g3. E1 g3 retained its handles and observation across R1 failure/recovery.

Initial tester 7725776307667584676 timed out after E1 switched to RSI. Final proof requests CopyBuffer before checking BarsCalculated, keeps exact-count and warmup requirements, and leaves Consume identical. Final tester 7725776538658943890 reached RSI at 10:18, MACD restored at 10:19 and final recovery at 10:20. Parity 15/15, max buffer delta 3e-14 versus predeclared 1e-10. Tester generated 616 bars and 2438 ticks, zero deals and trades.

Final resources chart and tester 13 logical creates and releases, peak 6, outstanding 0, 13/13 API acknowledgements each. Aggregate bind/read time chart 318/540 µs and tester 546204/26754 µs, six binds and fifteen successful reads per run. MQL program memory snapshot 0→1 MB in each. Counters and API acknowledgements provide logical lifecycle evidence. Timings and rounded program-memory samples cannot establish capacity or memory reclamation.

<b>FINDINGS</b> N01–N12 PASS for the local proof matrix. Fixture RSI/ADX thresholds chosen to exercise boundaries. F4 reused unchanged and blocked unattested data. Dynamic RSI tester readiness required CopyBuffer before BarsCalculated. Full live freshness, prefix coverage and memory reclamation remain unverified.

<b>CHANGES</b> Added isolated d05b proof sources, native logs and evaluator in proof/wp01-targeted-closure. Previous D05 iMACD proof referenced by hash. No production EA, main, order activity or production-parameter change.

<b>VERIFICATION</b> D05BRed, D05BProof, D05BReady all compiled 0 errors and 0 warnings. RED N05 detected, initial tester fail retained, final chart/tester failures=0. All three isolated charts closed. python -B [verify.py](http://verify.py) exit 0.

<b>EVIDENCE</b> Inline matrix, source, source diffs, hashes, evaluator, five runtime journals and tester reports. Prior MACD proof and F4 under <mention url="https://app.notion.com/p/448fe767ef7a81099cbdccf68e1cce42">20270101 · Codex · D05 iMACD Proof & F4 Evidence · WP02 Preparation · HOLD</mention>.

<b>OPEN\_ISSUES</b> Independent review pending. Single symbol/build/cutoff and generated ticks. No production ABI, real-feed freshness, profitability or broker approval inferred.

<b>NEXT\_ACTION</b> Independent review against the inline evidence and documented scope.

<b>SYNC\_STATUS</b> Readback pending.

# D05-B · matriks acceptance fixture

Baseline MDR-20270101-02, TS-03 dan SOP-EAX-20270101-01. Matriks diturunkan dari mandat D05-B dan arahan memakai standar bawaan. ID ini berlaku pada proof lokal. Prior D05 dan WP01 dipakai melalui tautan bukti. Native built-ins saja.

MACD menggunakan 12/26/9 PRICE\_CLOSE sesuai reference. iRSI menggunakan 14 PRICE\_CLOSE dan native buffer 0. Fixture memetakan nilai >50 BUY, \<50 SELL, =50 NONE. iADX menggunakan periode 14 dan MAIN\_LINE (0). Fixture memetakan >25 PASS dan ≤25 DENY. Transform dan batas kesetaraan dipilih untuk fixture, tanpa parameter EA. Besaran indikator mentah hanya dicatat untuk parity. Invalid terpisah dari NONE dan DENY. Directional AND memerlukan arah yang sama di setiap TF, Permission AND memerlukan seluruh frame PASS. EURUSD M1/M5/M15, cutoff historis 2026-12-16 10:16 waktu server.

| ID | Kondisi lulus | Bukti |
| --- | --- | --- |
| N01 | Baseline iMACD lawas dapat ditelusuri dan source hash cocok. Harness baru memakai native built-ins. | Manifest D05, source inspection dan start binding |
| N02 | iRSI closed-bar valid dan pemetaan ketiga nilai, termasuk equality. | Native buffer dan kontrol 49/50/51 |
| N03 | iADX MAIN\_LINE valid dan Permission PASS/DENY. | Native buffer dan kontrol 24/25/26 |
| N04 | Satu consumer portable memeriksa slot, provider, generation, TF dan cutoff, menerima hasil MACD dan RSI. | Trace initial/RSI/restored, wrong slot/cutoff |
| N05 | E1 MACD→RSI→MACD g1→g2→g3. Observasi g1 tetap ditolak setelah kiri dan kanan kembali identik. | RED melewati generation, GREEN menolak |
| N06 | Dua pergantian E1 mempertahankan handle, generation dan observasi R1. | Snapshot R1 dibandingkan sesudah setiap pergantian E1 |
| N07 | Kegagalan dan pemulihan R1 mempertahankan handle, generation dan observasi E1. | Snapshot E1 dibandingkan sesudah R1 gagal dan pulih |
| N08 | Gagal membangun TF2 setelah TF1 dan bersihkan temp. Short/empty/domain invalid ditolak. | Fault injection dan kontrol buffer |
| N09 | Closed-bar cutoff, warmup, filter MTF AND dan jumlah TF 1/2/3. | Native trace serta disagreement dan missing evidence |
| N10 | Chart dan tester cocok pada semua identitas sampel dan nilai indikator dalam toleransi 1e−10. | Evaluator tiga TF, termasuk native RSI dan ADX |
| N11 | Hitung create, logical releases, peak, release acknowledgement dan observasi resource. Tidak ada referensi tertahan. | Counter, native timing µs, program memory MB, journal penutupan chart |
| N12 | Connected, sync, causal tanpa freshness tetap BLOCK. | Gate F4 baseline. Tidak mengulang seri model broker D05 |

Jika baseline source berubah, run invalid, atau evidence tidak cukup untuk satu ID, laporkan status spesifik. Data tester menggunakan generated ticks. Cakupan cutoff tunggal tidak membuktikan broker freshness atau edge.

## Native source · D05BReady

```c++
#property strict
#define TAG "D05BReady|"
#define STALE_MUTANT false
#define RED false
enum Provider { MACD=0, RSI=1, ADX=2 };
const datetime cutoff=D'2026.12.16 10:16';
const ENUM_TIMEFRAMES frames[3]={PERIOD_M1,PERIOD_M5,PERIOD_M15};
struct Proof { int epoch,generation; long quote,attested_quote; bool verified; };
bool Gate(bool connected,bool synchronized,bool causal,int epoch,int gen,const Proof &p)
{
   if(RED)return connected && synchronized && causal;
   return connected && synchronized && causal && p.verified && p.epoch==epoch
      && p.generation==gen && p.quote>0 && p.quote==p.attested_quote;
}
struct Observation
{
   int slot, provider, generation, frame, count, direction;
   bool complete, permission;
   datetime source, close, at;
};
int failures=0,owned=0,peak=0,created=0,released=0,api_ok=0,api_fail=0;
ulong read_us=0, bind_us=0;
int reads=0, binds=0;
int readiness_logs=0;
int mem_start=0;
bool tester=false;
void Check(string id,string label,bool ok)
{
   if(!ok)failures++;
   PrintFormat(TAG+"CHECK %s %s ok=%d",id,label,ok);
}
bool Finite(double x){return MathIsValidNumber(x) && x!=EMPTY_VALUE;}
bool BufferValid(int p,int n,double x)
{
   return n==1 && Finite(x) && (p==MACD || (x>=0 && x<=100));
}
int Side(double a,double b){return a>b?1:(a<b?-1:0);}
bool Permit(double x){return x>25.0;}
int DirectionalAnd(int n,int a,int b,int c)
{
   return ((n<2||a==b) && (n<3||a==c))?a:0;
}
void Release(int h)
{
   if(IndicatorRelease(h))api_ok++;else api_fail++;
   --owned;++released;
}
class Binding
{
public:
   int slot,provider,count,generation,handles[3];
   bool valid;
   void Reset(int s)
   {
      slot=s;provider=-1;count=0;generation=0;valid=false;
      for(int i=0;i<3;i++)handles[i]=INVALID_HANDLE;
   }
   void Drop()
   {
      valid=false;provider=-1;count=0;
      for(int i=0;i<3;i++)
      {
         int id=handles[i];handles[i]=INVALID_HANDLE;
         if(id!=INVALID_HANDLE)Release(id);
      }
   }
   bool Bind(int p,int n,int fail_index=-1)
   {
      if(valid && provider==p && count==n && fail_index<0)return true;
      ulong start=GetMicrosecondCount();
      generation++;Drop();
      if(n<1||n>3||(slot==0&&p!=MACD&&p!=RSI)||(slot==1&&p!=ADX))return false;
      int pending[3]={INVALID_HANDLE,INVALID_HANDLE,INVALID_HANDLE};
      bool complete=true;
      for(int i=0;i<n;i++)
      {
         if(i==fail_index){complete=false;break;}
         if(p==MACD)pending[i]=iMACD(_Symbol,frames[i],12,26,9,PRICE_CLOSE);
         if(p==RSI)pending[i]=iRSI(_Symbol,frames[i],14,PRICE_CLOSE);
         if(p==ADX)pending[i]=iADX(_Symbol,frames[i],14);
         if(pending[i]==INVALID_HANDLE){complete=false;break;}
         owned++;created++;if(owned>peak)peak=owned;
      }
      if(complete)
      {
         for(int i=0;i<n;i++)handles[i]=pending[i];
         provider=p;count=n;valid=true;
      }
      else for(int i=0;i<n;i++)if(pending[i]!=INVALID_HANDLE)Release(pending[i]);
      bind_us+=GetMicrosecondCount()-start;binds++;
      PrintFormat(TAG+"BIND slot=%d requested=%d active=%d count=%d g=%d valid=%d owned=%d",
         slot,p,provider,count,generation,valid,owned);
      return valid;
   }
   bool Consume(const Observation &o)
   {
      return valid && o.complete && o.slot==slot && o.provider==provider
         && (STALE_MUTANT||o.generation==generation) && o.count==count
         && o.frame>=0 && o.frame<count && o.at==cutoff && o.source>0 && o.close<=o.at;
   }
   bool Read(int i,Observation &out,double &main,double &signal)
   {
      out.complete=false;
      if(!valid||i<0||i>=count)return false;
      ulong start=GetMicrosecondCount();
      int g=generation,h=handles[i],p=provider;
      ENUM_TIMEFRAMES tf=frames[i];
      MqlRates rates[];
      CopyRates(_Symbol,tf,0,37,rates);
      if(!SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
      int shift=iBarShift(_Symbol,tf,cutoff-1,false);
      if(shift<0)return false;
      datetime source=iTime(_Symbol,tf,shift);
      int seconds=PeriodSeconds(tf);
      if(source>0 && source+seconds>cutoff)source=iTime(_Symbol,tf,++shift);
      datetime first=(datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE);
      int warmup=p==MACD?35:p==ADX?28:15;
      if(source<=0||source+seconds>cutoff||shift<1||first<=0)return false;
      double a[1]={EMPTY_VALUE},b[1]={EMPTY_VALUE};
      // Requesting the buffer can trigger lazy calculation after a tester rebind.
      ResetLastError();
      int copied=CopyBuffer(h,0,shift,1,a);
      int err=GetLastError(),bars=BarsCalculated(h);
      if(!BufferValid(p,copied,a[0])||bars-shift<warmup)
      {
         if(readiness_logs<6)
         {
            readiness_logs++;
            PrintFormat(TAG+"WAIT slot=%d p=%d tf=%d shift=%d copied=%d bars=%d error=%d",
               slot,p,(int)tf,shift,copied,bars,err);
         }
         return false;
      }
      if(p==MACD)
      {
         copied=CopyBuffer(h,1,shift,1,b);
         if(!BufferValid(p,copied,b[0]))return false;
      }
      if(!valid || generation!=g || iTime(_Symbol,tf,shift)!=source
         || (datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE)!=first
         || !SeriesInfoInteger(_Symbol,tf,SERIES_SYNCHRONIZED))return false;
      out.slot=slot;out.provider=p;out.generation=g;out.frame=i;out.count=count;
      out.source=source;out.close=source+seconds;out.at=cutoff;
      out.direction=p==ADX?0:Side(a[0],p==RSI?50.0:b[0]);
      out.permission=p==ADX&&Permit(a[0]);out.complete=true;
      main=a[0];signal=p==MACD?b[0]:0;
      read_us+=GetMicrosecondCount()-start;reads++;
      return true;
   }
};
Binding e,r;
Observation macd_original,adx_original,restored;
int adx_handles[3], e_handles[3];
int stage=0,attempts=0;
void Finish()
{
   e.Drop();r.Drop();
   Check("N11","logical_handle_balance",owned==0&&created==released&&api_ok+api_fail==released);
   if(!tester)Check("N11","chart_release_acks",api_fail==0);
   PrintFormat(TAG+"RESOURCE created=%d released=%d peak=%d remaining=%d acks=%d rejects=%d binds=%d bind_us=%I64u reads=%d read_us=%I64u mql_mb_start=%d mql_mb_end=%d",
      created,released,peak,owned,api_ok,api_fail,binds,bind_us,reads,read_us,mem_start,MQLInfoInteger(MQL_MEMORY_USED));
   PrintFormat(TAG+"END failures=%d stage=%d",failures,stage);
   stage=99;ExpertRemove();
}
bool Capture(Binding &b,string label,Observation &first)
{
   Observation samples[3];
   double raw[3],signal[3];
   if(!b.valid)return false;
   for(int i=0;i<b.count;i++)if(!b.Read(i,samples[i],raw[i],signal[i]))return false;
   first=samples[0];
   int dirs[3]={0,0,0};
   bool pass=true,consumed=true;
   for(int i=0;i<b.count;i++)
   {
      Observation s=samples[i];
      consumed=consumed&&b.Consume(s);dirs[i]=s.direction;pass=pass&&s.permission;
      PrintFormat(TAG+"SAMPLE %s slot=%d provider=%d g=%d tf=%d open=%I64d close=%I64d cutoff=%I64d main=%.16g signal=%.16g dir=%d perm=%d",
         label,s.slot,s.provider,s.generation,(int)frames[i],(long)s.source,(long)s.close,(long)s.at,raw[i],signal[i],s.direction,s.permission);
   }
   Check("N04",label+"_consumer",consumed);
   PrintFormat(TAG+"AGG %s n=%d dir=%d permit=%d",label,b.count,DirectionalAnd(b.count,dirs[0],dirs[1],dirs[2]),pass);
   return true;
}
bool SameHandles(Binding &b,const int &ids[])
{
   for(int i=0;i<3;i++)if(b.handles[i]!=ids[i])return false;
   return true;
}
int OnInit()
{
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO)return INIT_FAILED;
   tester=(bool)MQLInfoInteger(MQL_TESTER);
   PrintFormat(TAG+"INIT build=%d tester=%d",(int)TerminalInfoInteger(TERMINAL_BUILD),tester);
   mem_start=MQLInfoInteger(MQL_MEMORY_USED);
   e.Reset(0);r.Reset(1);
   Check("N02","rsi_boundary",Side(49,50)==-1&&Side(50,50)==0&&Side(51,50)==1);
   Check("N03","adx_boundary",!Permit(24)&&!Permit(25)&&Permit(26));
   Check("N08","short_empty_invalid",!BufferValid(RSI,0,50)&&!BufferValid(RSI,1,EMPTY_VALUE)
      && !BufferValid(ADX,1,101)&&!BufferValid(RSI,1,-1));
   Check("N09","unanimity",DirectionalAnd(3,1,1,1)==1&&DirectionalAnd(3,1,-1,1)==0&&DirectionalAnd(1,-1,0,0)==-1);
   Proof p;p.verified=false;p.epoch=1;p.generation=1;p.quote=1000;p.attested_quote=1000;
   Check("N12","freshness_unverified_blocks",!Gate(true,true,true,1,1,p));
   if(!e.Bind(MACD,3)||!r.Bind(ADX,3))return INIT_FAILED;
   Check("N01","native_reference_start",e.provider==MACD&&e.generation==1);
   for(int i=0;i<3;i++)adx_handles[i]=r.handles[i];
   if(!tester && !EventSetTimer(1))return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void Step()
{
   if(stage==99 || (tester && TimeCurrent()<=cutoff))return;
   if(++attempts>30){Check("N09","timeout",false);Finish();return;}
   if(stage==0)
   {
      if(!Capture(e,"macd_initial",macd_original)||!Capture(r,"adx_initial",adx_original))return;
      Observation wrong=macd_original;wrong.at--;
      Check("N04","wrong_slot_cutoff_block",!r.Consume(macd_original)&&!e.Consume(wrong));
      Check("N05","switch_rsi",e.Bind(RSI,2)&&e.generation==2&&!e.Consume(macd_original));
      Check("N06","r_unchanged_after_rsi",r.generation==1&&r.Consume(adx_original)&&SameHandles(r,adx_handles));
      stage=1;return;
   }
   if(stage==1)
   {
      Observation obs;
      if(!Capture(e,"rsi",obs))return;
      Check("N02","rsi_native",obs.provider==RSI&&e.Consume(obs));
      Check("N05","switch_macd",e.Bind(MACD,3)&&e.generation==3);
      Check("N05","same_provider_old_generation_block",!e.Consume(macd_original));
      Check("N06","r_unchanged_after_macd",r.generation==1&&r.Consume(adx_original)&&SameHandles(r,adx_handles));
      stage=2;return;
   }
   if(stage==2)
   {
      Observation obs;
      if(!Capture(e,"macd_restored",restored)||!Capture(r,"adx_preserved",obs))return;
      Check("N03","adx_native",obs.provider==ADX&&r.Consume(obs));
      for(int i=0;i<3;i++)e_handles[i]=e.handles[i];
      int prior_create=created;
      Check("N08","tmp_tf2_rollback",!r.Bind(ADX,3,1)&&r.generation==2&&!r.valid&&owned==3
            && created==prior_create+1&&!r.Consume(adx_original));
      Check("N07","e_unchanged_after_r_fail",e.generation==3&&e.Consume(restored)&&SameHandles(e,e_handles));
      Check("N07","r_recover_one",r.Bind(ADX,1)&&r.generation==3&&!r.Consume(adx_original));
      stage=3;return;
   }
   if(stage==3)
   {
      Observation obs;
      if(!Capture(r,"adx_recovered",obs))return;
      Check("N07","e_unchanged_after_r_recover",e.generation==3&&e.Consume(restored)&&SameHandles(e,e_handles));
      Check("N09","native_cardinality",obs.count==1&&restored.count==3);
      Finish();
   }
}
void OnTick(){if(tester)Step();}
void OnTimer(){Step();}
void OnDeinit(const int reason){EventKillTimer();e.Drop();r.Drop();}
```

## Diff READY → initial dan initial → RED

```diff
--- D05BReady
+++ D05BProof
@@ -1,5 +1,5 @@
 #property strict
-#define TAG "D05BReady|"
+#define TAG "D05BProof|"
 #define STALE_MUTANT false
 #define RED false
 enum Provider { MACD=0, RSI=1, ADX=2 };
@@ -21,7 +21,6 @@
 int failures=0,owned=0,peak=0,created=0,released=0,api_ok=0,api_fail=0;
 ulong read_us=0, bind_us=0;
 int reads=0, binds=0;
-int readiness_logs=0;
 int mem_start=0;
 bool tester=false;
 void Check(string id,string label,bool ok)
@@ -115,22 +114,11 @@
       if(source>0 && source+seconds>cutoff)source=iTime(_Symbol,tf,++shift);
       datetime first=(datetime)SeriesInfoInteger(_Symbol,tf,SERIES_FIRSTDATE);
       int warmup=p==MACD?35:p==ADX?28:15;
-      if(source<=0||source+seconds>cutoff||shift<1||first<=0)return false;
+      int bars=BarsCalculated(h);
+      if(source<=0||source+seconds>cutoff||shift<1||bars-shift<warmup||first<=0)return false;
       double a[1]={EMPTY_VALUE},b[1]={EMPTY_VALUE};
-      // Requesting the buffer can trigger lazy calculation after a tester rebind.
-      ResetLastError();
       int copied=CopyBuffer(h,0,shift,1,a);
-      int err=GetLastError(),bars=BarsCalculated(h);
-      if(!BufferValid(p,copied,a[0])||bars-shift<warmup)
-      {
-         if(readiness_logs<6)
-         {
-            readiness_logs++;
-            PrintFormat(TAG+"WAIT slot=%d p=%d tf=%d shift=%d copied=%d bars=%d error=%d",
-               slot,p,(int)tf,shift,copied,bars,err);
-         }
-         return false;
-      }
+      if(!BufferValid(p,copied,a[0]))return false;
       if(p==MACD)
       {
          copied=CopyBuffer(h,1,shift,1,b);
```

```diff
--- D05BProof
+++ D05BRed
@@ -1,6 +1,6 @@
 #property strict
-#define TAG "D05BProof|"
-#define STALE_MUTANT false
+#define TAG "D05BRed|"
+#define STALE_MUTANT true
 #define RED false
 enum Provider { MACD=0, RSI=1, ADX=2 };
 const datetime cutoff=D'2026.12.16 10:16';
```

## Evaluator

```py
"""Evaluate only D05-B artifacts and the referenced baseline source hash."""
from decimal import Decimal
from hashlib import sha256
import json
from pathlib import Path
import re

here=Path(__file__).resolve().parent
out=here/'logs'
def load(stem):
    return json.loads((out/(stem+'.json')).read_bytes())
def digest(path):
    return sha256(path.read_bytes()).hexdigest()
def trace(stem):
    j=load(stem+'-journal')
    assert not j['truncated'] and j['records_count']==len(j['records'])
    return [r['message'].split('|',1)[1] for r in j['records']]
def one(rows,prefix):
    row,=[x for x in rows if x.startswith(prefix)]
    return row
def decode(line):
    return dict(re.findall(r'(\w+)=([^\s]+)',line))

baseline=here.parent/'d05'
base_hash=json.loads((baseline/'logs/D05Reference-chart-hashes.json').read_bytes())['local']
assert digest(baseline/'D05Reference.mq5')==base_hash
ref=(here/'D05BProof.mq5').read_text()
assert (here/'D05BRed.mq5').read_text()==ref.replace('D05BProof|','D05BRed|').replace('#define STALE_MUTANT false','#define STALE_MUTANT true')
print('N01 baseline source',base_hash)
for name in ('D05BRed','D05BProof','D05BReady'):
    stem=name+'-chart'
    hashes=load(stem+'-hashes')
    assert hashes['local']==hashes['mq5']==digest(here/(name+'.mq5'))
    assert '0 errors, 0 warnings' in load(stem+'-compile')['content'][0]['text']
    ch=load(stem+'-chart')
    assert load(stem+'-closed')=={'ok':True,'chart_id':ch['chart_id']} and ch['account_type']=='demo'
    print(name,'closed chart',ch['chart_id'],'source',hashes['local'],'EX5',hashes['ex5'])

red=trace('D05BRed-chart')
assert [r for r in red if r.startswith('CHECK ') and r.endswith('ok=0')]==['CHECK N05 same_provider_old_generation_block ok=0']
assert one(red,'END ')=='END failures=1 stage=3'
print('RED only N05 rejected a stale-generation defect')
first=trace('D05BProof-tester')
assert one(first,'END ')=='END failures=1 stage=1' and 'CHECK N09 timeout ok=0' in first
assert not any(s.startswith('SAMPLE rsi ') for s in first)
print('Initial tester stalled after RSI rebind. Preserved run',load('D05BProof-tester-report')['run_id'])
ready=(here/'D05BReady.mq5').read_text()
def consumer(s):
    return s[s.index('   bool Consume('):s.index('   bool Read(')]
assert consumer(ready)==consumer(ref)
chart=trace('D05BReady-chart')
tester=trace('D05BReady-tester')
assert load('D05BReady-chart-hashes')==load('D05BReady-tester-hashes')
report=load('D05BReady-tester-report')
assert report['deals']==report['trades']==0 and report['generated_ticks']>0
print('Tester',report)
expected={
 'macd_initial':(0,0,1,[1,5,15]),'adx_initial':(1,2,1,[1,5,15]),
 'rsi':(0,1,2,[1,5]),'macd_restored':(0,0,3,[1,5,15]),
 'adx_preserved':(1,2,1,[1,5,15]),'adx_recovered':(1,2,3,[1])
}
groups=[]
for mode,t in [('chart',chart),('tester',tester)]:
    assert one(t,'END ')=='END failures=0 stage=3'
    checks=[s for s in t if s.startswith('CHECK ')]
    assert all(r.endswith('ok=1') for r in checks)
    assert {r.split()[1] for r in checks}=={f'N{i:02d}' for i in range(1,13)}-{'N10'}
    resource=decode(one(t,'RESOURCE '))
    assert int(resource['remaining'])==0 and int(resource['peak'])==6
    assert int(resource['created'])==int(resource['released'])==13
    assert int(resource['acks'])+int(resource['rejects'])==13
    if mode=='chart':assert int(resource['acks'])==13
    assert int(resource['reads'])>=15 and int(resource['bind_us'])>0
    print(mode,'resource',resource)
    samples={}
    for label,(slot,p,g,tfs) in expected.items():
        rows=[decode(s) for s in t if s.startswith('SAMPLE '+label+' ')]
        assert [int(r['tf']) for r in rows]==tfs
        dirs=[]
        permissions=[]
        for r in rows:
            assert tuple(int(r[k]) for k in ('slot','provider','g'))==(slot,p,g)
            assert 0<int(r['open'])<int(r['close'])<=int(r['cutoff'])
            assert int(r['close'])-int(r['open'])==60*int(r['tf'])
            a,b=Decimal(r['main']),Decimal(r['signal'])
            d=0 if p==2 else (a>(50 if p==1 else b))-(a<(50 if p==1 else b))
            assert int(r['dir'])==d and int(r['perm'])==int(p==2 and a>25)
            dirs.append(d)
            permissions.append(p==2 and a>25)
        agg=decode(one(t,'AGG '+label+' '))
        assert int(agg['n'])==len(rows)
        assert int(agg['dir'])==(dirs[0] if all(d==dirs[0] for d in dirs) else 0)
        assert int(agg['permit'])==int(all(permissions))
        samples[label]=rows
    for left,right in [('macd_initial','macd_restored'),('adx_initial','adx_preserved')]:
        assert all({k:v for k,v in a.items() if k!='g'}=={k:v for k,v in b.items() if k!='g'} for a,b in zip(samples[left],samples[right]))
    groups.append(samples)
worst=Decimal(0)
for label in expected:
    for a,b in zip(groups[0][label],groups[1][label]):
        assert {k:v for k,v in a.items() if k not in ('main','signal')}=={k:v for k,v in b.items() if k not in ('main','signal')}
        worst=max(worst,*(abs(Decimal(a[k])-Decimal(b[k])) for k in ('main','signal')))
assert worst<=Decimal('1e-10')
print('N10 chart/tester parity 15/15. Maximum absolute buffer delta',worst)
print('N01-N12 PASS within D05-B fixture scope. F4 operational freshness and resource reclamation unverified.')
```

## Hasil verifikasi

```javascript
N01 baseline source 07604877190b0f385a9d278854e61ceb546548fa78d5288e93b7de74b4478263
D05BRed closed chart 141616700777643 source 541461f190eb36eaebdd54b05d611e51e2d893aa75038cc8f1056e2aa765988a EX5 21a34019311cf68379ab70044e48dad7514c1ff2400fb5a9ef8e5f4f4f54ec80
D05BProof closed chart 141617095314169 source e46d629844889d6f13c004e301764433d664a7afa3635cd68825d491e2807112 EX5 a1d48b5bae9191fb0bbe042845e81c97434c5788bee06bd63a0f120b1681d5c1
D05BReady closed chart 141617639212912 source c0b4229dad12fcbe0a3010e8aeb8a96518ff5ae6351d998cf0ea24d69f063867 EX5 36f663855f9ee6fe413b5369378aa284d365b5cdfc06d2896cfdd8183f5fc2ab
RED only N05 rejected a stale-generation defect
Initial tester stalled after RSI rebind. Preserved run 7725776307667584676
Tester {'run_id': '7725776538658943890', 'generated_bars': 616, 'generated_ticks': 2438, 'symbol': 'EURUSD', 'initial_deposit': 10000.0, 'withdrawal': 0.0, 'profit': 0.0, 'deals': 0, 'trades': 0}
chart resource {'created': '13', 'released': '13', 'peak': '6', 'remaining': '0', 'acks': '13', 'rejects': '0', 'binds': '6', 'bind_us': '318', 'reads': '15', 'read_us': '540', 'mql_mb_start': '0', 'mql_mb_end': '1'}
tester resource {'created': '13', 'released': '13', 'peak': '6', 'remaining': '0', 'acks': '13', 'rejects': '0', 'binds': '6', 'bind_us': '546204', 'reads': '15', 'read_us': '26754', 'mql_mb_start': '0', 'mql_mb_end': '1'}
N10 chart/tester parity 15/15. Maximum absolute buffer delta 3E-14
N01-N12 PASS within D05-B fixture scope. F4 operational freshness and resource reclamation unverified.
```

## D05BRed-chart

57 native records · truncated=false

```json
{
  "local": "541461f190eb36eaebdd54b05d611e51e2d893aa75038cc8f1056e2aa765988a",
  "mq5": "541461f190eb36eaebdd54b05d611e51e2d893aa75038cc8f1056e2aa765988a",
  "ex5": "21a34019311cf68379ab70044e48dad7514c1ff2400fb5a9ef8e5f4f4f54ec80"
}
```

```javascript
2027.01.01 16:56:56.291 D05BRed|INIT build=6410 tester=0
2027.01.01 16:56:56.291 D05BRed|CHECK N02 rsi_boundary ok=1
2027.01.01 16:56:56.291 D05BRed|CHECK N03 adx_boundary ok=1
2027.01.01 16:56:56.291 D05BRed|CHECK N08 short_empty_invalid ok=1
2027.01.01 16:56:56.291 D05BRed|CHECK N09 unanimity ok=1
2027.01.01 16:56:56.291 D05BRed|CHECK N12 freshness_unverified_blocks ok=1
2027.01.01 16:56:56.291 D05BRed|BIND slot=0 requested=0 active=0 count=3 g=1 valid=1 owned=3
2027.01.01 16:56:56.292 D05BRed|BIND slot=1 requested=2 active=2 count=3 g=1 valid=1 owned=6
2027.01.01 16:56:56.292 D05BRed|CHECK N01 native_reference_start ok=1
2027.01.01 16:56:57.292 D05BRed|SAMPLE macd_initial slot=0 provider=0 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 perm=0
2027.01.01 16:56:57.292 D05BRed|SAMPLE macd_initial slot=0 provider=0 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 perm=0
2027.01.01 16:56:57.292 D05BRed|SAMPLE macd_initial slot=0 provider=0 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 perm=0
2027.01.01 16:56:57.292 D05BRed|CHECK N04 macd_initial_consumer ok=1
2027.01.01 16:56:57.292 D05BRed|AGG macd_initial n=3 dir=0 permit=0
2027.01.01 16:56:57.292 D05BRed|SAMPLE adx_initial slot=1 provider=2 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:56:57.292 D05BRed|SAMPLE adx_initial slot=1 provider=2 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=24.68060160499168 signal=0 dir=0 perm=0
2027.01.01 16:56:57.292 D05BRed|SAMPLE adx_initial slot=1 provider=2 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=42.69441140933066 signal=0 dir=0 perm=1
2027.01.01 16:56:57.292 D05BRed|CHECK N04 adx_initial_consumer ok=1
2027.01.01 16:56:57.292 D05BRed|AGG adx_initial n=3 dir=0 permit=0
2027.01.01 16:56:57.292 D05BRed|CHECK N04 wrong_slot_cutoff_block ok=1
2027.01.01 16:56:57.315 D05BRed|BIND slot=0 requested=1 active=1 count=2 g=2 valid=1 owned=5
2027.01.01 16:56:57.315 D05BRed|CHECK N05 switch_rsi ok=1
2027.01.01 16:56:57.315 D05BRed|CHECK N06 r_unchanged_after_rsi ok=1
2027.01.01 16:56:58.315 D05BRed|SAMPLE rsi slot=0 provider=1 g=2 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=30.55303002754144 signal=0 dir=-1 perm=0
2027.01.01 16:56:58.315 D05BRed|SAMPLE rsi slot=0 provider=1 g=2 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=26.99563136370791 signal=0 dir=-1 perm=0
2027.01.01 16:56:58.315 D05BRed|CHECK N04 rsi_consumer ok=1
2027.01.01 16:56:58.315 D05BRed|AGG rsi n=2 dir=-1 permit=0
2027.01.01 16:56:58.315 D05BRed|CHECK N02 rsi_native ok=1
2027.01.01 16:56:58.315 D05BRed|BIND slot=0 requested=0 active=0 count=3 g=3 valid=1 owned=6
2027.01.01 16:56:58.315 D05BRed|CHECK N05 switch_macd ok=1
2027.01.01 16:56:58.315 D05BRed|CHECK N05 same_provider_old_generation_block ok=0
2027.01.01 16:56:58.315 D05BRed|CHECK N06 r_unchanged_after_macd ok=1
2027.01.01 16:56:59.284 D05BRed|SAMPLE macd_restored slot=0 provider=0 g=3 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 perm=0
2027.01.01 16:56:59.284 D05BRed|SAMPLE macd_restored slot=0 provider=0 g=3 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 perm=0
2027.01.01 16:56:59.284 D05BRed|SAMPLE macd_restored slot=0 provider=0 g=3 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 perm=0
2027.01.01 16:56:59.284 D05BRed|CHECK N04 macd_restored_consumer ok=1
2027.01.01 16:56:59.284 D05BRed|AGG macd_restored n=3 dir=0 permit=0
2027.01.01 16:56:59.284 D05BRed|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:56:59.284 D05BRed|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=24.68060160499168 signal=0 dir=0 perm=0
2027.01.01 16:56:59.284 D05BRed|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=42.69441140933066 signal=0 dir=0 perm=1
2027.01.01 16:56:59.284 D05BRed|CHECK N04 adx_preserved_consumer ok=1
2027.01.01 16:56:59.284 D05BRed|AGG adx_preserved n=3 dir=0 permit=0
2027.01.01 16:56:59.284 D05BRed|CHECK N03 adx_native ok=1
2027.01.01 16:56:59.284 D05BRed|BIND slot=1 requested=2 active=-1 count=0 g=2 valid=0 owned=3
2027.01.01 16:56:59.284 D05BRed|CHECK N08 tmp_tf2_rollback ok=1
2027.01.01 16:56:59.284 D05BRed|CHECK N07 e_unchanged_after_r_fail ok=1
2027.01.01 16:56:59.284 D05BRed|BIND slot=1 requested=2 active=2 count=1 g=3 valid=1 owned=4
2027.01.01 16:56:59.284 D05BRed|CHECK N07 r_recover_one ok=1
2027.01.01 16:57:00.286 D05BRed|SAMPLE adx_recovered slot=1 provider=2 g=3 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:57:00.286 D05BRed|CHECK N04 adx_recovered_consumer ok=1
2027.01.01 16:57:00.286 D05BRed|AGG adx_recovered n=1 dir=0 permit=1
2027.01.01 16:57:00.286 D05BRed|CHECK N07 e_unchanged_after_r_recover ok=1
2027.01.01 16:57:00.286 D05BRed|CHECK N09 native_cardinality ok=1
2027.01.01 16:57:00.286 D05BRed|CHECK N11 logical_handle_balance ok=1
2027.01.01 16:57:00.286 D05BRed|CHECK N11 chart_release_acks ok=1
2027.01.01 16:57:00.286 D05BRed|RESOURCE created=13 released=13 peak=6 remaining=0 acks=13 rejects=0 binds=6 bind_us=24340 reads=15 read_us=321 mql_mb_start=0 mql_mb_end=1
2027.01.01 16:57:00.286 D05BRed|END failures=1 stage=3
```

## D05BProof-chart

57 native records · truncated=false

```json
{
  "local": "e46d629844889d6f13c004e301764433d664a7afa3635cd68825d491e2807112",
  "mq5": "e46d629844889d6f13c004e301764433d664a7afa3635cd68825d491e2807112",
  "ex5": "a1d48b5bae9191fb0bbe042845e81c97434c5788bee06bd63a0f120b1681d5c1"
}
```

```javascript
2027.01.01 16:57:35.443 D05BProof|INIT build=6410 tester=0
2027.01.01 16:57:35.443 D05BProof|CHECK N02 rsi_boundary ok=1
2027.01.01 16:57:35.443 D05BProof|CHECK N03 adx_boundary ok=1
2027.01.01 16:57:35.443 D05BProof|CHECK N08 short_empty_invalid ok=1
2027.01.01 16:57:35.443 D05BProof|CHECK N09 unanimity ok=1
2027.01.01 16:57:35.443 D05BProof|CHECK N12 freshness_unverified_blocks ok=1
2027.01.01 16:57:35.443 D05BProof|BIND slot=0 requested=0 active=0 count=3 g=1 valid=1 owned=3
2027.01.01 16:57:35.443 D05BProof|BIND slot=1 requested=2 active=2 count=3 g=1 valid=1 owned=6
2027.01.01 16:57:35.443 D05BProof|CHECK N01 native_reference_start ok=1
2027.01.01 16:57:36.444 D05BProof|SAMPLE macd_initial slot=0 provider=0 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 perm=0
2027.01.01 16:57:36.444 D05BProof|SAMPLE macd_initial slot=0 provider=0 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 perm=0
2027.01.01 16:57:36.444 D05BProof|SAMPLE macd_initial slot=0 provider=0 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 perm=0
2027.01.01 16:57:36.444 D05BProof|CHECK N04 macd_initial_consumer ok=1
2027.01.01 16:57:36.444 D05BProof|AGG macd_initial n=3 dir=0 permit=0
2027.01.01 16:57:36.444 D05BProof|SAMPLE adx_initial slot=1 provider=2 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:57:36.444 D05BProof|SAMPLE adx_initial slot=1 provider=2 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=24.68060160499168 signal=0 dir=0 perm=0
2027.01.01 16:57:36.444 D05BProof|SAMPLE adx_initial slot=1 provider=2 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=42.69441140933066 signal=0 dir=0 perm=1
2027.01.01 16:57:36.444 D05BProof|CHECK N04 adx_initial_consumer ok=1
2027.01.01 16:57:36.444 D05BProof|AGG adx_initial n=3 dir=0 permit=0
2027.01.01 16:57:36.444 D05BProof|CHECK N04 wrong_slot_cutoff_block ok=1
2027.01.01 16:57:36.444 D05BProof|BIND slot=0 requested=1 active=1 count=2 g=2 valid=1 owned=5
2027.01.01 16:57:36.444 D05BProof|CHECK N05 switch_rsi ok=1
2027.01.01 16:57:36.444 D05BProof|CHECK N06 r_unchanged_after_rsi ok=1
2027.01.01 16:57:37.444 D05BProof|SAMPLE rsi slot=0 provider=1 g=2 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=30.55303002754144 signal=0 dir=-1 perm=0
2027.01.01 16:57:37.444 D05BProof|SAMPLE rsi slot=0 provider=1 g=2 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=26.99563136370791 signal=0 dir=-1 perm=0
2027.01.01 16:57:37.444 D05BProof|CHECK N04 rsi_consumer ok=1
2027.01.01 16:57:37.444 D05BProof|AGG rsi n=2 dir=-1 permit=0
2027.01.01 16:57:37.444 D05BProof|CHECK N02 rsi_native ok=1
2027.01.01 16:57:37.444 D05BProof|BIND slot=0 requested=0 active=0 count=3 g=3 valid=1 owned=6
2027.01.01 16:57:37.444 D05BProof|CHECK N05 switch_macd ok=1
2027.01.01 16:57:37.444 D05BProof|CHECK N05 same_provider_old_generation_block ok=1
2027.01.01 16:57:37.444 D05BProof|CHECK N06 r_unchanged_after_macd ok=1
2027.01.01 16:57:38.445 D05BProof|SAMPLE macd_restored slot=0 provider=0 g=3 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 perm=0
2027.01.01 16:57:38.445 D05BProof|SAMPLE macd_restored slot=0 provider=0 g=3 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 perm=0
2027.01.01 16:57:38.445 D05BProof|SAMPLE macd_restored slot=0 provider=0 g=3 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 perm=0
2027.01.01 16:57:38.445 D05BProof|CHECK N04 macd_restored_consumer ok=1
2027.01.01 16:57:38.445 D05BProof|AGG macd_restored n=3 dir=0 permit=0
2027.01.01 16:57:38.445 D05BProof|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:57:38.445 D05BProof|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=24.68060160499168 signal=0 dir=0 perm=0
2027.01.01 16:57:38.445 D05BProof|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=42.69441140933066 signal=0 dir=0 perm=1
2027.01.01 16:57:38.445 D05BProof|CHECK N04 adx_preserved_consumer ok=1
2027.01.01 16:57:38.445 D05BProof|AGG adx_preserved n=3 dir=0 permit=0
2027.01.01 16:57:38.445 D05BProof|CHECK N03 adx_native ok=1
2027.01.01 16:57:38.445 D05BProof|BIND slot=1 requested=2 active=-1 count=0 g=2 valid=0 owned=3
2027.01.01 16:57:38.445 D05BProof|CHECK N08 tmp_tf2_rollback ok=1
2027.01.01 16:57:38.445 D05BProof|CHECK N07 e_unchanged_after_r_fail ok=1
2027.01.01 16:57:38.445 D05BProof|BIND slot=1 requested=2 active=2 count=1 g=3 valid=1 owned=4
2027.01.01 16:57:38.445 D05BProof|CHECK N07 r_recover_one ok=1
2027.01.01 16:57:39.458 D05BProof|SAMPLE adx_recovered slot=1 provider=2 g=3 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:57:39.458 D05BProof|CHECK N04 adx_recovered_consumer ok=1
2027.01.01 16:57:39.458 D05BProof|AGG adx_recovered n=1 dir=0 permit=1
2027.01.01 16:57:39.458 D05BProof|CHECK N07 e_unchanged_after_r_recover ok=1
2027.01.01 16:57:39.458 D05BProof|CHECK N09 native_cardinality ok=1
2027.01.01 16:57:39.458 D05BProof|CHECK N11 logical_handle_balance ok=1
2027.01.01 16:57:39.458 D05BProof|CHECK N11 chart_release_acks ok=1
2027.01.01 16:57:39.458 D05BProof|RESOURCE created=13 released=13 peak=6 remaining=0 acks=13 rejects=0 binds=6 bind_us=336 reads=15 read_us=499 mql_mb_start=0 mql_mb_end=1
2027.01.01 16:57:39.458 D05BProof|END failures=0 stage=3
```

## D05BProof-tester

27 native records · truncated=false

```json
{
  "local": "e46d629844889d6f13c004e301764433d664a7afa3635cd68825d491e2807112",
  "mq5": "e46d629844889d6f13c004e301764433d664a7afa3635cd68825d491e2807112",
  "ex5": "a1d48b5bae9191fb0bbe042845e81c97434c5788bee06bd63a0f120b1681d5c1"
}
```

```javascript
2027.01.01 16:57:54.134 2026.12.16 00:00:00   D05BProof|INIT build=6410 tester=1
2027.01.01 16:57:54.134 2026.12.16 00:00:00   D05BProof|CHECK N02 rsi_boundary ok=1
2027.01.01 16:57:54.134 2026.12.16 00:00:00   D05BProof|CHECK N03 adx_boundary ok=1
2027.01.01 16:57:54.134 2026.12.16 00:00:00   D05BProof|CHECK N08 short_empty_invalid ok=1
2027.01.01 16:57:54.134 2026.12.16 00:00:00   D05BProof|CHECK N09 unanimity ok=1
2027.01.01 16:57:54.134 2026.12.16 00:00:00   D05BProof|CHECK N12 freshness_unverified_blocks ok=1
2027.01.01 16:57:54.134 2026.12.16 00:00:00   D05BProof|BIND slot=0 requested=0 active=0 count=3 g=1 valid=1 owned=3
2027.01.01 16:57:54.134 2026.12.16 00:00:00   D05BProof|BIND slot=1 requested=2 active=2 count=3 g=1 valid=1 owned=6
2027.01.01 16:57:54.134 2026.12.16 00:00:00   D05BProof|CHECK N01 native_reference_start ok=1
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|SAMPLE macd_initial slot=0 provider=0 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=-0.0002414878460972325 signal=-0.0001598185190884846 dir=-1 perm=0
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|SAMPLE macd_initial slot=0 provider=0 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=-0.000134478660577253 signal=-1.91071612528009e-05 dir=-1 perm=0
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|SAMPLE macd_initial slot=0 provider=0 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=-0.0004042595796063253 signal=-0.0004220730296783264 dir=1 perm=0
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|CHECK N04 macd_initial_consumer ok=1
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|AGG macd_initial n=3 dir=0 permit=0
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|SAMPLE adx_initial slot=1 provider=2 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|SAMPLE adx_initial slot=1 provider=2 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=24.68060160499168 signal=0 dir=0 perm=0
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|SAMPLE adx_initial slot=1 provider=2 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=42.69441140933063 signal=0 dir=0 perm=1
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|CHECK N04 adx_initial_consumer ok=1
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|AGG adx_initial n=3 dir=0 permit=0
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|CHECK N04 wrong_slot_cutoff_block ok=1
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|BIND slot=0 requested=1 active=1 count=2 g=2 valid=1 owned=5
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|CHECK N05 switch_rsi ok=1
2027.01.01 16:57:54.134 2026.12.16 10:17:00   D05BProof|CHECK N06 r_unchanged_after_rsi ok=1
2027.01.01 16:57:54.134 2026.12.16 10:47:00   D05BProof|CHECK N09 timeout ok=0
2027.01.01 16:57:54.134 2026.12.16 10:47:00   D05BProof|CHECK N11 logical_handle_balance ok=1
2027.01.01 16:57:54.134 2026.12.16 10:47:00   D05BProof|RESOURCE created=8 released=8 peak=6 remaining=0 acks=8 rejects=0 binds=3 bind_us=436674 reads=6 read_us=327 mql_mb_start=0 mql_mb_end=1
2027.01.01 16:57:54.134 2026.12.16 10:47:00   D05BProof|END failures=1 stage=1
```

```json
{
  "run_id": "7725776307667584676",
  "generated_bars": 643,
  "generated_ticks": 2546,
  "symbol": "EURUSD",
  "initial_deposit": 10000.0,
  "withdrawal": 0.0,
  "profit": 0.0,
  "deals": 0,
  "trades": 0
}
```

## D05BReady-chart

57 native records · truncated=false

```json
{
  "local": "c0b4229dad12fcbe0a3010e8aeb8a96518ff5ae6351d998cf0ea24d69f063867",
  "mq5": "c0b4229dad12fcbe0a3010e8aeb8a96518ff5ae6351d998cf0ea24d69f063867",
  "ex5": "36f663855f9ee6fe413b5369378aa284d365b5cdfc06d2896cfdd8183f5fc2ab"
}
```

```javascript
2027.01.01 16:58:29.849 D05BReady|INIT build=6410 tester=0
2027.01.01 16:58:29.849 D05BReady|CHECK N02 rsi_boundary ok=1
2027.01.01 16:58:29.849 D05BReady|CHECK N03 adx_boundary ok=1
2027.01.01 16:58:29.849 D05BReady|CHECK N08 short_empty_invalid ok=1
2027.01.01 16:58:29.849 D05BReady|CHECK N09 unanimity ok=1
2027.01.01 16:58:29.849 D05BReady|CHECK N12 freshness_unverified_blocks ok=1
2027.01.01 16:58:29.849 D05BReady|BIND slot=0 requested=0 active=0 count=3 g=1 valid=1 owned=3
2027.01.01 16:58:29.849 D05BReady|BIND slot=1 requested=2 active=2 count=3 g=1 valid=1 owned=6
2027.01.01 16:58:29.849 D05BReady|CHECK N01 native_reference_start ok=1
2027.01.01 16:58:30.869 D05BReady|SAMPLE macd_initial slot=0 provider=0 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 perm=0
2027.01.01 16:58:30.869 D05BReady|SAMPLE macd_initial slot=0 provider=0 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 perm=0
2027.01.01 16:58:30.869 D05BReady|SAMPLE macd_initial slot=0 provider=0 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 perm=0
2027.01.01 16:58:30.869 D05BReady|CHECK N04 macd_initial_consumer ok=1
2027.01.01 16:58:30.869 D05BReady|AGG macd_initial n=3 dir=0 permit=0
2027.01.01 16:58:30.869 D05BReady|SAMPLE adx_initial slot=1 provider=2 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:58:30.869 D05BReady|SAMPLE adx_initial slot=1 provider=2 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=24.68060160499168 signal=0 dir=0 perm=0
2027.01.01 16:58:30.869 D05BReady|SAMPLE adx_initial slot=1 provider=2 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=42.69441140933066 signal=0 dir=0 perm=1
2027.01.01 16:58:30.869 D05BReady|CHECK N04 adx_initial_consumer ok=1
2027.01.01 16:58:30.869 D05BReady|AGG adx_initial n=3 dir=0 permit=0
2027.01.01 16:58:30.869 D05BReady|CHECK N04 wrong_slot_cutoff_block ok=1
2027.01.01 16:58:30.869 D05BReady|BIND slot=0 requested=1 active=1 count=2 g=2 valid=1 owned=5
2027.01.01 16:58:30.869 D05BReady|CHECK N05 switch_rsi ok=1
2027.01.01 16:58:30.869 D05BReady|CHECK N06 r_unchanged_after_rsi ok=1
2027.01.01 16:58:31.853 D05BReady|SAMPLE rsi slot=0 provider=1 g=2 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=30.55303002754144 signal=0 dir=-1 perm=0
2027.01.01 16:58:31.853 D05BReady|SAMPLE rsi slot=0 provider=1 g=2 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=26.99563136370791 signal=0 dir=-1 perm=0
2027.01.01 16:58:31.853 D05BReady|CHECK N04 rsi_consumer ok=1
2027.01.01 16:58:31.853 D05BReady|AGG rsi n=2 dir=-1 permit=0
2027.01.01 16:58:31.853 D05BReady|CHECK N02 rsi_native ok=1
2027.01.01 16:58:31.854 D05BReady|BIND slot=0 requested=0 active=0 count=3 g=3 valid=1 owned=6
2027.01.01 16:58:31.854 D05BReady|CHECK N05 switch_macd ok=1
2027.01.01 16:58:31.854 D05BReady|CHECK N05 same_provider_old_generation_block ok=1
2027.01.01 16:58:31.854 D05BReady|CHECK N06 r_unchanged_after_macd ok=1
2027.01.01 16:58:32.853 D05BReady|SAMPLE macd_restored slot=0 provider=0 g=3 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=-0.0002414878460972325 signal=-0.0001598185190884898 dir=-1 perm=0
2027.01.01 16:58:32.853 D05BReady|SAMPLE macd_restored slot=0 provider=0 g=3 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=-0.000134478660577253 signal=-1.910716125280827e-05 dir=-1 perm=0
2027.01.01 16:58:32.854 D05BReady|SAMPLE macd_restored slot=0 provider=0 g=3 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=-0.0004042595796063253 signal=-0.0004220730296783251 dir=1 perm=0
2027.01.01 16:58:32.854 D05BReady|CHECK N04 macd_restored_consumer ok=1
2027.01.01 16:58:32.854 D05BReady|AGG macd_restored n=3 dir=0 permit=0
2027.01.01 16:58:32.854 D05BReady|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:58:32.854 D05BReady|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=24.68060160499168 signal=0 dir=0 perm=0
2027.01.01 16:58:32.854 D05BReady|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=42.69441140933066 signal=0 dir=0 perm=1
2027.01.01 16:58:32.854 D05BReady|CHECK N04 adx_preserved_consumer ok=1
2027.01.01 16:58:32.854 D05BReady|AGG adx_preserved n=3 dir=0 permit=0
2027.01.01 16:58:32.854 D05BReady|CHECK N03 adx_native ok=1
2027.01.01 16:58:32.854 D05BReady|BIND slot=1 requested=2 active=-1 count=0 g=2 valid=0 owned=3
2027.01.01 16:58:32.854 D05BReady|CHECK N08 tmp_tf2_rollback ok=1
2027.01.01 16:58:32.854 D05BReady|CHECK N07 e_unchanged_after_r_fail ok=1
2027.01.01 16:58:32.854 D05BReady|BIND slot=1 requested=2 active=2 count=1 g=3 valid=1 owned=4
2027.01.01 16:58:32.854 D05BReady|CHECK N07 r_recover_one ok=1
2027.01.01 16:58:33.855 D05BReady|SAMPLE adx_recovered slot=1 provider=2 g=3 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:58:33.855 D05BReady|CHECK N04 adx_recovered_consumer ok=1
2027.01.01 16:58:33.855 D05BReady|AGG adx_recovered n=1 dir=0 permit=1
2027.01.01 16:58:33.855 D05BReady|CHECK N07 e_unchanged_after_r_recover ok=1
2027.01.01 16:58:33.855 D05BReady|CHECK N09 native_cardinality ok=1
2027.01.01 16:58:33.855 D05BReady|CHECK N11 logical_handle_balance ok=1
2027.01.01 16:58:33.855 D05BReady|CHECK N11 chart_release_acks ok=1
2027.01.01 16:58:33.856 D05BReady|RESOURCE created=13 released=13 peak=6 remaining=0 acks=13 rejects=0 binds=6 bind_us=318 reads=15 read_us=540 mql_mb_start=0 mql_mb_end=1
2027.01.01 16:58:33.856 D05BReady|END failures=0 stage=3
```

## D05BReady-tester

56 native records · truncated=false

```json
{
  "local": "c0b4229dad12fcbe0a3010e8aeb8a96518ff5ae6351d998cf0ea24d69f063867",
  "mq5": "c0b4229dad12fcbe0a3010e8aeb8a96518ff5ae6351d998cf0ea24d69f063867",
  "ex5": "36f663855f9ee6fe413b5369378aa284d365b5cdfc06d2896cfdd8183f5fc2ab"
}
```

```javascript
2027.01.01 16:58:47.215 2026.12.16 00:00:00   D05BReady|INIT build=6410 tester=1
2027.01.01 16:58:47.215 2026.12.16 00:00:00   D05BReady|CHECK N02 rsi_boundary ok=1
2027.01.01 16:58:47.215 2026.12.16 00:00:00   D05BReady|CHECK N03 adx_boundary ok=1
2027.01.01 16:58:47.215 2026.12.16 00:00:00   D05BReady|CHECK N08 short_empty_invalid ok=1
2027.01.01 16:58:47.215 2026.12.16 00:00:00   D05BReady|CHECK N09 unanimity ok=1
2027.01.01 16:58:47.215 2026.12.16 00:00:00   D05BReady|CHECK N12 freshness_unverified_blocks ok=1
2027.01.01 16:58:47.215 2026.12.16 00:00:00   D05BReady|BIND slot=0 requested=0 active=0 count=3 g=1 valid=1 owned=3
2027.01.01 16:58:47.215 2026.12.16 00:00:00   D05BReady|BIND slot=1 requested=2 active=2 count=3 g=1 valid=1 owned=6
2027.01.01 16:58:47.215 2026.12.16 00:00:00   D05BReady|CHECK N01 native_reference_start ok=1
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|SAMPLE macd_initial slot=0 provider=0 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=-0.0002414878460972325 signal=-0.0001598185190884846 dir=-1 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|SAMPLE macd_initial slot=0 provider=0 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=-0.000134478660577253 signal=-1.91071612528009e-05 dir=-1 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|SAMPLE macd_initial slot=0 provider=0 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=-0.0004042595796063253 signal=-0.0004220730296783264 dir=1 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|CHECK N04 macd_initial_consumer ok=1
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|AGG macd_initial n=3 dir=0 permit=0
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|SAMPLE adx_initial slot=1 provider=2 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|SAMPLE adx_initial slot=1 provider=2 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=24.68060160499168 signal=0 dir=0 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|SAMPLE adx_initial slot=1 provider=2 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=42.69441140933063 signal=0 dir=0 perm=1
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|CHECK N04 adx_initial_consumer ok=1
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|AGG adx_initial n=3 dir=0 permit=0
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|CHECK N04 wrong_slot_cutoff_block ok=1
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|BIND slot=0 requested=1 active=1 count=2 g=2 valid=1 owned=5
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|CHECK N05 switch_rsi ok=1
2027.01.01 16:58:47.215 2026.12.16 10:17:00   D05BReady|CHECK N06 r_unchanged_after_rsi ok=1
2027.01.01 16:58:47.215 2026.12.16 10:18:00   D05BReady|SAMPLE rsi slot=0 provider=1 g=2 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=30.55303002754144 signal=0 dir=-1 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:18:00   D05BReady|SAMPLE rsi slot=0 provider=1 g=2 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=26.99563136370791 signal=0 dir=-1 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:18:00   D05BReady|CHECK N04 rsi_consumer ok=1
2027.01.01 16:58:47.215 2026.12.16 10:18:00   D05BReady|AGG rsi n=2 dir=-1 permit=0
2027.01.01 16:58:47.215 2026.12.16 10:18:00   D05BReady|CHECK N02 rsi_native ok=1
2027.01.01 16:58:47.215 2026.12.16 10:18:00   D05BReady|BIND slot=0 requested=0 active=0 count=3 g=3 valid=1 owned=6
2027.01.01 16:58:47.215 2026.12.16 10:18:00   D05BReady|CHECK N05 switch_macd ok=1
2027.01.01 16:58:47.215 2026.12.16 10:18:00   D05BReady|CHECK N05 same_provider_old_generation_block ok=1
2027.01.01 16:58:47.215 2026.12.16 10:18:00   D05BReady|CHECK N06 r_unchanged_after_macd ok=1
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|SAMPLE macd_restored slot=0 provider=0 g=3 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=-0.0002414878460972325 signal=-0.0001598185190884846 dir=-1 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|SAMPLE macd_restored slot=0 provider=0 g=3 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=-0.000134478660577253 signal=-1.91071612528009e-05 dir=-1 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|SAMPLE macd_restored slot=0 provider=0 g=3 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=-0.0004042595796063253 signal=-0.0004220730296783264 dir=1 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|CHECK N04 macd_restored_consumer ok=1
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|AGG macd_restored n=3 dir=0 permit=0
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=5 open=1797415800 close=1797416100 cutoff=1797416160 main=24.68060160499168 signal=0 dir=0 perm=0
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|SAMPLE adx_preserved slot=1 provider=2 g=1 tf=15 open=1797415200 close=1797416100 cutoff=1797416160 main=42.69441140933063 signal=0 dir=0 perm=1
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|CHECK N04 adx_preserved_consumer ok=1
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|AGG adx_preserved n=3 dir=0 permit=0
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|CHECK N03 adx_native ok=1
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|BIND slot=1 requested=2 active=-1 count=0 g=2 valid=0 owned=3
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|CHECK N08 tmp_tf2_rollback ok=1
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|CHECK N07 e_unchanged_after_r_fail ok=1
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|BIND slot=1 requested=2 active=2 count=1 g=3 valid=1 owned=4
2027.01.01 16:58:47.215 2026.12.16 10:19:00   D05BReady|CHECK N07 r_recover_one ok=1
2027.01.01 16:58:47.215 2026.12.16 10:20:00   D05BReady|SAMPLE adx_recovered slot=1 provider=2 g=3 tf=1 open=1797416100 close=1797416160 cutoff=1797416160 main=33.51683159624393 signal=0 dir=0 perm=1
2027.01.01 16:58:47.215 2026.12.16 10:20:00   D05BReady|CHECK N04 adx_recovered_consumer ok=1
2027.01.01 16:58:47.215 2026.12.16 10:20:00   D05BReady|AGG adx_recovered n=1 dir=0 permit=1
2027.01.01 16:58:47.215 2026.12.16 10:20:00   D05BReady|CHECK N07 e_unchanged_after_r_recover ok=1
2027.01.01 16:58:47.215 2026.12.16 10:20:00   D05BReady|CHECK N09 native_cardinality ok=1
2027.01.01 16:58:47.215 2026.12.16 10:20:00   D05BReady|CHECK N11 logical_handle_balance ok=1
2027.01.01 16:58:47.215 2026.12.16 10:20:00   D05BReady|RESOURCE created=13 released=13 peak=6 remaining=0 acks=13 rejects=0 binds=6 bind_us=546204 reads=15 read_us=26754 mql_mb_start=0 mql_mb_end=1
2027.01.01 16:58:47.215 2026.12.16 10:20:00   D05BReady|END failures=0 stage=3
```

```json
{
  "run_id": "7725776538658943890",
  "generated_bars": 616,
  "generated_ticks": 2438,
  "symbol": "EURUSD",
  "initial_deposit": 10000.0,
  "withdrawal": 0.0,
  "profit": 0.0,
  "deals": 0,
  "trades": 0
}
```

## Referensi native

[iRSI](https://www.mql5.com/en/docs/indicators/irsi) · [iADX](https://www.mql5.com/en/docs/indicators/iadx) · [Contoh MetaEditor ADX 14 di atas 25](https://www.metatrader5.com/en/metaeditor/help/practical_examples/creating_automated_strategies)

## Verifikasi publikasi

SYNCED. Source final, evaluator dan 254/254 baris native runtime cocok setelah pembacaan kembali. Handoff terbaru telah diperiksa.
</content>
</page>
---

## 20270101 · Claude · EAX-D05-B Independent Review · PARTIALLY VERIFIED · BLOCK promosi · HOLD

Source: https://app.notion.com/p/448fe767ef7a8188b9cdcc34dad3a0f9

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a8188b9cdcc34dad3a0f9 as of 2027-01-01T10:09:45.203Z:
<page url="https://app.notion.com/p/448fe767ef7a8188b9cdcc34dad3a0f9">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · Claude · EAX-D05-B Independent Review · PARTIALLY VERIFIED · BLOCK promosi · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>ENTRY\_ID</b> EAX-D05-B-REVIEW-CLAUDE-20270101-01<br /><b>AGENT</b> Claude · <b>MODEL</b> Claude Sonnet 5.6 · <b>TIMESTAMP</b> 2027-01-01 17:09 WIB<br /><b>SOP</b> SOP-EAX-20270101-01 ACK<br /><b>BASELINE</b> MDR-20270101-02 · TS-03<br /><b>REPOSITORY\_HEAD</b> proof/wp01-targeted-closure @ e93606b (dilaporkan Codex, tidak diperiksa)<br /><b>SCOPE</b> Read-only. Review statis source D05BReady, evaluator, diff, jurnal inline dan hasil RED/GREEN. Tidak compile, tidak run MT5, tidak hash ulang byte, tidak akses repo, main atau G7. Skill file Quant-Pro, Superpowers dan 100x tidak dieksekusi pada sesi ini.<br /><b>EVIDENCE</b> <mention url="https://app.notion.com/p/448fe767ef7a81c18213d87aafec2ec6">20270101 · Codex · D05-B Native PIN Interchangeability · VERIFIED scoped · HOLD</mention>

## Verdict

- Status bukti: <b>PARTIALLY VERIFIED</b>.
- Fixture terbatas (pergantian provider, generation, isolasi slot): dapat diterima dengan koreksi klaim R01, R02 dan R05.
- Tahap berikut (pemakaian sebagai consumer contract, E1×R1, slot tambahan): <b>BLOCK</b>.
- GO hanya untuk remediasi minimal terisolasi dalam otorisasi yang berlaku.

## Yang didukung source dan jurnal

- E1 MACD→RSI→MACD menaikkan g1→g2→g3; observasi MACD g1 ditolak pada g3. RED gagal hanya pada kontrol itu.
- R1 mempertahankan handle, generation dan observasi saat E1 berganti. E1 bertahan saat R1 gagal lalu pulih.
- Timestamp closed bar pada cutoff 10:16 benar: M1 10:15–10:16, M5 10:10–10:15, M15 10:00–10:15.
- Nilai MACD D05-B (chart dan tester) sama dengan digit yang dicetak pada jurnal D05 baseline.
- Release logis 13/13, sisa 0. Total 254 baris jurnal konsisten (57+57+27+57+56).

## Temuan

### R01 · HIGH · Identitas parameter dan TF tidak ada di consumer

- Jenis: klaim matriks tidak sesuai source, dan gap kontrak TS-03. Belum memicu kesalahan pada fixture karena konstanta.
- Source: struct Observation tanpa field TF atau input signature. Consume tidak memeriksa TF. Fast path Bind hanya membandingkan provider dan count. Matriks N04 menyatakan TF diperiksa.
- Counterexample: bila periode RSI 14→21 atau M5→M30 dijadikan dapat diubah, Bind(RSI, n) mengembalikan true tanpa generation baru dan observasi lama diterima. D05 baseline memeriksa TF; WP01 R2/C2 menguji perubahan input. Keduanya tidak dibawa ke D05-B.
- Remediasi: tambah TF dan signature input bertipe pada binding dan observasi; bandingkan di fast path dan Consume; satu kontrol negatif ubah periode/TF beserta mutant.

### R02 · HIGH · F4 tidak terhubung ke consumer

- Jenis: klaim bukti berlebih (N12).
- Source: Gate hanya dipanggil satu kali pada struct sintetis di OnInit. Read dan Consume tidak memanggilnya. Tidak ada kasus disconnect/reconnect dan tidak ada RED untuk N12 di D05-B.
- Counterexample: Consume mengembalikan true tanpa input koneksi atau freshness. Klaim bahwa F4 memblokir data tak teratestasi tidak berlaku pada jalur observasi. MDR-02 melarang data stale menghasilkan eligibility.
- Remediasi: satu fungsi eligibility = kelengkapan observasi AND Gate; uji dengan observasi native; mutant tanpa Gate harus gagal. Jangan membuat timeout baru; tetap BLOCK bila freshness tak terbukti.

### R03 · HIGH bersyarat · Release handle tanpa guard shared

- Jenis: cacat laten. Tidak terpicu di fixture karena E1 dan R1 memakai indikator berbeda.
- Source: Drop dan rollback memanggil IndicatorRelease tanpa memeriksa pemakai lain. WP01 C1 melaporkan kerusakan X1 akibat release handle bersama dan menambahkan guard.
- Counterexample: E1 dan X1 memakai iMACD identik; rebind atau rollback E1 dapat merusak X1.
- Remediasi: pakai ulang guard WP01 dan satu uji dua binding identik, sebelum slot E2/E3/X1.

### R04 · MEDIUM-HIGH · Komposisi E1 Directional × R1 Permission belum ada

- Jenis: bukti belum tersedia dan gap kontrak.
- Source: DirectionalAnd dan pass hanya dipakai untuk CHECK sintetis atau log AGG. Tidak ada fungsi yang menggabungkan arah dan permission. Consume per frame, sehingga kelengkapan 1–3 TF tidak dipaksakan. AGG E1 selalu permit=0 dan AGG R1 selalu dir=0.
- Counterexample: R1 invalid (g2) atau satu TF hilang tidak menghasilkan verdict BLOCK eksplisit; pemanggil dapat mengagregasi 2 dari 3 observasi.
- Remediasi: evaluator murni yang mewajibkan jumlah frame tepat, cutoff sama, semua Consume true, arah E1 bukan NONE dan semua R1 PASS; truth table dan kontrol missing-frame.

### R05 · MEDIUM · Cakupan bukti lebih sempit dari label

- Parity 15/15 hanya berisi 8 observasi unik (MACD 3 TF, ADX 3 TF, RSI M1/M5); sisanya ulangan.
- Belum ada native RSI M15, RSI BUY/NONE, agregat E1 BUY, atau Permission 3 TF PASS.
- N09 menyebut missing evidence, tetapi tidak ada kontrol agregat dengan frame hilang. N08 short/empty hanya menguji helper BufferValid; rollback memakai injeksi sebelum pemanggilan native.
- Hanya satu mutant. Kegagalan bind E1 terhadap R1 tidak diuji pada D05-B.
- Remediasi: koreksi teks klaim; tambah kasus hanya sebagai bagian uji R01–R04.

### R06 · MEDIUM · Kausalitas dan prefix invariance

- VERIFIED terbatas: pemilihan closed bar pada satu cutoff historis.
- Chart (history sampai 2027-01-01) sama dengan tester (berjalan sampai sekitar cutoff): dukungan terbatas bahwa bar setelah cutoff tidak mengubah 8 nilai tersebut.
- NOT VERIFIED: prefix invariance dengan history terpotong, batas bar live, repaint umum. D05-B tidak lagi mencatat history\_first, bars dan shift seperti D05.
- Gap aktual pada kontrak: Consume menerima close \<= cutoff tanpa batas umur sumber. Gap M15 dapat membuat bar beberapa jam lebih lama diterima.
- Remediasi: catat history\_first/bars/shift pada run berikut; tetapkan pemeriksaan expected bar atau kebijakan gap dari aturan existing, tanpa parameter rekaan.

### R07 · LOW · Atribusi akar masalah readiness

- Urutan CopyBuffer lalu BarsCalculated tetap fail-closed (jumlah tepat dan warmup dipertahankan).
- Run tester awal berhenti setelah rebind RSI; run sesudah perubahan lulus. Run gagal tidak mencatat bars/error, sehingga lazy calculation adalah penjelasan yang konsisten, belum terisolasi. PARTIALLY VERIFIED pada build 6410 ini.

## Matriks acceptance dan G01–G05

- <b>Matriks acceptance awal: DATA TIDAK TERSEDIA.</b> Tidak ditemukan pada halaman dan pencarian Notion yang diperiksa. Entri inspeksi 16:53 WIB juga menyatakan N01–N12 tidak ditemukan. Perbandingan langsung NOT VERIFIED.
- Matriks Codex disusun oleh implementer dari TS-03 dan skenario yang diminta, sehingga belum merupakan acuan independen.
- Dibanding TS-03, belum ada: supported version, input signature, event presence, health, TF per observasi; uji duplicate dan prefix/repaint.
- <b>G01–G05: DATA TIDAK TERSEDIA, NOT VERIFIED.</b> Definisi temuan D05-B dengan ID tersebut tidak ditemukan. FCA-G01–G04 di MDR adalah topik Account Guard dan proteksi, bukan temuan ini. Nomor R01–R07 di atas tidak dipetakan ke G01–G05.

## Provenance otorisasi

MDR-20270101-02 mengotorisasi reference proof native iMACD. Perluasan RSI/ADX dicatat Codex sebagai arahan owner, tetapi amendemen atau kutipannya tidak ditemukan pada sumber yang dibaca. Owner perlu mencatatnya. Ini bukan cacat source.

## Blocker dan langkah berikut

1. Owner menyediakan matriks acceptance awal dan teks G01–G05 untuk review delta.
2. Codex mengerjakan R01–R04 saja pada proof terisolasi; tidak mengulang uji lain yang memadai.
3. Reviewer independen memeriksa source, RED/GREEN dan jurnal delta.

DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED. Tidak ada perubahan MDR, repo, production atau trading.
</content>
</page>
---

## 20270101 · ChatGPT · D05 PIN Research · SOP ACK & scope correction · HOLD

Source: https://app.notion.com/p/448fe767ef7a81d7a543cbe42db8e1d0

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a81d7a543cbe42db8e1d0 as of 2027-01-01T09:26:50.529Z:
<page url="https://app.notion.com/p/448fe767ef7a81d7a543cbe42db8e1d0">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · ChatGPT · D05 PIN Research · SOP ACK & scope correction · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>ACK SOP-EAX-20270101-01</b> · ChatGPT · <date start="2027-01-01" /> WIB (jam presisi tidak diverifikasi).

Baseline: <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>, <mention url="https://app.notion.com/p/448fe767ef7a813484dadb0bca0ec8d6">EAX — Technical Specification v1.0 · Implementation Contract · Review Candidate</mention>, <mention url="https://app.notion.com/p/448fe767ef7a81099cbdccf68e1cce42">20270101 · Codex · D05 iMACD Proof & F4 Evidence · WP02 Preparation · HOLD</mention>, <mention url="https://app.notion.com/p/447fe767ef7a81cab886c6e5849a0817">EAX — 100x Engineer Skill · Shared Agent Engineering Protocol</mention>.

Objective: konsistensi antar-chat untuk D05 discovery, source/input/output dan feasibility. Quant-Pro sebagai satu workflow; metodologi pendukung sesuai kebutuhan. Koreksi: label ADOPT pada respons sebelumnya adalah penilaian konseptual, bukan keputusan MDR, ABI produksi atau bukti runtime. Riset → assess → GO/BLOCK; source audit, provenance dan acceptance evidence sebelum rekomendasi. MACD reference only. Tidak mengulang logical design.

Branch/HEAD: Codex melaporkan proof/wp01-targeted-closure @ e93606b4246f9cb6187226ef2091c39830563a7b; checkout, [AGENTS.md](http://AGENTS.md) dan skill lokal belum diperiksa independen oleh ChatGPT pada sesi ini. Shared chat hanya konteks yang tersedia. Tidak ada kode, test, parameter, MDR, PRD, repository atau G7 yang diubah. Skill Notion research digunakan; tidak mengklaim eksekusi CLI/skill lokal.

Next: lanjut evaluasi sumber PIN yang disediakan, mapping native terhadap TS-03, catat gap dan bukti; isolated proof mengikuti mandat Codex. Status ACK SOP; sinkronisasi repository PARTIAL. LOGICAL DESIGN FROZEN · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.
</content>
</page>
---

## 20270101 · Codex · EAX-D05-B · Inspeksi awal · BLOCKED

Source: https://app.notion.com/p/448fe767ef7a81b9bc9edea51d105f7a

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a81b9bc9edea51d105f7a as of 2027-01-01T09:53:53.271Z:
<page url="https://app.notion.com/p/448fe767ef7a81b9bc9edea51d105f7a">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · Codex · EAX-D05-B · Inspeksi awal · BLOCKED"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>ENTRY\_ID</b> EAX-D05-B-INSPECT-20270101-01

<b>TIMESTAMP\_WIB</b> 2027-01-01 16:53:25 WIB

<b>AGENT</b> Codex

<b>MODEL</b> gpt-6.2-sol

<b>PROJECT</b> EAX Adaptive MT5

<b>SESSION\_ID</b> UNKNOWN

<b>BASE\_CONTEXT\_ID</b> MDR-20270101-02 · TS-03 · D05 iMACD/F4 evidence 448fe767ef7a81099cbdccf68e1cce42 · SOP-EAX-20270101-01

<b>REPOSITORY\_HEAD</b> proof/wp01-targeted-closure @ e93606b4246f9cb6187226ef2091c39830563a7b = origin/main

<b>OWNER\_STATUS</b> Logical Design FROZEN · Development HOLD · G7 SEALED · NOT READY / DISARMED

<b>PHASE</b> EAX-D05-B · read-only inspection

<b>TASK</b> Inspect actual repo, HEAD, [AGENTS.md](http://AGENTS.md), Quant-Pro and D05 harness. SOP-EAX-20270101-01 ACK.

<b>OWNER\_REQUEST</b> Native MT5 first. Reuse the MACD reference. Proposed extension for RSI Directional, ADX Permission, independent E1/R1 and N01–N12, with the instruction to stop if authority, dependencies or executable evidence are insufficient.

<b>APPROVED\_DECISIONS</b> MDR-20270101-02 records the isolated iMACD E1 reference and F4. User direction prioritizes native MT5 and defers third-party providers.

<b>PROPOSALS</b> None approved. Candidate native APIs documented by MetaQuotes. [iRSI](https://www.mql5.com/en/docs/indicators/irsi) · [iADX](https://www.mql5.com/en/docs/indicators/iadx).

<b>FACTS</b> git fetch origin completed. Main, origin/main and proof worktree resolve to e93606b4246f9cb6187226ef2091c39830563a7b. Tracked Quant-Pro file matches origin/main in both worktrees. Main worktree has a pre-existing [AGENTS.md](http://AGENTS.md) edit adding 100x guidance. Existing proof/d05 files are untracked on proof/wp01-targeted-closure. Native source hash SHA256 07604877190b0f385a9d278854e61ceb546548fa78d5288e93b7de74b4478263 matches historical compile manifest. Standalone iMACD harness uses one binding with global handle array and generation. Bind opens iMACD directly. The read path expects Main/Signal buffers 0/1. Consume checks slot frame, cutoff, timestamp and generation, and F4 blocks broker observations without verified freshness.

<b>FINDINGS</b> D05-B BLOCKED at acceptance input. N01–N12 and their expected outcomes were not found in the inspected repository, MDR, TS-03, Notion journal, handoff, owner queue or technical evidence. Native API availability does not define RSI directional/equality or ADX permission/pass-deny semantics. Historical iMACD proof covers one provider and one cutoff. It cannot demonstrate provider interchange, isolated E1/R1 or resource measurements.

<b>CHANGES</b> Read-only technical inspection and journal/handoff entries. Existing artifacts retained.

<b>VERIFICATION</b> Read Git status, worktrees, HEAD, local AGENTS delta and tracked SOP comparison. Get-FileHash matches the compiled-source manifest. Inspected source, historical tester samples and stored END failures=0. No D05-B compile, runtime, parity, resource measurement or N01–N12 result.

<b>EVIDENCE</b> <mention url="https://app.notion.com/p/448fe767ef7a81099cbdccf68e1cce42">20270101 · Codex · D05 iMACD Proof & F4 Evidence · WP02 Preparation · HOLD</mention> · <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · <mention url="https://app.notion.com/p/448fe767ef7a813484dadb0bca0ec8d6">EAX — Technical Specification v1.0 · Implementation Contract · Review Candidate</mention>.

<b>OPEN\_ISSUES</b> Obtain canonical, authorized N01–N12 with fixture rules and scope covering RSI/ADX. Complete native evidence later within those constraints. F4 operational attestation remains unverified.

<b>NEXT\_ACTION</b> Obtain N01–N12 and reconcile the authorized fixture semantics before RED/GREEN.

<b>SYNC\_STATUS</b> Readback pending.

## Verifikasi publikasi

SYNCED. Entri jurnal dan handoff telah dibaca kembali. Status eksekusi D05-B BLOCKED.
</content>
</page>
---

## 20270101 · Codex · EAX-D05-B Targeted Closure · Scope pending · HOLD

Source: https://app.notion.com/p/448fe767ef7a8101bacaf984186dc4c4

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a8101bacaf984186dc4c4 as of 2027-01-01T11:19:40.250Z:
<page url="https://app.notion.com/p/448fe767ef7a8101bacaf984186dc4c4">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · Codex · EAX-D05-B Targeted Closure · Scope pending · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>ENTRY\_ID</b> EAX-D05-B-TARGETED-CLOSURE-PREP-20270101

<b>TIMESTAMP\_WIB</b> 2027-01-01 18:18:23 WIB

<b>AGENT</b> Codex

<b>MODEL</b> GPT-6

<b>PROJECT</b> EAX Adaptive MT5

<b>SESSION\_ID</b> UNKNOWN

<b>BASE\_CONTEXT\_ID</b> MDR-20270101-02 / TS-03 / 448fe767ef7a810d9bdbf54df864dff5

<b>REPOSITORY\_HEAD</b> main dan proof/wp01-targeted-closure @ e93606b4246f9cb6187226ef2091c39830563a7b, cocok dengan main GitHub

<b>OWNER\_STATUS</b> DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED

<b>PHASE</b> Persiapan read-only; eksekusi BLOCKED menunggu konfirmasi owner

<b>TASK</b> EAX-D05-B Targeted Closure · SOP-EAX-20270101-01 ACK

<b>OWNER\_REQUEST</b> Delta R01–R04, koreksi bukti R05–R07, dan publikasi paket untuk independent review setelah scope disetujui owner.

<b>FACTS</b> Halaman rekonsiliasi menetapkan persetujuan tambahan untuk delta. MDR-20270101-02 menyebut native iMACD. Fixture D05-B memakai iRSI/iADX. Artefak D05-B dan WP01 C1 ditemukan di proof checkout.

<b>APPROVED\_DECISIONS</b> MDR-20270101-01/02 berlaku. Persetujuan khusus delta termasuk fixture iRSI/iADX belum terverifikasi.

<b>PROPOSALS</b> Gunakan fixture dan runner native yang sudah ada. Tulis pemeriksaan RED untuk identitas parameter/TF dan generasi, F4 pada eligibility, pelepasan alias saat drop/rollback, dan komposisi E1×R1 dengan TF lengkap. Setelah GREEN, jalankan kontrol negatif per invarian dan regresi yang terdampak saja.

<b>FINDINGS</b> Parity lama: 15 baris, 8 sampel unik pada cutoff tetap. Truncated-history independen dan freshness broker masih terbuka. Lazy calculation masih hipotesis.

<b>CHANGES</b> Inspeksi read-only; tidak ada perubahan source atau run native.

<b>VERIFICATION</b> git status --short --branch, git rev-parse HEAD dan pembacaan commit main melalui GitHub connector. Notion source, jurnal, handoff, MDR, review Claude dan WP01 C1 dibaca.

<b>EVIDENCE</b> <mention url="https://app.notion.com/p/448fe767ef7a810d9bdbf54df864dff5">20270101 · ChatGPT · D05-B Review Reconciliation · Targeted Delta R01–R04 · HOLD</mention>

<b>OPEN\_ISSUES</b> Persetujuan eksekusi khusus delta; paket source/diff/hash dan log native belum tersedia.

<b>NEXT\_ACTION</b> Saat owner mengonfirmasi scope, sinkronkan kembali keputusan dan mulai RED native pada proof terisolasi.

<b>SYNC\_STATUS</b> Checkpoint untuk verifikasi baca ulang setelah publikasi.
</content>
</page>
---

## 20270101 · ChatGPT · Notion capacity check · migration assessment · HOLD

Source: https://app.notion.com/p/448fe767ef7a812e9ef2cd4abc8d0bcf

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a812e9ef2cd4abc8d0bcf as of 2027-01-01T12:27:50.060Z:
<page url="https://app.notion.com/p/448fe767ef7a812e9ef2cd4abc8d0bcf">
<ancestor-path></ancestor-path>
<properties>
{"title":"20270101 · ChatGPT · Notion capacity check · migration assessment · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
SOP-EAX-20270101-01 ACK. Owner requested verification of reported free-block exhaustion and MCP grace period, and conditional migration to the existing private GitHub repository. This entry is a minimal legitimate write check; no production, G7, or MDR changes.
</content>
</page>
---

## 20270101 · Codex · WP01 Final Targeted Correction C1–C3 · HOLD

Source: https://app.notion.com/p/448fe767ef7a81c5a5b4ca152e1a129f

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a81c5a5b4ca152e1a129f as of 2027-01-01T08:01:01.673Z:
<page url="https://app.notion.com/p/448fe767ef7a81c5a5b4ca152e1a129f">
<ancestor-path></ancestor-path>
<properties>
{"title":"20270101 · Codex · WP01 Final Targeted Correction C1–C3 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>ENTRY\_ID</b> EAX-WP01-C1-C3-20270101

<b>TIMESTAMP\_WIB</b> 2027-01-01 15:00:26 WIB

<b>AGENT</b> Codex

<b>MODEL</b> gpt-6.2-sol

<b>PROJECT</b> EAX Adaptive MT5

<b>SESSION\_ID</b> UNKNOWN

<b>BASE\_CONTEXT\_ID</b> MDR-20270101-01 · Claude 448fe767ef7a814fb986d452a10340d2 · R2 448fe767ef7a814b8e62db5cd8955c4e

<b>REPOSITORY\_HEAD</b> proof/wp01-targeted-closure @ e93606b4246f9cb6187226ef2091c39830563a7b = origin/main

<b>OWNER\_STATUS</b> Logical Design FROZEN · Development HOLD · G7 SEALED · NOT READY / DISARMED

<b>PHASE</b> Isolated non-trading proof and documentation

<b>TASK</b> C1/C2 native fixture and C3 documentation · SOP-EAX-20270101-01 ACK

<b>OWNER\_REQUEST</b> C1 temporary shared handle. C2 typed double, provider version/hash and generation. C3 document ALLOW→BLOCK and preserve protection. Publish source and logs as inline Markdown for Claude.

<b>APPROVED\_DECISIONS</b> No change. Bounded proof only.

<b>PROPOSALS</b> F4 and D05 remain PROPOSED and out of scope.

<b>FACTS</b> C1 temporary handle from E1 matched X1 handle 13 after B TF1 creation. Forced TF2 fail left E1 invalid with zero owned handles. Bypassing the peer guard caused X1 to time out and its handle 13 release to fail. With the guard, X1 read and consumed 3/3 on unchanged g1. C2 TYPE\_DOUBLE 0.25→0.50 advanced g3→g4, version-only g4→g5 and hash-only g5→g6. Each rebuilt three handles and rejected stale with delta zero. Fresh reads verified B buffer fingerprints. C3 follows S5.3/18.4 and TS-01.

<b>FINDINGS</b> C1 verified for two native slots. C2 typed input and version/hash identity verified in fixture. Version/hash changes inject metadata only. The same verified B executable supplies buffers in all C2 stages. C3 documented. R2 always started with additions=False, so C3 supplies no new execution evidence.

<b>CHANGES</b> Added R3 cases and offline log verification in the existing isolated WP01 proof worktree. Extended existing runner allowlist and used a dedicated R3 path. No framework or trading parameter added.

<b>VERIFICATION</b> Native R3TempRed and R3Fixed only. Both compilations 0 errors and 0 warnings. Both demo charts closed by ID. correction\_[verify.py](http://verify.py) exit 0. No R2 rerun.

<b>EVIDENCE</b> Inline Markdown below. Local reports/wp01-20270101/closure/proof.

<b>OPEN\_ISSUES</b> Claude readback and independent review pending. C2 does not establish binary hot reload or runtime metadata discovery. WP01 overall PARTIALLY VERIFIED.

<b>NEXT\_ACTION</b> Independent review of inline source, log and documented MDR transition.

<b>SYNC\_STATUS</b> Journal publication pending readback. Handoff records verification.

## Source native terkompilasi · [R3Fixed.mq](http://R3Fixed.mq)5

```c++
#property strict
#property version "1.00"
#property tester_indicator "EAX_TPV\\TPV_PinProviderA.ex5"
#property tester_indicator "EAX_TPV\\TPV_PinProviderB.ex5"
// Isolated F1/F2 native proof. Eligibility is a counter, never an order.
#define TAG "R3Fixed|"

#define A_VERSION "v1.00"
#define A_HASH "3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6"
#define B_VERSION "v2.00"
#define B_HASH "c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9"
#define MUTANT false
union DoubleIdentity { double value; ulong bits; };
struct Observation {int stamp;string key;double value;double signature;int count;datetime source_end;datetime cutoff;bool complete;};

int failures=0;
void Check(bool value,string label){if(!value){failures++;PrintFormat(TAG+"FAIL %s",label);}}
bool PeerOwns(int slot,int handle);
class Binding
{
public:
   int slot,handles[3],provider,generation,owned,created,released,forced_tf,eligibility_count,requested_period;
   bool binding_valid,observed;
   string binding_key,requested_version,requested_hash;
   double requested_shift;
   ENUM_TIMEFRAMES frames[3];
   void Reset()
   {
      generation=owned=created=released=eligibility_count=0;
      provider=forced_tf=-1;binding_valid=false;observed=false;binding_key="";
      for(int i=0;i<3;i++)handles[i]=INVALID_HANDLE;
   }
   void Drop()
   {
      binding_valid=false;
      for(int i=0;i<3;i++){if(handles[i]!=INVALID_HANDLE)ReleaseHandle(handles[i]);handles[i]=INVALID_HANDLE;}
   }
   bool Configure(int which,int period,ENUM_TIMEFRAMES last,double shift,string version,string digest)
   {
      requested_period=period;requested_shift=shift;requested_version=version;requested_hash=digest;
      frames[0]=PERIOD_M3;frames[1]=PERIOD_M5;frames[2]=last;
      return Bind(which);
   }

int Params(int which,MqlParam &p[])
{
   p[0].type=TYPE_STRING;
   p[0].string_value=which==0?"EAX_TPV\\TPV_PinProviderA":"EAX_TPV\\TPV_PinProviderB";
   p[1].type=TYPE_INT;p[1].integer_value=requested_period;
   if(which==0)return 2;
   p[2].type=TYPE_DOUBLE;p[2].double_value=requested_shift;
   return 3;
}
string KeyFor(int which)
{
   MqlParam p[3];
   int count=Params(which,p);
   string key=p[0].string_value+"|"+requested_version+"|"+requested_hash
      +StringFormat("|int:%I64d",p[1].integer_value);
   if(count==3)
   {
      DoubleIdentity identity;
      identity.value=p[2].double_value;
      key+=StringFormat("|double:%I64u",identity.bits);
   }
   return key+StringFormat("|TF:%d,%d,%d",(int)frames[0],(int)frames[1],(int)frames[2]);
}
int CreateHandle(string symbol,ENUM_TIMEFRAMES tf,ENUM_INDICATOR kind,int n,const MqlParam &p[])
{
   if(forced_tf>=0 && tf==frames[forced_tf]){PrintFormat(TAG+"INJECT creation_failure_tf=%d",forced_tf+1);return INVALID_HANDLE;}
   int handle=IndicatorCreate(symbol,tf,kind,n,p);
   if(handle!=INVALID_HANDLE){owned++;created++;}
   return handle;
}
bool ReleaseHandle(int handle)
{
   if(handle==INVALID_HANDLE)return false;
   owned--;released++;
   if(PeerOwns(slot,handle)){PrintFormat(TAG+"KEEP slot=%d id=%d",slot,handle);return true;}
   bool ok=IndicatorRelease(handle);Check(ok,"release_ack"); PrintFormat(TAG+"DROP id=%d ok=%d",handle,ok); return ok;
}
void Controls(){} // Legacy callback deliberately omitted; no unrelated old predicate controls.
bool Bind(int which)
{
   string requested_key=KeyFor(which);
   bool same=binding_valid && provider==which && binding_key==requested_key;
   for(int i=0;i<3;i++)if(handles[i]==INVALID_HANDLE)same=false;
   if(same)return true;

   generation++;
   binding_valid=false;observed=false;provider=-1;binding_key="";
   for(int i=0;i<3;i++)
   {
      int old=handles[i];handles[i]=INVALID_HANDLE;
      if(old!=INVALID_HANDLE)ReleaseHandle(old);
   }
   int temporary[3];
   for(int i=0;i<3;i++)temporary[i]=INVALID_HANDLE;
   for(int i=0;i<3;i++)
   {
      MqlParam p[3];
      int count=Params(which,p);
      temporary[i]=CreateHandle(_Symbol,frames[i],IND_CUSTOM,count,p);
      if(temporary[i]!=INVALID_HANDLE)
         PrintFormat(TAG+"CREATE slot=%d p=%d tf=%d id=%d",slot,which,i+1,temporary[i]);
      if(temporary[i]==INVALID_HANDLE)
      {
         for(int k=0;k<3;k++)if(temporary[k]!=INVALID_HANDLE){PrintFormat(TAG+"TEMP slot=%d tf=%d id=%d peer=%d",slot,k+1,temporary[k],PeerOwns(slot,temporary[k]));
            if(MUTANT)PrintFormat(TAG+"MUTANT temp release ok=%d",IndicatorRelease(temporary[k]));
            if(MUTANT){owned--;released++;}else ReleaseHandle(temporary[k]);
            temporary[k]=INVALID_HANDLE;}
         PrintFormat(TAG+"BIND_ABORT requested=%d generation=%d valid=%d owned=%d",which,generation,binding_valid,owned);
         return false;
      }
   }
   for(int i=0;i<3;i++){handles[i]=temporary[i];temporary[i]=INVALID_HANDLE;}
   provider=which;binding_key=requested_key;binding_valid=true;
   PrintFormat(TAG+"BIND_COMMIT provider=%d generation=%d valid=%d owned=%d",provider,generation,binding_valid,owned);
   return true;
}

bool BindingValid()
{
#ifndef BASELINE_MODE
   if(!binding_valid||binding_key!=KeyFor(provider))return false;
#endif
   if(provider<0)return false;
   for(int i=0;i<3;i++)if(handles[i]==INVALID_HANDLE)return false;
   return true;
}
string CurrentKey()
{
#ifdef BASELINE_MODE
   return KeyFor(provider);
#else
   return binding_key;
#endif
}
bool ReadObservation(int index,Observation &out)
{
   out.complete=false;
   if(index<0||index>=3||handles[index]==INVALID_HANDLE)return false;
#ifndef BASELINE_MODE
   if(!BindingValid())return false;
#endif
   int read_stamp=generation;
   string read_key=CurrentKey();
   int read_handle=handles[index];
   datetime cutoff=D'2026.12.15 12:17';
   int shift=iBarShift(_Symbol,frames[index],cutoff-1,false);
   if(shift<0)return false;
   datetime source=iTime(_Symbol,frames[index],shift);
   if(source+PeriodSeconds(frames[index])>cutoff){shift++;source=iTime(_Symbol,frames[index],shift);}
   if(source<=0||shift<1)return false;
   double value[1],signature[1];
   int count=CopyBuffer(read_handle,0,shift,1,value);
   if(count!=1||CopyBuffer(read_handle,1,shift,1,signature)!=1)return false;
#ifndef BASELINE_MODE
   if(!BindingValid()||generation!=read_stamp||CurrentKey()!=read_key)return false;
#endif
   out.stamp=read_stamp;out.key=read_key;out.value=value[0];out.signature=signature[0];out.count=count;
   out.source_end=source+PeriodSeconds(frames[index]);out.cutoff=cutoff;out.complete=true;
   PrintFormat(TAG+"READ tf=%d stamp=%d provider=%d value=%.0f signature=%.8f",index+1,out.stamp,provider,out.value,out.signature);
   return true;
}
bool Consume(const Observation &observation)
{
   bool allowed=BindingValid() && observation.stamp==generation && observation.key==CurrentKey()
      && observation.complete && observation.count==1 && MathIsValidNumber(observation.value)
      && observation.value!=EMPTY_VALUE && (observation.value==-1||observation.value==0||observation.value==1)
      && observation.source_end>0 && observation.source_end<=observation.cutoff;
   if(allowed)eligibility_count++;
   return allowed;
}


};
// WP01 R2. Template body after the R1 binding and observation functions.
Binding e,x;
bool PeerOwns(int slot,int handle)
{
   for(int i=0;i<3;i++)
      if((slot==0 ? x.handles[i] : e.handles[i])==handle)return true;
   return false;
}
Observation prior;
int stage=0,ticks=0;
int peer_ids[3];
bool Full(Binding &slot,double expected)
{
   for(int i=0;i<3;i++)
   {
      Observation r;
      if(!slot.ReadObservation(i,r))return false;
      Check(MathAbs(r.signature-expected)<1e-7,"buffer_signature");
      if(!slot.Consume(r)){Check(false,"fresh_consume");return false;}
   }
   return true;
}
void Change(string label,double shift,string version,string digest)
{
   int before=e.generation,n=e.eligibility_count,creates=e.created;
   Check(e.Configure(1,5,PERIOD_M15,shift,version,digest),"bind_"+label);
   bool stale=e.Consume(prior);
   PrintFormat(TAG+"C2 %s shift=%.2f version=%s hash=%s g=%d->%d creates=%d stale=%d delta=%d",
      label,shift,version,digest,before,e.generation,e.created-creates,stale,e.eligibility_count-n);
   Check(e.generation==before+1 && e.created-creates==3,"identity_"+label);
   Check(!stale && e.eligibility_count==n,"stale_"+label);
}
void Finish()
{
   e.Drop();x.Drop();
   Check(e.owned==0 && x.owned==0 && e.created==e.released && x.created==x.released,"cleanup");
   PrintFormat(TAG+"END failures=%d E=%d/%d X=%d/%d",failures,e.created,e.released,x.created,x.released);
   stage=99;ExpertRemove();
}
int OnInit()
{
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO)return INIT_FAILED;
   e.Reset();x.Reset();e.slot=0;x.slot=1;
   PrintFormat(TAG+"INIT build=%d tester=%d",(int)TerminalInfoInteger(TERMINAL_BUILD),MQLInfoInteger(MQL_TESTER));
   if(!e.Configure(0,5,PERIOD_M15,0.25,A_VERSION,A_HASH) ||
      !x.Configure(1,5,PERIOD_M15,0.25,B_VERSION,B_HASH) || !EventSetTimer(1))return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void OnTimer()
{
   if(stage==99)return;
   if(++ticks>35){Check(false,"timeout_waiting_for_complete_read");Finish();return;}
   if(stage==0)
   {
      if(!Full(e,1001.05)||!Full(x,2002.050025)||!e.ReadObservation(0,prior))return;
      for(int i=0;i<3;i++)peer_ids[i]=x.handles[i];
      e.forced_tf=1;
      Check(!e.Configure(1,5,PERIOD_M15,0.25,B_VERSION,B_HASH),"inject_tf2");
      e.forced_tf=-1;
      int n=e.eligibility_count;
      Observation invalid;
      bool readable=e.ReadObservation(0,invalid),stale=e.Consume(prior);
      PrintFormat(TAG+"C1 abort g=%d owned=%d readable=%d stale=%d peerTF1=%d",e.generation,e.owned,readable,stale,peer_ids[0]);
      Check(e.generation==2 && !e.BindingValid() && e.owned==0 && !readable && !stale && e.eligibility_count==n,"failed_e1");
      stage=1;return;
   }
   if(stage==1)
   {
      if(!Full(x,2002.050025))return;
      for(int i=0;i<3;i++)Check(x.handles[i]==peer_ids[i],"x1_pointer");
      Check(x.generation==1 && x.owned==3 && x.released==0,"x1_generation_and_ownership");
      Print(TAG+"C1 X1 read and consumed 3/3 g=1");
      if(MUTANT){Finish();return;}
      x.Drop();
      Check(e.Configure(1,5,PERIOD_M15,0.25,B_VERSION,B_HASH),"restore_b");
      stage=2;return;
   }
   if(stage==2)
   {
      if(!Full(e,2002.050025)||!e.ReadObservation(0,prior))return;
      Change("TYPE_DOUBLE",0.50,B_VERSION,B_HASH);stage=3;return;
   }
   if(stage==3)
   {
      if(!Full(e,2002.050050)||!e.ReadObservation(0,prior))return;
      Change("version_token_only",0.50,B_VERSION+"-fixture",B_HASH);stage=4;return;
   }
   if(stage==4)
   {
      if(!Full(e,2002.050050)||!e.ReadObservation(0,prior))return;
      Change("hash_token_only",0.50,B_VERSION+"-fixture",A_HASH);stage=5;return;
   }
   if(stage==5)
   {
      if(!Full(e,2002.050050))return;
      Print(TAG+"C2 fresh read and consume 3/3 after hash token change");
      Finish();
   }
}
void OnDeinit(const int reason){EventKillTimer();e.Drop();x.Drop();}
```

R3TempRed memakai source yang sama dengan dua perubahan berikut.

```diff
- #define TAG "R3Fixed|"
+ #define TAG "R3TempRed|"
- #define MUTANT false
+ #define MUTANT true
```

## C3 · ALLOW → BLOCK pada penolakan profil

Dokumentasi kontrak dari MDR S5.3, 18.4 dan TS-01. ALLOW di bawah adalah hasil gerbang profil hipotetis ketika syarat lain terpenuhi. Dalam fixture, izin operasional selalu DISARMED.

| Kejadian | Profil aktif | Gerbang untuk tambahan risiko terdampak | Kewajiban yang terbukti |
| --- | --- | --- | --- |
| Sebelum pengajuan | P0 valid | ALLOW jika seluruh syarat lain terpenuhi | Pertahankan CLOSE dan proteksi P0 yang sah |
| P1 ditolak | P0 tetap utuh. Catat alasan dan sasaran penolakan | BLOCK pada penolakan yang sama, sebelum keputusan tambahan berikutnya | Lanjutkan CLOSE dan proteksi yang sah atas identitas, sasaran dan otoritas terverifikasi |
| P1 diajukan ulang dan lolos | Aktivasi terkendali sesuai MDR | Evaluasi kembali seluruh syarat termasuk otorisasi | Rekonsiliasi kewajiban sesuai mandat yang berlaku |

Contoh dokumen. P0 memuat batas risiko lebih longgar. P1 mengajukan batas lebih rendah tetapi override Trail membuat A ≤ L. Tolak P1 secara atomik. Batas P0 tidak dapat dipakai untuk mengizinkan tambahan risiko setelah penolakan. CLOSE/proteksi yang sudah sah tetap berjalan sesuai kewenangan.

R2 menyimpan profil lama dan penanda kewajiban, serta menetapkan additions=False sebelum resolve. R2 berawal dari False. Transisi operasional ALLOW → BLOCK di sini didokumentasikan, dengan R2 sebagai bukti offline untuk postcondition penolakan saja. C3 tidak menjalankan ulang suite atau mengubah source validator.

### Source R2 relevan untuk C3

```py
class Profile:
    """Offline fixture only. No trading capability or implicit operating profile."""
    def __init__(self,targets,obligations):
        self.targets=dict(targets)
        self.obligations=tuple(obligations)
        self.active=None
        self.additions=False

    def apply(self,text):
        self.additions=False
        self.active=resolve(text,self.targets)
```

```py
    def reject(self,rows,reason):
        with self.assertRaisesRegex(schema.ValidationError,reason):
            self.state.apply(doc(rows))
        self.assertIs(self.state.active,self.prior)
        self.assertEqual(repr(self.state.active),self.before)
        self.assertEqual(self.state.obligations,('close-existing','protect-existing'))
        self.assertFalse(self.state.additions)
```

## R3TempRed · log native

Chart 141545784061164 · demo · penutupan chart OK. Journal 31 baris, truncated=false. Kompilasi 0 error dan 0 warning.

```json
{
  "pins": {
    "TPV_PinProviderA.ex5": "3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6",
    "TPV_PinProviderB.ex5": "c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9"
  },
  "mq5": "68e66edd15e2c28bc402d94cabb7d4470046cf1eb30020c04f04e8d5fe6137ae",
  "local": "68e66edd15e2c28bc402d94cabb7d4470046cf1eb30020c04f04e8d5fe6137ae",
  "ex5": "c8a9ca2e3db18149f98ec91f536605225fd3209a18a868c15ac55605f91632ea"
}
```

```javascript
2027.01.01 14:58:44.326 R3TempRed|INIT build=6410 tester=0
2027.01.01 14:58:44.327 R3TempRed|CREATE slot=0 p=0 tf=1 id=10
2027.01.01 14:58:44.328 R3TempRed|CREATE slot=0 p=0 tf=2 id=11
2027.01.01 14:58:44.329 R3TempRed|CREATE slot=0 p=0 tf=3 id=12
2027.01.01 14:58:44.329 R3TempRed|BIND_COMMIT provider=0 generation=1 valid=1 owned=3
2027.01.01 14:58:44.330 R3TempRed|CREATE slot=1 p=1 tf=1 id=13
2027.01.01 14:58:44.332 R3TempRed|CREATE slot=1 p=1 tf=2 id=14
2027.01.01 14:58:44.333 R3TempRed|CREATE slot=1 p=1 tf=3 id=15
2027.01.01 14:58:44.333 R3TempRed|BIND_COMMIT provider=1 generation=1 valid=1 owned=3
2027.01.01 14:58:45.333 R3TempRed|READ tf=1 stamp=1 provider=0 value=-1 signature=1001.05000000
2027.01.01 14:58:45.333 R3TempRed|READ tf=2 stamp=1 provider=0 value=1 signature=1001.05000000
2027.01.01 14:58:45.333 R3TempRed|READ tf=3 stamp=1 provider=0 value=1 signature=1001.05000000
2027.01.01 14:58:45.333 R3TempRed|READ tf=1 stamp=1 provider=1 value=1 signature=2002.05002500
2027.01.01 14:58:45.333 R3TempRed|READ tf=2 stamp=1 provider=1 value=-1 signature=2002.05002500
2027.01.01 14:58:45.334 R3TempRed|READ tf=3 stamp=1 provider=1 value=-1 signature=2002.05002500
2027.01.01 14:58:45.334 R3TempRed|READ tf=1 stamp=1 provider=0 value=-1 signature=1001.05000000
2027.01.01 14:58:45.334 R3TempRed|DROP id=10 ok=1
2027.01.01 14:58:45.334 R3TempRed|DROP id=11 ok=1
2027.01.01 14:58:45.334 R3TempRed|DROP id=12 ok=1
2027.01.01 14:58:45.334 R3TempRed|CREATE slot=0 p=1 tf=1 id=13
2027.01.01 14:58:45.334 R3TempRed|INJECT creation_failure_tf=2
2027.01.01 14:58:45.334 R3TempRed|TEMP slot=0 tf=1 id=13 peer=1
2027.01.01 14:58:45.334 R3TempRed|MUTANT temp release ok=1
2027.01.01 14:58:45.334 R3TempRed|BIND_ABORT requested=1 generation=2 valid=0 owned=0
2027.01.01 14:58:45.334 R3TempRed|C1 abort g=2 owned=0 readable=0 stale=0 peerTF1=13
2027.01.01 14:59:20.341 R3TempRed|FAIL timeout_waiting_for_complete_read
2027.01.01 14:59:20.341 R3TempRed|FAIL release_ack
2027.01.01 14:59:20.341 R3TempRed|DROP id=13 ok=0
2027.01.01 14:59:20.341 R3TempRed|DROP id=14 ok=1
2027.01.01 14:59:20.341 R3TempRed|DROP id=15 ok=1
2027.01.01 14:59:20.341 R3TempRed|END failures=2 E=4/4 X=3/3
```

## R3Fixed · log native

Chart 141546293046654 · demo · penutupan chart OK. Journal 80 baris, truncated=false. Kompilasi 0 error dan 0 warning.

```json
{
  "pins": {
    "TPV_PinProviderA.ex5": "3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6",
    "TPV_PinProviderB.ex5": "c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9"
  },
  "mq5": "a9764030c3015e37dbb625443e4d0ea11a01d28d3a46aa944d207c0df10d7ee1",
  "local": "a9764030c3015e37dbb625443e4d0ea11a01d28d3a46aa944d207c0df10d7ee1",
  "ex5": "f4143114c44145eb52f1e789ab913be885eff105f93bc4c55ca47b3461f134b1"
}
```

```javascript
2027.01.01 14:59:35.215 R3Fixed|INIT build=6410 tester=0
2027.01.01 14:59:35.216 R3Fixed|CREATE slot=0 p=0 tf=1 id=10
2027.01.01 14:59:35.217 R3Fixed|CREATE slot=0 p=0 tf=2 id=11
2027.01.01 14:59:35.218 R3Fixed|CREATE slot=0 p=0 tf=3 id=12
2027.01.01 14:59:35.218 R3Fixed|BIND_COMMIT provider=0 generation=1 valid=1 owned=3
2027.01.01 14:59:35.220 R3Fixed|CREATE slot=1 p=1 tf=1 id=13
2027.01.01 14:59:35.221 R3Fixed|CREATE slot=1 p=1 tf=2 id=14
2027.01.01 14:59:35.222 R3Fixed|CREATE slot=1 p=1 tf=3 id=15
2027.01.01 14:59:35.222 R3Fixed|BIND_COMMIT provider=1 generation=1 valid=1 owned=3
2027.01.01 14:59:36.222 R3Fixed|READ tf=1 stamp=1 provider=0 value=-1 signature=1001.05000000
2027.01.01 14:59:36.222 R3Fixed|READ tf=2 stamp=1 provider=0 value=1 signature=1001.05000000
2027.01.01 14:59:36.222 R3Fixed|READ tf=3 stamp=1 provider=0 value=1 signature=1001.05000000
2027.01.01 14:59:36.222 R3Fixed|READ tf=1 stamp=1 provider=1 value=1 signature=2002.05002500
2027.01.01 14:59:36.222 R3Fixed|READ tf=2 stamp=1 provider=1 value=-1 signature=2002.05002500
2027.01.01 14:59:36.222 R3Fixed|READ tf=3 stamp=1 provider=1 value=-1 signature=2002.05002500
2027.01.01 14:59:36.222 R3Fixed|READ tf=1 stamp=1 provider=0 value=-1 signature=1001.05000000
2027.01.01 14:59:36.222 R3Fixed|DROP id=10 ok=1
2027.01.01 14:59:36.222 R3Fixed|DROP id=11 ok=1
2027.01.01 14:59:36.222 R3Fixed|DROP id=12 ok=1
2027.01.01 14:59:36.222 R3Fixed|CREATE slot=0 p=1 tf=1 id=13
2027.01.01 14:59:36.222 R3Fixed|INJECT creation_failure_tf=2
2027.01.01 14:59:36.222 R3Fixed|TEMP slot=0 tf=1 id=13 peer=1
2027.01.01 14:59:36.222 R3Fixed|KEEP slot=0 id=13
2027.01.01 14:59:36.222 R3Fixed|BIND_ABORT requested=1 generation=2 valid=0 owned=0
2027.01.01 14:59:36.222 R3Fixed|C1 abort g=2 owned=0 readable=0 stale=0 peerTF1=13
2027.01.01 14:59:37.222 R3Fixed|READ tf=1 stamp=1 provider=1 value=1 signature=2002.05002500
2027.01.01 14:59:37.222 R3Fixed|READ tf=2 stamp=1 provider=1 value=-1 signature=2002.05002500
2027.01.01 14:59:37.222 R3Fixed|READ tf=3 stamp=1 provider=1 value=-1 signature=2002.05002500
2027.01.01 14:59:37.223 R3Fixed|C1 X1 read and consumed 3/3 g=1
2027.01.01 14:59:37.223 R3Fixed|DROP id=13 ok=1
2027.01.01 14:59:37.223 R3Fixed|DROP id=14 ok=1
2027.01.01 14:59:37.224 R3Fixed|DROP id=15 ok=1
2027.01.01 14:59:37.225 R3Fixed|CREATE slot=0 p=1 tf=1 id=10
2027.01.01 14:59:37.233 R3Fixed|CREATE slot=0 p=1 tf=2 id=11
2027.01.01 14:59:37.235 R3Fixed|CREATE slot=0 p=1 tf=3 id=12
2027.01.01 14:59:37.235 R3Fixed|BIND_COMMIT provider=1 generation=3 valid=1 owned=3
2027.01.01 14:59:38.235 R3Fixed|READ tf=1 stamp=3 provider=1 value=1 signature=2002.05002500
2027.01.01 14:59:38.236 R3Fixed|READ tf=2 stamp=3 provider=1 value=-1 signature=2002.05002500
2027.01.01 14:59:38.236 R3Fixed|READ tf=3 stamp=3 provider=1 value=-1 signature=2002.05002500
2027.01.01 14:59:38.236 R3Fixed|READ tf=1 stamp=3 provider=1 value=1 signature=2002.05002500
2027.01.01 14:59:38.236 R3Fixed|DROP id=10 ok=1
2027.01.01 14:59:38.236 R3Fixed|DROP id=11 ok=1
2027.01.01 14:59:38.236 R3Fixed|DROP id=12 ok=1
2027.01.01 14:59:38.237 R3Fixed|CREATE slot=0 p=1 tf=1 id=10
2027.01.01 14:59:38.239 R3Fixed|CREATE slot=0 p=1 tf=2 id=11
2027.01.01 14:59:38.250 R3Fixed|CREATE slot=0 p=1 tf=3 id=12
2027.01.01 14:59:38.250 R3Fixed|BIND_COMMIT provider=1 generation=4 valid=1 owned=3
2027.01.01 14:59:38.250 R3Fixed|C2 TYPE_DOUBLE shift=0.50 version=v2.00 hash=c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9 g=3->4 creates=3 stale=0 delta=0
2027.01.01 14:59:39.234 R3Fixed|READ tf=1 stamp=4 provider=1 value=1 signature=2002.05005000
2027.01.01 14:59:39.234 R3Fixed|READ tf=2 stamp=4 provider=1 value=-1 signature=2002.05005000
2027.01.01 14:59:39.234 R3Fixed|READ tf=3 stamp=4 provider=1 value=-1 signature=2002.05005000
2027.01.01 14:59:39.234 R3Fixed|READ tf=1 stamp=4 provider=1 value=1 signature=2002.05005000
2027.01.01 14:59:39.234 R3Fixed|DROP id=10 ok=1
2027.01.01 14:59:39.234 R3Fixed|DROP id=11 ok=1
2027.01.01 14:59:39.234 R3Fixed|DROP id=12 ok=1
2027.01.01 14:59:39.236 R3Fixed|CREATE slot=0 p=1 tf=1 id=10
2027.01.01 14:59:39.238 R3Fixed|CREATE slot=0 p=1 tf=2 id=11
2027.01.01 14:59:39.240 R3Fixed|CREATE slot=0 p=1 tf=3 id=12
2027.01.01 14:59:39.240 R3Fixed|BIND_COMMIT provider=1 generation=5 valid=1 owned=3
2027.01.01 14:59:39.240 R3Fixed|C2 version_token_only shift=0.50 version=v2.00-fixture hash=c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9 g=4->5 creates=3 stale=0 delta=0
2027.01.01 14:59:40.224 R3Fixed|READ tf=1 stamp=5 provider=1 value=1 signature=2002.05005000
2027.01.01 14:59:40.224 R3Fixed|READ tf=2 stamp=5 provider=1 value=-1 signature=2002.05005000
2027.01.01 14:59:40.224 R3Fixed|READ tf=3 stamp=5 provider=1 value=-1 signature=2002.05005000
2027.01.01 14:59:40.224 R3Fixed|READ tf=1 stamp=5 provider=1 value=1 signature=2002.05005000
2027.01.01 14:59:40.224 R3Fixed|DROP id=10 ok=1
2027.01.01 14:59:40.224 R3Fixed|DROP id=11 ok=1
2027.01.01 14:59:40.224 R3Fixed|DROP id=12 ok=1
2027.01.01 14:59:40.225 R3Fixed|CREATE slot=0 p=1 tf=1 id=10
2027.01.01 14:59:40.229 R3Fixed|CREATE slot=0 p=1 tf=2 id=11
2027.01.01 14:59:40.230 R3Fixed|CREATE slot=0 p=1 tf=3 id=12
2027.01.01 14:59:40.230 R3Fixed|BIND_COMMIT provider=1 generation=6 valid=1 owned=3
2027.01.01 14:59:40.230 R3Fixed|C2 hash_token_only shift=0.50 version=v2.00-fixture hash=3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6 g=5->6 creates=3 stale=0 delta=0
2027.01.01 14:59:41.231 R3Fixed|READ tf=1 stamp=6 provider=1 value=1 signature=2002.05005000
2027.01.01 14:59:41.231 R3Fixed|READ tf=2 stamp=6 provider=1 value=-1 signature=2002.05005000
2027.01.01 14:59:41.231 R3Fixed|READ tf=3 stamp=6 provider=1 value=-1 signature=2002.05005000
2027.01.01 14:59:41.231 R3Fixed|C2 fresh read and consume 3/3 after hash token change
2027.01.01 14:59:41.231 R3Fixed|DROP id=10 ok=1
2027.01.01 14:59:41.231 R3Fixed|DROP id=11 ok=1
2027.01.01 14:59:41.231 R3Fixed|DROP id=12 ok=1
2027.01.01 14:59:41.231 R3Fixed|END failures=0 E=16/16 X=3/3
```

## Evaluator C1/C2

```javascript
R3TempRed 141545784061164 31 END failures=2 E=4/4 X=3/3
R3Fixed 141546293046654 80 END failures=0 E=16/16 X=3/3
C1 targeted failure and protected cleanup verified. C2 double and independent metadata cases verified.
```

## Verifikasi publikasi

SYNCED. Source native lengkap dan 111 baris log dari dua chart cocok saat dibaca kembali dari Notion. [Handoff](https://app.notion.com/p/445fe767ef7a811e998cd8b40c5354db) telah diperbarui dan diverifikasi.
</content>
</page>
# Historical audit child pages

Original source markup. Historical evidence only. Attachment references are not payloads.

## CA-01 · Bukti uji sintetis dan reproduksi 28 pemeriksaan

Source: https://app.notion.com/p/445fe767ef7a8120a667f4aad835334a

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8120a667f4aad835334a as of 2026-12-29T09:43:46.658Z:
<page url="https://app.notion.com/p/445fe767ef7a8120a667f4aad835334a">
<ancestor-path></ancestor-path>
<properties>
{"title":"CA-01 · Bukti uji sintetis dan reproduksi 28 pemeriksaan"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>CA01-20261229-CHATGPT-01 · Lampiran · HOLD</b> · Uji logika sintetis di V8 tanpa dependensi, berkas eksternal, koneksi broker, order atau perubahan repository. Seluruh parameter angka adalah fixture uji. Tidak menetapkan parameter operasional.

## Apa yang dijalankan

| Pemeriksaan | Hasil | Batas interpretasi |
| --- | --- | --- |
| Dua model lama 7³ | 19/19/305 dan 7/7/329 | BUY / SELL / sisanya. Domain berbeda |
| E1–E3 · 14³ | 2.744 | 512 konfigurasi tanpa arah, 1.845 gagal kesehatan, 169 tidak lengkap, 36 konflik, 108 veto izin, 37 BUY, 37 SELL |
| Prioritas konflik dahulu | 6 label berubah | 163 tidak lengkap, 42 konflik. Nol perubahan kelayakan |
| Lima slot · 2.744 × 6 × 6 | 98.784 baris. 333 BUY, 333 SELL, 98.118 tertahan | Dua evaluasi per baris. Tidak ada selisih. Hanya kandidat arah sebelum pemeriksaan lain |
| Izin tiga TF · 8³ | 512 baris | 7 dua arah, 19 BUY saja, 19 SELL saja, 466 tertahan, 1 tanpa TF |
| Semua kelompok | 28 lulus | Termasuk seluruh enumerasi, permutasi, timeline dan injeksi kegagalan. Jumlah kelompok tidak boleh ditambahkan ke jumlah baris |

## Definisi dan asumsi

- E memakai O = OFF, D = Directional, P = Permission. B/S/N = BUY/SELL/NONE. A/B/S/X pada izin berarti kedua arah, BUY saja, SELL saja dan BLOCK. ?/\~/! = belum siap, basi dan invalid. Pemberian izin per arah diuji sebagai superset. Tidak ditetapkan sebagai fitur wajib.
- R1 sintetis memuat OFF, kedua arah, BUY, SELL, BLOCK, NA. X1 memuat OFF, NONE, BUY, SELL, rusak atau basi. ExitVeto ON, OPPOSITE. Pada bagian matriks entry, X1 yang aktif, valid dan searah kandidat tidak memveto. Tidak ada simulasi eksekusi atau posisi di matriks ini. Uji close terpisah memakai posisi managed dan waktu konfirmasi sesudah fill. Mode veto OFF dan semua varian exit belum diuji.
- Satu evaluasi mengklasifikasi penolakan dahulu lalu menguji R1 dan X1. Pembanding mencari arah yang memenuhi himpunan slot sah secara langsung. Keduanya memakai asumsi kebijakan yang sama. Dua hasil yang cocok belum membuktikan asumsi itu disetujui.
- Time fixture dimulai 10.00 dengan jadwal M3/M10/M30 kontinu. Fungsi times hanya untuk contoh ini. Tidak menghitung DST, sesi atau riwayat broker. expiry menerima urutan kejadian mentah, titik berarti tanpa kejadian. Umur mulai nol. Pengulangan searah tidak mereset asal. Contoh continuous menunggu pemicu terpisah setelah expiry.
- replay menyimulasikan status persisten, satu huruf generasi, satu huruf arah, dan angka 1 untuk izin akhir. Izin akhir dianggap telah melewati konfirmasi. Ini memisahkan pengujian konsumsi dari nextFull dan retry. Tanda ? pada uji recovery berarti gangguan data arah. Kasus netral yang sah diikuti arah baru adalah hipotesis uji.
- coherent menguji sebagian invarian tiga TF aktif. Kasus sequence, jumlah hasil, mask, waktu, generasi dan payload ilegal menggunakan nilai buatan. Tidak menjalankan protokol baca serentak. ABI menguji tabrakan indeks saja. Tidak ada hasil MT5, performa strategi atau validasi live.

## Hasil asli

```json
{
  "rv": {
    "both": 7,
    "buy": 19,
    "sell": 19,
    "none": 466,
    "empty": 1
  },
  "sum": {
    "config": 512,
    "B": 37,
    "S": 37,
    "incomplete": 169,
    "fault": 1845,
    "conflict": 36,
    "veto": 108
  },
  "other": {
    "config": 512,
    "B": 37,
    "S": 37,
    "incomplete": 163,
    "fault": 1845,
    "conflict": 42,
    "veto": 108
  },
  "delta": 6,
  "rows": 2744,
  "pairs": 98784,
  "pass": {
    "B": 333,
    "S": 333
  },
  "checks": [
    "E",
    "reasons",
    "5 slots",
    "async",
    "mix",
    "false BUY",
    "late",
    "edge N",
    "fixed",
    "continuous",
    "flip",
    "reconfirm",
    "gate",
    "recovery",
    "neutral",
    "X1",
    "X1 time",
    "scope",
    "mask",
    "R1",
    "read",
    "ABI",
    "retry",
    "order",
    "consume",
    "343a",
    "343b",
    "TF permission"
  ]
}
```

## Reproduksi audit

Eksekusi fungsi berikut pada mesin JavaScript standar. Nilai pertama yang berbeda dari ekspektasi menghentikan pemeriksaan dengan nama kasus. Bandingkan hasil dengan JSON di atas. Ini lampiran pemeriksaan desain, tanpa kode produk.

```javascript
function run(){
const E="O DB DS DN D? D~ D! PA PB PS PX P? P~ P!".split(" ")
const R="O A B S X ?".split(" "), X="O N B S ! ~".split(" ")
const dirs=["B","S"], sum={}, other={}, pass={B:0,S:0}, checks=[]
let rows=0, pairs=0, delta=0
function check(label,got,want){
 if(JSON.stringify(got)!==JSON.stringify(want)) throw Error(label+" "+JSON.stringify(got))
 checks.push(label)
}
function classify(row,conflictFirst){
 const d=row.filter(v=>v[0]=="D").map(v=>v[1])
 if(!d.length) return "config"
 if(row.some(v=>/[?!~]/.test(v))) return "fault"
 if(conflictFirst && d.includes("B") && d.includes("S")) return "conflict"
 if(d.includes("N")) return "incomplete"
 if(new Set(d).size>1) return "conflict"
 return row.some(v=>v[0]=="P" && v!="PA" && v[1]!=d[0])?"veto":d[0]
}
for(const a of E) for(const b of E) for(const c of E){
 const row=[a,b,c], f=classify(row,false), g=classify(row,true)
 rows++
 sum[f]=(sum[f]||0)+1
 other[g]=(other[g]||0)+1
 if(f!=g) delta++
 for(const r of R) for(const x of X){
  const ok=dirs.includes(f)&&["O","A",f].includes(r)&&["O","N",f].includes(x)
  const ref=dirs.find(d=>row.includes("D"+d)&&
    row.every(z=>["O","D"+d,"PA","P"+d].includes(z))&&
    ({B:"OAB",S:"OAS"})[d].includes(r)&&({B:"ONB",S:"ONS"})[d].includes(x))
  if((ok?f:undefined)!==ref) throw Error([a,b,c,r,x])
  if(ok) pass[f]++
  pairs++
 }
}
check("E",[rows,sum.config,sum.fault,sum.incomplete,sum.conflict,sum.veto,sum.B,sum.S],
 [2744,512,1845,169,36,108,37,37])
check("reasons",[other.conflict,other.incomplete,delta],[42,163,6])
check("5 slots",[pairs,pass.B,pass.S],[98784,333,333])
const tf=[3,10,30], times=t=>tf.map(k=>Math.floor(t/k)*k)
const snap=(t,b)=>times(t).every((v,i)=>b[i]===v)
check("async",times(10),[9,10,0])
check("mix",[snap(30,[27,30,30]),snap(30,[30,30,30]),snap(30,[30,40,30])],[false,true,false])
check("false BUY",["BSB","SBB","BBB"].map(s=>classify([...s].map(v=>"D"+v),false)),["conflict","conflict","B"])
function valid(origin,latest,n){return n>0 && latest>=origin && latest-origin<n}
check("late",[valid(3,5,2),valid(5,5,2)],[false,true])
check("edge N",[0,1,2,3].map(i=>valid(0,i,2)),[true,true,false,false])
function expiry(trace,n){
 let at=-1, dir="", out=[]
 for(let i=0;i<trace.length;i++){
  const v=trace[i]
  if(v!="."&&trace[i-1]!=v&&(dir!=v||!valid(at,i,n))){dir=v;at=i}
  out.push(valid(at,i,n)?dir:"-")
 }
 return out.join("")
}
check("fixed",expiry("BB.S.",2),"BB-SS")
check("continuous",expiry("BBBB.B",2),"BB---B")
check("flip",expiry("BS..",2),"BSS-")
function nextFull(t,k){return (Math.ceil(t/k)+1)*k}
const ready=nextFull(10+20/60,3)
check("reconfirm",[ready,valid(4,ready/3,1),valid(5,ready/3,1)],[15,false,true])
function replay(seq){
 let prev=null,gen=null,used=true, born=[],entries=[]
 for(const [i,[g,d,allow]] of seq.entries()){
  if(gen!=g||d=="?"){gen=g;prev=d=="?"?null:d;used=true;continue}
  if(prev!=null && d!=prev && dirs.includes(d)){born.push(i);used=false}
  if(d=="N")used=true
  prev=d
  if(allow&&!used){entries.push(i);used=true}
 }
 return [born,entries]
}
check("gate",replay(["AN1","AB","AB1","AB","AB1"]),[[1],[2]])
check("recovery",replay(["AB1","A?","AB1","BB1","AB1"]),[[],[]])
check("neutral",replay(["AB1","AN1","AB1","AS1"]),[[2,3],[2,3]])
const close=(pos,x,confirmed,fill,managed)=>managed && dirs.includes(x)&&x!=pos&&confirmed>fill
check("X1",["O","N","!","~","B","S"].map(x=>close("B",x,12,10,true)),[false,false,false,false,false,true])
check("X1 time",[9,10,12].map(t=>close("B","S",t,10,true)),[false,false,true])
check("scope",close("B","S",12,10,false),false)
const mask=(req,got)=>req>0&&req===got
check("mask",[mask(7,3),mask(3,3),mask(0,0)],[false,true,false])
const allow=(a,d)=>a.length>0&&a.every(v=>v=="A"||v==d)
check("R1",[["A","B"],["B","S"],["A","?"],[]].map(r=>allow(r,"B")),[true,false,false,false])
function coherent(z){
 return z.count==3 && z.start>0 && !(z.start%2) && z.start==z.end &&
  z.generation==z.expected && mask(7,z.m) && snap(30,z.bars) &&
  z.tf.length==3 && z.tf.every(v=>["B","S","N"].includes(v))
}
const base={count:3,start:2,end:2,generation:3,expected:3,m:7,bars:[30,30,30],tf:["B","B","B"]}
check("read",[{}, {count:2},{start:3,end:3},{end:4},{generation:1},{m:3},
 {bars:[30,20,30]},{tf:["B","B","BAD"]}].map(v=>coherent({...base,...v})),
 [true,false,false,false,false,false,false,false])
const idx=base=>[...Array(15)].map((_,i)=>i+base)
check("ABI",[9,10].map(b=>idx(b).filter(k=>[9,24].includes(k))),[[9],[24]])
function mayCheck(t,lastFull,until,linked,submitted){return linked && !submitted && t>=lastFull && t<until}
check("retry",[[12,15,15,true,false],[15,15,15,true,false],[15,15,18,true,false],
 [16,15,18,false,false],[16,15,18,true,true]].map(v=>mayCheck(...v)),[false,false,true,false,false])
let permutationErrors=0
for(const a of E) for(const b of E) for(const c of E){
 let v=classify([a,b,c],false)
 for(const row of [[a,c,b],[b,a,c],[b,c,a],[c,a,b],[c,b,a]])
  if(v!=classify(row,false)) permutationErrors++
}
check("order",permutationErrors,0)
function candidates(h,invalid){
 const eligible=new Set(),entries=[]
 for(const [origin,perm,health] of h){
  if(!health){if(invalid)eligible.add(origin);continue}
  if(perm && !eligible.has(origin)){eligible.add(origin); entries.push(origin)}
 }
 return entries
}
check("consume",candidates([[4,1,1],[4,0,1],[4,1,1],[7,1,1]],true),[4,7])
function olderAlphabet(domain){
 let count=[0,0,0]
 for(const a of domain)for(const b of domain)for(const c of domain){
  let v=[a,b,c]
  if(v.every(t=>"OPB".includes(t))&&v.includes("B"))count[0]++
  else if(v.every(t=>"OPS".includes(t))&&v.includes("S"))count[1]++
  else count[2]++
 }
 return count
}
check("343a",olderAlphabet("OPX!NBS"),[19,19,305])
check("343b",olderAlphabet("O!~?NBS"),[7,7,329])
const pv="OABSX?!~", rv={both:0,buy:0,sell:0,none:0,empty:0}
for(const a of pv)for(const b of pv)for(const c of pv){
 const row=[a,b,c].filter(v=>v!="O")
 let u=allow(row,"B"),v=allow(row,"S")
 let k=!row.length?"empty":u&&v?"both":u?"buy":v?"sell":"none"
 rv[k]++
}
check("TF permission",[rv.empty,rv.both,rv.buy,rv.sell,rv.none],[1,7,19,19,466])
return {rv,sum,other,delta,rows,pairs,pass,checks}
}
console.log(JSON.stringify(run(), null, 2))
```
</content>
</page>
---

## CA-02 · Bukti 18 pemeriksaan dan 360 urutan notifikasi · HOLD

Source: https://app.notion.com/p/445fe767ef7a8124a755cfc7e17c55e4

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8124a755cfc7e17c55e4 as of 2026-12-29T09:59:27.869Z:
<page url="https://app.notion.com/p/445fe767ef7a8124a755cfc7e17c55e4">
<ancestor-path></ancestor-path>
<properties>
{"title":"CA-02 · Bukti 18 pemeriksaan dan 360 urutan notifikasi · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>CA02-20261229-CHATGPT-01 · Audit sintetis V8</b> · Tanpa MT5, koneksi broker, order, dependensi atau perubahan repo. Angka hanya untuk contoh.

## Interpretasi

- A dan B adalah dua tiket deal masuk masing-masing 40 dan 10 unit. B dilaporkan dua kali. D adalah exit 20 unit. C ialah kabar pembatalan sisa dan U ialah timeout. Ada 6! / 2! = 360 susunan unik. Susunan adalah urutan penerimaan informasi. Tidak ada klaim semua susunan terjadi di pasar. Tidak ada estimasi probabilitas.
- early menghitung C sebelum A maupun kedua B. over membekukan volume batal pada C lalu menguji total akhir. Jumlah itu bertumpang tindih. wrong menghitung perbedaan dari 50 unit masuk dan 30 terbuka pada himpunan ADD lengkap. Fungsi reconcile memakai data final terpisah. ordered corrections hanya menguji koreksi dengan urutan versi yang diketahui.
- Matriks fallback dan reversal menguji ketatnya prasyarat usulan dengan boolean independen. Nilai 255 dan 511 ialah mask seluruh bit aktif. Ini pemeriksaan kebijakan model, tidak menguji jalur order. Contoh PROTECTED memakai open 100, memeriksa sebagian syarat saja, tanpa harga bid/ask, tick atau freeze broker.
- Fungsi permitted mengasumsikan close, cancel dan repair sudah memenuhi syarat target serta kewenangan pada mode proteksi. Fungsi steps memeriksa kegagalan pengiriman ganda dengan menahan reservasi lama. Penyelesaian reservasi tanpa bukti dan batas waktu recovery belum diuji. Semua contoh terpisah, tidak ada simulasi end-to-end.

## Keluaran asli

```json
{
  "n": 360,
  "wrong": 0,
  "early": 90,
  "over": 210,
  "ok": [
    "distinct traces",
    "early cancel no fill visible",
    "frozen cancel overflow",
    "broker facts",
    "fallback",
    "reverse",
    "flat alone",
    "protected fixture",
    "BUY fixture",
    "missing TP or server",
    "capacity",
    "authority",
    "retry",
    "no new budget",
    "ordered corrections",
    "restart",
    "late close balance",
    "same amount distinct tickets"
  ]
}
```

## Reproduksi

Jalankan blok JavaScript ini di mesin JavaScript standar. Pemeriksaan berhenti saat ada hasil yang menyimpang.

```javascript
function audit(){
 const ok=[]
 function eq(k,v,w){if(JSON.stringify(v)!==JSON.stringify(w))throw Error(k+JSON.stringify(v));ok.push(k)}
 function* perm(a){
  if(!a.length){yield [];return}
  for(const x of new Set(a)) {
   const b=a.slice(); b.splice(b.indexOf(x),1)
   for(const p of perm(b))yield [x,...p]
  }
 }
 // 100 units requested. A,B entry, D exit. C cancellation notice. U timeout.
 function reduce(seq){
  const d=new Map()
  let canceled=false,early=false,provisional=null
  for(const x of seq){
   if(x=="C"){canceled=true;provisional=100-(d.get("A")||0)-(d.get("B")||0)}
   else if(x!="U")d.set(x,{A:40,B:10,D:-20}[x])
   if(canceled&&!d.has("A")&&!d.has("B"))early=true
  }
  const fill=(d.get("A")||0)+(d.get("B")||0)
  return [fill,fill+(d.get("D")||0),provisional+fill>100,early]
 }
 let n=0,over=0,early=0,wrong=0
 for(const p of perm([..."ABBDCU"])){
  const [f,l,o,e]=reduce(p)
  n++;over+=+o;early+=+e
  if(f!=50||l!=30)wrong++
 }
 eq("distinct traces",[n,wrong],[360,0])
 eq("early cancel no fill visible",early,90)
 eq("frozen cancel overflow",over,210)
 // Final broker evidence explicitly supplied, never inferred from silence.
 function reconcile([fill,working,canceled,closed,live,complete]){
  if(!complete||fill+working+canceled!=100||fill-closed!=live||
   Math.min(fill,working,canceled,closed,live)<0)return "wait"
  return working?"working":live?"manage":"flat"
 }
 eq("broker facts",[[40,0,60,0,40,false],[50,0,60,20,30,true],
 [50,0,50,20,30,true],[50,0,50,50,0,true],[40,60,0,40,0,true],
 [40,0,60,0,50,true]].map(reconcile),["wait","wait","manage","flat","working","wait"])
 function matrix(n,fn){
  let a=[]
  for(let i=0;i<2**n;i++)if(fn(...Array.from({length:n},(_,k)=>!!(i&(1<<k)))))a.push(i)
  return a
 }
 // Compare relaxed vs restrictive predicates. Conditional policy, no live order.
 let f=matrix(8,(natural,terminal,zero,valid,clear,fresh,unused,known)=>
    natural&&terminal&&zero&&valid&&clear&&fresh&&unused&&known)
 let loose=matrix(8,(natural,terminal,zero)=>natural&&terminal&&zero)
 eq("fallback",[f,loose.length],[[255],32])
 const rev=matrix(9,(flat,noWorking,noIntent,match,age,permit,risk,armed,owned)=>
   flat&&noWorking&&noIntent&&match&&age&&permit&&risk&&armed&&owned)
 eq("reverse",rev,[511])
 eq("flat alone",matrix(9,flat=>flat).length,256)
 function protectedStop(side,sl,tp,server){
  return server&&[sl,tp].every(x=>Number.isFinite(x)&&x>0)&&
   (side=="S"?sl<=100&&tp<100:sl>=100&&tp>100)
 }
 eq("protected fixture", [0,99,100,101,NaN].map(x=>protectedStop("S",x,90,true)),[false,true,true,false,false])
 eq("BUY fixture",[0,99,100,101].map(x=>protectedStop("B",x,110,true)),[false,false,true,true])
 eq("missing TP or server",[protectedStop("S",99,0,true),protectedStop("S",99,90,false)],[false,false])
 function accept(items,free,slots){
  let r=[]
  for(const k of items)if(k<=free&&slots>0){r.push(k);free-=k;slots--}
  return r
 }
 eq("capacity",[accept([6,6],10,2),accept([3,3],10,1),accept([3],2,1)],[[6],[3],[]])
 const actions=["entry","reverse","fallback","close","cancel","repair"]
 function permitted(mode,blocked){
  return actions.filter((a,i)=>mode=="armed"&&!blocked||mode!="off"&&i>=3)
 }
 eq("authority",[permitted("off",false),permitted("protect",false),permitted("armed",true)],
  [[],actions.slice(3),actions.slice(3)])
 const attempt=(state,knownZero,valid,spent)=>state=="REJECT"&&knownZero&&valid&&!spent
 eq("retry",["PERSISTED","SENT","TIMEOUT","PARTIAL","REJECT"].map(s=>attempt(s,true,true,false)),[false,false,false,false,true])
 eq("no new budget",[attempt("REJECT",true,true,true),attempt("REJECT",true,false,false)],[false,false])
 function history(events){
   const deals=new Map()
   for(const [id,amount] of events)if(amount===null)deals.delete(id);else deals.set(id,amount)
   return [...deals.values()].reduce((a,b)=>a+b,0)
 }
 eq("ordered corrections",[history([[1,40],[1,40],[2,10],[2,8]]),history([[1,40],[2,10],[2,null]])],[48,40])
 function steps(trace){
   let durable="idle", sent=0, recovered=false
   for(const t of trace){
    if(t=="restart")recovered=true
    if(t=="trigger"&&durable=="idle"){durable="reserved";recovered=false}
    if(t=="send"&&durable=="reserved"&&!recovered){sent++;durable="uncertain"}
    if(t=="fill")durable="used"
   }
   return sent
 }
 eq("restart",[["trigger","restart","trigger","send"],["trigger","send","restart","trigger","send"],
 ["trigger","send","fill","restart","trigger","send"]].map(steps),[0,1,1])
 eq("late close balance",reconcile([50,0,50,40,10,true]),"manage")
 eq("same amount distinct tickets",history([[1,40],[2,40],[1,40]]),80)
 return {n,wrong,early,over,ok}
}
console.log(JSON.stringify(audit(),null,2))
```
</content>
</page>
---

## CA-03 · Lampiran uji logika dan reproduksi · HOLD

Source: https://app.notion.com/p/445fe767ef7a81e1862ed965fa8258be

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81e1862ed965fa8258be as of 2026-12-29T10:05:43.450Z:
<page url="https://app.notion.com/p/445fe767ef7a81e1862ed965fa8258be">
<ancestor-path></ancestor-path>
<properties>
{"title":"CA-03 · Lampiran uji logika dan reproduksi · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Uji mikro desain, tanpa kode EA. Volume dalam unit integer, grid berawal di nol, maksimum 20, batas global 40 dan alokasi 1% hanya untuk fixture. 60 basis × 12 biaya × 3 step × 2 minimum × 3 nilai reservasi × 4 mode permintaan. Pembanding mencari volume valid dengan enumerasi tanpa memakai rumus pembulatan kandidat. Dua hitungan unsafe membandingkan alternatif sengaja longgar untuk 12.960 kasus otomatis. Pemeriksaan sampingan hanya ilustrasi batas. Tidak menguji kontrak broker, kurs, money stop-out aktual, risiko gap, alokasi DYNAMIC atau konsistensi crash. Kasus partial repriced melaporkan kapasitas nol. Defisit tetap perlu disajikan terpisah.

## Keluaran V8

```json
{
  "grid": [
    51840,
    0,
    0
  ],
  "unsafeMinimum": 7842,
  "unsafeNearest": 3122,
  "float risk": [
    0,
    2
  ],
  "stale price": [
    2,
    0
  ],
  "capital": [
    0,
    1,
    1
  ],
  "other cap": 0,
  "cluster": [
    2,
    30
  ],
  "parent": 5,
  "direction volume": 20,
  "tick drift": [
    true,
    false
  ],
  "floor equality": [
    [
      false,
      true
    ],
    [
      false,
      true
    ]
  ],
  "floating giveback": [
    0,
    35
  ],
  "fees": [
    1,
    -1
  ],
  "unchanged cap": 0,
  "partial repriced": 0,
  "stale snapshot": [
    -2,
    4
  ],
  "margin money": [
    false,
    true
  ],
  "margin ratio": [
    true,
    false
  ],
  "priority": [
    [
      2,
      3
    ],
    [
      2,
      3
    ],
    [
      2,
      3
    ]
  ],
  "earliest": [
    1
  ],
  "missing": [],
  "giveback gate": [
    false,
    true
  ],
  "net cost once": [
    true,
    false
  ],
  "reserve": [
    66,
    60,
    36
  ]
}
```

## Reproduksi sintetis

```javascript
function audit(){
 const results={}
 function test(name,obj,expected){if(JSON.stringify(obj)!=JSON.stringify(expected))throw Error(name+JSON.stringify(obj));results[name]=obj}
 // Integer money and lot steps. Allocation target is given, not optimized.
 function size(b,e,cost,max,step,min,cap,reserve,fix){
  const budget=Math.min(Math.floor(Math.min(b,e)/100),cap-reserve)
  if(cost<=0||step<=0||budget<=0)return 0
  const v=fix??Math.floor(Math.min(max,budget/cost)/step)*step
  return v>=min&&v<=max&&v%step==0&&v*cost<=budget?v:0
 }
 let n=0,err=0,force=0,up=0,fixed=0
 for(let r=1;r<=60;r++)for(let c=1;c<=12;c++)
 for(const step of [1,2,5])for(const min of [step,2*step])
 for(const reserve of [0,13,39])for(const fix of [undefined,1,5,10]){
  const b=Math.min(r,40-reserve)
  const feasible=Array.from({length:21},(_,i)=>i).filter(i=>
    i>=min&&i%step==0&&i*c<=b&&(fix===undefined||i===fix))
  const best=Math.max(0,...feasible)
  const actual=size(10000,r*100,c,20,step,min,40,reserve,fix)
  n++
  if(best!==actual)err++
  if(fix===undefined){
   if(!best&&min*c>b)force++
   const v=Math.min(20,Math.round(b/c/step)*step)
   if(v>=min&&v*c>b)up++
  }else if(actual&&actual!==fix)fixed++
 }
 test("grid",[n,err,fixed],[51840,0,0])
 results.unsafeMinimum=force
 results.unsafeNearest=up
 test("float risk",[size(1000,600,4,20,1,1,50,0,2),size(1000,1200,4,20,1,1,50,0,2)],[0,2])
 test("stale price",[4,6].map(c=>size(1000,1000,c,20,1,1,20,0,2)),[2,0])
 test("capital",[1199,1200,1500].map(v=>size(v,v,12,10,1,1,50,0)),[0,1,1])
 test("other cap",size(50000,50000,12,10,1,1,11,0),0)
 function room(caps,used){return Math.max(0,Math.min(...caps.map((v,i)=>v-used[i])))}
 test("cluster",[room([100,40,30],[70,38,0]),room([100,30],[70,0])],[2,30])
 test("parent",room([80,100],[75,0]),5)
 test("direction volume",room([500],[300+180]),20)
 test("tick drift",[99,101].map(d=>d*2<=200),[true,false])
 test("floor equality",[-100,30].map(f=>[f+6,f+7].map(x=>x-6>f)),[[false,true],[false,true]])
 test("floating giveback",[Math.max(0,100-105),Math.max(0,140-105)],[0,35])
 test("fees",[10-9,10-9-2],[1,-1])
 test("unchanged cap",room([100],[40+30+30]),0)
 test("partial repriced",room([100],[40+36+30]),0)
 test("stale snapshot",[10-6-6,10-6],[-2,4])
 test("margin money",[70,90].map(x=>x>80),[false,true])
 test("margin ratio",[90,200].map(m=>100*200/m>120),[true,false])
 function allocate(items,global,cluster,symbol){
  let a=[]
  for(const i of items.slice().sort((a,b)=>a.t-b.t||a.p-b.p||a.id-b.id)){
   if(i.cost>Math.min(global,cluster[i.c]??-1,symbol[i.s]??-1))continue
   global-=i.cost;cluster[i.c]-=i.cost;symbol[i.s]-=i.cost;a.push(i.id)
  }
  return a
 }
 const x={t:1,p:2,c:0,s:0,cost:6,id:1},y={...x,p:1,s:1,id:2},z={...y,c:1,s:2,id:3,t:2,cost:4}
 test("priority",[[x,y,z],[z,y,x],[z,x,y]].map(v=>allocate(v,12,[10,6],[6,6,6])),[[2,3],[2,3],[2,3]])
 test("earliest",allocate([x,{...y,t:2}],10,[10],[6,6]),[1])
 test("missing",allocate([x],12,[],[6]),[])
 function stress(current,changes,costs,floor){
  return current-changes.reduce((n,d)=>n+Math.max(0,d),0)-costs>floor
 }
 test("giveback gate",[stress(40,[35,6],0,0),stress(40,[0,6],0,0)],[false,true])
 test("net cost once",[stress(40,[35,3],1,0),stress(40,[35,3],2,0)],[true,false])
 function snap(before,after,residual,confirmed){
  return confirmed?after+residual:Math.max(before,after+residual)
 }
 test("reserve",[[60,36,30,false],[60,36,0,false],[60,36,0,true]].map(r=>snap(...r)),[66,60,36])
 return results
}
console.log(JSON.stringify(audit(),null,2))
```
</content>
</page>
---

## CA-04 · Lampiran uji logika dan reproduksi · HOLD

Source: https://app.notion.com/p/445fe767ef7a817b9941efb2f08916b6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a817b9941efb2f08916b6 as of 2026-12-29T10:07:19.004Z:
<page url="https://app.notion.com/p/445fe767ef7a817b9941efb2f08916b6">
<ancestor-path></ancestor-path>
<properties>
{"title":"CA-04 · Lampiran uji logika dan reproduksi · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Eksperimen sintetis. Peak 150–800 dan net 0 sampai peak inklusif. Tidak menyimulasikan slippage, lintasan lengkap atau probabilitas. closeAt berhenti pada breach pertama. Archive memeriksa empat kondisi logis. Net memakai contoh deal unik. Net vs reason hanya memperlihatkan independensi tanda uang. Tidak ada mesin streak atau server.

## Keluaran V8

```json
{
  "trail": [
    103,
    97
  ],
  "stepInvariant": 0,
  "different": [
    56230,
    53730,
    2500
  ],
  "two paths": [
    [
      false,
      true
    ],
    [
      true,
      false
    ]
  ],
  "lostPeak": [
    30,
    330
  ],
  "latch": 5,
  "partial": [
    40,
    40,
    38
  ],
  "archive": [
    8
  ],
  "net vs reason": [
    true,
    true,
    true
  ]
}
```

## Reproduksi sintetis

```javascript
function audit(){
 const r={}
 function eq(k,v,w){if(JSON.stringify(v)!=JSON.stringify(w))throw Error(k+JSON.stringify(v));r[k]=v}
 function trail(side,current,proposals){
  return proposals.filter(v=>Number.isFinite(v)&&v>0).reduce((a,v)=>side=="B"?Math.max(a,v):Math.min(a,v),current)
 }
 eq("trail",[trail("B",90,[100,97,103]),trail("S",110,[101,0,97,105])],[103,97])
 const tab=[[150,30],[220,60],[310,170],[470,260],[600,400]]
 const floor=(h)=>h<150?null:30+100*Math.floor((h-150)/100)
 const table=h=>tab.filter(([a])=>h>=a).at(-1)?.[1]??null
 let diff=0,err=0,step=0,custom=0
 for(let h=150;h<=800;h++){
  if(floor(h)>=h||floor(h)<floor(h-1))err++
  for(let x=0;x<=h;x++){
   const a=x<=floor(h),b=x<=table(h)
   if(a!=b){diff++;if(a)step++;else custom++}
  }
 }
 eq("stepInvariant",err,0)
 r.different=[diff,step,custom]
 eq("two paths",[[220,55],[250,100]].map(([h,x])=>[x<=floor(h),x<=table(h)]),[[false,true],[true,false]])
 eq("lostPeak",[floor(240),floor(450)],[30,330])
 const path=[120,150,349,350,315,230,600]
 function closeAt(p){
  let peak=-Infinity
  for(const [i,x] of p.entries()){
   peak=Math.max(peak,x)
   if(floor(peak)!=null&&x<=floor(peak))return i
  }
  return null
 }
 eq("latch",closeAt(path),5)
 function net(deals,live){return [...new Map(deals).values()].reduce((a,b)=>a+b,live)}
 eq("partial", [net([[1,-2]],42),net([[1,-2],[2,20],[2,20]],22),net([[1,-2],[2,20],[3,-2]],22)],[40,40,38])
 function archive(p,w,u,done){return p==0&&w==0&&u==0&&done}
 eq("archive",Array.from({length:16},(_,i)=>i).filter(i=>archive(i&1,i&2,i&4,i&8)),[8])
 eq("net vs reason",["lock","SL","manual"].map(k=>net([[1,1],[2,-2]],0)<0),[true,true,true])
 return r
}
console.log(JSON.stringify(audit(),null,2))
```
</content>
</page>
---

## CA-05 · Lampiran uji logika dan reproduksi · HOLD

Source: https://app.notion.com/p/445fe767ef7a81479813ff6e0797ff42

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81479813ff6e0797ff42 as of 2026-12-29T10:08:03.122Z:
<page url="https://app.notion.com/p/445fe767ef7a81479813ff6e0797ff42">
<ancestor-path></ancestor-path>
<properties>
{"title":"CA-05 · Lampiran uji logika dan reproduksi · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Fixture kewenangan 3 keadaan tersimpan × 3 batas kebijakan × 64 kombinasi enam bukti (identitas, checkpoint, kepemilikan, intent, guard, data). 0/1/2 adalah tingkat maksimum model. Jika syarat tidak lengkap model menahan pemulihan otomatis. Ini bukan aturan final perlindungan. Interval menit \[awal,akhir) dan prioritas 0/1/2 hanya fixture. Tidak ada kalender, aturan prop firm, broker atau terminal riil.

## Keluaran V8

```json
{
  "restart": [
    572,
    3,
    1
  ],
  "floors": [
    20,
    5
  ],
  "external": -10,
  "overlap": [
    0,
    1,
    1,
    1,
    1,
    2,
    2,
    2,
    0
  ],
  "ack": [
    false,
    false
  ],
  "calendar": [
    true,
    true,
    false
  ],
  "cash": 20
}
```

## Reproduksi sintetis

```javascript
function audit(){
 const r={}
 function eq(k,v,w){if(JSON.stringify(v)!=JSON.stringify(w))throw Error(k);r[k]=v}
 function restore(saved,allowed,ok){
  if(!ok.every(Boolean))return 0
  return Math.min(saved,allowed)
 }
 let result=[0,0,0]
 for(let saved=0;saved<=2;saved++)for(let policy=0;policy<=2;policy++)
 for(let i=0;i<64;i++){
  let flags=Array.from({length:6},(_,j)=>!!(i&(1<<j)))
  result[restore(saved,policy,flags)]++
 }
 eq("restart",result,[572,3,1])
 function head(e,limits){return e-Math.max(...limits)}
 eq("floors",[[980,970,950],[990,970,995]].map(l=>head(1000,l)),[20,5])
 eq("external",head(950,[900,960]),-10)
 function windows(t,rows){return rows.filter(([a,b])=>a<=t&&t<b).reduce((v,row)=>Math.max(v,row[2]),0)}
 const rows=[[10,70,1],[60,240,1],[180,360,2]]
 eq("overlap",[9,10,69,70,179,180,240,359,360].map(t=>windows(t,rows)),[0,1,1,1,1,2,2,2,0])
 const can=(enabled,valid,hit,ack)=>!enabled||valid&&!hit
 eq("ack",[false,true].map(a=>can(true,false,false,a)),[false,false])
 eq("calendar",[can(false,false,false,false),can(true,true,false,false),can(true,true,true,true)],[true,true,false])
 function pnl(initial,end,flows){return end-initial-flows.reduce((a,b)=>a+b,0)}
 eq("cash",pnl(1000,1120,[200,-100]),20)
 return r
}
console.log(JSON.stringify(audit(),null,2))
```
</content>
</page>
---

## CA-06 · Lampiran uji logika dan reproduksi · HOLD

Source: https://app.notion.com/p/445fe767ef7a81009a1dd3c8676ea925

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81009a1dd3c8676ea925 as of 2026-12-29T10:08:49.812Z:
<page url="https://app.notion.com/p/445fe767ef7a81009a1dd3c8676ea925">
<ancestor-path></ancestor-path>
<properties>
{"title":"CA-06 · Lampiran uji logika dan reproduksi · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Fixture menggunakan 10 peluang fiktif dengan hasil nol untuk opportunity tanpa fill. Prefix mendeteksi satu fungsi sengaja memakai data selanjutnya. Purge memakai interval setengah terbuka sintetis. Fungsi G7 hanya pemeriksaan syarat boolean. Tidak terhubung ke data dan tidak memanggil gate aktual. Selisih equity dengan balance hanya ilustrasi tanpa kredit atau operasi eksternal.

## Keluaran V8

```json
{
  "perFillVsPerSignal": [
    [
      5,
      1
    ],
    [
      2,
      2
    ]
  ],
  "prefix": [
    true,
    false
  ],
  "purge": [
    [
      4,
      7
    ]
  ],
  "G7 policy": [
    false,
    false,
    false,
    true
  ],
  "headroom": [
    10,
    90,
    20
  ]
}
```

## Reproduksi sintetis

```javascript
function audit(){
 const out={}
 function eq(k,v,w){if(JSON.stringify(v)!=JSON.stringify(w))throw Error(k);out[k]=v}
 const opportunities=[1,2,3,4,5,6,7,8,9,10]
 function report(pl){
  const vals=opportunities.map(k=>pl[k]??0)
  const total=vals.reduce((a,b)=>a+b)
  return [total/Object.keys(pl).length,total/opportunities.length]
 }
 eq("perFillVsPerSignal",[report({1:5,2:5}),report(Object.fromEntries(opportunities.map(k=>[k,2])))],[[5,1],[2,2]])
 const price=[1,4,3,8,1]
 const causal=a=>a.map((p,i)=>p-(a[i-1]??p))
 const bad=a=>a.map((p,i)=>(a[i+1]??p)-p)
 const prefix=f=>price.every((p,i)=>f(price.slice(0,i+1))[i]===f(price)[i])
 eq("prefix",[prefix(causal),prefix(bad)],[true,false])
 const overlap=(train,test)=>train.filter(([a,b])=>a<test[1]&&test[0]<b)
 eq("purge",overlap([[1,5],[4,7],[7,9]],[5,7]),[[4,7]])
 const gate=(frozen,unused,prepassed)=>frozen&&unused&&prepassed
 eq("G7 policy",[gate(false,true,true),gate(true,false,true),gate(true,true,false),gate(true,true,true)],[false,false,false,true])
 const dash=(e,b,peak,floor)=>[e-b,peak-e,e-floor]
 eq("headroom",dash(1010,1000,1100,990),[10,90,20])
 return out
}
console.log(JSON.stringify(audit(),null,2))
```
</content>
</page>
---

## FA-01 · Final Architecture Cross-Audit · MDR-20261230-08 · HOLD

Source: https://app.notion.com/p/445fe767ef7a8139873ac843a1f317a7

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8139873ac843a1f317a7 as of 2026-12-29T20:50:26.590Z:
<page url="https://app.notion.com/p/445fe767ef7a8139873ac843a1f317a7">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673" title="P1 · Konsolidasi 57 temuan menjadi 41 kelompok dan urutan grill · HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-4-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-5-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FA-01 · Final Architecture Cross-Audit · MDR-20261230-08 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
30 Desember 2026 WIB · Basis MDR-20261230-08 · PRD dan development HOLD · NOT READY / DISARMED

## Putusan

Tahan pembekuan spesifikasi. Risiko utama ada pada perpindahan status, terutama saat satu kejadian memengaruhi sinyal, reservasi risiko dan pemulihan sekaligus. Tidak ada persetujuan baru, perubahan Git, tiket, order, pembukaan G7 atau uji MT5. Seluruh koreksi di bawah berstatus PROPOSED. Keputusan Ey yang sudah berlaku tetap mengikat.

Sumber utama <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> dan <mention url="https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673">P1 · Konsolidasi 57 temuan menjadi 41 kelompok dan urutan grill · HOLD</mention> beserta enam laporan CA. Pemeriksaan indeks menemukan 57 ID CA unik pada 41 kelompok K, setiap ID ada dalam laporan asal. Itu bukti cakupan dokumen saja. Klaim teknis, teks primer yang hilang, kode dan perilaku broker belum diverifikasi. Angka contoh bersifat sintetis. Prioritas F menilai dampak gabungan dan tidak mengubah register K.

## P0 — integritas dan proteksi

### F01 · K01–03, K06 · Q4b, Q12–21

Semua E dapat menjadi Permission. AND atas nol sumber arah dapat lolos bila implementasi hanya mencari ketidaksetujuan. Validasi konfigurasi efektif per simbol setelah override. Wajib ada Directional aktif. Slot wajib yang gagal tetap memblokir. Uji tiga Permission, R1 NA dan provider lama setelah swap. Tolak frame campuran versi, generasi, simbol atau cutoff. Dashboard cukup memeriksa kontrak dan stamp per TF. Jangan gandakan predikat PIN. Uji swap A→B→A dengan biner EA tetap, agen dingin dan hangat, X1 OFF tanpa file serta dependensi bertingkat. Jumlah buffer dan host M1 belum terbukti.

### F02 · K04–05, K12, K17 · Q7–10, Q20, OD-04.2

Permission M1, Directional M5, filter selesai 10.01. K05 baru siap 10.10. Retry Q9 yang dimulai 10.01 dapat habis sebelum itu atau memperpanjang reversal jika ditambahkan sesudahnya. Pisahkan retry normal dari reverse. Usulan satu jendela reverse mulai saat konfirmasi, berakhir paling lambat pada batas bar Directional berikut atau expiry sumber yang lebih awal. Tidak ada stacking. CROSS habis 10.06 gagal. STATE tetap sah hanya jika konsensus terjaga. Uji N−1, N, N+1 dan putus data. Pulih dari NA tidak menciptakan event baru. Jangan anggap semua TF wajib tutup bersamaan.

### F03 · K07–10 · Q13, Q19, Q22–23, OD-04

Permission BLOCK yang diproses dengan keluar dini dapat menelan close lawan. Tentukan kewajiban close lebih dulu, lalu veto entry. X1 OFF tidak memveto. Saat ON, bandingkan waktu konfirmasi dengan fill tiap posisi, bukan waktu baca. Fill 10.00 dan 10.05, X1 10.03 hanya menyasar yang pertama. Timestamp sama gagal syarat ketat. Gabung close manual, basket dan X1 atas target sama. Validasi identitas saat aksi. Simpan semua sebab dan satu alasan utama stabil meski urutan loop dibalik.

### F04 · K11–12, K14, K16 · OD-03.1/3

Crash setelah submit sebelum respons dapat menyebabkan duplikasi bila sinyal baru dianggap terpakai pada fill. Bedakan kesempatan terkunci sebelum submit dari konsumsi saat fill pertama. Pulihkan intent ambigu melalui rekonsiliasi. Timeout bukan bukti nol fill. Hanya expiry alami final nol fill dengan semua gate valid boleh memakai satu fallback MARKET bila dipilih. Default CANCEL. Uji restart pada setiap batas penyimpanan termasuk sebelum dan sesudah fallback. Tidak boleh ada dua request aktif untuk kesempatan sama.

### F05 · K13–16, K22, K31 · OD-02.2, OD-03

Cancel diminta tidak sama dengan cancel final. Untuk volume 1,00 dengan fill 0,40 dan sisa 0,60 belum pasti, slot simbol tetap terpakai dan sisa tetap dicadangkan. Deal tambahan 0,20 mengubah total menjadi 0,60 dan sisa maksimum 0,40. Replay deal sama tidak mengubah jumlah. Verifikasi SL/TP setiap penambahan. Jangan mengejar kekurangan. Bedakan waktu fill dan laporan. Saat news kelola sesuai CONDITIONAL, saat CLOSING tutup sesuai wewenang. VIRTUAL yang mengirim MARKET harus memeriksa harga dan risiko terkini. Jangan klaim jaminan harga LIMIT.

### F06 · K18–25 · Q24–35, Q43

Dua kandidat berisiko 6 dapat lolos dari snapshot sisa 10 yang sama. Urutkan FIRST berdasar waktu eligible, prioritas saat seri, lalu kunci stabil untuk seri penuh. Perbarui reservasi sebelum kandidat berikut. Hitung eksposur aktual, sisa pesanan dan intent tanpa duplikasi. Contoh 36+30+40 terhadap 100 menghasilkan defisit 6, bukan 0. Dynamic Remaining hanya membagi sisa anggaran simbol atas slot bebas. Terapkan seluruh cap aktif dan margin dalam satuan masing-masing. Posisi BE tetap memakai slot. FIXED tidak dipecah. Uji pembulatan tick dan volume, lot minimum terlalu besar, konversi mata uang hilang, mode margin nominal vs persen. Capital Feasibility dan eksekusi harus memakai kalkulasi sama.

### F07 · K24, K27 · Q34–37, Q50–52

BE, trail dan repair bisa saling menimpa. Satu pemilik target SL per posisi. Gunakan kandidat valid paling protektif dan verifikasi ulang terhadap server. BUY tidak turun, SELL tidak naik. SL nol tidak pernah dianggap terlindungi, sekalipun lolos perbandingan numerik SELL. Pertahankan TP wajib. Uji freeze, reject, fill tambahan dan respons modifikasi lama. Jangan aktifkan scale-in PROTECTED hanya karena permintaan SL sudah dikirim.

### F08 · K26, K28–32 · Q47–48, OD-01

Anchor persentase sebelum entry pertama ambigu jika pending pertama kedaluwarsa tanpa fill. Usulkan snapshot provisional sebelum submit terkait, komit saat fill pertama, buang setelah nol fill final tanpa kewajiban lain. Kunci basis selama siklus. Jangan hitung biaya yang telah dibukukan dua kali. Pisahkan NetStress > floor + buffer untuk entry dari net ≤ floor untuk close aktif. Floor 30, buffer 0, stress 29/30/31 menghasilkan tolak/tolak/lolos gerbang ini. STEP unlimited dan Continuous saja. Bekukan contoh output persis di Activation dan setiap batas Trail termasuk loncatan beberapa step. Jangan hidupkan tabel lama.

### F09 · K29–31, K33 · OD-02.3, OD-05.1

Partial close dapat membuat realized bertambah tanpa mengurangi floating tersisa di snapshot lama. Bangun net dari komponen satu cutoff. CLOSING tetap terkunci walau profit pulih. Arsip satu kali setelah posisi, working order, sisa intent dan deal cocok. Hasil net negatif setelah lock tetap LOSS, nol mempertahankan streak. Uji replay sesudah restart dan biaya datang terlambat. Koreksi catatan siklus yang sama, jangan tambah siklus fiktif.

### F10 · K29, K34–35 · Q39–44

RESTORE & CONTINUE tidak membuktikan peak selama offline. Pisahkan checkpoint proteksi dari grafik. Saat rekonsiliasi belum lengkap, PROTECTION sesuai wewenang, AUTO\_CANCEL hanya pending entry managed dalam fallback. Jangan naikkan PAUSED, HALT atau pilihan PROTECTION eksplisit. Uji akun berubah, checkpoint ganda rusak, pending tanpa posisi dan arus kas bersamaan reset. Payout −200 menggeser HWM 1600→1400 dan floor internal 1400→1200 satu kali. Jika floor eksternal 1350 tetap mengikat pada basis sama, equity 1300 memberi headroom −50 meski internal +100. Jangan pakai nilai internal saja atau menggeser floor basket.

### F11 · K36–37 · Q46, Q56–57

Berakhirnya news tidak menghapus rollover yang masih aktif. Satukan interval larangan entry, pertahankan aksi tiap sumber. Weekend Close All tetap berlaku di tengah Manage Only. Mulai konfirmasi K05 setelah veto terakhir selesai. Uji sesi lintas tengah malam, perubahan zona waktu, jam tutup simbol dan feed kosong. Kalender kosong hanya sah dengan cakupan waktu, mapping mata uang dan kesehatan feed terbukti. Link cadangan bersifat informatif. Hilangkan sakelar 24/5 terpisah hanya jika himpunan jam dan aksi akhir tetap identik.

### F12 · K41 · G7

Membuka holdout yang sama untuk kandidat cadangan setelah gagal tetap membocorkan hasil. Sebelum unseal, arsipkan kandidat tunggal, konfigurasi, seluruh trial, pemisahan data, biaya, ambang dan otorisasi. Uji perubahan data masa depan tidak mengubah sinyal masa lalu. Perubahan kandidat sesudah unseal membutuhkan data independen baru. Tidak ada pembukaan pada audit ini.

## P1 — kualitas pengukuran dan pemeliharaan

### F13 · K29, K38 · Q38, Q45–46

Filter XAUUSD dapat membuat headroom akun tampak mengikuti simbol. Pakai snapshot global dengan waktu eksplisit untuk risiko, subset untuk analitik. Equity 1010, peak 1100 dan floor 990 memberi DD 90 dan headroom 20 di semua tampilan. Akui realisasi saat terjadi, atribusikan MFE/MAE siklus penuh saat selesai. Tandai PARTIAL, pecah durasi lintas periode dan jangan isi gap dengan nol. Tampilkan jumlah sampel yang dikecualikan. Uji HIDDEN vs FULL dengan hasil keputusan identik.

### F14 · K39–40 · Q50, Q53–55

Jika daftar peluang dibentuk setelah fill, LIMIT menghilangkan peluang gagal dari penyebut. Gunakan ID peluang sebelum cabang metode. Bandingkan juga simulasi jalur portofolio aktual karena posisi tertahan mengubah kesempatan berikutnya. Dari 100 peluang, 40 transaksi menghasilkan net 400 berarti 10 per terisi dan 4 per peluang. Satu fallback tidak menambah penyebut. Pisahkan Diagnostic, Baseline dan Full System, larang ekspor Diagnostic ke demo.

### F15 · Tata kelola lintas K

Daftar grill lama pada konsolidasi, Q37 OFF, Q26 ALLOW dan Q4b lama dapat menimpa OD terbaru bila agen hanya membaca potongan. Terapkan Q50 untuk proteksi wajib, OD-01.2 untuk lock dan Q4b terbaru untuk provider terpisah. Jangan menerjemahkan huruf Q49.2/49.3 menjadi perilaku tanpa teks opsi. Q51 belum merinci seluruh mode. Pulihkan bukti primer sebelum meminta keputusan ulang. Pisahkan ID P1, R2, CA, K dan FA.

## Penyederhanaan dan batas keputusan

- Satu profil efektif per simbol dengan asal nilai. Override preferensi tidak menghapus cap induk. Jangan perluas scope PIN ke cluster hanya karena risk mendukung cluster.
- Satu sumber status untuk keputusan, dashboard dan jurnal. Simpan alasan terurut. Satu pengendali proteksi dan close dengan sasaran per posisi. Satu catatan kesempatan menghubungkan percobaan, fallback dan fill.
- Bedakan jam sumber, konfirmasi dan retry. Satu fungsi validasi waktu cukup, dengan konteks eksplisit. Tidak ada parameter baru yang disetujui.
- Bukti yang diperlukan sebelum freeze meliputi kontrak PIN dan swap di tester, jejak crash serta duplikat, batas basket dan arus kas, lintas sesi, paritas dashboard dan kontrol kebocoran. Audit dokumen tidak meluluskan uji tersebut.
- Prioritas pembahasan pemilik jika bukti lama tidak menyelesaikan perbedaan ialah F02 (TF retry normal saat Permission lebih cepat) dan F08 (kapan anchor pending dikunci). Perbedaan ini memengaruhi order dan nominal proteksi. Sisanya berupa rekonsiliasi bukti dan pengujian dahulu. PRD dan development tetap HOLD.

## Indeks verifikasi 41 kelompok

Kolom terakhir berisi skenario warisan untuk diuji, bukan hasil lulus. Keputusan MDR terbaru mengatasi pertanyaan historis.

- <b>K01 → F01</b> · CA01-01 · Tolak konfigurasi tanpa Directional. D/D/P tetap bekerja bersama R1 dan X1. Ganti provider tanpa recompile EA.
- <b>K02 → F01</b> · CA01-02 · Uji indeks unik, versi, enum per TF, payload terpotong dan pergantian generasi. Jumlah buffer belum terkunci.
- <b>K03 → F01</b> · CA01-04 + CA01-05 · Pada cutoff yang sama, tolak M3 lama saat M10 sudah baru dan keduanya jatuh tempo. Bedakan NONE sah, warmup, gap sesi dan repaint dengan replay kausal.
- <b>K04 → F02</b> · CA01-03 + CA01-07 · Uji A→B→A, restart, polling, SL, izin pulih dan pergantian arah sah. Pertahankan konsumsi dan bentuk baseline baru tanpa replay.
- <b>K05 → F02</b> · CA01-06 + CA01-08 · Bandingkan N−1/N dan filter pulih 10.10.20. CROSS M3 yang berakhir 10.15 tidak diperpanjang oleh konfirmasi. Perjelas cakupan clock untuk TF Permission.
- <b>K06 → F01</b> · CA01-09 + CA01-10 · Izin BUY dan SELL yang berlawanan menghasilkan irisan kosong. Simpan arah mentah. BLOCK atau NA sendiri tidak memicu close. Kebijakan reverse di OD-04.
- <b>K07 → F03</b> · CA01-11 · Bandingkan bar mulai sebelum fill dan konfirmasi sesudahnya, sinyal lama terlambat terbaca, serta timestamp sama. OFF tidak memveto.
- <b>K08 → F03</b> · CA01-13 · Enam permutasi BUY/SELL/NONE tetap tertahan. Rekam semua sebab dan alasan utama yang konsisten.
- <b>K09 → F03</b> · CA01-12 + CA02-09 + CA06-03 · Dua ticket satu simbol, sort UI, close manual dan modify terlambat. Verifikasi scope dan volume terkini, satu aksi efektif per target.
- <b>K10 → F03</b> · CA02-01 · Uji news, spread, PAUSED, PROTECTION dan DISARMED per jenis tindakan. Hormati otoritas yang terbukti.
- <b>K11 → F04</b> · CA02-02 + CA02-12 · Rekonstruksi opportunity, attempt, intent, deal dan target dari crash sebelum dan sesudah submit. Tanpa kirim ulang bila hasil belum pasti.
- <b>K12 → F02/F04</b> · CA02-03 · Retry tidak memperpanjang usia, menaikkan deviasi atau menghabiskan jatah repair. Uji dua retcode beruntun.
- <b>K13 → F05</b> · CA02-05 · Bandingkan virtual dan broker pada gap, freeze dan pasar tutup. Pertahankan MARKET default dan opsi LIMIT.
- <b>K14 → F04/F05</b> · CA02-06 · Bandingkan expiry waktu alami tanpa fill dengan cancel, veto, partial, sinyal mati dan timeout. Pastikan paling banyak satu fallback bila diizinkan.
- <b>K15 → F05</b> · CA02-07 + CA05-05 · Pisahkan waktu eksekusi dari waktu laporan. Rekonsiliasi fill, sisa dan pembatalan ketika veto mulai. Tentukan aksi atas volume terlambat.
- <b>K16 → F04/F05</b> · CA02-08 · Pastikan proteksi setiap volume teridentifikasi sejak fill. Uji batas minimum, repair gagal dan sisa bertambah. Tentukan apakah terima atau tutup.
- <b>K17 → F02</b> · CA02-10 · Tahan reverse-open selama veto, working lama atau intent ambigu. Pisahkan veto sebelum close dari veto sesudahnya dan hak konfirmasi ulang.
- <b>K18 → F06</b> · CA03-01 + CA03-03 · Hitung kembali sesudah pembulatan tick, perubahan kurs dan fill. Uji spread sudah tercakup dan komisi dua sisi tanpa hitung ganda.
- <b>K19 → F06</b> · CA03-02 + CA03-04 · Satu validator untuk sizing dan panel. Uji lot minimum, batas arah, grid, modal, fixed lot dan cap nominal yang tidak selesai dengan top-up.
- <b>K20 → F06</b> · CA03-05 · Bandingkan penjatahan per slot dan sisa anggaran pada batas 1/2/3 posisi. Jangan pecah fixed lot atau terapkan DYNAMIC ke TP.
- <b>K21 → F06</b> · CA03-06 · Uji mapping cluster hilang, alias, perubahan cluster dan OFF. Bandingkan sisa sejenis setelah pemakaian tanpa melemahkan mandat induk.
- <b>K22 → F05/F06</b> · CA02-04 + CA03-10 · Dua kandidat 6 pada sisa 10 hanya satu lolos. Partial 36 + sisa 30 + posisi lain 40 terhadap cap 100 harus menampilkan defisit 6.
- <b>K23 → F06</b> · CA03-11 · Balik urutan simbol. Pada waktu eligible berbeda, yang lebih awal didahulukan. Gunakan prioritas kustom hanya untuk seri.
- <b>K24 → F06/F07</b> · CA03-07 + CA03-12 · Pisahkan risiko dari entry, kelayakan BE bersih biaya dan potensi giveback dari harga sekarang. Uji SL nol, BUY/SELL dan beberapa BE serentak.
- <b>K25 → F06</b> · CA03-09 · Uji stop-out uang dan persen, margin nol, pending yang sudah dibukukan dan posisi eksternal. Verifikasi proyeksi akhir.
- <b>K26 → F08</b> · CA03-08 · Uji floor 30 dan proyeksi net 29, 30, 31. Bedakan izin entry saat lock, syarat tambahan dan CLOSING.
- <b>K27 → F07</b> · CA04-01 · Uji kandidat berlawanan urutan untuk BUY/SELL. Stop terverifikasi tidak mundur. ON tidak memaksa aktivasi sebelum ambang.
- <b>K28 → F08</b> · CA04-02 · Hanya STEP unlimited default dan Continuous Trailing. Tidak ada migrasi tabel. Ketidakekuivalenan matematis dipertahankan sebagai catatan historis.
- <b>K29 → F08/F09/F10/F13</b> · CA04-03 + CA06-02 · Dua riwayat berakhir pada 240 dengan peak 240 atau 450. Simpan cakupan data dan basis rata-rata. Jangan pulihkan floor berdasarkan perkiraan sebagai fakta.
- <b>K30 → F08/F09</b> · CA04-04 · Partial close tanpa biaya baru menjaga net. Komisi lain bernilai sama pada tiket berbeda tetap dihitung.
- <b>K31 → F05/F08/F09</b> · CA02-11 + CA04-05 · Uji profit pulih setelah trigger, pending hidup dan close ditolak. Arsip satu kali setelah posisi, order, intent dan deal terverifikasi.
- <b>K32 → F08</b> · CA04-06 · Uji konversi nominal, basis persentase, biaya tercatat versus tersisa, dan perubahan profil. Satuan tetap configurable.
- <b>K33 → F09</b> · CA04-07 · Uji net negatif, nol dan positif untuk SL, lock dan manual. Putuskan cooldown dan streak secara independen.
- <b>K34 → F10</b> · CA05-01 + CA05-02 · AUTO\_RESUME tetap default. Uji checkpoint hilang, akun berbeda, order tanpa posisi, PAUSED dan veto lama. Putuskan hak minimum saat bukti parsial.
- <b>K35 → F10</b> · CA05-03 + CA05-04 · Uji payout, deposit, perubahan hari dan batas eksternal di atas internal. Floor internal tetap mengikuti peak. Bedakan anchor yang dapat dipulihkan.
- <b>K36 → F11</b> · CA05-06 · Gabungkan blokir tanpa kehilangan aksi per jendela. Uji waktu lintas hari dan sesi berdampingan.
- <b>K37 → F11</b> · CA05-07 · Uji mapping simbol, zona, horizon, koneksi dan alarm. Bedakan kosong valid dan NA. Tautan visual tidak memberi otorisasi.
- <b>K38 → F13</b> · CA06-01 · Pastikan equity 1.010, peak 1.100, floor 990 menghasilkan DD 90 dan headroom 20. UI tersembunyi tidak memengaruhi guard.
- <b>K39 → F14</b> · CA06-04 · Labeli kontrol riset. Pisahkan pengaruh guard dan trailing. Jangan ekspor profil yang kehilangan proteksi wajib.
- <b>K40 → F14</b> · CA06-05 · Hitung per opportunity dan per fill, termasuk ditolak, expiry dan partial. Satu fallback tetap satu kesempatan.
- <b>K41 → F12</b> · CA06-06 · Pisahkan seleksi dev dan evaluasi final. Tinjau manifest, bukti segel dan otorisasi sebelum satu pembukaan. Audit ini tidak membuka G7.
</content>
</page>
---

## FD-01 · Final Decision Consolidation & Architecture Consistency Check · HOLD

Source: https://app.notion.com/p/445fe767ef7a818fa54bc2cee82690e2

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a818fa54bc2cee82690e2 as of 2026-12-30T04:59:14.525Z:
<page url="https://app.notion.com/p/445fe767ef7a818fa54bc2cee82690e2">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673" title="P1 · Konsolidasi 57 temuan menjadi 41 kelompok dan urutan grill · HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-4-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-5-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FD-01 · Final Decision Consolidation & Architecture Consistency Check · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Acuan desain · MDR-20261230-31 × FIA-01 CLOSED</b> · <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention><br />Gunakan ringkasan per modul dan periksa amendemen MDR setelah 31. Finalisasi PRD dan development HOLD · G7 tersegel · NOT READY / DISARMED.<br />ARSIP · Ringkasan ini dibuat sebelum FH-A/B/C, CI-01/04/06 dan FIA-G1/G2. Matriks serta fallback terdahulu tidak berlaku sebagai kebijakan aktif.

<b>FH-02 · Pemeriksaan konsistensi akhir · MDR-20261230-26</b> · <mention url="https://app.notion.com/p/446fe767ef7a810b9a3dd3cc3cf6fe43">FH-02 · Pemeriksaan konsistensi akhir CI-01–CI-10 · MDR-26 · HOLD</mention><br />FH-A/B/C disetujui. Temuan desain masih terbuka pada CI-01 kompatibilitas model dan Q25, CI-04 urutan fill seri dengan basis berbeda, CI-06 late fill saat cancel selektif. Matriks model lama FH-01 dan FD-01 bersifat historis. Saran FH-02 belum menjadi keputusan pemilik. PRD dan development HOLD.

30 Desember 2026 WIB · MDR-20261230-22 · DESIGN REVIEW · PRD dan development HOLD · NOT READY / DISARMED

## Putusan

Antrean keputusan pemilik FA-02 telah dijawab. Pemeriksaan teks menemukan 57 nomor Q1–Q57, 12 ID OD-Q1–12 dan amendemen OD-Q7.1. Q4b dan Q-A–E tetap berlaku sesuai amendemen. Kelengkapan nomor tidak membuktikan kelengkapan opsi historis. Desain belum layak dibekukan karena masih ada batas perilaku antaraturan yang memerlukan rekonsiliasi. Semua usulan CI di bawah bersifat PROPOSED. Tidak ada perubahan persetujuan melalui audit ini.

<mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · <mention url="https://app.notion.com/p/445fe767ef7a81a3bb63fe82260f5209">05 · Owner Decision Queue</mention> · <mention url="https://app.notion.com/p/445fe767ef7a81389990ece7c27dbca5">FA-03 · Rekonsiliasi ChatGPT × DeepSeek × Codex CLI × AG · Entry Mode ALL · HOLD</mention> · <mention url="https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673">P1 · Konsolidasi 57 temuan menjadi 41 kelompok dan urutan grill · HOLD</mention>

## Ringkasan keputusan aktif

Nomor akhir mengacu pada MDR-20261230. Baca keputusan terbaru per topik. OD-Q berbeda dari register OD-01–05 sebelumnya.

- Q1 / 09 · Account Guard internal HYBRID. PERCENT mengalikan HWM dan floor dengan rasio balance setelah/sebelum. MONEY menambahkan delta. Arus kas satu kali, batas eksternal mandiri, basis basket aktif tidak diganti.
- Q2 / 10 · Effective Risk = maksimum risiko awal terhadap SL dan stress dari equity ke SL, tambah biaya tersisa sekali. BE memakai slot. Dynamic Remaining membagi sisa risiko simbol setelah reservasi dengan slot bebas. Semua cap tetap mengikat, FIXED tidak dipecah.
- Q3 / 11 · Retry normal pra-submit maksimum satu bar Directional tercepat sejak penolakan sementara pertama. Spread normal saja langsung evaluasi. K05 dan OD-04.2 tetap berlaku untuk konfirmasi dan reversal tanpa stacking.
- Q4 / 12 · Snapshot tiap percobaan sebelum submit, VIRTUAL saat trigger. Eksekusi positif pertama menurut waktu broker mengunci basis global dari snapshot terkait. Nol fill final tidak memulai siklus.
- Q5 / 15 · Hybrid Reservation. Hitung posisi fisik dan slot tambahan yang masih dapat terisi tanpa hitung ganda. Cancel belum final tetap dicadangkan.
- Q6 / 16 · PROTECTION saat belum pasti. Kerusakan statistik saja PARTIAL. Bila bukti proteksi basket wajib terbukti hilang permanen, tutup managed terverifikasi sesuai otorisasi. Self-healing dibatasi hak awal.
- Q7 / 13 dan Q7.1 / 14 · ALL riset menjalankan tiga simulasi terpisah. ALL operasional adalah profil kombinasi yang memerlukan validasi tersendiri. Default MARKET, SINGLE, satu posisi per simbol. Profil global, cluster, simbol. Pending default VIRTUAL, fallback CANCEL.
- Q8 / 18 menggantikan 17 dan tabel lama · Continuous saja. Activation = First Lock + Trail. Floor = peak − Trail setelah aktif. Net ≤ floor memicu close. Entry saat lock tunduk AllowEntryOnLock dan NetStress > floor + buffer. Buffer tidak mengubah ambang close.
- Q9 / 19 · Hilangnya validitas membatalkan pending. Tidak ada fallback saat veto. Late fill direkonsiliasi dan dilindungi.
- Q10 / 20 · STATE default NEW SIGNAL atau RECONFIRM. CROSS/EVENT wajib event baru. Pemulihan izin atau koneksi bukan episode arah baru.
- Q11 / 21 · Setelah cooldown, streak tetap. LOSS baru pada atau di atas ambang memicu ulang sekali. WIN reset, BE mempertahankan streak. Q49.2/49.3 dan Q51 tetap gap bukti historis.
- Q12 / 22 · Account Guard seluruh akun, aksi hanya managed. AUTO/PAUSE/RESUME sesuai hak. CLOSE SYMBOL/ALL mencakup pending sesuai scope. CLOSE PROFIT/LOSS menarget posisi terkait. Emergency Stop memerlukan reset manual setelah restart sekalipun. Tidak ada Close Entire Account.

## Kontrak lintas modul yang perlu diselesaikan

P0 berarti risiko salah eksposur atau kewenangan. P1 berarti ketidakjelasan strategi atau pengukuran. Skenario berikut merupakan uji penerimaan yang diusulkan, belum dijalankan di MT5.

### CI-01 · P0 · OD-03.1 × Q7.1 × Q5

MARKET terisi sementara LIMIT dan STOP sah sudah dicadangkan. Jika konsumsi kesempatan membatalkan semua leg, MULTI\_LEG tidak berfungsi. Jika konsumsi ditunda, retry dapat menggandakan order. Usulan kunci kesempatan terhadap pemicu baru, catat fill dan batalkan sisa partial per leg. Leg saudara MULTI\_LEG hanya bertahan dalam alokasi awal selama semua gate valid. FIRST\_TRIGGER harus eksklusif atau cadangkan semua potensi fill. Uji partial, cancel terlambat dan restart di antara fill.

### CI-02 · P0 · Q2 × Q5 × Q7.1

Sisa anggaran simbol 120, tiga slot, anggaran satu sinyal 60. Tiga alokasi masing-masing 40 lolos batas simbol tetapi melampaui anggaran sinyal. Pertahankan kedua batas. Usulan alokasi tiap leg dibatasi pula oleh sisa anggaran kesempatan. Bila dibagi rata, maksimum 20 per leg sebelum batas lain. Jangan menaikkan volume minimum. Uji urutan leg dibalik dan dua simbol bersaing.

### CI-03 · P0 · Q12 × Q6 × OD-02/03

Emergency Stop → cancel → restart → fill terlambat. Kunci manual harus bertahan, menolak AUTO\_RESUME dan entry sekaligus mempertahankan kewajiban proteksi/close managed. Uji pasar tutup, target asing, klik ganda dan akun berubah. Usulan pisahkan reset kunci dari otorisasi entry. Jangan biarkan reset menghapus kewajiban belum final. Posisi eksternal dapat menjaga akun di bawah batas meski seluruh managed flat.

### CI-04 · P0 · Q4 × Q6

Dua fill pembuka dengan waktu identik tetapi snapshot 950 dan 920. Urutan pesan tidak membuktikan urutan eksekusi. Butuh bukti urutan broker yang bisa direplay. Bila ambigu, tahan entry dalam PROTECTION. Pisahkan bukti hilang permanen dari keterlambatan. Uji sumber checkpoint lama valid namun versi baru rusak. Jangan memilih nilai minimum sebagai pengganti bukti.

### CI-05 · P0 · Q9 × OD-03.3 × Q3

Spread melebar setelah pending dikirim berarti cancel. Pulihnya spread bukan retry pra-submit. Saat expiry bertepatan dengan hilangnya sinyal, veto menang. Uji nol fill final dan late fill. Usulan satu kunci fallback per kesempatan agar beberapa leg kedaluwarsa tidak menghasilkan beberapa MARKET pengganti.

### CI-06 · P0 · Q12 × Q10 × Q11

CLOSE ALL ketika BUY persisten dengan RECONFIRM. Q12 meminta sinyal baru. Usulan manual CLOSE ALL menunggu episode baru sekalipun RECONFIRM dipilih. Bedakan dari TP biasa. Untuk CLOSE PROFIT/LOSS, tentukan nasib pending saudara sebelum menyebut simbol flat. Cegah re-entry selama rekonsiliasi. Tolak aksi atas target yang berubah setelah sortir atau konfirmasi.

### CI-07 · P1 · Q3 × Q10

Saat filter dan cooldown berakhir tidak serempak, satu bar yang memenuhi kedua syarat dapat dipakai setelah waktu terakhir yang mengikat. Hindari dua kali menunggu. Uji event yang kedaluwarsa sebelum konfirmasi, dan spread saja tanpa jeda baru.

### CI-08 · P0 · Q1 × Q8 × OD-01.2

First Lock 30, Trail 100. Peak 129 belum aktif, 130 memberi 30, 200 memberi 100. Pada net 100 close. NetStress 100 dan buffer nol menolak tambahan. Deposit tidak menggeser floor basket aktif. Uji pembulatan nilai batas, rekonsiliasi biaya serta drawdown eksternal. Jangan lemahkan floor saat restart.

### CI-09 · P1 · Q7 × K39–41

Bedakan tiga trial metode tunggal dari trial strategi gabungan. Jangan menjumlah hasil tiga jalur independen sebagai hasil MULTI\_LEG. Uji isolasi ledger, fallback satu peluang dan seleksi sebelum OOS. G7 tetap tersegel.

### CI-10 · P0 · Q4b × Q12 × dashboard

Pergantian provider menginvalidasi state sinyal, tidak boleh menghilangkan ownership posisi atau latch emergency. Uji swap A→B→A, generasi campuran, semua Permission, X1 OFF, UI HIDDEN, restart dan posisi eksternal. Prioritas proteksi tetap independen dari rendering.

## Enumerasi konfigurasi

Pemeriksaan kombinatorial 7 mode × 3 kebijakan = 21 pasangan. Klasifikasi usulan, bukan pembatasan profil baru.

- 3 mode tunggal × SINGLE jelas. 6 mode tunggal dengan kebijakan lain redundan.
- 4 kombinasi × SINGLE tidak memiliki pemilih leg yang ditentukan.
- 3 kombinasi FIRST\_TRIGGER yang memuat MARKET cenderung langsung memilih MARKET. LIMIT\_STOP × FIRST\_TRIGGER perlu bukti eksklusivitas.
- 4 kombinasi MULTI\_LEG memerlukan kapasitas penuh untuk 2 atau 3 leg. Dengan default cap 1 seluruhnya tidak kompatibel.<br />Jangan menambahkan parameter untuk menyelesaikan kombinasi ambigu. Dokumentasikan pasangan legal dan tolak profil yang tidak konsisten.

## Status dan tindak lanjut

Pisahkan dahulu CI-01/02 dan CI-06 sebagai kebijakan yang mungkin mengubah transaksi. Sisanya memerlukan spesifikasi bukti atau test vector. Jangan mengulang 12 keputusan. Teks lama ALL hanya riset, STEP, restart tanpa recovery dan close seluruh akun tidak berlaku sebagai default aktif. Satu sumber status untuk UI dan jurnal, satu ledger kesempatan beserta leg, satu mekanisme reservasi, satu pengendali close. Tidak ada otorisasi baru.<br />Cakupan hanya audit dokumen dan enumerasi abstrak. Tidak ada pemeriksaan ulang Git, perubahan kode, tiket, eksekusi broker, Strategy Tester, optimasi atau pembukaan G7. RV-01–22 tetap NOT VERIFIED. Finalisasi PRD dan development tetap HOLD.

<page url="https://app.notion.com/p/445fe767ef7a81ed84aed1f7a3bfded6">
FH-01 · Final Architecture Hardening CI-01–10 · Multi-Leg Execution & Risk · HOLD
</page>
</content>
</page>
---

## 01 · Codex CLI Independent Audit

Source: https://app.notion.com/p/445fe767ef7a81eba1e7f34e8dc54e1a

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81eba1e7f34e8dc54e1a as of 2026-12-29T21:48:37.967Z:
<page url="https://app.notion.com/p/445fe767ef7a81eba1e7f34e8dc54e1a">
<ancestor-path></ancestor-path>
<properties>
{"title":"01 · Codex CLI Independent Audit"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Provenansi Eksekusi Primer Codex CLI (Read-Only)</b> · <code>codex-cli 0.180.0</code> · Model aktual: <code>gpt-6.3-astra</code> · Effort: <code>high</code> · Sandbox: <code>read-only</code> · Thread/Session ID: <code>01a2c3af-9ea7-7602-a032-b1fee2ec201e</code> · Exit Code: <code>0</code> · Durasi: <code>18m59s</code> · Token: <code>input=3,491,425 (cached=3,374,690), output=48,615, reasoning=703</code> · Raw file verbatim: <code>FA-01-CODEX-ADVERSARIAL-REVIEW.md</code> (<code>159,252</code> byte raw / <code>3,576</code> baris, SHA-256 <code>4a2e1168a86bcb9d5fa1938c9d75af8f4d5d28baad62701edfcbd9584849adc5</code>, lengkap di <code>EAX-FA02-Offline.zip</code>).

## Putusan Independen Codex CLI

- <b>FA-01 (</b><b><code>F01–F15</code></b><b>):</b> <code>13 VALID</code>, <code>2 PARTIALLY VALID</code> (<code>F02</code>, <code>F08</code>), <code>0 INVALID</code>, <code>0 DUPLICATE</code>, <code>0 SUPERSEDED</code>, <code>0 INSUFFICIENT EVIDENCE</code>, <code>0 PROTOTYPE REQUIRED</code>.
- <b>Cakupan:</b> <code>37/37</code> snapshot SHA-256 cocok; <code>57/57</code> ID CA unik; <code>41/41</code> kelompok K cocok; <code>15/15</code> F cocok; <code>OD-01..OD-05</code> & <code>MDR-20261229-17..20</code> + <code>MDR-20261230-01..08</code> diverifikasi.
- <b>Konflik historis AST Q58:</b> <code>14/36</code> vs <code>15/36</code> → <code>INSUFFICIENT_EVIDENCE</code> (skrip asli tidak tersedia di snapshot). Aritmetika key komisi duplikat (<code>213</code> vs <code>206</code>) direproduksi.
- <b>Temuan Baru Codex CLI (</b><b><code>ADV-001..ADV-015</code></b><b>):</b> 13 Critical, 2 Major (<code>ADV-009</code> & <code>ADV-014</code> Major):

| ID | Severity | Judul | Bukti / Counterexample | Status |
| --- | --- | --- | --- | --- |
| <code>ADV-001</code> | Critical | Two separate sequence guards accept torn PIN frame | 70 interleavings: 2-guard <code>17 clean + 4 torn</code>, 1-token <code>2 clean + 0 torn</code> | <code>SIMULATED_SYNTHETIC</code> |
| <code>ADV-002</code> | Critical | Strict <code>X1</code> chronology underdefined at mixed <code>s</code>/<code>ms</code> | <code>100800>100500</code> true vs truncated <code>100>100</code> false | <code>RUNTIME_VERIFICATION_REQUIRED</code> |
| <code>ADV-003</code> | Critical | One hedging order can spawn multiple physical positions | <code>60</code> unit = 1 ID atau 2 ID (<code>SL=[101,0]</code>) | <code>RUNTIME_VERIFICATION_REQUIRED</code> |
| <code>ADV-004</code> | Critical | Prior <code>A4</code> trailing reducer fails on missing SELL stop | <code>min(0,100,97)=0</code> vs filtered <code>97</code> | <code>SIMULATED_SYNTHETIC</code> |
| <code>ADV-005</code> | Critical | Fill-price adjustment can silently loosen initial hard SL | Fill <code>99</code> geser SL <code>90→89</code> (risk <code>18→20</code>); fill <code>103</code> risk <code>26</code> | <code>SIMULATED_SYNTHETIC</code> |
| <code>ADV-006</code> | Critical | Smallest <code>CycleRiskBase</code> not universally conservative | <code>H=200</code>: base <code>800→104</code>, base <code>1000→30</code> | <code>SIMULATED_SYNTHETIC</code> |
| <code>ADV-007</code> | Critical | % trailing recomputation undoes K35 cash-flow adjustment | Payout <code>-200</code>: K35 <code>700</code> vs 90% recomputed <code>720</code> (<code>+1→720.9</code>) | <code>SIMULATED_SYNTHETIC</code> |
| <code>ADV-008</code> | Critical | Balance ops include canceled-trade corrections | <code>1000→980</code>: withdrawal (<code>floor 880</code>) vs correction (<code>PnL -20, floor 900</code>) | <code>RUNTIME_VERIFICATION_REQUIRED</code> |
| <code>ADV-009</code> | Major | Historical cycle revision invalidates downstream streak | <code>[-2,0,+1,-1]</code> streak <code>1</code> → revisi <code>[-2,0,-1,-1]</code> streak <code>3</code> | <code>SIMULATED_SYNTHETIC</code> |
| <code>ADV-010</code> | Critical | Valid older A/B checkpoint can roll back newer floor | Floor <code>30</code> lama valid vs <code>330</code> baru rusak saat net <code>240</code> | <code>RUNTIME_VERIFICATION_REQUIRED</code> |
| <code>ADV-011</code> | Critical | Correct final totals hide unsafe intermediate prefixes | <code>180/360</code> permutasi negatif di prefix sebelum berakhir <code>(50,30)</code> | <code>SIMULATED_SYNTHETIC</code> |
| <code>ADV-012</code> | Critical | UI delay on shared event thread skips intermediate peaks | <code>100,200,120</code>: cepat <code>(200,True)</code>, delay <code>(120,False)</code> | <code>RUNTIME_VERIFICATION_REQUIRED</code> |
| <code>ADV-013</code> | Critical | Float rounding breaks strict lock/<code>STEP</code> & <code>2**53</code> IDs | <code>0.1+0.2>0.3==True</code>, <code>(0.3-0.1)//0.1==1.0</code>, <code>2**53==2**53+1</code> | <code>SIMULATED_SYNTHETIC</code> |
| <code>ADV-014</code> | Major | Portfolio-state contamination biases <code>K40</code> opportunities | Independen <code>[2,10]</code> vs terkontaminasi <code>[2,0]</code> | <code>SIMULATED_SYNTHETIC</code> |
| <code>ADV-015</code> | Critical | Local <code>FIRST</code>/reservation fails vs competing EA instances | Dua instans baca free <code>10</code> → approve <code>6+6=12</code> | <code>RUNTIME_VERIFICATION_REQUIRED</code> |

## Inti Rekomendasi Codex CLI (PROPOSED)

- <b><code>F02</code></b><b>:</b> Satu evaluator interval <code>[Start, min(X, WindowEnd(Start,R)))</code>. Catat <code>CROSS_ONLY</code> Case A (<code>TF_dir_fastest</code> → <code>0%</code>) vs Case B (TF lebih lambat, mis. <code>M30</code> vs <code>M5</code> → bisa bertahan <code>10:10<10:30</code>). Konfirmasi arti <code>Q9</code> <code>"TF ENTRY tercepat"</code>.
- <b><code>F08</code></b><b>:</b> Simpan bukti pre-submit per-attempt, komit sekali pada eksekusi positif pertama berdasarkan kronologi broker. Tolak anchor yang dipilih dari urutan notifikasi pertama (<code>{800:4, 1000:2}</code> vs <code>{800:6, 1000:0}</code>).
- <b><code>EntryMode ALL</code></b><b>:</b> Rekomendasikan <b>Alternative D</b> (batch WF orchestration; EA tetap <code>MARKET | LIMIT | STOP</code>).
- <b>Status:</b> <code>DESIGN AUDIT ONLY / PRD FINALIZATION HOLD / DEVELOPMENT HOLD / NOT READY / DISARMED</code>.
</content>
</page>
---

## 02 · AG Independent Verification

Source: https://app.notion.com/p/445fe767ef7a813ea915c20611bc2873

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a813ea915c20611bc2873 as of 2026-12-29T21:47:39.200Z:
<page url="https://app.notion.com/p/445fe767ef7a813ea915c20611bc2873">
<ancestor-path></ancestor-path>
<properties>
{"title":"02 · AG Independent Verification"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Verifier:</b> Antigravity (AG) · 30 Desember 2026 WIB · Basis <code>MDR-20261230-08</code> · Suite independen: <code>fa02_adversarial_suite.py</code> (<code>Python 3.14.11</code>, exit <code>0</code>, <code>35/35 PASS</code>, <code>12/12</code> invarian <code>PASS</code>). Laporan penuh: <code>FA-01-AG-INDEPENDENT-VERIFICATION.md</code>.

## 1. Verdict AG

- <b><code>FA-01</code></b><b> (</b><b><code>F01–F15</code></b><b>):</b> <code>13 CONFIRMED</code>, <code>2 PARTIALLY_CONFIRMED</code> (<code>F02</code>, <code>F08</code>), <code>0 REJECTED_WITH_EVIDENCE</code>.
- <b><code>ADV-001..ADV-015</code></b><b> (Codex):</b> Seluruh <code>10/10</code> klaim numerik direproduksi ulang dengan hasil <b>100% cocok eksak</b> (<code>ADV-001</code>: 17/4 vs 2/0; <code>ADV-004</code>: 0 vs 97; <code>ADV-005</code>: 26/20/18/20; <code>ADV-006</code>: 24/30/104/130; <code>ADV-007</code>: 700 vs 720/720.9; <code>ADV-009</code>: 1 vs 3; <code>ADV-011</code>: 180/360; <code>ADV-013</code>: True/1.0/True; <code>F02 Case B</code>: True; <code>F08</code>: \{800:4,1000:2\} vs \{800:6,1000:0\}; <code>K40 zero-PnL</code>: 3.3333/5.0/10.0).
- <b>Dokumentasi Resmi MQL5 (</b><b><code>mql5.com</code></b><b>):</b> <code>8/8 CONFIRMED</code> (<code>IndicatorCreate</code> 64 elem = nama + 63 param; <code>#property tester_indicator</code> wajib untuk string dinamis agar tidak <code>4802</code>; <code>IndicatorRelease</code> tidak jalan di Tester; <code>ORDER_FILLING_RETURN</code> wajib untuk pending; <code>OnTradeTransaction</code> antrean 1.024 tak berurutan; <code>DEAL_TYPE_BUY_CANCELED</code>/<code>SELL_CANCELED</code> + <code>BALANCE</code>/<code>CORRECTION</code>; <code>CalendarValueHistory</code> tidak tersedia native di Tester; hedging partial fill dapat memicu multi-<code>POSITION_IDENTIFIER</code>).

## 2. Empat Temuan Baru AG (<code>ADV-016..ADV-019</code>)

| ID | Severity | Judul | Root Cause & Bukti | Rekomendasi Minimal (<code>PROPOSED</code>) |
| --- | --- | --- | --- | --- |
| <code>ADV-016</code> | Major | Seqlock 25–27 buffer overengineering utk MQL5 single-thread | <code>seq_begin</code>/<code>seq_end</code> tidak menyelesaikan <code>4806</code> / <code>BarsCalculated</code> / async TF stale. | Uji kontrak ringkas + count + due-bar time + <code>BarsCalculated</code> dulu di <code>RV-04</code> sebelum seqlock. |
| <code>ADV-017</code> | Critical | Distorsi % DD ekstrem di K35 additive literal | Modal <code>$1.000</code> (10% DD, floor <code>$900</code>): deposit <code>+$9.000</code> → buffer <code>$100</code> jadi <b><code>1.0%</code></b>; withdraw <code>-$900</code> → floor <b><code>$0</code></b> (guard mati!). | Pisahkan arus kas normal dari event scaling/rebaseline (<code>OD-Q1</code>) + invarian <code>Floor > 0</code>. |
| <code>ADV-018</code> | Major | Tebing <code>MAX_AGE_BARS(2)</code> mid-bar (<code>0%</code>) & <code>#property tester_indicator</code>  • <code>X1 OFF</code> | Veto selesai <code>t_clear > origin_close</code> → <code>reconfirm_done == expiry</code> (<code>0/3</code> TF lolos; <code>N=3</code> lolos <code>3/3</code>). <code>X1.ex5</code> absen gagal resolusi Tester. | Dokumentasikan tebing <code>N=1/N=2</code> (<code>OD-Q3</code>) dan uji loading opsional <code>X1 OFF</code> di <code>RV-02</code>. |
| <code>ADV-019</code> | Critical | <code>Q28 Dynamic Remaining</code> BE budget-reuse spike | Cap <code>2%</code>, 2 slot: Pos 1 pindah BE (<code>open_sl=0%</code>, giveback <code>0.8%</code>). Jika <code>UsedSymbolRisk=0</code>, Slot 2 dapat <b><code>2.0%</code></b> (total stress <code>2.8%</code>)! | Tegaskan definisi <code>UsedSymbolRisk</code> di <code>OD-Q2</code> (jangan anggap BE = nol risiko untuk reuse budget). |

## 3. Perbedaan Nuansa AG vs Codex (Tanpa Konsensus Paksa)

1. <b><code>ADV-001</code></b><b> vs </b><b><code>ADV-016</code></b><b>:</b> Codex mendorong immutable frame/token karena torn read 4/70; AG setuju nol torn frame wajib, namun menekankan MQL5 single-thread perlu diuji <code>4806</code>/due-bar timestamp dulu sebelum kompleksitas seqlock.
2. <b><code>F08</code></b><b> Shared Provisional Anchor:</b> Codex memaparkan dua opsi netral; AG <b>secara eksplisit menolak</b> <i>shared</i> provisional anchor lintas simbol (<code>G21</code>: inflasi <b>25%</b> akibat pending A belum terisi + payout <code>-200</code> + fill B).
3. <b>K35 Scaling (</b><b><code>ADV-017</code></b><b>):</b> Menambahkan sisi kebalikan dari <code>ADV-007</code> (bahkan K35 aditif literal rusak pada scaling/penarikan besar).

## 4. Ringkasan Suite 35 Grup & 12 Invarian

- <code>G01–G35</code>: <b><code>35/35 PASS</code></b> (<code>0 FAIL</code>, <code>0 SKIPPED</code>).
- <code>INV-01..INV-12</code>: <b><code>12/12 PASS</code></b> (termasuk verifikasi alternatif: kardinalitas deklaratif vs imperatif <code>INV-02</code>, prefix check <code>INV-05</code>, 6 permutasi urutan simbol <code>INV-06</code>, invalid seed <code>INV-07</code>, tabel kebenaran 16-state <code>INV-08</code>).
- <b>Catatan:</b> Bukti simulasi model sintetis saja, <b>bukan</b> bukti runtime MQL5/broker.
</content>
</page>
---

## 03 · Cross-Reconciliation

Source: https://app.notion.com/p/445fe767ef7a81fe8966d67141ba828e

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81fe8966d67141ba828e as of 2026-12-29T21:48:38.813Z:
<page url="https://app.notion.com/p/445fe767ef7a81fe8966d67141ba828e">
<ancestor-path></ancestor-path>
<properties>
{"title":"03 · Cross-Reconciliation"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Master Cross-Reconciliation FA-02 (Codex CLI × AG)</b> · 30 Desember 2026 WIB · Basis <code>MDR-20261230-08</code> · Repo <code>main</code> @ <code>b9b732e</code> (0 perubahan) · Laporan lengkap: <code>FA-01-CROSS-RECONCILIATION.md</code>.

## 1. Verdict & Tiga Kelemahan Terbesar

<b>HOLD — FA-01 akurat pada risiko struktural (</b><b><code>13/15</code></b><b> valid penuh, </b><b><code>2/15</code></b><b> parsial), namun belum siap untuk pembekuan PRD.</b>

1. <b>Multi-posisi hedging & state eksekusi non-atomik</b> (<code>ADV-003</code>, <code>ADV-011</code>, <code>ADV-015</code>, <code>F04</code>, <code>F05</code>).
2. <b>Ambiguitas </b><b><code>CycleRiskBase</code></b><b>, distorsi cash-flow </b><b><code>K35</code></b><b> & </b><b><code>Q28</code></b><b> BE budget-reuse</b> (<code>F08</code>, <code>ADV-006</code>, <code>ADV-007</code>, <code>ADV-017</code>, <code>ADV-019</code>).
3. <b>Celah timing, packaging & runtime MT5</b> (<code>F02</code>, <code>ADV-001</code>/<code>ADV-016</code>, <code>ADV-002</code>, <code>ADV-012</code>, <code>ADV-018</code>).

## 2. Matriks Cakupan

- <code>Q1–Q57</code>: tercakup (duplikasi seri Doc Q1–Q3 dipisah).
- <code>Q58</code> (<code>Q-F1..Q-F5</code>, <code>K1–K4</code> historis), <code>P1-C01..C12</code> ≠ <code>Q58-R2-C01..C17</code>.
- <code>CA01..CA06</code>: <code>57/57</code> unik → <code>K01..K41</code>: <code>41/41</code> cocok → <code>F01..F15</code>: <code>15/15</code> terverifikasi.
- <code>OD-01..OD-05</code> + <code>MDR-20261229-17..20</code> + <code>MDR-20261230-01..08</code>: utuh, tidak diubah.
- Temuan baru gabungan: <b><code>19 ADV</code></b> (<code>15 Critical</code>, <code>4 Major</code> — <code>ADV-001..015</code> Codex, <code>ADV-016..019</code> AG).

## 3. Matriks <code>F01–F15</code>

| ID | Codex | AG | Severity | Catatan Utama |
| --- | --- | --- | --- | --- |
| <code>F01</code> | VALID | CONFIRMED | Critical | Tolak 8/27 konfigurasi tanpa Directional; kontrak & generasi PIN |
| <code>F02</code> | PARTIALLY VALID | PARTIALLY\_CONFIRMED | Critical | <code>Q9</code> TF ENTRY vs <code>K05</code> Directional; <code>CROSS_ONLY</code> Case A (<code>0%</code>) vs Case B (<code>M30</code> selamat) + <code>ADV-018</code> <code>N=2</code> |
| <code>F03</code> | VALID | CONFIRMED | Critical | Close duty sebelum entry veto; <code>OD-04.3</code> butuh <code>POSITION_TIME_MSC</code> (<code>ADV-002</code>) |
| <code>F04</code> | VALID | CONFIRMED | Critical | <code>PERSISTED</code> ambigu → <code>RECONCILING</code>, nol blind resend |
| <code>F05</code> | VALID | CONFIRMED | Critical | 360 permutasi <code>(50,30)</code>; hedging split <code>ADV-003</code> & prefix negatif <code>ADV-011</code> |
| <code>F06</code> | VALID | CONFIRMED | Critical | <code>6+6>10</code>, <code>51.840</code> sizing grid <code>0</code> selisih; <code>ADV-019</code> <code>Q28</code> BE probe |
| <code>F07</code> | VALID | CONFIRMED | Critical | <code>SELL SL=0</code> ditolak; <code>ADV-004</code> seed bug; <code>ADV-005</code> slippage drift |
| <code>F08</code> | PARTIALLY VALID | PARTIALLY\_CONFIRMED | Critical | Tolak shared provisional anchor (<code>G21</code>, inflasi 25%); <code>ADV-006</code> non-monotonic <code>STEP</code> |
| <code>F09</code> | VALID | CONFIRMED | Critical | Single-cutoff net, <code>CLOSING</code> latch, <code>1/16</code> archive barrier |
| <code>F10</code> | VALID | CONFIRMED | Critical | Recovery ceiling & external headroom <code>-50</code>; <code>ADV-007/008/010/017</code> |
| <code>F11</code> | VALID | CONFIRMED | Major | Union interval + aksi terpisah; kalender Tester tidak native |
| <code>F12</code> | VALID | CONFIRMED | Critical | <code>G7</code> single-use seal; <code>p_fp</code> 10× retry = <code>0.4013</code> |
| <code>F13</code> | VALID | CONFIRMED | Major | Global risk tetap (<code>DD=90/HR=20</code>); <code>ADV-012</code> latency UI event queue |
| <code>F14</code> | VALID | CONFIRMED | Major | Denominator per peluang (<code>LIMIT 5/1</code> vs <code>MARKET 2/2</code>); <code>ADV-014</code> |
| <code>F15</code> | VALID | CONFIRMED | Major | Ledger supersesi; teks asli <code>Q49.2/49.3</code> & <code>Q51</code> masih hilang |

## 4. Ringkasan Simplifikasi

- <b>KEEP:</b> Role <code>D/P</code> <code>E1–E3</code>, 5 slot, 3 TF/PIN, Hybrid PIN, <code>MaxAgeBars</code>, <code>ExitVeto</code>, budget retry terpisah, <code>MARKET/LIMIT/STOP</code>, <code>VIRTUAL/BROKER</code>, fallback, <code>FIXED/RISK_PERCENT</code>, Cluster Guard, <code>RiskBase</code>/<code>CycleRiskBase</code>, <code>STEP</code>/<code>CONTINUOUS</code>, <code>AllowEntryOnLock</code>/<code>LockRiskBuffer</code>, <code>AUTO_RESUME</code>/<code>PROTECTION</code>, jadwal independen, 6 view dashboard.
- <b>MERGE:</b> AND evaluator, validity evaluator, interval/retry evaluator, shared intent ledger (transisi per aksi!), sizing+feasibility validator, monotonic stop arbiter, schedule overlap merger.
- <b>DERIVE:</b> Origin tuple, <code>Dynamic Remaining</code>, scope global vs terfilter (<code>K38</code>).
- <b>SYSTEM\_MANAGED:</b> Validasi <code>≥1 DIR</code>, skema buffer (pasca-prototipe), <code>ORDER_FILLING</code> resolver, recovery ceiling, <code>K35</code> dedup, <code>K29.2</code>/<code>K29.3</code>.
- <b>DEFER:</b> Extra anti-churn (<code>Q11</code>), Alt B multi-leg, Alt C OCO, live auto-switch.
- <b>REMOVE\_CANDIDATE:</b> Logika strategi di EA, transisi tunggal universal, <code>MinFillRatio</code>, sakelar SL/TP/trail OFF, tabel 3/5-step lama, param EA <code>ResearchEntryMode=ALL</code>, sakelar <code>24/5</code> terpisah (hanya setelah bukti ekuivalensi).

## 5. Kesiapan PRD & Hal <code>NOT VERIFIED</code>

- <b>PRD Readiness:</b> <b>HOLD — NOT READY FOR FREEZE</b> (menunggu <code>OD-Q1..OD-Q6</code> + prototipe <code>RV-01..RV-18</code>).
- <b>Belum Diverifikasi:</b> Transkrip primer asli (<code>Q49.2/49.3</code>, <code>Q51</code>), skrip AST <code>14/36</code> vs <code>15/36</code>, kode produk EA (belum ada), perilaku aktual broker Afterprime-Ltd, <code>EAX-FA01-Offline.zip</code> (tidak ada di disk), edge/profitabilitas/G0–G6, dan <code>G7</code> (tersegel).
</content>
</page>
---

## 04 · Entry Mode ALL Evaluation

Source: https://app.notion.com/p/445fe767ef7a81ea90a5e2f5da05eb83

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81ea90a5e2f5da05eb83 as of 2026-12-29T21:47:39.223Z:
<page url="https://app.notion.com/p/445fe767ef7a81ea90a5e2f5da05eb83">
<ancestor-path></ancestor-path>
<properties>
{"title":"04 · Entry Mode ALL Evaluation"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>STATUS: </b><b><code>PROPOSED / NOT APPROVED</code></b> · Tidak ada perubahan EA atau parameter baru yang disetujui. Laporan penuh: <code>FA-01-ENTRY-MODE-ALL-ANALYSIS.md</code>.

## Peringatan Istilah

Hindari nama <code>MARKET_STOP_LIMIT</code> karena MT5 memiliki tipe order pending native <code>BUY_STOP_LIMIT</code>/<code>SELL_STOP_LIMIT</code>.

## Perbandingan Empat Alternatif (Ringkas 20 Kriteria)

| Alternatif | Manfaat Riset | Param EA Baru | Risiko Eksekusi & Eksposur | Kesesuaian <code>1 pos/simbol</code> | Kompleksitas & Race | Rekomendasi |
| --- | --- | --- | --- | --- | --- | --- |
| <b>A. Research-only </b><b><code>ALL</code></b> | Tinggi | +1 selector riset | Nol (offline) | Sesuai | Sedang | Dapat diterima hanya jika murni shorthand manifest |
| <b>B. Multi-Leg Simultaneous</b> | Rendah (strategi beda!) | Tinggi | Sangat tinggi (3× eksposur / gagal <code>min_lot</code>) | <b>Melanggar</b> | Sangat tinggi | <b>TOLAK</b> untuk riset perbandingan |
| <b>C. First-Fill-Wins / OCO</b> | Rendah (hanya uji OCO) | Tinggi | Tinggi (<code>MARKET</code> dominan + double-fill race) | Tidak terjamin | Tinggi (MT5 tanpa OCO native) | <b>TUNDA</b> sebagai hipotesis strategi terpisah |
| <b>D. Batch WF Orchestration</b> | <b>Tinggi</b> | <b>0</b> | <b>Nol</b> | <b>Sesuai penuh</b> | <b>Rendah</b> | <b>DIREKOMENDASIKAN</b> |

## Bukti Counterexample Sintetis (<code>G31–G33</code> AG & <code>T30–T32</code> Codex)

- <b>Alt B (</b><b><code>G31</code></b><b>):</b> Tanpa split → <code>3%</code> eksposur (3× cap). Split <code>1/3</code> pada akun <code>$1.000</code> (<code>min_lot</code> risk <code>$6</code>) → <code>$3.33 < $6</code>, <b>semua 3 leg ditolak</b>.
- <b>Alt C (</b><b><code>G32</code></b><b>):</b> <code>MARKET</code> sinkron di <code>t=0</code> membuat <code>LIMIT/STOP</code> degeneratif. Pada latensi cancel <code>10</code>: waktu <code>[0,50,60]→1</code> fill, <code>[0,5,9]→3</code> fill, <code>[30,31,70]→2</code> fill.
- <b>WF Leakage (</b><b><code>G33</code></b><b>):</b> 500 simulasi pure-noise (<code>edge=0.0</code>, 3 mode): pilih terbaik di OOS = <b><code>+0.0800</code></b> (palsu!) vs pilih IS saja lalu evaluasi OOS = <b><code>+0.0002</code></b>. Deterministik Codex: Train <code>[3,2,1]</code>, OOS <code>[-4,1,5]</code> → jujur <code>-4</code> vs curang <code>+5</code>.
- <b>Zero-PnL Fill Denominator:</b> <code>PnL=[0,10,0]</code>, <code>fill=[1,1,0]</code> → per peluang <code>3.3333</code>, per fill benar <code>5.0</code>, salah (<code>non-zero</code>) <code>10.0</code>.

## Protokol Walk-Forward Wajib (Jika Alt D Disetujui)

1. <code>opportunity_id</code> eksogen dibentuk <b>sebelum</b> cabang <code>MARKET</code>/<code>LIMIT</code>/<code>STOP</code> (<code>ADV-014</code>).
2. Simulasi portofolio terisolasi per metode (jangan jumlahkan PnL 3 run; 1 fallback tetap 1 peluang).
3. Catat seluruh 3 trial pada registry untuk <code>DSR</code>/<code>PBO</code>.
4. Seleksi hanya memakai jendela sebelum OOS (purge + embargo).
5. Laporkan expectancy <b>per seluruh peluang</b> (utama) + per fill, fill rate, biaya, slippage & drawdown.
6. Tidak ada pergantian metode live otomatis.

<b>Rekomendasi Final:</b> <b>Alternative D</b> — EA tetap <code>EntryMode = MARKET | LIMIT | STOP</code> (default <code>MARKET</code>), tanpa parameter <code>ResearchEntryMode</code> terpisah.
</content>
</page>
---

## 06 · Evidence Manifest

Source: https://app.notion.com/p/445fe767ef7a818abb26de2f5407d5f6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a818abb26de2f5407d5f6 as of 2026-12-29T21:48:57.067Z:
<page url="https://app.notion.com/p/445fe767ef7a818abb26de2f5407d5f6">
<ancestor-path></ancestor-path>
<properties>
{"title":"06 · Evidence Manifest"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Evidence Manifest Forensik — FA-02</b> · Generated <code>2026-12-30T04:45+07:00</code> WIB (<code>FA-01-EVIDENCE-MANIFEST.md</code>, SHA-256 <code>15e1cf51173557252dd43672eb5735f872e47092847fe4a493572364c0357376</code>).

## 1. Repository & Snapshot

- <b>Repo:</b> <code>C:\EAX\eax-adaptive-mt5</code> (<code>main</code> @ <code>b9b732e1dc538230f6ce2c4d8225dc80712c6b5f</code>).
- <b>Working Tree Sebelum & Sesudah:</b> Bersih (<code>## main...origin/main</code>, 0 perubahan).
- <b>Offline Fallback </b><b><code>EAX-FA01-Offline.zip</code></b><b>:</b> <code>NOT_PRESENT_ON_DISK</code> — snapshot Notion MCP langsung digunakan.
- <b>Snapshot:</b> <code>29</code> halaman Notion + <code>8</code> file repo = <code>37/37</code> file (<code>SOURCE_MANIFEST.json</code> SHA-256 <code>f7ebe749903fc973af44239cb4d13b6979949aed3c2777deb2bae1c8f5da3d95</code>).

## 2. Codex CLI & Python

- <b>Codex CLI:</b> <code>codex-cli 0.180.0</code> · Model: <code>gpt-6.3-astra</code> · Effort: <code>high</code> · Sandbox: <code>read-only</code> · Thread: <code>01a2c3af-9ea7-7602-a032-b1fee2ec201e</code> · Exit <code>0</code> · Durasi <code>18m59s</code> · Token <code>in=3,491,425 / out=48,615 / reason=703</code>.
- <b>Raw Output Codex:</b> <code>codex_raw_output.md</code> (<code>159,252</code> byte, SHA-256 <code>4a2e1168a86bcb9d5fa1938c9d75af8f4d5d28baad62701edfcbd9584849adc5</code>).
- <b>Python:</b> <code>Python 3.14.11</code> · <code>fa02_adversarial_suite.py</code> (<code>exit 0</code>) · Grup: <b><code>35/35 PASS</code></b> (<code>0 FAIL</code>, <code>0 SKIPPED</code>) · Invarian: <b><code>12/12 PASS</code></b>.
- <b>Paket Offline:</b> <code>EAX-FA02-Offline.zip</code> (<code>120,174</code> byte, <code>11</code> file, SHA-256 <code>5b8fbeea8dbf10d839344a090e0e158316af2598a141a627b394aec8788d54f4</code>, <b>secret scan: </b><b><code>0</code></b><b> hit</b>).

## 3. Batasan Bukti

- Simulasi Python = bukti model sintetis <b>saja</b>.
- Zero kode produksi, zero Strategy Tester, zero order, zero perubahan repo, zero <code>G7</code> unseal.
</content>
</page>
---

## 07 · Runtime Verification Backlog

Source: https://app.notion.com/p/445fe767ef7a8135bcf2df89d3f9e255

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8135bcf2df89d3f9e255 as of 2026-12-29T21:47:39.244Z:
<page url="https://app.notion.com/p/445fe767ef7a8135bcf2df89d3f9e255">
<ancestor-path></ancestor-path>
<properties>
{"title":"07 · Runtime Verification Backlog"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>STATUS: </b><b><code>ALL 22 ITEMS NOT RUN / NOT VERIFIED</code></b> · Memerlukan otorisasi eksplisit pemilik sebelum menjalankan prototipe MetaEditor, Strategy Tester, atau diagnostik broker demo.

| ID | Area Uji | Kriteria Kelulusan Falsifiable |
| --- | --- | --- |
| <code>RV-01</code> | Packaging provider | Biner EA tetap identik melewati swap <code>A→B→A</code> pada agen tester dingin & hangat |
| <code>RV-02</code> | Dependensi opsional | <code>X1/R1 OFF</code> tanpa file <code>.ex5</code> opsional lulus sesuai kontrak (<code>ADV-018</code>) |
| <code>RV-03</code> | Loader generik | Param dinamis, dependensi bertingkat, <code>IndicatorCreate</code> ≤63 param tanpa recompile EA |
| <code>RV-04</code> | Konsistensi frame PIN | Nol frame torn, stale, lintas generasi, atau <code>4806</code> lolos (<code>ADV-001</code> / <code>ADV-016</code>) |
| <code>RV-05</code> | Integritas bar sumber | Replay closed-bar kausal cocok & mendeteksi due-bar hilang |
| <code>RV-06</code> | Resolusi waktu <code>X1</code> | Kronologi <code>POSITION_TIME_MSC</code> vs konfirmasi terverifikasi di presisi broker (<code>ADV-002</code>) |
| <code>RV-07</code> | Fragmentasi hedging | Semua <code>POSITION_IDENTIFIER</code> dari partial fill terlindungi & dihitung (<code>ADV-003</code>) |
| <code>RV-08</code> | Kompatibilitas request | <code>MARKET/LIMIT/STOP</code> & <code>ORDER_FILLING_RETURN</code> pending tervalidasi per simbol |
| <code>RV-09</code> | Recovery crash | Crash di tiap batas persist/submit/ack/fill → nol blind resend |
| <code>RV-10</code> | Disorder notifikasi | Invarian aman di setiap <b>prefix</b>  • antrean 1.024 + update/delete deal (<code>ADV-011</code>) |
| <code>RV-11</code> | Margin & sizing | <code>OrderCalcProfit</code>/<code>OrderCalcMargin</code>/<code>ACCOUNT_MARGIN_SO_MODE</code> sesuai broker |
| <code>RV-12</code> | Repair proteksi | SL/TP hilang, freeze, reject & respons modify basi tidak melonggarkan stop |
| <code>RV-13</code> | Siklus basket | Nol anchor/arsip ganda lintas zero-fill, competing symbol, partial & restart |
| <code>RV-14</code> | Recovery akun | Slot korup, revokasi otoritas & anchor parsial tetap terkunci (<code>ADV-010</code>) |
| <code>RV-15</code> | Klasifikasi arus kas | <code>DEAL_TYPE_BALANCE</code>/<code>CORRECTION</code>/<code>CANCELED</code> terpisah akurat (<code>ADV-008</code>) |
| <code>RV-16</code> | Jadwal & kalender | DST, libur, kalender Tester cache & tumpang tindih veto sesuai aksi |
| <code>RV-17</code> | Performa UI | Keputusan identik <code>FULL</code> vs <code>HIDDEN</code> di bawah beban render terukur (<code>ADV-012</code>) |
| <code>RV-18</code> | Multi-instans | Peluncuran ganda & takeover tidak menciptakan dua writer (<code>ADV-015</code>) |
| <code>RV-19</code> | Analitik | Fixture historis cocok <code>K29.2</code> Hybrid & <code>K29.3</code> <code>PARTIAL</code> |
| <code>RV-20</code> | Paritas riset | Lintasan Python vs native MQL5 cocok dalam toleransi beku |
| <code>RV-21</code> | Trial registry | Semua seleksi & kegagalan tercatat lengkap |
| <code>RV-22</code> | Kontrol akses <code>G7</code> | Nol akses pra-freeze & nol penggunaan ulang data <code>G7</code> |
</content>
</page>
---

## FA-03 · Rekonsiliasi ChatGPT × DeepSeek × Codex CLI × AG · Entry Mode ALL · HOLD

Source: https://app.notion.com/p/445fe767ef7a81389990ece7c27dbca5

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81389990ece7c27dbca5 as of 2026-12-29T22:07:01.440Z:
<page url="https://app.notion.com/p/445fe767ef7a81389990ece7c27dbca5">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a8197a9e6e7d5ef44c39f" title="FA-02 — Independent Adversarial Review · Codex CLI × AG — HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-4-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-5-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FA-03 · Rekonsiliasi ChatGPT × DeepSeek × Codex CLI × AG · Entry Mode ALL · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
PROPOSED · Keputusan baru, finalisasi PRD dan development HOLD · NOT READY / DISARMED · G7 tetap tersegel.

## Lingkup dan kekuatan bukti

<mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> sampai MDR-20261230-08. <mention url="https://app.notion.com/p/445fe767ef7a8139873ac843a1f317a7">FA-01 · Final Architecture Cross-Audit · MDR-20261230-08 · HOLD</mention>, DELTA-FA01-REVIEW DeepSeek yang disampaikan Ey (offline, checksum tidak diverifikasi), <mention url="https://app.notion.com/p/445fe767ef7a8197a9e6e7d5ef44c39f">FA-02 — Independent Adversarial Review · Codex CLI × AG — HOLD</mention> dan tujuh halaman di bawahnya.

- <mention url="https://app.notion.com/p/445fe767ef7a81eba1e7f34e8dc54e1a">01 · Codex CLI Independent Audit</mention>
- <mention url="https://app.notion.com/p/445fe767ef7a813ea915c20611bc2873">02 · AG Independent Verification</mention>
- <mention url="https://app.notion.com/p/445fe767ef7a81fe8966d67141ba828e">03 · Cross-Reconciliation</mention>
- <mention url="https://app.notion.com/p/445fe767ef7a81ea90a5e2f5da05eb83">04 · Entry Mode ALL Evaluation</mention>
- <mention url="https://app.notion.com/p/445fe767ef7a81a3bb63fe82260f5209">05 · Owner Decision Queue</mention>
- <mention url="https://app.notion.com/p/445fe767ef7a818abb26de2f5407d5f6">06 · Evidence Manifest</mention>
- <mention url="https://app.notion.com/p/445fe767ef7a8135bcf2df89d3f9e255">07 · Runtime Verification Backlog</mention>

Codex dan AG melaporkan 13 valid, 2 parsial F02/F08, nol ditolak. Mereka menilai risiko desain. DeepSeek terutama menilai apakah kebijakan sudah ada. Kebijakan tertulis belum membuktikan perilaku program. DeepSeek tidak mengevaluasi proposal ALL. Tidak ada voting empat suara. AG membaca hasil Codex sebelum reproduksi.<br />Manifest dan jurnal FA-02 melaporkan Codex CLI 0.180.0 exit 0, repo b9b732e bersih, 37/37 snapshot, AG 10/10 reproduksi numerik, 35/35 kelompok sintetis dan 12/12 invariant lulus. Ini ringkasan Notion. Sesi ini tidak menjalankan ulang CLI, Python AG, Git, MT5, broker, G0–G7 atau memeriksa ZIP FA-02. RV-01–22 belum dijalankan. Simulasi yang mendeteksi kegagalan dengan benar dapat berstatus PASS.

## Matriks rekonsiliasi

Setiap baris memuat risiko FA-01, posisi DeepSeek, delta Codex/AG dan tindak lanjut ChatGPT. Nomor ADV-001–015 dari Codex, ADV-016–019 dari AG. FA-02 memberi label 15 Critical dan 4 Major. Ini 19 laporan tambahan dengan akar masalah yang bertumpang tindih.

- F01 · PIN. DeepSeek meminta klarifikasi semua Permission. Q12 sudah melarang izin menciptakan arah. Blokir entry tanpa Directional, pertahankan monitoring dan proteksi. ADV-001 menunjukkan frame campuran pada model, ADV-016 mempertanyakan biaya seqlock. Uji integritas snapshot dan freshness secara terpisah di RV-04. Jumlah buffer belum dipilih. Pisahkan isu packaging ADV-018 ke RV-02.
- F02 · Parsial. DeepSeek benar memisahkan retry normal dari reverse. Codex menunjukkan CROSS lambat dapat bertahan, AG menunjukkan batas N=2. Usulan satu evaluator interval dengan alasan berbeda. K05 dan OD-04.2 tetap. Untuk Q9 usulkan TF Directional tercepat mulai dari kelayakan percobaan normal pertama, tanpa menumpuk jendela. Uji expiry eksklusif dan batas bar sumber. Definisi Q9 tetap OPEN.
- F03 · DeepSeek menerima prioritas close. ADV-002 menambah ketidakpastian resolusi waktu. Dua waktu 100500 dan 100800 ms berbeda tetapi sama setelah dipotong ke detik. Jika urutan tidak terbukti jangan aktifkan X1 atas posisi itu. Proteksi tetap berjalan.
- F04 · DeepSeek menerima kunci sebelum submit. ADV-011/015 memperluas cakupan ke setiap transisi dan instans pesaing. Validasi hak satu penulis untuk akun yang sama pada restart bersamaan. State lokal saja tidak menjamin eksklusivitas.
- F05 · DeepSeek mendukung reservasi sampai final. ADV-003/011 membutuhkan verifikasi fragmentasi fisik broker. Pantau satu intent ekonomi dan setiap posisi fisik. Setiap fill positif dilindungi, sisa belum final dicadangkan. Jangan menyimpulkan jumlah posisi broker dari simulasi.
- F06 · DeepSeek meminta definisi FIRST. ADV-015/019. Urutkan waktu eligible, prioritas, kunci stabil. Jika cap 2% dan stress BE 0,8% dalam basis sama, tersisa maksimal 1,2% sebelum batas lain. Definisikan biaya tersisa sekali. Jangan ubah pembagian Dynamic Remaining.
- F07 · DeepSeek menerima proteksi monoton. ADV-004/005/013. Buang SL nol sebelum memilih stop SELL. Bedakan stop terverifikasi dan target hasil perhitungan ulang. Uji risiko harga fill aktual dan larang pelonggaran senyap. Gunakan satuan diskret dan identitas eksak.
- F08 · Parsial. DeepSeek menerima snapshot provisional lalu komit pada fill pertama. Codex menyimpan bukti per percobaan menurut kronologi broker. AG menolak shared anchor dan antrean OD-Q4 mengutamakan pre-fill jika terlihat. Waktu mengambil nilai dan waktu mengunci nilai berbeda. Lihat uji pembeda di bawah.
- F09 · DeepSeek mengoreksi siklus yang sama. ADV-009 menambah kebutuhan menghitung ulang streak berikutnya dari siklus terdampak. Rekonstruksi counter dan cooldown secara deterministik tanpa memutar ulang order lama. ADV-011 mengharuskan pemeriksaan setiap prefix.
- F10 · DeepSeek menerima recovery. ADV-006/007/008/010/017 menunjukkan checksum valid belum membuktikan checkpoint terbaru. Pisahkan koreksi broker dari cash flow. Pertahankan K35 aditif. Perubahan basis persen setelah scaling perlu keputusan. Floor eksternal tetap independen.
- F11 · Semua menerima gabungan veto dan aksi terpisah. Jangan mulai K05 saat masih ada veto lain. Buktikan kesetaraan sesi dan aksi akhir sebelum menghapus opsi 24/5. Uji kalender kosong valid vs feed rusak.
- F12 · Semua mempertahankan G7 sekali. Catat seluruh percobaan termasuk mode gagal. Tidak boleh mengganti kandidat setelah membuka holdout yang sama.
- F13 · DeepSeek menerima scope hybrid. ADV-012 menunjukkan render dapat memengaruhi sampel peak dalam simulasi. Ukur keterlambatan dan bandingkan urutan keputusan FULL/HIDDEN pada input sama. Jangan merekonstruksi peak tak teramati sebagai fakta.
- F14 · DeepSeek menerima ID sebelum cabang. ADV-014 membuktikan jalur portofolio yang dibagi merusak pembandingan. Lihat usulan ALL.
- F15 · DeepSeek dan FA-02 sepakat soal bukti hilang. Pulihkan teks Q49.2/49.3, Q51 dan skrip AST Q58 jika tersedia. Jangan menebak arti huruf atau menaikkan status proposal.

## Uji pembeda dan pemeriksaan aritmetika

Hitung ulang terbatas di JavaScript dalam sesi ini, tanpa data pasar.

- F02 · origin 10.00, veto selesai 10.01, M5 selesai konfirmasi 10.10. Untuk asumsi expiry eksklusif origin + N bar M5, N=1/2/3 menghasilkan gagal/gagal/lolos waktu. Ini bukan peluang keberhasilan empiris. Jangan otomatis memperpanjang N.
- F08 · A dipasang saat basis 1000, B saat 950, B terisi pertama dengan basis sebelum fill 920, laporan A datang dulu. Anchor bersama 1000, per-attempt B 950, pre-fill B 920. Pada 10%, nominal 100/95/92. Usulan komit satu kali menurut urutan eksekusi terbukti. Jangan mengandalkan urutan notifikasi atau memilih minimum secara otomatis karena STEP tidak monoton terhadap basis. Jika pre-fill tidak teramati jangan mengganti definisi diam-diam. Nol fill final membuang kandidat anchor bila tidak ada kewajiban lain.
- ADV-007/017 · HWM 1000 floor 900, payout 200 memberi 700 secara aditif vs 720 bila dihitung ulang 90% dari 800. Deposit 9000 mempertahankan jarak nominal 100, kini 1%. Perbedaan ini konsekuensi basis nominal. Belum membuktikan K35 salah. Pisahkan scaling eksplisit dari arus kas biasa.
- ADV-009 · Urutan −2,0,+1,−1 menghasilkan streak 1. Revisi +1 menjadi −1 menghasilkan 3. Nol mempertahankan streak.
- ADV-013 · JavaScript menghasilkan 0.1+0.2 > 0.3 dan floor((0.3−0.1)/0.1)=1. Dua bilangan 2\^53 dan 2\^53+1 bertabrakan setelah konversi ke floating point. Keduanya berbeda sebagai integer eksak. Uji batas dengan unit yang ditentukan sebelum perbandingan.
- OCO · Waktu 0,5,9 semuanya mendahului cancel efektif 10 dalam contoh. Tidak ada jaminan satu fill dari permintaan cancel.

## Entry Mode ALL · OD-Q7 OPEN

Tujuan Ey ialah satu kali menjalankan riset WF. ChatGPT mengutamakan D, Codex dan AG merekomendasikan D. DeepSeek hanya mendukung prinsip K40.

- A · Parameter riset ALL dapat menjadi pintasan antarmuka bila diperlukan. Hindari dua konfigurasi yang bisa berbeda.
- B · Tiga kaki ekonomi merupakan strategi baru. Tanpa split bisa memakai tiga anggaran. Split dapat gagal minimum lot. Di luar kebutuhan batch.
- C · OCO berisiko fill ganda dan MARKET dapat mendominasi. Bukan pengganti tiga eksperimen independen.
- D · Rekomendasi PROPOSED. Satu manifest berisi daftar MARKET, LIMIT, STOP. Ekspansi ke tiga trial per konfigurasi yang sebanding. Jangan menambah enum ALL ke Dashboard, jangan kirim tiga order. MARKET tetap default. Dukungan STOP operasional perlu bukti spesifikasi tersendiri.
- Gunakan satu opportunity\_id sebelum cabang. Simulasikan ledger, posisi, margin, cooldown, basket dan cap secara terpisah. Ukur hasil per opportunity dan per transaksi, non-fill, partial, biaya dan fallback satu kali. Laporkan pula perbedaan peluang yang tidak bisa dieksekusi karena portofolio masing-masing.
- Seleksi hanya di data sebelum OOS setiap fold. Log seluruh variasi dan biaya. Jika pemilihan mode berubah per fold, evaluasi kebijakan pemilih itu secara terpisah dari strategi mode tetap. Jangan memasang mode otomatis. Bekukan satu kandidat sebelum G7.

## Disposisi 12 pertanyaan FA-02 · tanpa persetujuan baru

1. Keputusan material untuk ditinjau lebih dulu · OD-Q1 batas scaling dan update persen berikutnya, Q2 definisi stress BE, Q3 clock dan awal retry, Q4 anchor dan bukti hilang, Q7 batch ALL.
2. Siapkan bukti dulu · Q5 batas posisi fisik vs ekonomi, Q6 checkpoint yang tidak bisa dipulihkan. Pertahankan fallback PROTECTION dan batas otorisasi. Jangan membuat kewajiban re-arm manual baru.
3. Uji kontrak sebelum menambah opsi · Q8 kontinuitas floor saat aktivasi, Q9 batal saat sinyal mati dan rekonsiliasi late fill, Q10 episode baru setelah flat. Eskalasi jika hasil trading berubah.
4. Q11 cari bukti primer. Q12 pertahankan kendali managed-only dalam lingkup V1. Tidak ada perluasan wewenang.<br />Prioritas bukti berikutnya jika kelak diizinkan ialah konsistensi frame, pemulihan intent dan floor, fragmentasi fill, konsistensi risiko serta isolasi portofolio. Tidak ada tiket atau perubahan MDR melalui laporan ini.

## Indeks tambahan untuk pencarian ID

- ADV-005 → F07 · perubahan SL setelah harga fill berbeda.
- ADV-008 → F10 · pembatalan dan koreksi transaksi bukan otomatis penarikan.
- ADV-010 → F10 · checkpoint lama valid bisa menurunkan floor terpulihkan.
- ADV-017 → F10 · perubahan persentase headroom setelah arus kas besar.
- ADV-019 → F06 · stress tersisa setelah BE.
</content>
</page>
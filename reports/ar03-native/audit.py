"""Offline deterministic audit, run from ar03-native. Never launches MT5 or changes policy."""
import json
import re
import runpy
import sys
import zlib
from collections import Counter
from pathlib import Path
from hashlib import sha256

ROOT=Path(__file__).resolve().parent
PREV=ROOT.parent/'ar03-delta'
V=runpy.run_path(str(PREV/'delta.py'))
CASES=json.loads((ROOT/'cases.json').read_bytes())
GOOD={'22','23','26','28','29','31','32','33','34'}
ZERO={'01','03','09','13','14','15','18','19','20','21','41','42','43','44','45','46'}
def digest(file):
    return sha256(file.read_bytes()).hexdigest()
def read(folder,filename):
    f=folder/filename
    return f.read_bytes() if f.exists() else b''
def require(condition,msg):
    if not condition: raise ValueError(msg)
def decode(line):
    require(line.endswith(b'\n') and len(line)<=768 and line.startswith(b'@A0V2|'),'truncated')
    body=line[6:-14]
    require(V['AG']['frame_v2'](body.decode('ascii')).encode()==line,'frame')
    items=[x.split('=') for x in body.decode('ascii').split('|')]
    require(len(dict(items))==len(items),'duplicate')
    return dict(items)
def bound(row,v,role):
    require(row['ROLE']==role and row['RUN']==v['run'] and row['EPOCH']==str(v['epoch']),'binding')

def clock(n,v,raw):
    lines=raw.splitlines(True)
    if not lines:
        require(n.startswith('4') or n=='12','missing samples')
        return 0
    summary=decode(lines.pop())
    bound(summary,v,'R')
    chain=zlib.crc32(b''.join(x[6:-14]+b'\n' for x in lines))
    require(summary['TYPE']=='STEP_SUMMARY' and summary['CERT_QUANT_US']=='UNBOUNDED'
        and int(summary['BRK_COUNT'])*8==int(summary['RAW_SPACED_COUNT'])==len(lines)
        and summary['MASTER_CRC']==f'{chain:08X}', 'step summary')
    last_a=last_l=0
    for i,line in enumerate(lines):
        step=decode(line)
        bound(step,v,'R')
        require((step['TYPE'],int(step['BRK_ID']),int(step['I']))==('STEP',i//8+1,i%8),'step order')
        b,l,a=[int(step[k]) for k in ('B','L','A')]
        require(last_a<=b<=a and l>last_l,'R steps')
        if i==0: origin=b*1000-l
        jump=abs(b*1000-l-origin)>5000000
        require(jump==(n=='07' and i==15),'R clock discontinuity')
        last_a,last_l=a,l
    return len(lines)

def binding(path,v,role):
    src=path.read_text()
    for name,value in [('RUN_ID','"'+v['run']+'"'),('EPOCH_ID',str(v['epoch']))]:
        require(f'#define {role}_{name} {value}' in src.splitlines(),'binding '+name)
    require(v['run']+'_start.frm' in src,'gate file')

def audit(n,v):
    f=ROOT/'runs'/n
    raw,master,trace,gate,steps=[read(f,file+'.frm') for file in ['ref','master','subject','start','clock_samples']]
    sampled=clock(n,v,steps)
    if 'R' in v:
        binding(f/'R_binding.mqh',v,'R')
        if v['r_custody']=='AG':
            path,key=('custody/ag_ref_delta_r2_attestation.json','compiled_run_bound_builds') if int(n)<=22 else ('followup/ag_ref_delta_r2_followup_attestation.json','compiled_followup_builds')
            item=json.loads((ROOT/path).read_bytes())[key][v['scenario']]
            require(item['ex5_sha256']==v['r_pin'] and digest(f/'R_binding.mqh')==item['r_binding_sha256'],'R pins')
            if 'S' in v: require(digest(f/'S_binding.mqh')==item['s_binding_sha256'],'AG S pin')
    if n=='12':
        negatives=list(f.glob('neg*.frm'))
        require(len(negatives)==3,'negative files')
        for neg in negatives:
            try: V['AG']['validate_v2_stream'](neg.read_bytes().decode().splitlines(True),V['SCHEMA'])
            except ValueError: continue
            raise AssertionError('negative accepted')
        return {'native_R_negative_files':3}
    src=PREV/'SubjectDelta.mq5' if n=='01' else ROOT/('first_fix.mq5' if int(n)<22 else 'SubjectDelta.mq5')
    require(digest(src)==v['s_source'] and 'Result: 0 errors, 0 warnings,' in (f/'S.compile.txt').read_text(),'S build')
    binding(f/'S_binding.mqh',v,'S')
    if n=='45':
        require(not gate and not trace and raw==read(ROOT/'runs/01','ref.frm'),'preexisting')
        return dict(preexisting=True,D=0)
    require(gate and trace and raw,'missing')
    marker=decode(gate)
    bound(marker,v,'S')
    require(marker['TYPE']=='GATE','startup')
    if n in GOOD:
        mode={'26':'split','32':'split','28':'missed','33':'missed'}.get(n,'normal')
        V['compare'](raw,master,trace,v['run'],v['epoch'],'EXACT_3CD2B4B4',mode)
    if n=='03': V['stop_evidence'](raw,v['run'],v['epoch'],'EXACT_3CD2B4B4')
    if n=='04': require(raw.startswith(master) and not raw.endswith(b'\n') and b'TYPE=SEAL' not in raw,'partial stop')
    if n in ('06','08','09','10','11','35'):
        require(b'TYPE=SEAL' not in raw or not raw.endswith(b'\n'),'failed publication')
    if n in ('08','09','10','11','35'): require(raw!=master,'first/second destination')
    if n=='07': require(b'REASON=CLOCK_INVALID' in raw and b'CLOCK_OK=0' in raw,'clock fault')
    if n in ('41','42'):require(raw==read(ROOT/'runs/01','ref.frm'),'prior')
    if n=='46':require(int(decode(raw)['START_HOST_MS'])<int(marker['HOST']),'prestart')
    if n=='47':require(raw.endswith(b'\n!') and b'TYPE=SEAL' in raw,'trailing')
    lines=trace.splitlines(True)
    if n=='14':
        short=lines.pop()
        require(len(short)==68 and short.startswith(b'@A0V2|TYPE=E|') and not short.endswith(b'\n'),'short E')
    events=[decode(x) for x in lines]
    types=Counter(row['TYPE'] for row in events)
    require(types['GATE']==types['START']==1 and types['STEP']==8 and lines[9]==gate,'trace header')
    require(types['END']==int(n in GOOD) and types['READ']-types['POLL'] in (0,1),'trace end')
    require(types['D']==types['COMMIT']==types['E']-int(n in ('18','19')),'D admission')
    if n in ZERO: require(types['D']==0,'D on failure')
    if n in ('47','36','17','16','02'):require(types['D']==10,'full prefix')
    if n=='04':require(types['D']==1,'partial admitted')
    source=read(ROOT/'runs/01','ref.frm')[:110] if n in ('43','44') else raw
    if n=='43': require(raw==b'!'+source[1:],'prefix fault')
    if n=='44': require(raw==source[:75],'shrink')
    pos=reads=frames=parts=last=last_l=done=0
    pending=False
    require(events[0]['COMMON_ISO']=='EXACT_3CD2B4B4' and
            [x.get('I') for x in events[1:9]]==[str(i) for i in range(8)],'S samples')
    for idx,row in enumerate(events):
        bound(row,v,'S')
        kind=row['TYPE']
        host=int(row.get('HOST',row.get('B',0)))
        require(host>=last and row.get('ELIGIBLE','0')=='0','order')
        last=int(row.get('A',host))
        require(last>=host,'bracket')
        if kind in ('E','COMMIT','D','STEP'):
            loc=int(row.get('LOCAL',row.get('L',0)))
            require(loc>last_l,'local time')
            last_l=loc
        if kind=='READ':
            require(not pending,'READ before POLL')
            pending=True
            reads+=1
            end=int(row['BYTES'])
            require(pos<=end<=len(source) and int(row['N'])==reads,'cursor')
            pos=end
            prefix=source[:pos]
            require(row['PREFIX']==f'{zlib.crc32(prefix):08X}','observed prefix')
            frames=prefix.count(b'\n')
            tail=len(prefix.split(b'\n')[-1])
            parts+=int(tail>0)
        elif kind=='POLL':
            require(pending,'POLL without READ')
            pending=False
            require([int(row[k]) for k in ('N','FRAMES','TAIL')]==[reads,frames,tail],'poll')
        elif kind in ('E','COMMIT','D'):
            require(pending,'event outside READ')
            seq=int(row['SEQ'])
            require(seq==done+1 and seq<=prefix.count(b'|TYPE=REF|'),'receipt sequence')
            if kind=='COMMIT': require(events[idx-1]['TYPE']=='E','commit')
            if kind=='D':
                require(events[idx-1]['TYPE']=='COMMIT','D before commit')
                done+=1
    require(pending==(n in '02 03 05 07 13 14 15 16 17 18 19 20 21 41 42 46 47'.split()),'aborted READ')
    if n in ('42','43','44','04','26','32'):require(parts>0,'partial not seen')
    return dict(reads=reads,polls=types['POLL'],last_read_frames=frames,partial_reads=parts,
                E=types['E'],commit=types['COMMIT'],D=done,sealed=types['END'],R_spaced=sampled,
                transfer=len(raw),master=len(master),equal=raw==master)

def validate():
    import tempfile
    from collections import Counter
    runpy.run_path(str(ROOT/'seal_test.py'))['verify'](ROOT/'SubjectDelta.mq5')
    host=json.loads((ROOT/'host.json').read_bytes())
    rawlogs={role:(ROOT/(role+'_native.txt')).read_text() for role in 'SR'}
    prior=ROOT.parent/'ar03-p01'
    pins=json.loads((prior/'host.json').read_bytes())
    require({'S_terminal','R_terminal'} <= set(host),'host')
    for label,name in [('ReplayWhole','green_P01Subject'),('ReplaySplit','P01Subject')]:
        require(host[label]==pins['builds'][name]['ex5']['sha256'],'v1 binary')
    for probe,outcome in [('SnapshotProbe2','0'),('SnapshotProbe3','1')]:
        logs=[x.split('S_DIAG|')[1] for x in rawlogs['S'].splitlines() if probe+'\tS_DIAG|' in x]
        require(logs[0].startswith('whole ok='+outcome+' len=8034') and
                logs[1:3]==['valid_prefix ok=1','changed_prefix ok=0'],'snapshot probe')
    life=[json.loads(line) for line in (ROOT/'lifecycle.jsonl').read_text().splitlines()]
    require(life[-1]['finished'] and life[-1]['polls']==5388,'monitor')
    for role,total in [('S',43),('R',33)]:
        require(host[role+'_terminal']==pins['processes'][role]['terminal']['sha256'] and
                host[role+'_path']==pins['processes'][role]['path_probe']['sha256'],'prior path')
        log=(ROOT/(role+'_terminal.txt')).read_text()
        names=[Counter(re.findall("service '([^']+)' "+verb,log)) for verb in ('started','stopped','disabled')]
        require(names[0]==names[1]==names[2] and len(names[0])==total and max(names[0].values())==1,'service lifecycle')
        require('shutdown with 0' in log and rawlogs[role].count('GUARD role='+role)==total,'shutdown')
        start,end=[e for e in life if e.get('role')==role]
        require(start['pid']==end['pid'] and start['job_limit']==1 and start['child_restricted']
                and end['total']==1 and end['active']==end['exit']==0,'job')
    clean=(ROOT/'cleanup.txt').read_text()
    iso=(ROOT/'isolation.txt').read_text()
    post=(ROOT/'post.txt').read_text()
    require('POLICY_RECONCILED '+json.loads(iso[iso.index('{'):iso.index('\ncreated ',iso.index('{'))])['policy']['inventory'] in clean,'policy')
    require(clean.count('removed EAX_')==12 and clean.count('remove ')==8 and
            'remaining task rules 0' in post and post.count('remaining WFP filters 0')==2,'temporary rules')
    require(iso.count('"exact_app_only": true')==8 and iso.count('"action": "BLOCK"')==8,'filters')
    require(iso.count('"overriding_permits": 0')==8 and 'dispatch_path_absent=True' in post,'effective')
    for name in ('custody','followup'):
        library=ROOT/name
        for file,rec in json.loads((library/'manifest.json').read_bytes())['files'].items():
            require(digest(library/file)==rec['sha256'],'AG manifest')
    red={}
    with tempfile.TemporaryDirectory() as tmp:
        logs=Path(tmp)/'logs'
        logs.mkdir()
        # Use the actual S replay journal and the original R journal for v1 cross-references.
        (logs/'S_native.txt').write_text(rawlogs['S'],encoding='ascii')
        (logs/'R_native.txt').write_bytes((prior/'logs/R_native.txt').read_bytes())
        old=runpy.run_path(str(prior/'verify_p01.py'))
        old['subject'].__globals__['ROOT']=Path(tmp)
        for variant,baseline in [('whole','green'),('staged','restored')]:
            text=(ROOT/'replay'/(variant+'.txt')).read_text()
            raw=(prior/baseline/'ref_stream.frm').read_bytes()
            strict=variant=='staged'
            try:
                old['subject'](text,raw,strict)
            except ValueError as exc:
                reason=str(exc)
                require(reason==('continuity' if strict else 'counts'),'legacy rejection '+reason)
            else: raise ValueError('unexpected legacy offline acceptance')
            refs,last=old['reference'](raw)
            fields=old['fields']
            lines=text.splitlines()
            start,limit,end,tests,failed,frames,count,slots,parts,eligible=fields(
                lines[-1][4:],"start limit end tests failed frames refs slots fragments eligible"," ")
            require(last<start<=end<limit==start+15000 and (frames,count,slots)==(26,10,12)
                    and parts>0 and failed==eligible==0,'old stream accepted')
            prev=start
            local=-1
            made=seen=pos=steps=0
            for line in lines[1:-3]:
                kind,data=line.split(' ',1)
                if kind=='CHECK': continue
                if kind=='STEP':
                    i,b,l,a=fields(data,'i b local a',' ')
                    require(i==steps and not made and prev<=b<=a and local<l,'step')
                    steps+=1
                    prev,local=a,l
                elif kind=='SYNTH':
                    args,sep,suffix=data.partition('|')
                    p,b,l,a=fields(args,'p sb sl sa',' ')
                    require(not seen and p==refs[made][1] and sep+suffix==old['synthetic'](p)
                            and prev<=b<=a and local<l,'manufacture')
                    made+=1
                    prev,local=a,l
                elif kind=='RECEIPT':
                    seq,p,rb,ra,eb,el,ea,d,flag=fields(data,'seq p rb ra eb el ea d eligible',' ')
                    require(made==10 and (seq,p,rb,ra)==refs[seen][:4] and max(ra,prev)<=eb<=ea<=d<limit
                            and local<el and flag==0 and (not strict or ea<d),'receipt')
                    seen+=1
                    prev,local=d,el
                else:
                    require(kind=='POLL','row')
                    h,n,whole,partial=fields(data,'host bytes frames partial',' ')
                    chunk=raw[:n]
                    require(prev<=h<=end and pos<=n<=len(raw) and chunk.count(b'\n')==whole
                            and len(chunk.split(b'\n')[-1])==partial and seen==sum(x[-1]<whole for x in refs),'cursor')
                    prev,pos=h,n
            require(seen==10 and pos==len(raw) and steps==128*strict,'replay totals')
            if strict: require('bytes=826 frames=3 partial=131' in text,'split witness')
            red[variant]=dict(start=start,last_R=last,joined=seen,checks=tests,offline_rejection=reason)
    require(len(CASES)==len({v['run'] for v in CASES.values()})==39,'unique IDs')
    report={}
    for n,v in CASES.items():
        result=audit(n,v)
        for role in 'SR':
            if role not in v: continue
            logs='\n'.join(x for x in rawlogs[role].splitlines() if '\t'+v[role]+'\t' in x)
            require('portable=1 suffix=1 common_exact=1 offline=1 nontrade=1 nodll=1 tag=EXACT_3CD2B4B4' in logs,'guard '+n)
            if role=='S':
                if n=='45':
                    require('BLOCK preexisting channel' in logs,'preexisting guard')
                    continue
                require('result='+('SEALED' if n in GOOD else 'BLOCK')+' run='+v['run'] in logs and
                        'D_count='+str(result['D'])+' eligible=0' in logs,'S log '+n)
                if n in ('17','29','34'):require(logs.count('RENEW_REJECTED')==10,'renewal')
                if n in ('13','14','15','36'):require('class=INJECTED' in logs,'S fault')
            elif n!='12':
                require('GATE_VERIFIED run='+v['run'] in logs and 'END run='+v['run'] in logs,'gate journal '+n)
                require(logs.count('|RAW_STEP ')==result['R_spaced'],'samples '+n)
                if n in ('06','08','09','10','11','35'):
                    require('reason=WRITE_FAILED' in logs and 'class=INJECTED' in logs,'R fault '+n)
        report[n]=result
    totals={k:sum(row.get(k,0) for row in report.values())
            for k in ['reads','polls','E','commit','D','R_spaced']}
    require(list(totals.values())==[4796,4779,170,168,168,464],'totals')
    return dict(totals=totals,v1_replay=red,cases=report,eligibility=0,clock_bound='NOT VERIFIED',services=76,
                sealed=sorted(GOOD),cleanup='reconciled',independent_review='PENDING')

if __name__=='__main__':
    import os
    os.chdir(ROOT)
    print(json.dumps(validate(),sort_keys=True,indent=2))

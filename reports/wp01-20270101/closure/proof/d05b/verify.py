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

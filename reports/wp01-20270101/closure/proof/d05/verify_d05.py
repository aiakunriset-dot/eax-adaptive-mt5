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

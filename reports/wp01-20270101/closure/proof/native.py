"""Isolated chart proof, on the existing local MCP client. No trading."""
import sys, json, hashlib, time
from pathlib import Path
from datetime import datetime,timedelta

here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parents[3]/'reports/tooling-20270101'))
import native_benchmark as backend
name=sys.argv[1]
if name not in ('R2Red','R2InputRed','R2Fixed','R2SlotMut','R2TfMut','R3TempRed','R3Fixed'): raise SystemExit('unknown fixture')
out=here/'logs'
out.mkdir(exist_ok=True)
def save(key,data):
    with (out/(name+'-'+key+'.json')).open('x',encoding='utf8') as f:
        json.dump(data,f,indent=2)
c=backend.Editor.__new__(backend.Editor)
c.config=next(v for v in json.loads(backend.CONFIG.read_text(encoding='utf-8-sig'))['mcpServers'].values() if v.get('serverUrl')=='http://127.0.0.1:22346/mcp')
c.headers={**c.config.get('headers',{}),'Content-Type':'application/json','Accept':'application/json, text/event-stream'}
c.seq=0
c.rpc('initialize',{'protocolVersion':'2025-06-18','capabilities':{},'clientInfo':{'name':'wp01-r2','version':'1'}})
c.rpc('notifications/initialized',{},notification=True)
def call(tool,**args):
    if tool not in ('get_trading_account_info','get_workspace_info','chart_open','chart_add_expert','get_expert_journal','chart_close'):
        raise ValueError(tool)
    r=c.rpc('tools/call',{'name':tool,'arguments':args})
    if r.get('isError'):raise RuntimeError(tool)
    return r.get('structuredContent') or json.loads(next(x['text'] for x in r['content'] if x['type']=='text'))
def demo():
    if call('get_trading_account_info')['account']['type']!='demo':raise SystemExit('STOP non-demo')
demo()
print('ACCOUNT_TYPE demo',name,flush=True)
root=Path(call('get_workspace_info')['workspace']['mql5_folder'])
digest=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
pins={}
for row in json.loads((here.parents[1]/'remediation-artifacts/R1Fixed-candidate-inventory.json').read_bytes())['candidates']:
    p=Path(row['path'])
    if p.name in ('TPV_PinProviderA.ex5','TPV_PinProviderB.ex5'):
        assert digest(root/p)==row['sha256']
        pins[p.name]=row['sha256']
assert len(pins)==2
tpl=root/'Profiles/Templates/Default.tpl'
if tpl.exists():
    raw=tpl.read_bytes()
    assert '<expert' not in raw.decode('utf-16' if raw.startswith(b'\xff\xfe') else 'utf-8-sig').lower()
src=here/(name+'.mq5')
dest=root/('Experts/EAX_WP01_R3_20270101' if name.startswith('R3') else 'Experts/EAX_WP01_R2_20270101')/src.name
assert not dest.exists() and not dest.with_suffix('.ex5').exists()
editor=backend.Editor()
assert not editor.tool('write_file',{'path':str(dest),'content':src.read_text(),'encoding':'utf-8','overwrite':False}).get('isError')
assert dest.read_text(encoding='utf-8-sig')==src.read_text()
result=editor.tool('compile_file',{'path':str(dest)})
save('compile',result)
output='\n'.join(x.get('text','') for x in result['content'])
print(output,flush=True)
if 'Compilation succeeded: 0 errors, 0 warnings' not in output:raise SystemExit(2)
save('hashes',dict(pins=pins,mq5=digest(dest),local=digest(src),ex5=digest(dest.with_suffix('.ex5'))))
demo()
start=datetime.now()
cid=str(call('chart_open',symbol='EURUSD',period='M1')['chart_id'])
try:
    save('chart',dict(chart_id=cid,start=start.isoformat(),account_type='demo'))
    call('chart_add_expert',chart_id=cid,expert_path=str(dest.with_suffix('.ex5')))
    for i in range(14):
        time.sleep(4)
        log=call('get_expert_journal',datetime_from=(start-timedelta(seconds=1)).isoformat(timespec='seconds'),
            datetime_to=(datetime.now()+timedelta(seconds=1)).isoformat(timespec='seconds'),filter=name+'|',mql5_program_name=name,limit=10000)
        lines=[r['message'] for r in log['records']]
        if any('|END ' in l for l in lines):break
    save('journal',log)
    print('\n'.join(l for l in lines if '|READ ' not in l),flush=True)
    assert not log['truncated'] and any('|END ' in l for l in lines)
finally:
    save('closed',call('chart_close',chart_id=cid))

"""Reuse the existing local MCP client and chart/tester actions."""
import hashlib
import json
import sys
import time
from datetime import datetime,timedelta
from pathlib import Path

here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parents[4]/'reports/tooling-20270101'))
import native_benchmark as backend
GATE='bool Gate(bool connected,bool synchronized,bool causal,int epoch,int gen,const Proof &p)\n{\n   if(RED)return connected && synchronized && causal;\n   return connected && synchronized && causal && p.verified && p.epoch==epoch\n      && p.generation==gen && p.quote>0 && p.quote==p.attested_quote;\n}'
name,mode=sys.argv[1:]
assert name in ('D05BRed','D05BProof','D05BReady') and mode in ('chart','tester')
assert name!='D05BRed' or mode=='chart'
out=here/'logs'
out.mkdir(exist_ok=True)
def save(key,data):
    path=out/f'{name}-{mode}-{key}.json'
    with path.open('x',encoding='utf8') as f:json.dump(data,f,indent=2)
c=backend.Editor.__new__(backend.Editor)
c.config=next(v for v in json.loads(backend.CONFIG.read_text(encoding='utf-8-sig'))['mcpServers'].values() if v.get('serverUrl')=='http://127.0.0.1:22346/mcp')
c.headers={**c.config.get('headers',{}),'Content-Type':'application/json','Accept':'application/json, text/event-stream'}
c.seq=0
c.rpc('initialize',{'protocolVersion':'2025-06-18','capabilities':{},'clientInfo':{'name':'d05-isolated','version':'1'}})
c.rpc('notifications/initialized',{},notification=True)
def call(tool,**args):
    if tool not in {'get_trading_account_info','get_workspace_info','chart_open','chart_add_expert','get_expert_journal',
                    'chart_close','tester_prepare_config','tester_run_backtest','tester_wait','tester_get_report','get_tester_journal'}:
        raise ValueError(tool)
    r=c.rpc('tools/call',{'name':tool,'arguments':args})
    if r.get('isError'):raise RuntimeError(tool)
    return r.get('structuredContent') or json.loads(next(x['text'] for x in r['content'] if x['type']=='text'))
def demo():
    if call('get_trading_account_info')['account']['type']!='demo':raise SystemExit('STOP non-demo')
demo()
print('ACCOUNT_TYPE demo',name,mode,flush=True)
root=Path(call('get_workspace_info')['workspace']['mql5_folder'])
src=here/f'{name}.mq5'
source=(here/'Interchange.mq5.in').read_text().replace('%TAG%',name).replace('%RED%',str(name=='D05BRed').lower())
source=source.replace('%GATE%',GATE)
dest=root/'Experts/EAX_D05B_20270101'/src.name
ex5=dest.with_suffix('.ex5')
digest=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
if mode=='chart':
    src.write_text(source,encoding='utf8',newline='\n')
    assert not dest.exists() and not ex5.exists()
    editor=backend.Editor()
    assert not editor.tool('write_file',{'path':str(dest),'content':source,'encoding':'utf-8','overwrite':False}).get('isError')
    assert dest.read_text(encoding='utf-8-sig')==source
    result=editor.tool('compile_file',{'path':str(dest)})
    save('compile',result)
    compile_log='\n'.join(x.get('text','') for x in result.get('content',[]))
    print(compile_log,flush=True)
    assert 'Compilation succeeded: 0 errors, 0 warnings' in compile_log
else:
    assert src.read_text()==source==dest.read_text(encoding='utf-8-sig')
    hashes=json.loads((out/f'{name}-chart-hashes.json').read_bytes())
    assert hashes['ex5']==digest(ex5)
save('hashes',dict(local=digest(src),mq5=digest(dest),ex5=digest(ex5)))
demo()
start=datetime.now()
proof_filter=dict(filter=name+'|',limit=10000)
def times():
    return dict(datetime_from=(start-timedelta(seconds=1)).isoformat(timespec='seconds'),
                datetime_to=(datetime.now()+timedelta(seconds=1)).isoformat(timespec='seconds'))
if mode=='chart':
    tpl=root/'Profiles/Templates/Default.tpl'
    if tpl.exists():
        raw=tpl.read_bytes()
        assert '<expert' not in raw.decode('utf-16' if raw.startswith(b'\xff\xfe') else 'utf-8-sig').lower()
    cid=str(call('chart_open',symbol='EURUSD',period='M1')['chart_id'])
    try:
        save('chart',dict(chart_id=cid,started=start.isoformat(),account_type='demo'))
        call('chart_add_expert',chart_id=cid,expert_path=str(ex5))
        for i in range(12):
            time.sleep(3)
            journal=call('get_expert_journal',mql5_program_name=name,**times(),**proof_filter)
            if any('|END ' in r['message'] for r in journal['records']):break
        save('journal',journal)
    finally:
        save('closed',call('chart_close',chart_id=cid))
else:
    config=root/'Profiles/Tester'/('EAX_'+name+'_20270101.ini')
    assert not config.exists()
    call('tester_prepare_config',mql5_program_path=str(ex5),output_path=str(config),symbol='EURUSD',
         timeframe='M1',model='open prices',optimization=False,genetic=False,forward_mode=0,
         from_date='2026-12-16T00:00:00',to_date='2026-12-17T00:00:00',leverage=200,
         deposit=10000,deposit_currency='USD',execution_delay=0)
    run=call('tester_run_backtest',config_path=str(config),wait=False)
    save('run',run)
    rid=run['run_id']
    status=call('tester_wait',run_id=rid,timeout_sec=60)
    save('wait',status)
    assert status['status']=='stopped'
    save('report',call('tester_get_report',run_id=rid,file_format='json'))
    journal=call('get_tester_journal',**times(),**proof_filter)
    save('journal',journal)
print('\n'.join(r['message'] for r in journal['records']),flush=True)
assert not journal['truncated'] and any('|END ' in r['message'] for r in journal['records'])

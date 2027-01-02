"""O-1-P01D. Eight exact-app, temporary, transactionally added WFP DENY rules only."""
import ctypes as ct
import json
import os
import sys
import uuid
import runpy
from pathlib import Path

context = runpy.run_path(str(Path(__file__).with_name('prepare.py')))
private = context['PRIVATE']
pair = context['PAIR']
pins = json.loads((private/'paths.json').read_bytes())
prefix = json.loads((private/'before2.json').read_bytes())['prefix']
require = context['require']
layers = {
    'CONNECT_V4':'c38d57d1-05a7-4c33-904f-7fbceee60e82',
    'CONNECT_V6':'4a72393b-319f-44bc-84c3-ba54dcb3b6b4',
    'RECV_ACCEPT_V4':'e1cd9fe7-f4b5-4273-96c0-592e487b8650',
    'RECV_ACCEPT_V6':'a3b42c97-9f04-4672-b87e-cee9c483257f',
}
api=ct.WinDLL('fwpuclnt.dll')
U=ct.c_uint32
Q=ct.c_uint64
P=ct.c_void_p
G=ct.c_ubyte*16
def guid(s):
    return G.from_buffer_copy(uuid.UUID(s).bytes_le)

class Value(ct.Structure):
    _fields_=[('type',U),('ptr',P)]

class Condition(ct.Structure):
    _fields_=[('field',G),('match',U),('value',Value)]

class Filter(ct.Structure):
    _fields_=[('key',G),('name',ct.c_wchar_p),('description',ct.c_wchar_p),('flags',U),
              ('provider',P),('data',Value),('layer',G),('sublayer',G),('weight',Value),
              ('count',U),('conditions',ct.POINTER(Condition)),('action',U),('actionKey',G),
              ('context',Q*2),('reserved',P),('id',Q),('effectiveWeight',Value)]

def call(method,*args):
    status=getattr(api,method)(*args)
    if status:
        raise OSError(method+' '+hex(status & 0xffffffff))

def modify(cleanup=False):
    require(ct.sizeof(Filter)==200 and ct.sizeof(Condition)==40,'x64 layout')
    if (private/'dispatch.started').exists():
        events=[json.loads(x) for x in (private/'lifecycle.jsonl').read_text().splitlines()]
        require(cleanup and events[-1].get('finished') and
                {v['role'] for v in events if v.get('exit')==0 and v['total']==1 and v['active']==0}=={'S','R'},'jobs not terminated')
    require(prefix.startswith('EAX_O1_P01D_') and len(prefix)==44,'scope')
    journal=private/'wfp-keys.json'
    if cleanup:
        keys=json.loads(journal.read_bytes())
    else:
        keys={role+'_'+layer:str(uuid.uuid4()) for role in ('S','R') for layer in layers}
        with journal.open('x') as f:
            json.dump(keys,f)
    engine=P()
    call('FwpmEngineOpen0',None,10,None,None,ct.byref(engine))
    try:
        call('FwpmTransactionBegin0',engine,0)
        for role in ('S','R'):
            exe=pair/role/'terminal64.exe'
            require(context['pin'](exe)==context['TERMINAL'] and str(exe)==pins['paths'][role],'exact app')
            app=P()
            call('FwpmGetAppIdFromFileName0',ct.c_wchar_p(str(exe)),ct.byref(app))
            require(app.value,'empty appid')
            condition=Condition(guid('d78e1e87-8644-4ea5-9437-d809ecefc971'),0,Value(12,app))
            for layer,layer_id in layers.items():
                tag=role+'_'+layer
                name=prefix+'_WFP_'+tag
                key=guid(keys[tag])
                if cleanup:
                    found=ct.POINTER(Filter)()
                    call('FwpmFilterGetByKey0',engine,ct.byref(key),ct.byref(found))
                    require(found.contents.name==name and found.contents.action==0x1001,'ownership')
                    call('FwpmFilterDeleteByKey0',engine,ct.byref(key))
                    print('remove',tag)
                else:
                    rule=Filter()
                    rule.key=key
                    rule.name=name
                    rule.layer=guid(layer_id)
                    rule.action=0x1001  # FWP_ACTION_BLOCK
                    rule.count=1
                    rule.conditions=ct.pointer(condition)
                    identifier=Q()
                    call('FwpmFilterAdd0',engine,ct.byref(rule),None,ct.byref(identifier))
                    print('block',tag,identifier.value)
            api.FwpmFreeMemory0(ct.byref(app))
        call('FwpmTransactionCommit0',engine)
        print('committed')
    finally:
        api.FwpmEngineClose0(engine)

if __name__=='__main__':
    require(sys.argv[1:] in (['add'],['remove']),'mode')
    modify(sys.argv[1]=='remove')

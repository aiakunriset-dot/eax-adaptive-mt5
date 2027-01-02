import os,subprocess,json,xml.etree.ElementTree as et,tempfile,pathlib
p=pathlib.Path
root=p('../../..').resolve()
pins=json.loads((root/'eax-ar03-p01d-bindings/paths.json').read_text())
def filters(role,*args):
    with tempfile.TemporaryDirectory() as tmp:
        xml=p(tmp)/'filters.xml'
        subprocess.run(['netsh.exe','wfp','show','filters','file='+str(xml),'appid='+pins["paths"][role],'userid='+os.environ["COMPUTERNAME"]+'\\'+os.environ["USERNAME"],*args,'verbose=on'],capture_output=True,check=True)
        return et.parse(xml).findall('./filters/item')

import ctypes as c, runpy, hashlib
ctx=runpy.run_path('prepare.py')
req=ctx['require']
private=ctx['PRIVATE']
keys=json.loads((private/'wfp-keys.json').read_text())
prefix=json.loads((private/'before2.json').read_text())['prefix']
def check(role,args=()):
    full=ctx['PAIR']/role/'terminal64.exe'
    req(str(full)==pins['paths'][role] and ctx['pin'](full)==ctx['TERMINAL'],'image')
    device=c.create_unicode_buffer(1024)
    req(c.windll.kernel32.QueryDosDeviceW(full.drive,device,len(device)), 'device')
    nt=(device.value+str(full)[2:]).lower()
    all_rules=filters(role,*args)
    own=[]
    for layer in ('CONNECT_V4','CONNECT_V6','RECV_ACCEPT_V4','RECV_ACCEPT_V6'):
        tag=role+'_'+layer
        sub=[f for f in all_rules if f.findtext('layerKey')=='FWPM_LAYER_ALE_AUTH_'+layer and
             'FWPM_FILTER_FLAG_BOOTTIME' not in [flag.text for flag in f.findall('flags/item')]]
        hits=[f for f in sub if f.findtext('filterKey','').strip('{}').lower()==keys[tag]]
        req(len(hits)==1,'no effective deny '+tag)
        f=hits[0]
        req(f.findtext('displayData/name')==prefix+'_WFP_'+tag and f.findtext('action/type')=='FWP_ACTION_BLOCK' and
            f.findtext('subLayerKey')=='FWPM_SUBLAYER_UNIVERSAL' and
            'FWPM_FILTER_FLAG_DISABLED' not in [v.text for v in f.findall('flags/item')], 'action')
        cond=f.findall('filterCondition/item')
        req(len(cond)==1 and cond[0].findtext('fieldKey')=='FWPM_CONDITION_ALE_APP_ID'
            and cond[0].findtext('matchType')=='FWP_MATCH_EQUAL' and
            cond[0].findtext('conditionValue/byteBlob/asString')==nt,'not solely exact path')
        weight=int(f.findtext('effectiveWeight/uint64'))
        for other in sub:
            flags=[v.text for v in other.findall('flags/item')]
            if other is f or other.findtext('action/type')=='FWP_ACTION_BLOCK': continue
            req('FWPM_FILTER_FLAG_CLEAR_ACTION_RIGHT' not in flags,'hard permit')
            if other.findtext('subLayerKey')=='FWPM_SUBLAYER_UNIVERSAL':
                req(int(other.findtext('effectiveWeight/uint64'))<weight,'shadowed')
        own.append(dict(layer=layer,id=int(f.findtext('filterId')),exact_app_only=True,action='BLOCK',
                        sublayer='UNIVERSAL',weight=weight,overriding_permits=0))
    return own

if __name__=='__main__':
    req(os.environ['USERNAME'].lower()=='administrator','GUI user')
    proof={x:check(x) for x in ['S','R']}
    print(json.dumps(proof))

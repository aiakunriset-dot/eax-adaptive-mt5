"""Copy only explicit proof artefacts. Never copy EX5, profiles or market payloads."""
from pathlib import Path
import json,os,hashlib,runpy,shutil,re,difflib
root=Path('../../..').resolve()
pr=root/'eax-ar03-p01d-bindings'
pair=root/'eax-ar03-p01-disposable'
tmp=Path(os.environ['TEMP'])
sha=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
def save(path,obj):
    path.write_bytes((json.dumps(obj,sort_keys=True,indent=2)+'\n').encode())
def copy(f,to):
    to.parent.mkdir(exist_ok=True,parents=True)
    assert f.is_file() and not to.exists() and f.suffix not in ('.ex5','.exe')
    shutil.copyfile(f,to)

def collect():
    builds={}
    registered={}
    for key in ['custody','followup']:
        c=runpy.run_path(key+'.py')
        c['verify']()
        ag=c['ag']
        dest=Path(key)
        for f in [*c['pins'],'manifest.json']+(['verification.json'] if key=='custody' else []):
            copy(ag/f,dest/f)
        for slot,v in c['slots'].items():
            registered[slot[:2]]=(ag,slot,v)
    channel=pair/'private/AppData/Roaming/MetaQuotes/Terminal/Common/Files/EAX_AR03_A0_R2S'
    data=json.loads((pr/'pairs.json').read_bytes())
    more=json.loads((pr/'extra.json').read_bytes())
    data.update(more)
    for label,v in data.items():
        run=v['run']
        dest=Path('runs')/label
        dest.mkdir(parents=True)
        sname=('DS01' if label=='01' else 'CS35' if label=='35' else ('BS' if label in more else 'AS')+label)
        rname=('BR' if label in more and label!='22' else 'DR')+label
        item=dict(run=run,epoch=v['epoch'])
        if label in registered:
            ag,slot,rec=registered[label]
            item.update(r_custody='AG',scenario=slot)
            rb=ag/'private_pairs'/slot/'R_binding.mqh'
            assert sha(rb)==rec['r_binding_sha256']
            item['r_pin']=rec['ex5_sha256']
        elif not label.startswith('4'):
            item.update(r_custody='Codex rebind of AG R2',scenario=v['scenario'])
            rb=tmp/'EAX-O1-P01D-S-final'/label/'R_binding.mqh'
            item['r_pin']=v['R']['binary']
            assert sha(rb)==v['R']['binding']
            (dest/'R.compile.txt').write_bytes(v['R']['log'].replace('\r\n','\n').encode())
        if 'r_pin' in item:
            item['R']=rname
            assert sha(pair/'R/MQL5/Services'/(rname+'.ex5'))==item['r_pin']
            copy(rb,dest/'R_binding.mqh')
        if label!='12':
            if label in more:
                d=tmp/'EAX-O1-P01D-S-final'/('correct35' if label=='35' else label)
                assert sha(d/'SubjectDelta.ex5')==v['S']['binary']
            else:
                d=tmp/('EAX-O1-P01D-S-paired' if label=='01' else 'EAX-O1-P01D-S-corrected')/v['slot']
            raw=(d/'SubjectDelta.log').read_bytes()
            compiler=re.sub(r'(?i)[A-Z]:\\[^\r\n]*?\\(?=(?:SubjectDelta\.mq5|S_binding\.mqh|AR03A0FrameV2\.mqh))',r'<BUILD>\\',raw.decode('utf-16')).replace('\r\n','\n')
            assert ':\\' not in compiler and 'Result: 0 errors, 0 warnings,' in compiler
            (dest/'S.compile.txt').write_bytes(compiler.encode())
            item.update(S=sname,s_pin=sha(d/'SubjectDelta.ex5'),s_source=sha(d/'SubjectDelta.mq5'),s_log=sha(d/'SubjectDelta.log'))
            assert sha(pair/'S/MQL5/Services'/(sname+'.ex5'))==item['s_pin']
            copy(d/'S_binding.mqh',dest/'S_binding.mqh')
            if label not in more and label!='01' and not Path('first_fix.mq5').exists():
                copy(d/'SubjectDelta.mq5',Path('first_fix.mq5'))
        for src in [pair/'S/MQL5/Files',pair/'R/MQL5/Files/EAX_AR03_A0_R',channel]:
            for f in src.glob(run+'_*.frm'):
                copy(f,dest/f.name[38:])
        builds[label]=item
    save(Path('cases.json'),builds)
    for f in ['whole.txt','staged.txt']:
        copy(pr/f,Path('replay')/f)
    assert sha(pr/'whole.frm')==sha(Path('../ar03-p01/green/ref_stream.frm'))
    assert sha(channel/'ref_stream.frm')==sha(Path('../ar03-p01/restored/ref_stream.frm'))
    for role in 'SR':
        lines=(pair/role/'MQL5/Files/path.txt').read_text(encoding='utf-16').splitlines()
        assert lines==[str(channel.parent.parent),str(pair/role),'100']
        print(role,'exact path',sha(pair/role/'MQL5/Files/path.txt'))
    print('collected',len(builds))

if __name__=='__main__':collect()

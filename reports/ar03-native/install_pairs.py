import runpy, pathlib, json, shutil, os, hashlib
from pathlib import Path
c=runpy.run_path('custody.py')
c['verify']()
base=Path('../../..').resolve()
pair=base/'eax-ar03-p01-disposable'
private=base/'eax-ar03-p01d-bindings'
tmp=Path(os.environ['TEMP'])
pin=c['digest']
data={}
for slot,rec in c['slots'].items():
    label=slot[:2]
    folder=c['ag']/'private_pairs'/slot
    bind=json.loads((folder/'binding.json').read_bytes())
    files={}
    for role in 'SR':
        if role=='S' and label=='12':
            continue
        if role=='S':
            d=tmp/'EAX-O1-P01D-S-paired'/slot
            src=d/'SubjectDelta.ex5'
            assert pin(d/'SubjectDelta.mq5')==pin(Path('../ar03-delta/SubjectDelta.mq5'))
            assert pin(d/'S_binding.mqh')==rec['s_binding_sha256']
            assert pin(d/'AR03A0FrameV2.mqh')==pin(c['ag']/'AR03A0FrameV2.mqh')
            compiler=(d/'SubjectDelta.log').read_bytes()
            log=compiler.decode('utf-16').replace(str(d),'<BUILD>')
            assert 'Result: 0 errors, 0 warnings,' in log
            files['S_log']=log
            files['original_log_sha256']=hashlib.sha256(compiler).hexdigest()
        else:
            src=tmp/'EAX-AR03-P01-DELTA-R2-AG-RefBuild'/slot/(rec['wrapper']+'.ex5')
        dest=pair/role/'MQL5/Services'/('D'+role+label+'.ex5')
        assert not dest.exists()
        with dest.open('xb') as f:
            f.write(src.read_bytes())
        assert pin(dest)==pin(src)
        files[role]=pin(src)
    data[label]=dict(slot=slot,files=files,run=bind['run'],epoch=bind['epoch'])
(private/'pairs.json').write_text(json.dumps(data,indent=2))
print(len(data),'installed')

"""Fresh launcher bindings. Never write to AG's custody directory or modify an AG source."""
import os,subprocess,shutil,json,runpy
from pathlib import Path
c=runpy.run_path('followup.py')
c['verify']()
sha=c['digest']
ag=c['ag']
root=ag.parent
private=root/'eax-ar03-p01d-bindings'
pair=root/'eax-ar03-p01-disposable'
staging=runpy.run_path('../ar03-delta/staging.py')
assert os.environ['USERNAME'].lower()=='codexsandboxoffline' or subprocess.check_output(['whoami']).lower().strip().endswith(b'\\codexsandboxoffline')
folder=Path(os.environ['TEMP'])/'EAX-O1-P01D-S-final'
import sys
assert folder.is_dir()
editor=folder/'MetaEditor64.exe'

assert sha(editor)=='197dc3a0bf13409832efc229530c9d834e8259c75ea31adbdf989901fb704b01'
results=json.loads((private/'extra.json').read_bytes())
prior=json.loads((private/'pairs.json').read_bytes())

for slot,item in c['slots'].items():
    label=slot[:2]
    if label not in sys.argv[1:]: continue
    assert label not in results
    d=folder/label
    d.mkdir()
    b=ag/'private_pairs'/slot
    rec=json.loads((b/'binding.json').read_bytes())
    assert all(v['run']!=rec['run'] for v in [*results.values(),*prior.values()])
    shutil.copyfile(b/'S_binding.mqh',d/'S_binding.mqh')
    shutil.copyfile(ag/'AR03A0FrameV2.mqh',d/'AR03A0FrameV2.mqh')
    shutil.copyfile('SubjectDelta.mq5',d/'SubjectDelta.mq5')
    job=subprocess.run([str(editor),'/portable','/compile:'+str(d/'SubjectDelta.mq5'),'/log'],cwd=folder,creationflags=subprocess.CREATE_NO_WINDOW)
    log=(d/'SubjectDelta.log').read_bytes().decode('utf-16').replace(str(d),'<BUILD>')
    assert 'Result: 0 errors, 0 warnings,' in log and ':\\' not in log
    for role,src in [('S',d/'SubjectDelta.ex5'),('R',Path(os.environ['TEMP'])/'EAX-AR03-P01-DELTA-R2-FOLLOWUP-AG-RefBuild'/slot/(item['wrapper']+'.ex5'))]:
        dest=pair/role/'MQL5/Services'/('B'+role+label+'.ex5')
        with dest.open('xb') as f:f.write(src.read_bytes())
        assert sha(dest)==sha(src)
    results[label]=dict(run=rec['run'],epoch=rec['epoch'],scenario=slot,fault=item['s_fault'],
                        S=dict(source=sha(d/'SubjectDelta.mq5'),binary=sha(d/'SubjectDelta.ex5'),binding=item['s_binding_sha256'],log=log,exit=job.returncode))
    (private/'extra.json').write_text(json.dumps(results,indent=2))
    print(label,'0/0')

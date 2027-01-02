"""Fresh launcher bindings. Never write to AG's custody directory or modify an AG source."""
import os,subprocess,shutil,json,runpy
from pathlib import Path
c=runpy.run_path('custody.py')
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
if '--end' not in sys.argv: folder.mkdir()
editor=folder/'MetaEditor64.exe'
if '--end' not in sys.argv: shutil.copyfile(Path(os.environ['ProgramFiles'])/'Afterprime MT5 Terminal/MetaEditor64.exe',editor)
assert sha(editor)=='197dc3a0bf13409832efc229530c9d834e8259c75ea31adbdf989901fb704b01'
results=json.loads((private/'extra.json').read_bytes()) if '--end' in sys.argv else {}
prior=json.loads((private/'pairs.json').read_bytes())
for label,scenario,fault in [
    ('22','Observer','S_NONE'),('31','Observer','S_NONE'),('32','SplitAppend','S_NONE'),
    ('33','MissedSlot','S_NONE'),('34','Observer','S_RENEW'),('35','SlotFail','S_NONE'),('36','Observer','S_FAIL_END'),
    ('41','prior','S_NONE'),('42','partial','S_NONE'),('43','changed','S_NONE'),('44','shrink','S_NONE'),
    ('45','preexisting','S_NONE'),('46','prestart','S_NONE'),('47','trailing','S_NONE')]:
    if '--end' in sys.argv and label not in ('36',): continue
    if '--end' not in sys.argv and label=='36': continue
    d=folder/label
    if label=='22':
        d.mkdir()
        b=ag/'private_pairs/22_restored_green'
        rec=json.loads((b/'binding.json').read_bytes())
        shutil.copyfile(b/'S_binding.mqh',d/'S_binding.mqh')
    else:
        mode=scenario if scenario in staging['MODES'] else 'Observer'
        rec=staging['bind'](d,mode,fault)
        assert rec['run'] not in {v['run'] for v in list(results.values())+list(prior.values())}
    entry=dict(scenario=scenario,run=rec['run'],epoch=rec['epoch'],fault=fault)
    shutil.copyfile(ag/'AR03A0FrameV2.mqh',d/'AR03A0FrameV2.mqh')
    shutil.copyfile('SubjectDelta.mq5',d/'SubjectDelta.mq5')
    units=[('S','SubjectDelta')]
    if label.startswith('3'):
        wrapper='AR03Ref'+scenario+'V2'
        for name in [wrapper+'.mq5','AR03RefKernelV2.mqh']:
            assert sha(ag/name)==c['pins'][name]['sha256']
            shutil.copyfile(ag/name,d/name)
        shutil.copyfile(d/'R_request.txt',d/'R_binding.mqh')
        units.append(('R',wrapper))
    for role,name in units:
        job=subprocess.run([str(editor),'/portable','/compile:'+str(d/(name+'.mq5')),'/log'],cwd=folder,creationflags=subprocess.CREATE_NO_WINDOW)
        raw=(d/(name+'.log')).read_bytes()
        log=raw.decode('utf-16').replace(str(d),'<BUILD>')
        assert 'Result: 0 errors, 0 warnings,' in log and ':\\' not in log,log[-180:]
        compiled=d/(name+'.ex5')
        dest=pair/role/'MQL5/Services'/('B'+role+label+'.ex5')
        with dest.open('xb') as f:
            f.write(compiled.read_bytes())
        assert sha(dest)==sha(compiled)
        entry[role]=dict(source=sha(d/(name+'.mq5')),binary=sha(dest),binding=sha(d/(role+'_binding.mqh')),log=log,exit=job.returncode)
    results[label]=entry
    (private/'extra.json').write_text(json.dumps(results,indent=2))
    print(label,scenario,'0/0',flush=True)

# Correct only the pre-dispatch S header expectation for 35 using the pinned R wrapper.
if '--end' in sys.argv:
    d=folder/'35'
    src=d/'SubjectDelta.mq5'
    bh=d/'S_binding.mqh'
    if b'S_MAX_PROBES 12' in bh.read_bytes():
        x=folder/'correct35'
        x.mkdir()
        shutil.copyfile(src,x/src.name)
        shutil.copyfile(d/'AR03A0FrameV2.mqh',x/'AR03A0FrameV2.mqh')
        (x/bh.name).write_bytes(bh.read_bytes().replace(b'S_MAX_PROBES 12',b'S_MAX_PROBES 4'))
        job=subprocess.run([str(editor),'/portable','/compile:'+str(x/src.name),'/log'],cwd=folder,creationflags=subprocess.CREATE_NO_WINDOW)
        log=(x/'SubjectDelta.log').read_bytes().decode('utf-16').replace(str(x),'<BUILD>')
        assert 'Result: 0 errors, 0 warnings,' in log
        dest=pair/'S/MQL5/Services/CS35.ex5'
        with dest.open('xb') as f:f.write((x/'SubjectDelta.ex5').read_bytes())
        results['35']['S_superseded']=results['35']['S']
        results['35']['S']=dict(source=sha(src),binary=sha(dest),binding=sha(x/bh.name),log=log,exit=job.returncode)
        (private/'extra.json').write_text(json.dumps(results,indent=2))
        print('35 S header correction 0/0')

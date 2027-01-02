"""Read-only standalone entry point. Check the published outer ZIP hash before execution."""
import json
import runpy
import subprocess
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile

ROOT=Path(__file__).resolve().parent
BASE=ROOT.parent
OLD='ar03-delta/AR03-DELTA-BLOCKED.zip'
P01='ar03-p01/EAX-AR03-F4-A0-P01.zip'
ARCHIVE='O1-P01D-Claude.zip'

def check(ok,why):
    if not ok:
        raise ValueError(why)

def inventory():
    files={OLD:'6fc7764c420c820c4cc1fc19b510337dfec98da52c7443bf7c403fc14fface29',
           P01:'61a0d47f2194775175dcf400578f42f831d8332b14725ff54400567617a353f4'}
    for name,pin in files.items():
        check(sha256((BASE/name).read_bytes()).hexdigest()==pin,name)
    with ZipFile(BASE/OLD) as z:
        for name in z.namelist():
            check(name.startswith(('ar03-delta/','ar03-p01/')) and '..' not in name,'prior path')
            data=z.read(name)
            check(data==(BASE/name).read_bytes(),name)
            files[name]=sha256(data).hexdigest()
    for f in ROOT.rglob('*'):
        check(not f.is_symlink(),'link')
        if f.is_file() and f not in (ROOT/'manifest.json',ROOT/ARCHIVE):
            files[f.relative_to(BASE).as_posix()]=sha256(f.read_bytes()).hexdigest()
    return files

def run(folder,script,expected):
    actual=subprocess.check_output([sys.executable,'-B','-I',script],cwd=folder).replace(b'\r\n',b'\n')
    check(actual.strip()==(folder/expected).read_bytes().replace(b'\r\n',b'\n').strip(),script)
    return actual

def main():
    check(__debug__,'requires normal Python assertions')
    files=inventory()
    check(files==json.loads((ROOT/'manifest.json').read_bytes()),'inventory')
    prior=run(BASE/'ar03-delta','test_delta.py','results.txt')
    tests=json.loads(prior.split(b'\n',1)[1])
    check(len(tests['v1'])==5 and all(t['delta']=='REJECTED' for t in tests['v1'].values())
          and len(tests['rejections'])==51,'legacy and delta')
    report=json.loads(run(ROOT,'audit.py','results.json'))
    engine=runpy.run_path(str(ROOT/'audit.py'))
    d=ROOT/'runs/22'
    v=engine['CASES']['22']
    raw,master,trace=[(d/(n+'.frm')).read_bytes() for n in ('ref','master','subject')]
    lines=trace.splitlines(True)
    def omit(tag):
        i=next(i for i,line in enumerate(lines) if b'|TYPE='+tag+b'|' in line)
        return b''.join(lines[:i]+lines[i+1:])
    controls={}
    for key,r,m,t in [('copy',raw,master[:-1],trace),('poll',raw,master,omit(b'POLL')),
                      ('commit',raw,master,omit(b'COMMIT')),('trailing',raw+b'!',master+b'!',trace)]:
        try:
            engine['V']['compare'](r,m,t,v['run'],v['epoch'],'EXACT_3CD2B4B4','normal')
        except ValueError as exc:
            controls[key]=str(exc)
        else:
            raise ValueError('accepted '+key)
    print('Verified',len(files),'members. Legacy 5 and delta 51 rejected. Restored mutations',controls)
    print('Native archive',len(report['cases']),'cases. Sealed',report['sealed'],'eligibility',report['eligibility'])
    print('Independent audit and AD disposition pending.')

if __name__=='__main__':
    main()

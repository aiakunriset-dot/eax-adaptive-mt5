"""One private portable pair, fixed executable pins. No account or network actions."""
import ctypes as c
from ctypes import wintypes as w
import os,runpy,sys,subprocess,time,json
import psutil
from pathlib import Path
k=c.WinDLL('kernel32',use_last_error=True)
P=c.c_void_p
D=w.DWORD
Q=c.c_size_t
R=c.byref
class Startup(c.Structure):
    _fields_=[('cb',D),('reserved',P),('desk',P),('title',P),('coords',D*7),
              ('flags',D),('show',w.WORD),('unused',w.WORD),('res',P),('stdio',P*3),('attrs',P)]
class PI(c.Structure):
    _fields_=[('process',P),('thread',P),('pid',D),('tid',D)]
class Limits(c.Structure):
    _fields_=[('time',c.c_uint64*2),('flags',D),('minimum',Q),('maximum',Q),('active',D),('cpu',Q),('priority',D),('scheduler',D)]
class Counts(c.Structure):
    _fields_=[('time',c.c_uint64*4),('pageFaults',D),('total',D),('active',D),('terminated',D)]
def ok(v):
    if not v: raise c.WinError(c.get_last_error())
    return v

ctx=runpy.run_path('effective.py')
base=ctx['ctx']
priv=ctx['private']
pair=base['PAIR']
req=ctx['req']
redirect=runpy.run_path('folders.py')
env=redirect['env']
def guarded(role):
    target=pair/role
    exe=target/'terminal64.exe'
    files={str(x.relative_to(target)).replace('\\','/') for x in target.rglob('*') if x.is_file()}
    req(files=={'terminal64.exe','offline.ini','MQL5/Services/P01Path.ex5'},'inherited store')
    for item in (target,*target.rglob('*')): base['exact'](item)
    req(base['pin'](target/'offline.ini')=='0409aad1477874346c8e89dc52b7de3164b3b61d1bc420ad0147841190a7626b','ini')
    req(base['pin'](target/'MQL5/Services/P01Path.ex5')=='3f759b2a5e1d0934f669d603dc867c828a37a842b1a8c65cf438b4ba98762ba3','probe')
    req(len(ctx['check'](role))==4,'WFP')
    for proc in psutil.process_iter(['name','exe']):
        if proc.info['name']=='terminal64.exe':
            req(proc.info['exe'] and Path(proc.info['exe'])!=exe,'occupied')
    return exe

def launch(role):
    exe=guarded(role)
    k.CreateJobObjectW.restype=P
    job=P(ok(k.CreateJobObjectW(None,None)))
    lim=Limits()
    lim.flags=8  # JOB_OBJECT_LIMIT_ACTIVE_PROCESS, no breakaway
    lim.active=1
    ok(k.SetInformationJobObject(job,2,R(lim),c.sizeof(lim)))
    check=Limits()
    ok(k.QueryInformationJobObject(job,2,R(check),c.sizeof(check),None))
    req(check.active==1 and check.flags==8,'child boundary')
    size=Q()
    k.InitializeProcThreadAttributeList(None,2,0,R(size))
    attrs=c.create_string_buffer(size.value)
    ok(k.InitializeProcThreadAttributeList(attrs,2,0,R(size)))
    restrict=D(1)
    ok(k.UpdateProcThreadAttribute(attrs,0,0x2000D,R(job),c.sizeof(job),None,None))
    ok(k.UpdateProcThreadAttribute(attrs,0,0x2000E,R(restrict),c.sizeof(restrict),None,None))
    info=Startup()
    info.cb=c.sizeof(info)
    info.flags=1
    info.show=0
    info.attrs=c.cast(attrs,P)
    pi=PI()
    cmd=c.create_unicode_buffer(subprocess.list2cmdline([str(exe),'/portable','/config:'+str(exe.parent/'offline.ini')]))
    block=c.create_unicode_buffer('\0'.join(f'{key}={val}' for key,val in sorted(env.items()))+'\0')
    req(c.sizeof(info)==112 and c.sizeof(lim)==64,'x64 ABI')
    ok(k.CreateProcessW(str(exe),cmd,None,None,False,0x80400,block,str(exe.parent),R(info),R(pi)))
    k.CloseHandle(P(pi.thread))
    k.DeleteProcThreadAttributeList(attrs)
    return job,pi.pid,P(pi.process)

log=priv/'lifecycle.jsonl'
def record(**kw):
    line=json.dumps(dict(kw,unix=time.time(),tick=c.c_uint64(k.GetTickCount64()).value))
    print(line,flush=True)
    with log.open('a') as f: f.write(line+'\n')
def sample(role,item):
    job,pid,handle=item
    counts=Counts()
    ok(k.QueryInformationJobObject(job,1,R(counts),c.sizeof(counts),None))
    if k.WaitForSingleObject(handle,0)==0:
        code=D()
        ok(k.GetExitCodeProcess(handle,R(code)))
        record(exit=code.value,role=role,pid=pid,total=counts.total,active=counts.active)
        return False
    req(counts.total==counts.active==1,'child')
    p=psutil.Process(pid)
    req(Path(p.exe())==pair/role/'terminal64.exe' and p.username().lower()==psutil.Process().username().lower(),'identity')
    req(not p.children(),'child')
    req(not any(x.raddr and x.status=='ESTABLISHED' for x in p.net_connections('tcp')),'connected')
    return True

if __name__=='__main__':
    k.GetTickCount64.restype=c.c_uint64
    req(psutil.Process().username().lower().endswith('\\administrator'),'principal')
    req(all(' 0 True' in s for s in subprocess.check_output([sys.executable,'-B','-I','-c',redirect['probe']],env=env,text=True).splitlines()),'profile')
    req(not base['COMMON'].exists(),'common not empty')
    for r in 'SR': guarded(r)
    (priv/'dispatch.started').touch(exist_ok=False)
    children={}
    for r in 'S','R':
        children[r]=launch(r)
        record(role=r,pid=children[r][1],start=True,job_limit=1,child_restricted=True)
        time.sleep(1)
        req(sample(r,children[r]),'unexpected exit')
    polls=0
    while children:
        for r in list(children):
            if not sample(r,children[r]): del children[r]
        polls+=1
        if polls%60==0: record(polls=polls,roles=list(children))
        time.sleep(0.5)
    record(finished=True,polls=polls)

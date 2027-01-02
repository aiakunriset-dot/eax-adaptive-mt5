"""S-only fault injection on fresh channels. Never an independent R observation."""
from pathlib import Path
import json,sys,ctypes,time,runpy,re,hashlib
base=Path('../../..').resolve()
pair=base/'eax-ar03-p01-disposable'
private=base/'eax-ar03-p01d-bindings'
v=json.loads((private/'extra.json').read_bytes())
old=json.loads((private/'pairs.json').read_bytes())
folder=pair/'private/AppData/Roaming/MetaQuotes/Terminal/Common/Files/EAX_AR03_A0_R2S'
prior=(folder/(old['01']['run']+'_ref.frm')).read_bytes()
c=runpy.run_path('../ar03-delta/cases.py')
label=sys.argv[1]
assert label in ['41','42','43','44','45','46','47']
target=v[label]
run=target['run']
gate=folder/(run+'_start.frm')
file=folder/(run+'_ref.frm')
trace=pair/'S/MQL5/Files'/(run+'_subject.frm')
assert gate.exists()==(label!='45')
tick=ctypes.windll.kernel32.GetTickCount64
tick.restype=ctypes.c_uint64
def change(b):
    return b.replace(old['01']['run'],run).replace('EPOCH='+str(old['01']['epoch']),'EPOCH='+str(target['epoch']))
def post(data,mode='xb'):
    with file.open(mode) as f: assert f.write(data)==len(data)
    print(label,mode,tick(),len(data),hashlib.sha256(data).hexdigest(),flush=True)

if label in ('41','45'):
    post(prior)
elif label in ('42','43','44'):
    post(prior[:110])
    time.sleep(.45)
    assert trace.stat().st_size>1400
    if label=='42':
        post(prior[110:],'ab')
    elif label=='43':
        with file.open('r+b') as f:
            assert f.read(1)==b'@'
            f.seek(0)
            f.write(b'!')
        print('same-length prefix change',tick())
    else:
        with file.open('r+b') as f: f.truncate(75)
        print('shrink to 75',tick())
elif label=='46':
    header=c['AG']['parse_v2_frame'](prior.splitlines(True)[0].decode())[0]
    post(c['AG']['frame_v2'](change(header)).encode())
else:
    # Deliberately synthetic event times. Anchor a negative fixture for S alone,
    # so it reaches SEAL before a trailing byte, without altering any R stream.
    gate_ms=int(re.search(rb'HOST=(\d+)',gate.read_bytes())[1])
    rows,_=c['fixture']()
    shift=gate_ms+25-10000
    def adjust(m):
        value=int(m[2])
        if value: value+=shift
        return m[1]+str(value)
    for i,row in enumerate(rows):
        row=row.replace(c['RUN'],run).replace('EPOCH=17','EPOCH='+str(target['epoch'])).replace(c['TAG'],'EXACT_3CD2B4B4')
        row=re.sub(r'((?:HOST_B_MS|HOST_A_MS|PREV_POLL_HB_MS|PREV_POLL_HA_MS|START_HOST_MS|HARD_END_MS|STOP_HOST_MS|ACTUAL_MS|ACTUAL_END_MS|SCHED_MS)=)(\d+)',adjust,row)
        row=row.replace('RAW_OFF_MIN_US=9490000','RAW_OFF_MIN_US='+str(9490000+1000*shift)).replace('RAW_OFF_MAX_US=9510000','RAW_OFF_MAX_US='+str(9510000+1000*shift))
        rows[i]=row
    while tick()<gate_ms+1400: time.sleep(.01)
    post(c['seal'](rows)+b'!')

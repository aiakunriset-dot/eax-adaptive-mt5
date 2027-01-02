import sys
from pathlib import Path
import json, os,hashlib
base=Path('../../..').resolve()
priv=base/'eax-ar03-p01d-bindings'
pair=base/'eax-ar03-p01-disposable'
tmp=Path(os.environ['TEMP'])/'EAX-O1-P01D-S-corrected'
data=json.loads((priv/'pairs.json').read_bytes())
sha=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
ag=base/'eax-ar03-p01-delta-r2-ag-ref-handoff'
for i in range(2,int(sys.argv[1])+1):
    if i==12: continue
    num=f'{i:02}'
    slot=data[num]['slot']
    folder=tmp/slot
    assert sha(folder/'SubjectDelta.mq5')==sha(Path('SubjectDelta.mq5'))
    assert sha(folder/'S_binding.mqh')==sha(ag/'private_pairs'/slot/'S_binding.mqh')
    log=(folder/'SubjectDelta.log').read_bytes().decode('utf-16')
    assert 'Result: 0 errors, 0 warnings,' in log
    dest=pair/'S/MQL5/Services'/('AS'+num+'.ex5')
    src=folder/'SubjectDelta.ex5'
    if not dest.exists():
        with dest.open('xb') as f: f.write(src.read_bytes())
    assert sha(dest)==sha(src)
print('verified through',i)

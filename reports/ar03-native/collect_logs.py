from pathlib import Path
from hashlib import sha256
import json,re,os
base=Path('../../..').resolve()
pr=base/'eax-ar03-p01d-bindings'
pair=base/'eax-ar03-p01-disposable'
sha=lambda x:sha256(x.read_bytes()).hexdigest()
h={}
for role in 'SR':
    for kind,src in [('native',pair/role/'MQL5/Logs/20270103.log'),('terminal',pair/role/'logs/20270103.log')]:
        lines=src.read_text(encoding='utf-16').splitlines()
        name=f'{role}_{kind}.txt'
        if kind=='terminal':
            lines=[x for x in lines if '\tServices\t' in x or 'authorization failed' in x or 'MCP\tbind error' in x
                   or 'started for MetaQuotes' in x or 'exit with code' in x or 'stopped with 0' in x
                   or 'shutdown with 0' in x or 'Please update your MetaEditor' in x]
        assert not any(':\\' in x for x in lines)
        Path(name).write_bytes(('\n'.join(lines)+'\n').encode())
        h[name]=sha(src)
    h[role+'_path']=sha(pair/role/'MQL5/Files/path.txt')
    h[role+'_terminal']=sha(pair/role/'terminal64.exe')
    h[role+'_ini']=sha(pair/role/'offline.ini')
    h[role+'_probe']=sha(pair/role/'MQL5/Services/P01Path.ex5')
for name in ['ReplayWhole','ReplaySplit','SnapshotProbe2','SnapshotProbe3']:
    h[name]=sha(pair/('S/MQL5/Services/'+name+'.ex5'))
for name in ['SnapshotProbe','SnapshotProbe2','SnapshotProbe3']:
    d=Path(os.environ['TEMP'])/'EAX-O1-P01D-S-paired/01_normal_green'
    raw=(d/(name+'.log')).read_bytes()
    cleaned=re.sub(r'(?i)[a-z]:\\[^\\\r\n]+(?:\\[^\\\r\n]+)*?\\(?=[^\\\r\n ]+\.mq[5h])',r'<BUILD>\\',raw.decode('utf16'))
    assert ':\\' not in cleaned
    Path(name+'.compile.txt').write_bytes(cleaned.replace('\r\n','\n').encode())
Path('host.json').write_bytes((json.dumps(h,indent=2)+'\n').encode())
Path('lifecycle.jsonl').write_bytes((pr/'lifecycle.jsonl').read_bytes().replace(b'\r\n',b'\n'))

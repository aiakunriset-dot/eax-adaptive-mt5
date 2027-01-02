from pathlib import Path
import json,hashlib,os,re,subprocess,sys
ag=Path('../../../eax-ar03-p01-delta-r2-followup-ag-ref-handoff').resolve()
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
assert digest(ag/'manifest.json')=='29f3e73bddf00ae85421c9284e8a0d576c99d298d8912f1e1f342d71f029125e'
assert digest(ag/'ag_ref_delta_r2_followup_attestation.json')=='f23c6b445a107f8159f5fc4fad6068dcc6a5a1a660d36da4c048b2be82006e4f'
pins=json.loads((ag/'manifest.json').read_bytes())['files']
for f,d in pins.items():
    assert digest(ag/f)==d['sha256'] and (ag/f).stat().st_size==d['bytes'], f
print(len(pins),'AG inputs')
slots=json.loads((ag/'ag_ref_delta_r2_followup_attestation.json').read_bytes())['compiled_followup_builds']
def verify():
    old=json.loads(Path('../ar03-delta/builds.json').read_bytes())
    labels={b['binding']['run'] for b in old}
    for slot,item in slots.items():
        pair=ag/'private_pairs'/slot
        build=Path(os.environ['TEMP'])/'EAX-AR03-P01-DELTA-R2-FOLLOWUP-AG-RefBuild'/slot
        exe=build/(item['wrapper']+'.ex5')
        assert digest(exe)==item['ex5_sha256'] and exe.stat().st_size==item['ex5_bytes'],slot
        assert digest(pair/'R_binding.mqh')==digest(pair/'R_request.txt')==item['r_binding_sha256']
        assert digest(pair/'S_binding.mqh')==item['s_binding_sha256']
        r=(pair/'R_binding.mqh').read_text()
        s=(pair/'S_binding.mqh').read_text()
        assert all(line.replace('define R_','define S_') in s for line in r.splitlines())
        label=re.search('P01D_[0-9A-F]{32}',s)[0]
        assert label not in labels
        labels.add(label)
    print(len(slots),'R EX5 and independent S/R bindings verified')
if __name__=='__main__': verify()

from pathlib import Path
import json,hashlib,os,re,subprocess,sys
ag=Path('../../../eax-ar03-p01-delta-r2-ag-ref-handoff').resolve()
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
assert digest(ag/'manifest.json')=='7353d16852779c27135adc9230cccdccd3df2fdedd678fd4f1484cd52e060154'
assert digest(ag/'ag_ref_delta_r2_attestation.json')=='ac87c751200ead5cdcc08d06e9ea976c6bfe6acedf2bb7c7bcbd295919d695f2'
pins=json.loads((ag/'manifest.json').read_bytes())['files']
for f,d in pins.items():
    assert digest(ag/f)==d['sha256'] and (ag/f).stat().st_size==d['bytes'], f
print(len(pins),'AG inputs')
slots=json.loads((ag/'ag_ref_delta_r2_attestation.json').read_bytes())['compiled_run_bound_builds']
def verify():
    old=json.loads(Path('../ar03-delta/builds.json').read_bytes())
    labels={b['binding']['run'] for b in old}
    for slot,item in slots.items():
        pair=ag/'private_pairs'/slot
        build=Path(os.environ['TEMP'])/'EAX-AR03-P01-DELTA-R2-AG-RefBuild'/slot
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

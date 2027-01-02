from pathlib import Path
import json
import re
def verify(path):
    schema=json.loads(Path('../ar03-delta/reference/a0_schema_v2.json').read_bytes())
    src=path.read_text()
    for typ,name in [('HDR','Header'),('BRK','Bracket'),('REF','Reference'),('SLOT','Slot'),('SEAL','Seal')]:
        fields=schema['record_types'][typ]['required_fields']
        body=src.split('bool '+name+'(')[1].split('\n}')[0]
        width=int(re.search(r"StringSplit\(body,'\|',f\)!=(\d+)",body)[1])
        assert width==len(fields),(name,width,len(fields))
        for idx,key in re.findall(r'Number\(f\[(\d+)\],"([A-Z_0-9]+)"',body):
            assert fields[int(idx)]==key,(name,idx,key)
if __name__=='__main__':
    verify(Path('SubjectDelta.mq5'))
    print('native decoder widths and numeric indices match AG A0V2 schema')

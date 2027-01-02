import os,sys,subprocess,json,pathlib,ctypes
p=pathlib.Path
pins=json.loads(p('../../../eax-ar03-p01d-bindings/paths.json').read_text())
private=p(pins['paths']['S']).parent.parent/'private'
paths=dict(USERPROFILE=private,APPDATA=private/'AppData/Roaming',LOCALAPPDATA=private/'AppData/Local',TEMP=private/'Temp',TMP=private/'Temp')
env=os.environ.copy()
env.update({k:str(v) for k,v in paths.items()})
probe="""import ctypes,os
for i,name,target in [(5,'Documents',os.path.join(os.environ['USERPROFILE'],'Documents')),(26,'Roaming',os.environ['APPDATA']),(28,'Local',os.environ['LOCALAPPDATA'])]:
    buf=ctypes.create_unicode_buffer(32768)
    hr=ctypes.windll.shell32.SHGetFolderPathW(None,i,None,0,buf)
    print(name,hr,os.path.normcase(buf.value)==os.path.normcase(target))
"""
subprocess.run([sys.executable,'-B','-I','-c',probe],env=env,check=True)

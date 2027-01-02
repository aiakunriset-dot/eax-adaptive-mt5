"""Private staging, no terminal invocation. Run from this directory in the original worktree."""
from pathlib import Path
from hashlib import sha256
import json
import os
import stat
import zlib

HERE = Path(__file__).absolute().parent
OLD = HERE.parent/'ar03-p01'
BASE = HERE.parents[2]
PAIR = BASE/'eax-ar03-p01-disposable'
PRIVATE = BASE/'eax-ar03-p01d-bindings'
RETIRED = BASE/'eax-ar03-p01-disposable.retired-20270103'
COMMON = PAIR/'private/AppData/Roaming/MetaQuotes/Terminal/Common'
TERMINAL = 'fd9bbf7214ed3583c49af6816f243ff68245c1754e054b7a3dfb7b82e544cd82'


def require(value, label):
    if not value:
        raise RuntimeError(label)


def exact(path):
    require(str(path.resolve(strict=True)) == str(path), 'alias')
    for item in (path, *path.parents):
        require(not item.lstat().st_file_attributes & stat.FILE_ATTRIBUTE_REPARSE_POINT, 'reparse point')
    if path.is_file():
        require(path.stat().st_nlink == 1, 'links')


def pin(path):
    exact(path)
    return sha256(path.read_bytes()).hexdigest()


def main():
    exact(BASE)
    exact(PRIVATE)
    require(not os.path.lexists(PAIR), 'occupied')
    require(zlib.crc32(str(COMMON).lower().encode()) == 0x3CD2B4B4, 'common mismatch')
    host = json.loads((OLD/'host.json').read_bytes())
    paths = {}
    PAIR.mkdir()
    for role in ('S','R'):
        folder = PAIR/role
        folder.mkdir()
        service = folder/'MQL5/Services'
        service.mkdir(parents=True)
        for src,dest,expected in [
            (RETIRED/role/'terminal64.exe',folder/'terminal64.exe',TERMINAL),
            (OLD/'offline.ini',folder/'offline.ini',host['processes'][role]['config']['sha256']),
            (RETIRED/role/'MQL5/Services/P01Path.ex5', service/'P01Path.ex5',
             host['processes'][role]['services']['P01Path']['sha256'])]:
            require(pin(src)==expected, 'prior pin')
            with dest.open('xb') as f:
                f.write(src.read_bytes())
            require(pin(dest)==expected, 'staged pin')
        require(sum(x.is_file() for x in folder.rglob('*'))==3, 'unexpected files')
        paths[role]=str(folder/'terminal64.exe')
    for name in ('AppData/Roaming','AppData/Local','Documents','Temp'):
        p=PAIR/'private'/name
        p.mkdir(parents=True)
        exact(p)
    with (PRIVATE/'paths.json').open('x') as f:
        json.dump(dict(paths=paths,common=str(COMMON),terminal=TERMINAL),f)
    print('S/R 3 files each; exact paths, single links, pins and expected 3CD2B4B4 tag checked')


if __name__=='__main__':
    main()

"""Offline integer specification. Regenerate preregistration hashes without MT5."""
import hashlib
import json
from pathlib import Path

BASE = 978307200
HERE = Path(__file__).resolve().parent


def digest(data):
    return hashlib.sha256(data).hexdigest()


def rows_hash(rows):
    return digest("".join(",".join(map(str, row)) + "\n" for row in rows).encode())


def make():
    minute = []
    prev = 10000
    for i in range(1501):
        close = 10000 + 3*(i % 137) - 2*(i % 67) + (17*i+3) % 23
        minute.append((BASE+60*i, prev, max(prev, close)+3, min(prev, close)-2,
                       close, 10+i % 7, 2, 0))
        prev = close
    params = dict(name="EAX_SYN_AR02_70102", origin=None, epoch=BASE, time_unit="synthetic seconds",
                  price_scale=100, trade="disabled", quote="00:00-24:00 all days", contract=1,
                  phases=[1440, 1500], cutoffs=[1440, 1455, 1470, 1485, 1500],
                  warmup_min_closed=dict(A=7, B=7, J=82, MACD=35),
                  columns="seconds,O,H,L,C,ticks,spread,real_volume")
    result = dict(parameters=params, parameters_sha256=digest(json.dumps(params, sort_keys=True).encode()),
                  m1_sha256=rows_hash(minute), sources={n:digest((HERE/n).read_bytes().replace(b"\r\n", b"\n"))
                  for n in ("Manufactured.mqh", "fixture.py")}, grids=[])
    for last in params["phases"]:
        for width in [1,5,15]:
            grid = []
            for j in range(0,last+1,width):
                block = minute[j:min(j+width,last+1)]
                grid.append((block[0][0],block[0][1],max(r[2] for r in block),min(r[3] for r in block),
                             block[-1][4],sum(r[5] for r in block),2,0))
            result["grids"].append(dict(phase=last, tf=width, closed=len(grid)-1, first=grid[0][0],
                last_closed=grid[-2][0], context=grid[-1][0], sha256=rows_hash(grid)))
    return result


if __name__ == "__main__":
    print(json.dumps(make(), indent=2))

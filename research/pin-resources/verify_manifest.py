import hashlib
import json
from pathlib import Path

root = Path(__file__).resolve().parent
manifest = json.loads((root / "manifest.json").read_text(encoding="utf-8"))
failed = 0
for item in manifest["files"]:
    p = root / item["path"]
    try:
        data = p.read_bytes()
        ok = len(data) == item["bytes"] and hashlib.sha256(data).hexdigest() == item["sha256"]
    except OSError:
        ok = False
    print(("PASS" if ok else "FAIL") + " " + item["path"])
    failed += not ok
raise SystemExit(1 if failed else 0)

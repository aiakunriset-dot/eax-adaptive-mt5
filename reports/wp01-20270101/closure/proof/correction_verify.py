"""Verify only the new C1 and C2 native journals and provenance."""
import hashlib
import json
from pathlib import Path

base=Path(__file__).resolve().parent
data={}
for name in ("R3TempRed","R3Fixed"):
    def load(suffix):
        return json.loads((base/"logs"/f"{name}-{suffix}.json").read_bytes())
    j=load("journal")
    assert not j["truncated"] and len(j["records"])==j["records_count"]
    assert "0 errors, 0 warnings" in load("compile")["content"][0]["text"]
    ch=load("chart")
    assert ch["account_type"]=="demo" and load("closed")=={"ok":True,"chart_id":ch["chart_id"]}
    actual=hashlib.sha256((base/f"{name}.mq5").read_bytes()).hexdigest()
    assert actual==load("hashes")["local"]==load("hashes")["mq5"]
    messages=[r["message"] for r in j["records"]]
    assert all(m.startswith(name+"|") for m in messages)
    trace=[m.split("|",1)[1] for m in messages]
    temp,=[t for t in trace if t.startswith("TEMP slot=0 tf=1 id=")]
    handle=temp.split()[3].split("=")[1]
    assert temp.endswith("peer=1") and f"CREATE slot=1 p=1 tf=1 id={handle}" in trace
    assert f"C1 abort g=2 owned=0 readable=0 stale=0 peerTF1={handle}" in trace
    if name=="R3TempRed":
        assert "MUTANT temp release ok=1" in trace and "FAIL timeout_waiting_for_complete_read" in trace
        assert f"DROP id={handle} ok=0" in trace and not any("X1 read and consumed" in t for t in trace)
    else:
        assert f"KEEP slot=0 id={handle}" in trace
        assert "C1 X1 read and consumed 3/3 g=1" in trace
        assert "END failures=0 E=16/16 X=3/3" in trace and not any(t.startswith("FAIL ") for t in trace)
        for label,shift,before,after in [("TYPE_DOUBLE","0.50",3,4),("version_token_only","0.50",4,5),("hash_token_only","0.50",5,6)]:
            line,=[t for t in trace if t.startswith(f"C2 {label} shift={shift} ")]
            assert line.endswith(f"g={before}->{after} creates=3 stale=0 delta=0")
        assert "C2 fresh read and consume 3/3 after hash token change" in trace
    data[name]=(base/f"{name}.mq5").read_text()
    print(name,ch["chart_id"],j["records_count"],trace[-1])
assert data["R3TempRed"]==data["R3Fixed"].replace("R3Fixed|","R3TempRed|").replace("#define MUTANT false","#define MUTANT true")
print("C1 targeted failure and protected cleanup verified. C2 double and independent metadata cases verified.")

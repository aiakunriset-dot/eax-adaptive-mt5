"""Necessary structural checks only. Does not execute MQL5."""
from pathlib import Path
import re

root = Path(__file__).resolve().parent
old = (root.parent/"ar03-p01/P01Subject.mq5").read_text()
assert all(x in old for x in ('RUN=P01_SYNTH_GREEN_01|EPOCH=1', 'Available(ra,eb,ea,decision,ea,true)',
                              'void Note(string s){FileWriteString', 'if(!Consume(tail))'))
assert old.index('if(!Available(ra') < old.index('Note(StringFormat("RECEIPT')
print("V1 static RED: fixed identity, unchecked Note, D precedes receipt I/O", flush=True)
src = (root/"SubjectDelta.mq5").read_text()
assert not re.search(r"#import|(?:Order|Position|Symbol|History|Account|CopyTicks|CopyRates|WebRequest|Socket|Chart)\w*\(",src)
assert 'FILE_COMMON|FILE_READ' in src and 'P01_SYNTH_GREEN_01' not in src
for name in ("S_RUN_ID","S_EPOCH_ID","S_START_GATE_FILE","A0V2VerifyExactIsolation","A0V2WriteFramedChecked",
             "A0V2WriteBytesChecked","FileReadArray","S_FAIL_E","S_SHORT_E","S_FAIL_POLL",
             "S_FAIL_END","S_RENEW","S_CLOCK_RESET","S_CLOCK_JUMP","S_STALE","S_WRONG"):
    assert name in src, name
for path_name in ("S_START_GATE_FILE!=", "stream="):
    assert path_name+r'"EAX_AR03_A0_R2S\\"+S_RUN_ID' in src, path_name
def ordered(*items):
    start = 0
    for item in items:
        start = src.index(item, start)+len(item)
ordered('bool Publish(', 'if(published[', 'Event("E"', 'published[seq]=true', 'Event("COMMIT"',
        'if(!Fresh()', 'Event("D"', 'decided[seq]=true')
ordered('bool Observe(', 'Snapshot(', 'Emit("READ"', 'Consume(', 'Emit("POLL"', 'Snapshot(')
ordered('void OnStart()', 'A0V2VerifyExactIsolation', 'FileIsExist', 'FileOpen', 'Begin()', 'Observe()', 'Emit("END"')
print("V2 structural checks satisfied, native behavior NOT VERIFIED")

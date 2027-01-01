"""Show which defective chart journals the historical verifier admits."""
import copy
import json
from pathlib import Path
from unittest.mock import patch

from verify import legacy


def main():
    tag = "D05CProof-chart"
    journal = legacy.read(tag, "journal")
    original = legacy.read
    results = {}
    for case in ("missing_mandatory", "extra", "malformed", "release_rejected"):
        fixture = copy.deepcopy(journal)
        rows = fixture["records"]
        ix = next(i for i, row in enumerate(rows) if "|CHECK freshness_unattested " in row["message"])
        if case == "missing_mandatory":
            rows.pop(ix)
        elif case == "extra":
            rows.insert(ix, {**rows[ix], "message": "D05CProof|CHECK unexpected ok=1"})
        elif case == "malformed":
            rows[ix]["message"] = rows[ix]["message"].replace("ok=1", "ok=2")
        else:
            ending = rows[-1]["message"]
            rows[-1]["message"] = ending.replace("ack=9 rejected=0", "ack=8 rejected=1")
            if ending == rows[-1]["message"]:
                raise ValueError("Archived release counter fixture changed")
        fixture["records_count"] = len(rows)

        def read(name, kind):
            return fixture if (name, kind) == (tag, "journal") else original(name, kind)

        with patch.object(legacy, "read", side_effect=read):
            legacy.inspect("D05CProof", "chart")
        results[case] = "incorrectly accepted"
    recorded = json.loads(Path(__file__).with_name("ar05-red.json").read_bytes())
    if recorded != results:
        raise ValueError("AR05 RED differs from the recorded run")
    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    main()

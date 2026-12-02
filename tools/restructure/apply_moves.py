"""Applies docs/planes/tabla_equivalencias.csv with `git mv` (step 2 of the folder restructure).

Usage: python tools/restructure/apply_moves.py [--dry-run]

Rows whose destination is still occupied by another file that has to move first (the FX swap) wait until
that file has moved. Refuses to start if a destination exists that is not produced by the table itself.
"""
import csv
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TABLE = ROOT / "docs" / "planes" / "tabla_equivalencias.csv"


def main() -> int:
    dry = "--dry-run" in sys.argv
    rows = list(csv.DictReader(TABLE.open(encoding="utf-8")))
    pending = [r for r in rows if r["old"] != r["new"]]
    olds = {r["old"] for r in pending}
    for r in pending:
        dest = ROOT / r["new"]
        if dest.exists() and r["new"] not in olds and r["new"].lower() != r["old"].lower():
            print("ERROR: destination already exists:", r["new"])
            return 1
        if not (ROOT / r["old"]).exists():
            print("ERROR: source missing:", r["old"])
            return 1
    print("rows:", len(rows), "to move:", len(pending))
    moved = 0
    while pending:
        progress = False
        rest = []
        for r in pending:
            dest = ROOT / r["new"]
            case_only = r["new"].lower() == r["old"].lower()
            if dest.exists() and not case_only:
                rest.append(r)
                continue
            if not dry:
                dest.parent.mkdir(parents=True, exist_ok=True)
                steps = [(r["old"], r["old"] + ".restructure_tmp"), (r["old"] + ".restructure_tmp", r["new"])] if case_only                     else [(r["old"], r["new"])]
                for a, b in steps:
                    res = subprocess.run(["git", "mv", a, b], cwd=ROOT, capture_output=True, text=True)
                    if res.returncode != 0:
                        print("ERROR git mv:", a, "->", b, res.stderr.strip())
                        return 1
            moved += 1
            progress = True
        pending = rest
        if not progress:
            print("ERROR: circular or blocked moves:", [r["old"] for r in pending][:5])
            return 1
    print("moved:", moved)
    bad = [r["new"] for r in rows if not (ROOT / r["new"]).exists()]
    if not dry and bad:
        print("ERROR: missing destinations:", bad[:10])
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Rewrite literal paths from the executed move table; dynamic paths are edited separately."""

import argparse
import csv
import posixpath
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TABLE = ROOT / "docs/planes/tabla_equivalencias.csv"
MARKDOWN_LINK = re.compile(r"(?<=\]\()(?P<path>[^\s()#]+)(?=[)#\s])")


def load_moves():
    with TABLE.open(encoding="utf-8", newline="") as table:
        return {row["old"]: row["new"] for row in csv.DictReader(table)
                if row["old"] != row["new"] and row["new"]}


def rewrite(text, path, moves, literals):
    count = 0
    if path.suffix == ".md":
        old_doc = next((old for old, new in moves.items() if new == path.as_posix()), path.as_posix())

        def link(match):
            nonlocal count
            original = match["path"]
            if ":" in original or original.startswith("/"):
                return original
            old_target = posixpath.normpath(posixpath.join(posixpath.dirname(old_doc), original))
            target = moves.get(old_target, moves.get(original))
            if target is None:
                return original
            replacement = posixpath.relpath(target, path.parent.as_posix())
            count += replacement != original
            return replacement

        text = MARKDOWN_LINK.sub(link, text)
    text, literals_count = literals.subn(
        lambda m: (m["resource"] or "") + moves[m["old"]], text)
    return text, count + literals_count


def targets():
    for folder, pattern in (("scripts", "*.gd"), ("tests", "*.gd"), ("docs", "*.md"),
                            ("odd", "*.md"), ("tools", "*.py")):
        for path in (ROOT / folder).rglob(pattern):
            rel = path.relative_to(ROOT)
            if rel.parent == Path("tools/restructure") or rel.as_posix() in {
                "docs/planes/plan_estructura.md", "docs/planes/tabla_resumen.md",
            }:
                continue
            yield rel
    yield Path("project.godot")
    if (ROOT / "README.md").is_file():
        yield Path("README.md")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="write changes (default: dry run)")
    args = parser.parse_args()
    moves = load_moves()
    alternatives = "|".join(re.escape(p) for p in sorted(moves, key=len, reverse=True))
    literals = re.compile(r"(?<![\w./-])(?P<resource>res://)?(?P<old>" + alternatives + r")(?![\w./-])")
    for path in sorted(targets()):
        original = (ROOT / path).read_bytes().decode("utf-8")
        result, changes = rewrite(original, path, moves, literals)
        if result != original:
            print(f"{path.as_posix()}: {changes} replacements")
            if args.apply:
                (ROOT / path).write_bytes(result.encode("utf-8"))


if __name__ == "__main__":
    main()

"""Slice item icon sheets in catalog order. Run: python -B tools/icons/export_item_icons.py"""
from argparse import ArgumentParser
from pathlib import Path
import re

from PIL import Image

from export_weapon_icons import ROOT, icons

SRC = ROOT / "source_art/sprites/items"
OUT = ROOT / "assets/icons/items"
SHEET_ROWS = (2, 2, 2, 1)


def item_ids(data_path):
    data = data_path.read_text(encoding="utf-8")
    catalog = re.search(r"^const ITEMS\s*:=\s*\[(.*?)^\]", data, re.M | re.S)
    if not catalog:
        raise ValueError("Could not find ITEMS in scripts/data.gd")
    ids = re.findall(r'^\s*\{\s*"id"\s*:\s*"([a-z0-9_]+)"', catalog[1], re.M)
    sheet_count = 4 * sum(SHEET_ROWS)
    if len(ids) < sheet_count or len(set(ids)) != len(ids):
        raise ValueError(f"Expected at least {sheet_count} unique item IDs in scripts/data.gd")
    # The four original sheets cover the first 28 entries, not later additions.
    return ids[:sheet_count]


def main(source=SRC, output=OUT, data_path=ROOT / "scripts/data.gd"):
    sheets = [source / f"items_{i}.png" for i in range(1, len(SHEET_ROWS) + 1)]
    missing = [path.name for path in sheets if not path.is_file()]
    if missing:
        print(f"Sin cambios: faltan las hojas {', '.join(missing)}.")
        return

    # Validate all sheets before writing the first icon.
    ids = item_ids(data_path)
    frames = []
    for path, rows in zip(sheets, SHEET_ROWS, strict=True):
        try:
            with Image.open(path) as sheet:
                frames.extend(icons(sheet.convert("RGBA"), row_count=rows))
        except ValueError as error:
            raise ValueError(f"{path.name}: {error}") from error

    output.mkdir(parents=True, exist_ok=True)
    for item_id, frame in zip(ids, frames, strict=True):
        frame.save(output / f"{item_id}.png", optimize=True)
    print(f"Exportados {len(frames)} iconos de 96×96 a {output}.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--src", type=Path, default=SRC)
    parser.add_argument("--out", type=Path, default=OUT)
    args = parser.parse_args()
    main(args.src, args.out)

"""Export weapon sheet cells in CHARACTERS weapon order (Python + Pillow).

Run: python -B tools/icons/export_weapon_icons.py [--hires]
"""
import argparse
import json
import re

from PIL import Image

from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools/sprites'))
from prepare_sprites import alpha_gaps, alpha_mask

SRC = ROOT / 'source_art/sprites/weapons'

OUT = ROOT / "assets/icons"
SIZE = 96


def character_weapons():
    data = (ROOT / "scripts/data.gd").read_text(encoding="utf-8")
    block = re.search(r"^const CHARACTERS\s*:=\s*\[(.*?)^\]", data, re.M | re.S)
    if not block:
        raise ValueError("Could not find CHARACTERS in scripts/data.gd")
    records = re.findall(r'\{\s*"id"\s*:\s*"(\w+)"[^{}]*?"weapons"\s*:\s*(\[[^\]]*\])', block[1], re.S)
    if not records or len(records) != len(re.findall(r'"id"\s*:', block[1])):
        raise ValueError("Could not read every character's weapons in scripts/data.gd")
    seen = set()
    for character, array in records:
        ids = json.loads(array)
        if len(ids) != 8 or len(set(ids)) != 8 or seen.intersection(ids) or not all(re.fullmatch(r"\w+", id_) for id_ in ids):
            raise ValueError(f"{character}: expected eight unique weapon ids")
        seen.update(ids)
        yield character, ids


def cell_edges(mask, count):
    """Keep nominal boundaries unless they cut art; then use a nearby gutter."""
    width, height = mask.size
    gaps = list(alpha_gaps(mask))
    edges = [0]
    for i in range(1, count):
        edge = round(i * width / count)
        if mask.crop((edge - 1, 0, edge + 1, height)).getbbox() is not None:
            nearby = [(a + b) // 2 for a, b in gaps if abs((a + b) // 2 - edge) < width / (2 * count)]
            if not nearby:
                raise ValueError(f"No transparent gutter near column {edge}")
            edge = min(nearby, key=lambda x: abs(x - edge))
        edges.append(edge)
    return [*edges, width]


def clean_faint_pixels(icon, threshold):
    keep = icon.getchannel("A").point(lambda alpha: 255 if alpha > threshold else 0)
    return Image.composite(icon, Image.new("RGBA", icon.size), keep)


def icons(sheet, row_count=2, *, hires=False):
    size = 256 if hires else SIZE
    mask = alpha_mask(sheet)
    rows = cell_edges(mask.transpose(Image.Transpose.TRANSPOSE), row_count)
    for top, bottom in zip(rows, rows[1:]):
        row = sheet.crop((0, top, sheet.width, bottom))
        row_mask = mask.crop((0, top, sheet.width, bottom))
        columns = cell_edges(row_mask, 4)
        for left, right in zip(columns, columns[1:]):
            cell = (left, 0, right, row.height)
            bbox = row_mask.crop(cell).getbbox()
            if bbox is None:
                raise ValueError(f"Empty icon cell at ({left}, {top})")
            icon = row.crop(cell).crop(bbox)
            if hires:
                icon = clean_faint_pixels(icon, 20)
            # Two pixels of transparent bleed on each edge in the mipmapped output.
            scale = (size - (4 if hires else 0)) / max(icon.size)
            icon = icon.resize(tuple(max(1, round(side * scale)) for side in icon.size), Image.Resampling.LANCZOS)
            if hires:
                icon = clean_faint_pixels(icon, 8)
            canvas = Image.new("RGBA", (size, size))
            canvas.paste(icon, ((size - icon.width) // 2, (size - icon.height) // 2))
            yield canvas


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--hires", action="store_true", help="export only mipmapped 256 px icons to assets/icons/weapons_hires")
    parser.add_argument("--out", type=Path, help="override the selected icon output directory")
    args = parser.parse_args()
    hires = args.hires
    out = args.out or OUT / ("weapons_hires" if hires else "weapons")
    out.mkdir(parents=True, exist_ok=True)
    for character, ids in character_weapons():
        source = SRC / f"weapons_{character}.png"
        try:
            with Image.open(source) as im:
                frames = list(icons(im.convert("RGBA"), hires=hires))
        except ValueError as error:
            raise ValueError(f"{source.name}: {error}") from error
        for name, icon in zip(ids, frames, strict=True):
            icon.save(out / f"{name}.png", optimize=True)
            if hires:
                # Seed the import preset; Godot fills in the UID and cache paths on first import.
                preset = out / f"{name}.png.import"
                if not preset.exists():
                    preset.write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n'
                                      '[params]\n\nmipmaps/generate=true\n', encoding="utf-8")
        print(f"{character}: {', '.join(ids)}")


if __name__ == "__main__":
    main()

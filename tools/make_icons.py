"""Export weapon sheet cells in CHARACTERS weapon order (Python + Pillow).

Run: python -B tools/make_icons.py
"""
import json
import re

from PIL import Image

from prepare_sprites import ROOT, SRC, alpha_gaps, alpha_mask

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


def icons(sheet, row_count=2):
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
            scale = SIZE / max(icon.size)
            icon = icon.resize(tuple(max(1, round(side * scale)) for side in icon.size), Image.Resampling.LANCZOS)
            canvas = Image.new("RGBA", (SIZE, SIZE))
            canvas.paste(icon, ((SIZE - icon.width) // 2, (SIZE - icon.height) // 2))
            yield canvas


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for character, ids in character_weapons():
        source = SRC / f"weapons_{character}.png"
        try:
            with Image.open(source) as im:
                frames = list(icons(im.convert("RGBA")))
        except ValueError as error:
            raise ValueError(f"{source.name}: {error}") from error
        for name, icon in zip(ids, frames, strict=True):
            icon.save(OUT / f"{name}.png", optimize=True)
        print(f"{character}: {', '.join(ids)}")


if __name__ == "__main__":
    main()

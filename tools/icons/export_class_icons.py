"""Export the 3×2 magenta-keyed class sheet to six 128×128 PNGs.

Run: python -B tools/icons/export_class_icons.py [--src FILE] [--out DIR]
The input sheet can be JPEG or PNG.
"""
from argparse import ArgumentParser
from pathlib import Path

import numpy as np
from PIL import Image

from export_item_icons_keyed import key_magenta
from export_weapon_icons import ROOT

SRC = ROOT / "source_art/ui/pieces/class_icons.jpg"
OUT = ROOT / "assets/icons/classes"
IDS = ("utensilios", "picantes", "callejeras", "pesadas", "curativas", "veloces")
SIZE = 128
INSET = 4


def main(source=SRC, output=OUT):
    with Image.open(source) as sheet:
        width, height = sheet.size
        output.mkdir(parents=True, exist_ok=True)
        for index, class_id in enumerate(IDS):
            row, column = divmod(index, 3)
            cell = sheet.crop((column * width // 3, row * height // 2,
                               (column + 1) * width // 3, (row + 1) * height // 2))
            keyed = key_magenta(cell)
            ys, xs = np.nonzero(np.asarray(keyed.getchannel("A")) > 24)
            if not len(xs):
                raise ValueError(f"{source.name}: no object found in {class_id}")
            crop = keyed.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
            crop.thumbnail((SIZE - 2 * INSET, SIZE - 2 * INSET), Image.Resampling.LANCZOS)
            icon = Image.new("RGBA", (SIZE, SIZE))
            icon.paste(crop, ((SIZE - crop.width) // 2, (SIZE - crop.height) // 2))
            icon.save(output / f"{class_id}.png", optimize=True)
    print(f"Exportados {len(IDS)} iconos de {SIZE}×{SIZE} a {output}.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--src", type=Path, default=SRC)
    parser.add_argument("--out", type=Path, default=OUT)
    args = parser.parse_args()
    main(args.src, args.out)

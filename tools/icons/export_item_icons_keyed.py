"""Export single item icons drawn on a flat magenta background.

Run: python -B tools/icons/export_item_icons_keyed.py [--src DIR] [--out DIR]
Reads source_art/sprites/items/<id>.(png|jpg) for the ids below, removes the magenta
background (soft alpha plus fringe cleanup), crops to the object, centers it on a
transparent square and writes a 96x96 PNG to assets/icons/items/<id>.png.
"""
from argparse import ArgumentParser
from pathlib import Path

import numpy as np
from PIL import Image

from export_weapon_icons import ROOT

SRC = ROOT / "source_art/sprites/items"
OUT = ROOT / "assets/icons/items"
IDS = ("capa_luchador", "costal_maiz", "alacena", "zapatos_baile")
SIZE = 96
FILL = 0.84  # object share of the final square


def key_magenta(img):
    rgb = np.asarray(img.convert("RGB"), dtype=np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    # Magenta-ness: red and blue high, green low.
    magenta = np.minimum(r, b) - g
    alpha = 1.0 - np.clip((magenta - 60.0) / 110.0, 0.0, 1.0)
    # Despill: pull remaining pink fringes toward the green channel.
    spill = np.clip(np.minimum(r, b) - g, 0, None) * (alpha < 1.0)
    r = r - spill * 0.85
    b = b - spill * 0.85
    out = np.dstack([np.clip(r, 0, 255), g, np.clip(b, 0, 255), alpha * 255.0])
    return Image.fromarray(out.astype(np.uint8), "RGBA")


def export_one(path, out_path):
    keyed = key_magenta(Image.open(path))
    alpha = np.asarray(keyed)[..., 3]
    ys, xs = np.nonzero(alpha > 24)
    if not len(xs):
        raise ValueError(f"{path.name}: no object found")
    crop = keyed.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    side = max(crop.size)
    square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    square.paste(crop, ((side - crop.width) // 2, (side - crop.height) // 2))
    target = round(SIZE * FILL)
    icon = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    small = square.resize((target, target), Image.LANCZOS)
    icon.paste(small, ((SIZE - target) // 2, (SIZE - target) // 2), small)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    icon.save(out_path, optimize=True)


def main(source=SRC, output=OUT):
    done = 0
    for item_id in IDS:
        path = next((source / f"{item_id}{ext}" for ext in (".png", ".jpg", ".jpeg") if (source / f"{item_id}{ext}").is_file()), None)
        if path is None:
            print(f"Falta {item_id}")
            continue
        export_one(path, output / f"{item_id}.png")
        done += 1
    print(f"Exportados {done} iconos de {SIZE}x{SIZE} a {output}.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--src", type=Path, default=SRC)
    parser.add_argument("--out", type=Path, default=OUT)
    args = parser.parse_args()
    main(args.src, args.out)

"""Prepare the arena ground variants and the healing Tamal pickup icon (Pillow).

Run: python tools/sprites/prepare_ground_and_pickup.py [--src DIR] [--out DIR]

Inputs (in --src, default source_art/sprites):
  ground_var1..4 (.png/.jpg/.jpeg/.jfif)  -> <out>/backgrounds/ground_N.png (1024x1024 RGB)
  tamal_suerte.png (heal pickup art)      -> <out>/icons/items/tamal.png (128x128 RGBA)
The shop item icon assets/icons/items/tamal_suerte.png is a different file and is never written.
Missing inputs only print a warning.
"""
from argparse import ArgumentParser
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "source_art/sprites"
OUT = ROOT / "assets"

GROUND_COUNT = 4
GROUND_SIZE = 1024
GROUND_EXTENSIONS = (".png", ".jpg", ".jpeg", ".jfif")
TAMAL_SOURCE = "tamal_suerte.png"
TAMAL_SIZE = 128
TAMAL_MARGIN = 6


def find_ground(src, index):
    for extension in GROUND_EXTENSIONS:
        path = src / f"ground_var{index}{extension}"
        if path.exists():
            return path
    return None


def prepare_grounds(src, out):
    written = []
    for index in range(1, GROUND_COUNT + 1):
        path = find_ground(src, index)
        if path is None:
            print(f"warning: ground_var{index} not found in {src}")
            continue
        with Image.open(path) as im:
            ground = im.convert("RGB").resize((GROUND_SIZE, GROUND_SIZE), Image.Resampling.LANCZOS)
        target = out / "backgrounds" / f"ground_{index}.png"
        target.parent.mkdir(parents=True, exist_ok=True)
        ground.save(target, optimize=True)
        written.append(target)
        print(f"{path.name} -> {target}")
    return written


def prepare_tamal(src, out):
    path = src / TAMAL_SOURCE
    if not path.exists():
        print(f"warning: {TAMAL_SOURCE} not found in {src}")
        return None
    with Image.open(path) as im:
        art = im.convert("RGBA")
    # Ignore faint halos when trimming to the visible artwork.
    box = art.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
    if box is None:
        print(f"warning: {TAMAL_SOURCE} is fully transparent")
        return None
    art = art.crop(box)
    inner = TAMAL_SIZE - 2 * TAMAL_MARGIN
    scale = min(inner / art.width, inner / art.height)
    size = (max(1, round(art.width * scale)), max(1, round(art.height * scale)))
    art = art.resize(size, Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (TAMAL_SIZE, TAMAL_SIZE), (0, 0, 0, 0))
    canvas.alpha_composite(art, ((TAMAL_SIZE - size[0]) // 2, (TAMAL_SIZE - size[1]) // 2))
    target = out / "icons/items/tamal.png"
    target.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(target, optimize=True)
    print(f"{path.name} -> {target}")
    return target


def main():
    parser = ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--src", type=Path, default=SRC, help="folder with the source images")
    parser.add_argument("--out", type=Path, default=OUT, help="assets folder that receives backgrounds/ and icons/items/")
    args = parser.parse_args()
    prepare_grounds(args.src / 'backgrounds' if (args.src / 'backgrounds').is_dir() else args.src, args.out)
    prepare_tamal(args.src / 'items' if (args.src / 'items').is_dir() else args.src, args.out)


if __name__ == "__main__":
    main()

"""Prepare runtime weapon sheets without modifying the source PNGs."""
from argparse import ArgumentParser
import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
NAMES = ("slash_6f", "muzzle_4f", "impact_5f", "explosion_6f", "trail")


def clean(im):
    # Drop low-alpha matte noise. Pillow's RGBA resize filters premultiplied
    # pixels internally, so hidden RGB cannot bleed into opaque edges.
    im.putalpha(im.getchannel("A").point(lambda a: 0 if a < 12 else a))
    return im


def prepare(im, name):
    if name == "trail":
        return clean(im).resize((512, 128), Image.Resampling.LANCZOS)
    count = int(re.fullmatch(r".+_([1-9]\d*)f", name)[1])
    edge = im.height
    if im.width != edge * count:
        raise ValueError(f"{name}: expected {count} square frames")
    frames = [clean(im.crop((i * edge, 0, (i + 1) * edge, edge))) for i in range(count)]
    # Only remove padding shared by every frame, symmetrically, so that
    # growth, movement and center do not change between frames.
    boxes = [frame.getchannel("A").getbbox() for frame in frames]
    pad = min((min(*b[:2], edge - b[2], edge - b[3]) for b in boxes if b), default=0)
    sheet = Image.new("RGBA", (count * 256, 256))
    for i, frame in enumerate(frames):
        cell = frame.crop((pad, pad, edge - pad, edge - pad))
        sheet.paste(cell.resize((256, 256), Image.Resampling.LANCZOS), (i * 256, 0))
    return sheet


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "assets/fx")
    out = parser.parse_args().out
    out.mkdir(parents=True, exist_ok=True)
    for name in NAMES:
        with Image.open(ROOT / "source_art/fx" / f"{name}.png") as source:
            prepare(source.convert("RGBA"), name).save(out / f"{name}.png", optimize=True)


if __name__ == "__main__":
    main()

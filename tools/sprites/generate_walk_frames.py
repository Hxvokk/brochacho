"""Builds 4-frame walk cycles from static sprites (no AI needed).
The upper body bobs; the lower body is split into two legs that swing in opposite phase and lift.
Fallback only: python tools/sprites/generate_walk_frames.py
prepare_sprites.py uses these cycles for weaponless artwork and supplied walk sheets otherwise."""
import argparse
import math
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "assets/sprites"
# name -> (hip line as fraction of height, swing px per 192px height, bob px, lift px)
CFG = {
    "zombie": (0.58, 14, 4, 6), "runner": (0.58, 20, 5, 8), "bloater": (0.62, 10, 4, 5), "boss": (0.64, 20, 6, 8),
    "pastor": (0.60, 13, 4, 6),
    "burrito": (0.62, 11, 4, 5), "churro": (0.58, 18, 5, 8), "elote": (0.60, 13, 4, 6), "quesadilla": (0.60, 12, 4, 6),
}


def shear(img, dx_bottom, hip, h):
    # horizontal shear: pixels at hip stay put, pixels at the bottom move by dx_bottom
    k = dx_bottom / max(1, h - hip)
    return img.transform(img.size, Image.AFFINE, (1, -k, k * hip, 0, 1, 0), resample=Image.BICUBIC)


def make_walk(name, art_dir, out):
    out.mkdir(parents=True, exist_ok=True)
    hipf, swing, bob, lift = CFG[name]
    with Image.open(art_dir / f"{name}.png") as im:
        src = im.convert("RGBA")
    w, h = src.size
    s = h / 192.0
    sw, bb, lf = swing * s, min(bob, 5) * s * 0.6, 0.0
    pad = int(sw + 4)
    hip = int(h * hipf)
    cw, ch = w + 2 * pad, h + int(bb + lf) + 4
    for i in range(4):
        ph = i * math.pi / 2
        canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        upper = src.crop((0, 0, w, hip))
        ov = int(8 * s)  # legs start above the hip line so the upper body (drawn on top) hides the seam
        lower = src.crop((0, hip - ov, w, h))
        lower_full = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        lower_full.paste(lower, (0, hip - ov))
        mid = w // 2
        legs = []
        for side, (x0, x1) in enumerate(((0, mid), (mid, w))):
            part = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            part.paste(lower_full.crop((x0, 0, x1, h)), (x0, 0))
            sign = 1 if side == 0 else -1
            part = shear(part, sign * sw * math.sin(ph), hip, h)
            legs.append((part, 0))
        base_y = int(bb + lf) + 2
        bob_y = -int(round(bb * abs(math.sin(ph))))
        for part, dy in legs:
            canvas.alpha_composite(part, (pad, base_y + dy))
        canvas.alpha_composite(upper, (pad, base_y + bob_y))
        canvas.save(out / f"{name}_walk{i}.png", optimize=True)
    print(name, "ok")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ART)
    parser.add_argument("--preview", type=Path, default=ROOT / "captures/walk_sheet.png")
    args = parser.parse_args()
    # Preserve the original CLI set; Pastor used the supplied walk sheet.
    names = [name for name in CFG if name != "pastor"]
    groups = {name: "enemies" if name in ("zombie", "runner", "bloater") else
              "bosses" if name == "boss" else "heroes" for name in names}
    for name, group in groups.items():
        make_walk(name, ART / group, args.out / group)

    # Contact sheet for quick visual check.
    sheet = Image.new("RGBA", (4 * 260, len(names) * 220), (59, 42, 26, 255))
    for r, n in enumerate(names):
        for i in range(4):
            with Image.open(args.out / groups[n] / f"{n}_walk{i}.png") as f:
                f.thumbnail((250, 210))
                sheet.alpha_composite(f, (i * 260 + 5, r * 220 + 5))
    args.preview.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(args.preview)


if __name__ == "__main__":
    main()

"""Prepare static sprites and four-frame walk sheets for the game (Pillow).

Run: python tools/sprites/prepare_sprites.py [--src DIR] [--out DIR]
"""
from argparse import ArgumentParser
from itertools import groupby
from pathlib import Path

from PIL import Image, ImageChops, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "source_art/sprites"
OUT = ROOT / "assets/sprites"

# Sprite category, content ID, target height.
SPRITES = (
    ("heroes", "pastor", 192),
    ("heroes", "burrito", 192),
    ("heroes", "churro", 192),
    ("heroes", "elote", 192),
    ("heroes", "quesadilla", 192),
    ("enemies", "zombie", 192),
    ("enemies", "runner", 192),
    ("enemies", "bloater", 192),
    ("enemies", "armored", 200),
    ("enemies", "spitter", 192),
    ("enemies", "swarm", 128),
    ("enemies", "looter", 192),
    ("enemies", "charger", 200),
    ("enemies", "summoner", 208),
    ("bosses", "boss", 320),
    ("bosses", "mariachi", 320),
    ("bosses", "luchador", 320),
)
OPTIONAL_BOSSES = ("mariachi", "luchador")
# Static destructible props: content ID and target height.
PROPS = (
    ("crate", 160),
    ("pinata", 176),
    ("basket", 150),
)


def alpha_mask(im):
    # Ignore faint halos when locating the opaque artwork.
    return im.getchannel("A").point(lambda v: 255 if v > 20 else 0)


def alpha_gaps(mask):
    """Project alpha onto x and yield internal empty runs as half-open ranges."""
    box = mask.getbbox()
    if box is None:
        return
    left, top, right, bottom = box
    for empty, columns in groupby(
        range(left, right), lambda x: mask.crop((x, top, x + 1, bottom)).getbbox() is None
    ):
        if empty:
            gap = list(columns)
            yield gap[0], gap[-1] + 1


def resize_h(im, height):
    width = max(1, round(im.width * height / im.height))
    return im.resize((width, height), Image.Resampling.LANCZOS)


def split_by_components(sheet, mask, count=4):
    """Extract the largest connected poses and attach smaller blobs to the nearest body."""
    step = 6
    small = mask.resize((max(1, sheet.width // step), max(1, sheet.height // step)), Image.Resampling.BOX).point(lambda v: 255 if v > 0 else 0)
    w, h = small.size
    px = small.load()
    label = [[0] * w for _ in range(h)]
    boxes, areas = {}, {}
    n = 0
    for y0 in range(h):
        for x0 in range(w):
            if px[x0, y0] and not label[y0][x0]:
                n += 1
                stack = [(x0, y0)]
                label[y0][x0] = n
                x_min = x_max = x0
                y_min = y_max = y0
                area = 0
                while stack:
                    x, y = stack.pop()
                    area += 1
                    x_min, x_max, y_min, y_max = min(x_min, x), max(x_max, x), min(y_min, y), max(y_max, y)
                    for dx in (-2, -1, 0, 1, 2):
                        for dy in (-2, -1, 0, 1, 2):
                            xx, yy = x + dx, y + dy
                            if 0 <= xx < w and 0 <= yy < h and px[xx, yy] and not label[yy][xx]:
                                label[yy][xx] = n
                                stack.append((xx, yy))
                boxes[n], areas[n] = (x_min, y_min, x_max, y_max), area
    bodies = sorted(sorted(areas, key=areas.get, reverse=True)[:count], key=lambda k: boxes[k][0])
    if len(bodies) != count:
        return []

    def gap(a, b):
        ax0, ay0, ax1, ay1 = boxes[a]
        bx0, by0, bx1, by1 = boxes[b]
        return max(bx0 - ax1, ax0 - bx1, 0) + max(by0 - ay1, ay0 - by1, 0)

    owner = {k: k for k in bodies}
    for k in areas:
        if k not in owner:
            owner[k] = min(bodies, key=lambda body: gap(k, body))
    poses = []
    for body in bodies:
        keep = Image.new("L", (w, h), 0)
        kp = keep.load()
        for y in range(h):
            for x in range(w):
                if label[y][x] and owner[label[y][x]] == body:
                    kp[x, y] = 255
        keep = keep.resize(sheet.size, Image.Resampling.NEAREST).filter(ImageFilter.MaxFilter(2 * step + 1))
        alpha = ImageChops.multiply(sheet.getchannel("A"), keep)
        pose = sheet.copy()
        pose.putalpha(alpha)
        poses.append(pose.crop(alpha.point(lambda v: 255 if v > 20 else 0).getbbox()))
    return poses


def sheet_poses(sheet, count):
    mask = alpha_mask(sheet)
    # Reject gaps at the outer edges (e.g. between a stray pixel and frame 1).
    margin = sheet.width // 8
    gaps = [(a, b) for a, b in alpha_gaps(mask) if margin < (a + b) // 2 < sheet.width - margin]
    widest = sorted(gaps, key=lambda gap: gap[1] - gap[0], reverse=True)[:count - 1]
    if len(widest) == count - 1:
        cuts = [0, *sorted((a + b) // 2 for a, b in widest), sheet.width]
        poses = []
        for left, right in zip(cuts, cuts[1:]):
            box = mask.crop((left, 0, right, sheet.height)).getbbox()
            if box is None or right - left < margin:
                return split_by_components(sheet, mask, count)
            x0, y0, x1, y1 = box
            poses.append(sheet.crop((left + x0, y0, left + x1, y1)))
        return poses
    return split_by_components(sheet, mask, count)


def walk_frames(sheet, height, count=4):
    poses = sheet_poses(sheet, count)
    if len(poses) != count:
        return []
    # Put the bbox centers on the same axis and their feet on the same baseline.
    width = max(pose.width for pose in poses)
    bottom = max(pose.height for pose in poses)
    frames = []
    for pose in poses:
        canvas = Image.new("RGBA", (width, bottom))
        canvas.paste(pose, ((width - pose.width) // 2, bottom - pose.height))
        frames.append(resize_h(canvas, height))
    return frames


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--src", type=Path, default=SRC)
    parser.add_argument("--out", type=Path, default=OUT)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    for category, name, height in SPRITES:
        src = args.src / category
        out = args.out / category
        out.mkdir(parents=True, exist_ok=True)
        unarmed = src / f"{name}_unarmed.png"
        use_unarmed = category == "heroes" and unarmed.is_file()
        static_source = unarmed if use_unarmed else src / f"{name}.png"
        if static_source.is_file() or name not in OPTIONAL_BOSSES:
            with Image.open(static_source) as im:
                rgba = im.convert("RGBA")
                static = resize_h(rgba.crop(alpha_mask(rgba).getbbox()), height)
            static.save(out / f"{name}.png", optimize=True)
            print(f"{name}: {static.size}")

        if use_unarmed:
            from generate_walk_frames import make_walk

            make_walk(name, out, out)
            continue

        source = src / f"{name}_walk.png"
        try:
            with Image.open(source) as im:
                frames = walk_frames(im.convert("RGBA"), height)
        except FileNotFoundError:
            if name not in OPTIONAL_BOSSES:
                print(f"WARNING: {source.name} is missing; leaving {name} walk frames unchanged")
            continue
        if len(frames) != 4:
            print(f"WARNING: {source.name} does not separate into four frames; leaving {name} walk frames unchanged")
            continue
        for index, frame in enumerate(frames):
            frame.save(out / f"{name}_walk{index}.png", optimize=True)
        print(f"{name}: four walk frames, {frames[0].size}")


    props_out = args.out / "props"
    props_out.mkdir(exist_ok=True)
    for name, height in PROPS:
        source = args.src / "props" / f"{name}.png"
        if not source.is_file():
            continue
        with Image.open(source) as im:
            rgba = im.convert("RGBA")
            prop = resize_h(rgba.crop(alpha_mask(rgba).getbbox()), height)
        prop.save(props_out / f"prop_{name}.png", optimize=True)
        print(f"prop_{name}: {prop.size}")

    for id in ("boss", *OPTIONAL_BOSSES):
        source = args.src / "bosses" / f"{id}_attack.png"
        if not source.is_file():
            continue
        with Image.open(source) as im:
            frames = walk_frames(im.convert("RGBA"), 320, 2)
        if not frames:
            print(f"WARNING: {source.name} does not separate into two frames; leaving attack frames unchanged")
        for index, frame in enumerate(frames):
            frame.save(args.out / "bosses" / f"{id}_attack{index}.png", optimize=True)

    source = args.src / "projectiles/proj_boss.png"
    if source.is_file():
        out = args.out / "projectiles"
        out.mkdir(exist_ok=True)
        with Image.open(source) as im:
            icons = sheet_poses(im.convert("RGBA"), 2)
        if not icons:
            print(f"WARNING: {source.name} does not separate into two icons; leaving projectile icons unchanged")
        for name, icon in zip(("note", "star"), icons):
            icon.thumbnail((64, 64), Image.Resampling.LANCZOS)
            canvas = Image.new("RGBA", (64, 64))
            canvas.paste(icon, ((64 - icon.width) // 2, (64 - icon.height) // 2))
            canvas.save(out / f"proj_{name}.png", optimize=True)


if __name__ == "__main__":
    main()

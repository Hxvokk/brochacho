"""Slice the 4×4 stat atlas into UI textures. Run with Python and Pillow."""
from argparse import ArgumentParser
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
# Row-major source order, using the keys in Data.STATS.
STATS = (
    "hp", "regen", "lifesteal", "dmg",
    "melee_dmg", "ranged_dmg", "atk_speed", "crit",
    "armor", "dodge", "speed", "pickup",
    "coin_gain", "harvest", "xp_gain", "luck",
)


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "assets/icons/stats")
    out = parser.parse_args().out
    with Image.open(ROOT / "source_art/icons/stat_icons_sheet.png") as source:
        if source.size != (2048, 2048):
            raise ValueError("Expected a 2048×2048 stat atlas")
        sheet = source.convert("RGBA")
    out.mkdir(parents=True, exist_ok=True)
    for i, key in enumerate(STATS):
        x, y = i % 4 * 512, i // 4 * 512
        cell = sheet.crop((x, y, x + 512, y + 512))
        cell.resize((64, 64), Image.Resampling.LANCZOS).save(out / f"{key}.png", optimize=True)


if __name__ == "__main__":
    main()

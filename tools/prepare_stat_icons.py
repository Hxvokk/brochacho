"""Slice the 4×4 stat atlas into UI textures. Run with Python and Pillow."""
from pathlib import Path

from PIL import Image

ICONS = Path(__file__).resolve().parents[1] / "assets/icons"
# Row-major source order, using the keys in Data.STATS.
STATS = (
    "hp", "regen", "lifesteal", "dmg",
    "melee_dmg", "ranged_dmg", "atk_speed", "crit",
    "armor", "dodge", "speed", "pickup",
    "coin_gain", "harvest", "xp_gain", "luck",
)


def main():
    with Image.open(ICONS / "iconos_stats.png") as source:
        if source.size != (2048, 2048):
            raise ValueError("Expected a 2048×2048 stat atlas")
        sheet = source.convert("RGBA")
    out = ICONS / "stats"
    out.mkdir(exist_ok=True)
    for i, key in enumerate(STATS):
        x, y = i % 4 * 512, i // 4 * 512
        cell = sheet.crop((x, y, x + 512, y + 512))
        cell.resize((64, 64), Image.Resampling.LANCZOS).save(out / f"{key}.png", optimize=True)


if __name__ == "__main__":
    main()

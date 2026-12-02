"""Prepare the night-market UI and resize upgrade icons in place (Pillow).

Run: python tools/prepare_ui.py (UI and legacy icons), --new-upgrades, --card-frames, --hud, --shop, --portraits, --heroes, --screens, --picante or --results
"""
from collections import deque
from pathlib import Path
import sys

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "referencias/ui"
OUT = ROOT / "assets/ui"
RESAMPLE = Image.Resampling.LANCZOS
UPGRADES = ("batidor", "botas", "caldo", "canasto", "delantal", "guantes", "mirilla", "pulmones")


def source(name):
    with Image.open(SRC / f"{name}.png") as im:
        return im.convert("RGBA")


def trim(im):
    # Discard stray near-transparent pixels outside the actual artwork.
    return im.crop(im.getchannel("A").point(lambda alpha: 255 if alpha > 20 else 0).getbbox())


def save(im, name, size):
    im.resize(size, RESAMPLE).save(OUT / f"{name}.png", optimize=True)


def title_plaque():
    im = source("inicio_var1")
    # Trace the outside of the sign, in normalized 2000×1125 mockup coordinates.
    outline = [(966, 218), (1046, 194), (1054, 177), (1163, 151), (1278, 137),
               (1302, 116), (1351, 115), (1390, 109), (1418, 98), (1445, 109),
               (1481, 115), (1533, 116), (1555, 135), (1686, 151), (1784, 176),
               (1793, 195), (1869, 215), (1857, 258), (1848, 294), (1838, 354),
               (1829, 392), (1835, 408), (1819, 445), (1806, 452), (1747, 433),
               (1754, 415), (1651, 392), (1540, 378), (1510, 400), (1452, 404),
               (1418, 422), (1390, 407), (1325, 404), (1290, 381), (1178, 395),
               (1085, 420), (1094, 435), (1028, 454), (1009, 447), (999, 397),
               (990, 375), (992, 346), (980, 290), (978, 271)]
    mask = Image.new("L", im.size)
    ImageDraw.Draw(mask).polygon([(round(x * im.width / 2000), round(y * im.height / 1125))
                                  for x, y in outline], fill=255)
    im.putalpha(mask)
    plaque = trim(im)
    save(plaque, "title_plaque", (900, round(900 * plaque.height / plaque.width)))


def clean_frame_edges(im):
    # Grow the nearest solid RGB into low-alpha pixels (pixel-grid distance).
    # Preserve alpha, except for a short fade at the sheet cuts to avoid seams.
    width, height = im.size
    pixels = list(im.get_flattened_data() if hasattr(im, "get_flattened_data") else im.getdata())
    filled = bytearray(alpha >= 240 for _, _, _, alpha in pixels)
    queue = deque(i for i, solid in enumerate(filled) if solid)
    colors = [pixel[:3] for pixel in pixels]
    while queue:
        i = queue.popleft()
        x, y = i % width, i // width
        for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < width and 0 <= ny < height:
                j = ny * width + nx
                if not filled[j]:
                    filled[j] = 1
                    colors[j] = colors[i]
                    queue.append(j)
    for i, (r, g, b, alpha) in enumerate(pixels):
        x, y = i % width, i // width
        edge = min(x, width - 1 - x, y, height - 1 - y)
        alpha = round(alpha * min(1, edge / 5))
        # Keep the real glow hue; blend only the almost invisible fringe.
        mix = max(0, min(1, (alpha - 3) / 9))
        rgb = tuple(round(solid + (pixel - solid) * mix)
                    for solid, pixel in zip(colors[i], (r, g, b))) if mix < 1 else (r, g, b)
        pixels[i] = (*rgb, alpha)
    im.putdata(pixels)


def prepare_card_frames():
    OUT.mkdir(parents=True, exist_ok=True)
    sheet = source("marco_tarjeta_nivel")
    for tier in range(1, 5):
        center = round((tier - 0.5) * sheet.width / 4)
        # Same centered 802×1196 crop, retaining each tier's glow.
        cell = sheet.crop((center - 401, 10, center + 401, sheet.height - 10))
        frame = cell.resize((360, 540), RESAMPLE)
        clean_frame_edges(frame)
        frame.save(OUT / f"card_frame_{tier}.png", optimize=True)


def prepare_hud():
    folder = OUT / "hud"
    folder.mkdir(parents=True, exist_ok=True)
    sizes = {"panel_vida": (480, 200), "barra_marco": (640, 64),
             "chapa_nivel": (144, 48), "panel_ronda": (300, 180),
             "liston_ronda": (248, 80), "cadena_panel": (56, 336)}
    icons = ("corazon", "moneda", "nodo_vacio", "nodo_lleno", "calavera_final")
    for stem, size in (*sizes.items(), *((name, (96, 96)) for name in icons)):
        art = trim(source(f"piezas/hud_{stem}"))
        if stem in icons:
            art.thumbnail(size, RESAMPLE)
            texture = Image.new("RGBA", size)
            texture.paste(art, ((size[0] - art.width) // 2, (size[1] - art.height) // 2))
        else:
            texture = art.resize(size, RESAMPLE)
        darken_transparent_fringe(texture)
        texture.save(folder / f"{stem}.png", optimize=True)


def darken_transparent_fringe(texture):
    # The pieces have dark outlines. Remove gray RGB without changing alpha.
    pixels = texture.load()
    for y in range(texture.height):
        for x in range(texture.width):
            r, g, b, a = pixels[x, y]
            if a < 24:
                pixels[x, y] = (r * a // 24, g * a // 24, b * a // 24, a)


def prepare_picante():
    sheet = source("piezas/peligro_emblemas")
    width, height = sheet.width // 3, sheet.height // 2
    # Validate each cell boundary against the real alpha, not the preview matte.
    alpha = sheet.getchannel("A")
    cuts = [(x - 2, 0, x + 2, sheet.height) for x in (width, 2 * width)]
    cuts.append((0, height - 2, sheet.width, height + 2))
    if sheet.size != (3 * width, 2 * height) or any(alpha.crop(cut).getbbox() for cut in cuts):
        raise ValueError("Expected a 3×2 Picante emblem grid with transparent gutters")
    emblems = []
    for row in range(2):
        for col in range(3):
            cell = sheet.crop((col * width, row * height, (col + 1) * width, (row + 1) * height))
            box = cell.getchannel("A").point(lambda a: 255 if a > 20 else 0).getbbox()
            if box is None:
                raise ValueError(f"Empty Picante emblem at row {row + 1}, column {col + 1}")
            left, top, right, bottom = box
            art = cell.crop((left - 6, top - 6, right + 6, bottom + 6))
            darken_transparent_fringe(art)
            art.thumbnail((180, 180), RESAMPLE)
            texture = Image.new("RGBA", (192, 192))
            texture.paste(art, ((192 - art.width) // 2, (192 - art.height) // 2))
            darken_transparent_fringe(texture)
            emblems.append(texture)
    folder = OUT / "screens"
    folder.mkdir(parents=True, exist_ok=True)
    for i, emblem in enumerate(emblems, 1):
        emblem.save(folder / f"picante_{i}.png", optimize=True)


def prepare_results():
    sheet = source("piezas/resultado_emblemas")
    width = sheet.height
    if sheet.width != 2 * width or sheet.getchannel("A").crop(
            (width - 2, 0, width + 2, width)).getbbox():
        raise ValueError("Expected two square result cells with a transparent gutter")
    folder = OUT / "screens"
    folder.mkdir(parents=True, exist_ok=True)
    for col, name in enumerate(("derrota", "victoria")):
        art = trim(sheet.crop((col * width, 0, (col + 1) * width, width)))
        darken_transparent_fringe(art)
        art.thumbnail((244, 244), RESAMPLE)
        texture = Image.new("RGBA", (256, 256))
        texture.paste(art, ((256 - art.width) // 2, (256 - art.height) // 2))
        darken_transparent_fringe(texture)
        texture.save(folder / f"resultado_{name}.png", optimize=True)


def prepare_screens():
    folder = OUT / "screens"
    folder.mkdir(parents=True, exist_ok=True)
    plate = trim(source("piezas/creditos_placa_integrante")).resize((640, 160), RESAMPLE)
    darken_transparent_fringe(plate)
    plate.save(folder / "placa_integrante.png", optimize=True)

    sheet = source("piezas/ayuda_iconos")
    solid = sheet.getchannel("A").point(lambda a: 255 if a >= 192 else 0)

    def bands(mask):
        # The discs leave empty projection bands between rows and columns.
        active = [mask.crop((x, 0, x + 1, mask.height)).getbbox() is not None
                  for x in range(mask.width)]
        edges = [i for i, (left, right) in enumerate(zip([False] + active, active + [False]))
                 if left != right]
        return list(zip(edges[::2], edges[1::2]))

    columns = bands(solid)
    rows = bands(solid.transpose(Image.Transpose.TRANSPOSE))
    if len(columns) != 3 or len(rows) != 2:
        raise ValueError(f"Expected 3×2 help icon grid, found {len(columns)}×{len(rows)}")
    for i, (x0, y0, x1, y1) in enumerate((x0, y0, x1, y1)
            for y0, y1 in rows for x0, x1 in columns):
        art = sheet.crop((x0 - 3, y0 - 3, x1 + 3, y1 + 3))
        art.thumbnail((126, 126), RESAMPLE)
        texture = Image.new("RGBA", (128, 128))
        texture.paste(art, ((128 - art.width) // 2, (128 - art.height) // 2))
        darken_transparent_fringe(texture)
        texture.save(folder / f"ayuda_{i + 1}.png", optimize=True)


def prepare_shop():
    folder = OUT / "shop"
    folder.mkdir(parents=True, exist_ok=True)
    sizes = {"cabecera": (1024, 128), "titulo_pergamino": (630, 96),
             "boton_dorado": (480, 96), "boton_bronce": (320, 76),
             "boton_icono": (80, 80), "boton_bloquear": (144, 36),
             "candado": (48, 48), "precio": (196, 60), "panel_stats": (480, 480),
             "pestana_activa": (216, 52), "pestana_inactiva": (216, 52),
             "panel_inventario": (560, 140), "ranura": (72, 72),
             "tira_clases": (480, 58), "chip_clase": (120, 32)}
    # Bottom of the tab and icon area, measured on each trimmed source.
    card_splits = {"carta_comun": (.090, .548), "carta_raro": (.090, .504),
                   "carta_epico": (.094, .503), "carta_legendario": (.085, .504)}
    for stem in card_splits:
        sizes[stem] = (330, 500)
    for stem, size in sizes.items():
        original = {"candado": "icono_candado", "carta_legendario": "tienda_carta_legendaria"}.get(stem, f"tienda_{stem}")
        art = trim(source(f"piezas/{original}"))
        if stem in card_splits:
            # Resample the three contiguous bands onto shared overlay geometry.
            tab, divider = (round(y * art.height) for y in card_splits[stem])
            src = (0, tab, divider, art.height)
            dst = (0, 46, 235, size[1])
            texture = Image.new("RGBA", size)
            for i in range(3):
                band = art.resize((size[0], dst[i + 1] - dst[i]), RESAMPLE,
                                  box=(0, src[i], art.width, src[i + 1]))
                texture.paste(band, (0, dst[i]))
        elif stem == "candado":
            art.thumbnail(size, RESAMPLE)
            texture = Image.new("RGBA", size)
            texture.paste(art, ((size[0] - art.width) // 2, (size[1] - art.height) // 2))
        else:
            texture = art.resize(size, RESAMPLE)
        darken_transparent_fringe(texture)
        texture.save(folder / f"{stem}.png", optimize=True)


def prepare_new_upgrades():
    for name in ("salsa", "monedero", "paso_ligero"):
        with Image.open(ROOT / "assets/icons" / f"{name}.png") as im:
            icon = im.convert("RGBA").resize((256, 256), RESAMPLE)
        icon.save(ROOT / "assets/upgrades" / f"{name}.png", optimize=True)


def hero_sprite(stem):
    with Image.open(ROOT / "assets/sprites" / f"{stem}_sinarma.png") as im:
        return trim(im.convert("RGBA"))


def prepare_portraits():
    with Image.open(OUT / "pastor_portrait.png") as pastor:
        size = pastor.size
    for stem in ("burrito", "churro", "elote", "quesadilla"):
        portrait = hero_sprite(stem)
        scale = min(size[0] / portrait.width, size[1] / portrait.height)
        portrait = portrait.resize((round(portrait.width * scale), round(portrait.height * scale)), RESAMPLE)
        canvas = Image.new("RGBA", size)
        canvas.paste(portrait, ((size[0] - portrait.width) // 2, (size[1] - portrait.height) // 2))
        canvas.save(OUT / f"{stem}_portrait.png", optimize=True)


def prepare_heroes():
    OUT.mkdir(parents=True, exist_ok=True)
    width, height = 520, 780
    margin = 12
    for stem in ("pastor", "burrito", "churro", "elote", "quesadilla"):
        with Image.open(ROOT / "assets/sprites" / f"heroe_{stem}.png") as original:
            art = trim(original.convert("RGBA"))
        # Share the silhouette height unless a wider pose hits the side margins.
        scale = min((height - 2 * margin) / art.height, (width - 2 * margin) / art.width)
        art = art.resize((round(art.width * scale), round(art.height * scale)), RESAMPLE)
        darken_transparent_fringe(art)
        canvas = Image.new("RGBA", (width, height))
        canvas.paste(art, ((width - art.width) // 2, height - margin - art.height))
        canvas.save(OUT / f"{stem}_card.png", optimize=True)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    save(trim(source("panel")), "panel", (384, 384))
    sheet = source("bot\N{LATIN SMALL LETTER O WITH ACUTE}n")
    # Horizontal cuts in the blank gaps between the four vertically stacked states.
    for name, top, bottom in zip(("normal", "focused", "pressed", "disabled"),
                                 (0, 548, 1040, 1470), (548, 1040, 1470, sheet.height)):
        save(trim(sheet.crop((0, top, sheet.width, bottom))), f"button_{name}", (384, 66))
    save(trim(source("banderin_de_papel")), "banderin_de_papel", (1920, 120))
    # Normalized straight inner opening: x=.087..=.913, y=.056..=.88.
    # The medallion, ornaments and bottom ribbon intrude into that opening.
    save(trim(source("marco_loteria")), "marco_loteria", (568, 880))
    title_plaque()
    # Same unarmed sprite as the gameplay asset, but sized for the tall menu card.
    portrait = hero_sprite("pastor")
    save(portrait, "pastor_portrait", (round(600 * portrait.width / portrait.height), 600))
    for name in UPGRADES:
        path = ROOT / "assets/upgrades" / f"{name}.png"
        with Image.open(path) as im:
            if im.size == (256, 256):
                continue
            icon = im.convert("RGBA").resize((256, 256), RESAMPLE)
        icon.save(path, optimize=True)


if __name__ == "__main__":
    if sys.argv[1:] == ["--new-upgrades"]:
        prepare_new_upgrades()
    elif sys.argv[1:] == ["--card-frames"]:
        prepare_card_frames()
    elif sys.argv[1:] == ["--hud"]:
        prepare_hud()
    elif sys.argv[1:] == ["--shop"]:
        prepare_shop()
    elif sys.argv[1:] == ["--portraits"]:
        prepare_portraits()
    elif sys.argv[1:] == ["--heroes"]:
        prepare_heroes()
    elif sys.argv[1:] == ["--results"]:
        prepare_results()
    elif sys.argv[1:] == ["--screens"]:
        prepare_screens()
    elif sys.argv[1:] == ["--picante"]:
        prepare_picante()
    else:
        main()

"""Regenerates docs/prompts/animacion.md and the prompt section of docs/prompts/armas.md (copy-paste ready).
Run: python tools/sprites/generate_prompts.py"""
from argparse import ArgumentParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
T = "Transparent background (PNG with alpha channel)"
FENCE = "```"

# ------------------------------------------------------------------ animation
ANIM = [
    ("burrito", "Burrito Tanque", "Burrito Tanque", "burrito_walk.png", "Heavy slow stomping walk, the shield stays strapped on the arm."),
    ("churro", "Churro Veloz", "Churro Veloz", "churro_walk.png", "Fast running cycle, leaning forward, a blade in each hand."),
    ("elote", "Elote Francotirador", "Elote Francotirador", "elote_walk.png", "Steady cautious walk, rifle held across the chest."),
    ("quesadilla", "Quesadilla Curativa", "Quesadilla Curativa", "quesadilla_walk.png", "Calm steady walk, the vials swing slightly on the bandolier."),
    ("zombie", "Zombi normal", "Normal Zombie", "zombie_walk.png", "Slow tired stumbling walk with uneven steps, arms hanging loosely in front."),
    ("runner", "Zombi rápido", "Fast Zombie", "runner_walk.png", "Fast running cycle, leaning far forward."),
    ("bloater", "Zombi gordo", "Fat Zombie", "bloater_walk.png", "Slow heavy waddling walk, belly swaying, arms swinging."),
    ("boss", "Jefe zombi", "Zombie Boss", "boss_walk.png", "Slow powerful stomping walk, the cleaver held low at the side."),
]


def walk(name, note):
    enemy = "This is a stylized video game enemy sprite, fantasy horror look, nothing graphic. " if "Zombie" in name else ""
    return (
        enemy + "Use EXACTLY the attached character (%s) with no design changes. Create a walk-cycle sprite sheet: "
        "4 frames in a single horizontal row on one image of 2048x682, each frame 512 wide, evenly spaced, "
        "character facing right, same size, same position, same colors, same gear and same proportions in every frame. "
        "Only the legs, arms and slight body bob change. Frame 1: contact pose, left foot forward. Frame 2: passing pose. "
        "Frame 3: contact pose, right foot forward. Frame 4: passing pose. %s %s, no shadow, no text, no frame borders, no frame lines."
        % (name, note, T)
    )


anim = [
    "# Prompts de animación (caminata de 4 cuadros) — copiar y pegar\n",
    "Ya tienes la caminata del Taco al Pastor. Estas son las de los demás.\n",
    "## Cómo usarlo (3 pasos)",
    "1. Abre el chat de ChatGPT y **adjunta la imagen del personaje** (el PNG de `source_art/sprites/` en la carpeta de su categoría).",
    "2. Copia y pega el prompt completo de ese personaje. No hay nada que editar.",
    "3. Descarga el PNG y guárdalo con la ruta y el nombre indicados abajo.\n",
    "Si el resultado trae fondo, escribe: *\"Regenerate it with a fully transparent background (PNG with alpha channel).\"*",
    "Si el personaje cambia de diseño entre cuadros, escribe: *\"The character changed. Use EXACTLY the attached image for all 4 frames.\"*\n",
    "---\n",
]
for i, (fid, label, name, fn, note) in enumerate(ANIM):
    anim.append("## %d. %s" % (i + 1, label))
    category = "heroes" if i < 4 else "enemies" if i < 7 else "bosses"
    anim.append("**Adjunta:** `source_art/sprites/%s/%s.png` · **Guardar como:** `source_art/sprites/%s/%s`\n" % (category, fid, category, fn))
    anim.append(FENCE + "\n" + walk(name, note) + "\n" + FENCE + "\n")
anim += [
    "---\n",
    "## Si ChatGPT no mantiene al personaje igual",
    "- Pide **un cuadro a la vez** con la imagen adjunta, y pega: `Now give me only frame 2 of the same walk cycle (passing pose), same character, transparent background.` Luego júntalos en Photopea (4 capas en un lienzo de 2048×682).",
    "- Si un zombi sigue siendo rechazado: en el prompt cambia la palabra `Zombie` por `monster` (por ejemplo `Normal Monster`) y vuelve a intentarlo. O sube primero la imagen y escribe solo: `Create a 4-frame walk cycle sprite sheet of this video game character, facing right, transparent background.`",
    "- Si te sigue fallando, no pasa nada: esos personajes se quedan con imagen fija y yo los animo por código, como ya pasa ahora.\n",
    "## Ataque (opcional, solo si sobra tiempo)",
    "Adjunta la imagen del personaje y pega:",
    FENCE,
    "Use EXACTLY the attached character with no design changes. Create 2 frames side by side on a 1024x682 image: frame 1 is the wind-up pose (weapon pulled back), frame 2 is the strike pose (weapon swung forward, body leaning). Facing right, same style, same size. %s, no text, no borders." % T,
    FENCE,
    "",
]


# ------------------------------------------------------------------ weapons
CHARS = [
    ("pastor", "Taco al Pastor",
     ["a taco-shop trompo knife", "an adobo-marinated machete", "a spinning trompo blade weapon with circular blades", "a heavy butcher's cleaver axe"],
     ["a pineapple launcher", "a bomb made from a red salsa jar with a fuse", "a dart gun loaded with cilantro darts", "a sawed-off shotgun built from tortilla-press parts"]),
    ("burrito", "Burrito Tanque",
     ["a heavy cast-iron frying pan weapon", "a huge molcajete stone hammer", "a steel rolling pin club", "a spiked metal shield made from a pot lid"],
     ["a bean shotgun with a wide barrel", "a massive rice cannon", "a pot launcher that throws explosive pots", "a rapid-fire bean machine gun"]),
    ("churro", "Churro Veloz",
     ["twin short blades made from golden churros", "a long whip made from a twisted churro", "a katana with a caramel-glass blade", "claw gauntlets made of cinnamon sticks"],
     ["sugar shuriken throwing stars", "a cinnamon-stick dart blower", "a boomerang shaped like a curved churro", "a light crossbow with churro bolts"]),
    ("elote", "Elote Francotirador",
     ["a spiked corn-cob mace on a chain", "a pair of serrated corn knives with knuckle guards", "a corn scythe with a broad curved blade", "a spiked corn-cob club"],
     ["a long-barreled sniper rifle made from a corn cob", "a rapid-fire machine gun that shoots corn kernels", "a grenade launcher that shoots popcorn grenades", "a precise twin-barrel pistol built from small corn cobs"]),
    ("quesadilla", "Quesadilla Curativa",
     ["a broad kitchen spatula as a weapon", "a large boiling ladle weapon", "a long grill fork with three prongs", "a hot griddle plate used as a weapon with a glowing hot edge"],
     ["a pistol that shoots melted cheese", "a bandolier throwing vials of green salsa", "a crossbow that fires nopal cactus spines", "a launcher that fires heavy cheese wheels"]),
]


def sheet(name, m, r):
    return (
        'Create an icon sheet of 8 weapons for the game character "%s" in the same dark, gritty graphic-novel style as the characters '
        "(bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn and scarred look, Mexican street-food theme).\n\n"
        "Layout: a grid of 4 columns x 2 rows on a single 2048x1024 image, each weapon in its own 512x512 cell, centered, with margin, "
        "same scale, no overlap, no grid lines, no text, no labels.\n"
        "Top row (melee, left to right): 1) %s, 2) %s, 3) %s, 4) %s.\n"
        "Bottom row (ranged, left to right): 5) %s, 6) %s, 7) %s, 8) %s.\n"
        "Each weapon is shown alone, diagonal angle, pointing up-right, made from kitchen and street-food elements turned into rugged, "
        "imposing weapons. %s." % ((name,) + tuple(m) + tuple(r) + (T,))
    )


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "docs/prompts")
    args = parser.parse_args()
    out = args.out
    source = ROOT / "docs/prompts/armas.md"
    out.mkdir(parents=True, exist_ok=True)
    (out / "animacion.md").write_text("\n".join(anim), encoding="utf-8")
    path = out / "armas.md"
    s = source.read_text(encoding="utf-8")
    s = s[: s.index("## Cómo pedirlos a ChatGPT")]
    s += "\n".join([
        "## Cómo pedirlos a ChatGPT (copiar y pegar)\n",
        "Una imagen por personaje con sus **8 iconos en una cuadrícula de 4×2**: fila de arriba cuerpo a cuerpo, fila de abajo a distancia, en el mismo orden de las tablas. Yo los recorto en 40 iconos.\n",
        "1. Abre la **misma conversación** que usaste para los sprites, para mantener el estilo oscuro.",
        "2. Copia y pega el prompt completo de cada personaje. No hay nada que editar.",
        "3. Descarga el PNG y guárdalo con la ruta y el nombre indicados abajo.\n",
        "Si el resultado trae fondo, escribe: *\"Regenerate it with a fully transparent background (PNG with alpha channel).\"*",
        "Si mezcla el orden o repite armas, escribe: *\"Keep exactly the order I listed, left to right, each weapon different.\"*\n",
        "---\n",
    ])
    for i, (fid, name, m, r) in enumerate(CHARS):
        s += "\n## %d. %s\n**Guardar como:** `source_art/sprites/weapons/weapons_%s.png`\n\n%s\n%s\n%s\n" % (i + 1, name, fid, FENCE, sheet(name, m, r), FENCE)
    s += "\n".join([
        "",
        "---\n",
        "## Si ChatGPT rechaza o mezcla los iconos",
        "- Pídelos en dos imágenes de 4 (una con la fila de cuerpo a cuerpo y otra con la de distancia).",
        "- Evita las palabras \"blood\", \"kill\" y \"gun that shoots people\". Ya usé \"launcher\" y \"dart gun\" en los prompts.",
        "",
    ])
    open(path, "w", encoding="utf-8").write(s)

    print("ok")


if __name__ == "__main__":
    main()

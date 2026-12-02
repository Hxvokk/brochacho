#!/usr/bin/env python3
"""Historical planner for the executed restructure; do not rerun on the moved tree.

The recorded plan was executed on 2026-12-01. This planner writes the original
move table and summary; it does not move files or update references.
"""

import csv
import hashlib
import io
import re
import struct
import subprocess
import unicodedata
from collections import Counter, defaultdict
from dataclasses import dataclass
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parents[2]
HEROES = 'pastor burrito churro elote quesadilla'.split()
ENEMIES = 'zombie runner bloater armored spitter swarm looter charger summoner'.split()
BOSSES = 'boss mariachi luchador'.split()
GROUPS = {'heroes': HEROES, 'enemies': ENEMIES, 'bosses': BOSSES}
ORIGINAL_IDS = dict(zip(
    ['Taco al Pastor', 'Burrito Tanque', 'Churro Veloz', 'Elote Francotirador',
     'Quesadilla Curativa', 'Zombie Normal', 'Zombie Veloz', 'Zombie Gordo',
     'Zombie Acorazado', 'Zombie Escupidor', 'Zombie Enjambre', 'Zombie Costalero',
     'Zombie Embestidor', 'Zombie Invocador', 'Jefe Zombie', 'Mariachi Zombie', 'Luchador Zombie'],
    HEROES + ENEMIES + BOSSES, strict=True,
))
PROPS = {'Caja': 'crate', 'Pinata': 'pinata', 'Canasta': 'basket'}
SHEETS = {'iconos_stats': 'stat_icons_sheet', 'salsa': 'upgrade_salsa',
          'monedero': 'upgrade_monedero', 'paso_ligero': 'upgrade_paso_ligero'}
BROTATO = {
    'in game': 'in_game', 'menu': 'menu', 'seleccion de personajes': 'character_select',
    'seleccion de arma inicial': 'weapon_select', 'seleccion de dificultad': 'difficulty_select',
    'seleccion de aumento de stats': 'levelup_select', 'tienda': 'shop',
    'opcion de combinar la misma arma': 'weapon_merge',
}
MOCKUPS = {
    'inicio_var1': 'main_menu_v1', 'inicio_var2': 'main_menu_v2', 'opciones': 'options',
    'hud_ingame': 'hud', 'level_up': 'level_up', 'tienda': 'shop', 'pausa': 'pause',
    'como_jugar': 'how_to_play', 'elegi_personaje': 'character_select', 'elige_arma': 'weapon_select',
    'peligro': 'picante_select', 'derrota': 'defeat', 'victoria': 'victory', 'creditos': 'credits',
}
PIECES = {
    'panel': 'panel', 'botón': 'button_states', 'banderin_de_papel': 'papel_picado_banner',
    'marco_loteria': 'lottery_frame', 'marco_tarjeta_nivel': 'level_card_frames',
    'resultado_emblemas': 'result_emblems', 'ayuda_iconos': 'how_to_play_icons',
    'peligro_emblemas': 'picante_emblems', 'creditos_placa_integrante': 'credits_member_plate',
    'icono_candado': 'padlock_icon',
}
HUD = dict(zip(
    'barra_marco cadena_panel calavera_final chapa_nivel corazon liston_ronda moneda nodo_lleno nodo_vacio panel_ronda panel_vida'.split(),
    'bar_frame chain_panel end_skull level_badge heart round_ribbon coin filled_node empty_node round_panel health_panel'.split(),
    strict=True,
))
SHOP = dict(zip(
    ('boton_bloquear boton_bronce boton_dorado boton_icono cabecera candado carta_comun carta_epico '
     'carta_legendario carta_raro chip_clase panel_inventario panel_stats pestana_activa pestana_inactiva '
     'precio ranura tira_clases titulo_pergamino').split(),
    ('lock_button bronze_button gold_button icon_button header padlock common_card epic_card '
     'legendary_card rare_card class_chip inventory_panel stats_panel active_tab inactive_tab '
     'price slot class_strip scroll_title').split(), strict=True,
))
DOCS = {
    'DOCUMENTACION.md': 'documentacion.md', 'Estilo_musical.md': 'prompts/musica.md',
    'asignaci_n_y_r_brica_de_evaluaci_n.md': 'proyecto/rubrica_evaluacion.md',
    'propuesta_de_mejoras_del_juego.md': 'proyecto/propuesta_de_mejoras.md',
    **{f'PLAN_{name.upper()}.md': f'planes/plan_{name}.md'
       for name in ('estructura', 'mejoras', 'referencias_brotato')},
    **{f'PROMPTS_{name.upper()}.md': f'prompts/{name}.md'
       for name in ('ui', 'sprites', 'animacion', 'armas', 'items', 'jefes', 'sin_armas', 'pendientes')},
}
TOOLS = {
    'gen_prompts.py': ('sprites/generate_prompts.py', 'Lee/reemplaza secciones de PROMPTS_ARMAS.md y escribe PROMPTS_ANIMACION.md; actualizar docs/prompts, rutas incluidas en los textos y cálculo de la raíz.'),
    'make_audio.py': ('audio/generate_audio.py', 'Salida assets/audio: separar efectos (sfx/) de music.wav generado (music/); recalcular la raíz.'),
    'make_cursor_sfx.py': ('audio/generate_cursor_sfx.py', 'Salida assets/audio → assets/audio/sfx; recalcular la raíz.'),
    'make_icons.py': ('icons/export_weapon_icons.py', 'Lee weapons_<id>.png desde SRC de prepare_sprites y scripts/data.gd; actualizar import entre carpetas y SRC a source_art/sprites/weapons; salidas a weapons/ y weapons_hires/.'),
    'make_item_icons.py': ('icons/export_item_icons.py', 'Lee items_N.png desde SRC de prepare_sprites y scripts/data.gd; actualizar imports entre carpetas (usa también make_icons), SRC a source_art/sprites/items y salida a assets/icons/items.'),
    'make_walk.py': ('sprites/generate_walk_frames.py', 'Lee/escribe assets/art → assets/sprites por categoría; vista previa shots/walk_sheet.png → captures/walk_sheet.png; recalcular la raíz.'),
    'prepare_extras.py': ('sprites/prepare_ground_and_pickup.py', 'Lee ground_varN.* y tamal_suerte.png de assets/sprites → source_art/sprites/backgrounds e items; salidas ground_N.png y tamal.png a assets/backgrounds y assets/icons/items; recalcular la raíz.'),
    'prepare_fx.py': ('fx/prepare_effects.py', 'Lee assets/fx → source_art/fx; escribe assets/fx_game → assets/fx; recalcular la raíz.'),
    'prepare_sprites.py': ('sprites/prepare_sprites.py', 'Lee assets/sprites → source_art/sprites (categorías y nombres nuevos); escribe assets/art → assets/sprites (categorías); recalcular la raíz.'),
    'prepare_stat_icons.py': ('icons/export_stat_icons.py', 'Lee assets/icons/iconos_stats.png → source_art/icons/stat_icons_sheet.png; conserva assets/icons/stats como salida; recalcular la raíz.'),
    'prepare_ui.py': ('ui/prepare_ui.py', 'Lee referencias/ui (incl. piezas), assets/sprites (retratos/cartas) y assets/icons (hojas de mejoras) → source_art/ui, source_art/sprites/heroes y source_art/icons; actualizar nombres y salidas de assets/ui y assets/icons/upgrades; recalcular la raíz.'),
    'run_smoke.sh': ('run_smoke.sh', 'La ubicación y res://tests/smoke.gd no cambian; no requiere actualizar rutas propias.'),
}
MARKERS = {
    'assets/fx/.gdignore': ('source_art/.gdignore', 'Protege todos los originales; jamás dejarlo en assets/fx.'),
    'assets/sprites/.gdignore': ('source_art/sprites/.gdignore', 'Redundante bajo source_art; jamás dejarlo en assets/sprites.'),
    'referencias/.gdignore': ('source_art/references/.gdignore', 'Redundante bajo source_art; conservar durante la migración.'),
    'shots/.gdignore': ('captures/.gdignore', 'Evita que Godot importe las capturas.'),
}
ROOT_FILES = {'.gitattributes', '.gitignore', 'main.tscn', 'project.godot', 'assets/icon.png'}
OUTPUTS = {'docs/planes/tabla_equivalencias.csv', 'docs/planes/tabla_resumen.md'}
TARGET_DIRS = set('''assets assets/audio/music assets/audio/sfx assets/backgrounds assets/fonts assets/fx
    assets/icons/items assets/icons/stats assets/icons/upgrades assets/icons/weapons assets/icons/weapons_hires
    assets/sprites/heroes assets/sprites/enemies assets/sprites/bosses assets/sprites/props assets/sprites/projectiles
    assets/ui/skin assets/ui/cards assets/ui/hud assets/ui/shop assets/ui/screens
    source_art source_art/fx source_art/icons source_art/references source_art/references/brotato
    source_art/sprites source_art/sprites/heroes source_art/sprites/enemies source_art/sprites/bosses
    source_art/sprites/items source_art/sprites/props source_art/sprites/projectiles source_art/sprites/weapons
    source_art/sprites/backgrounds source_art/sprites/needs_review source_art/ui/mockups source_art/ui/pieces
    docs docs/planes docs/prompts docs/proyecto docs/gdd docs/gdd/diagramas captures
    tools tools/audio tools/icons tools/sprites tools/ui tools/fx tools/restructure'''.split())


@dataclass(frozen=True)
class Row:
    old: str
    new: str
    kind: str
    reason: str


def snake(name):
    name = unicodedata.normalize('NFKD', name).encode('ascii', 'ignore').decode()
    name = re.sub(r'([A-Z])([A-Z][a-z])', r'\1_\2', name)
    name = re.sub(r'([a-z0-9])([A-Z])', r'\1_\2', name)
    return re.sub(r'[^a-z0-9]+', '_', name.lower()).strip('_')


def family(content_id):
    return next((group for group, ids in GROUPS.items() if content_id in ids), None)


def original(stem):
    content_id = ORIGINAL_IDS.get(stem)
    if content_id:
        return family(content_id), content_id
    if stem in PROPS:
        return 'props', PROPS[stem]
    if stem == 'taco_walk':
        return 'heroes', 'pastor_walk'
    content_id = re.sub(r'_(walk|attack)$', '', stem)
    if family(content_id):
        return family(content_id), stem
    for hero in HEROES:
        if stem == f'heroe_{hero}':
            return 'heroes', f'{hero}_card_art'
        if stem == f'{hero}_sinarma':
            return 'heroes', f'{hero}_unarmed'
        if stem == f'weapons_{hero}':
            return 'weapons', stem
    if re.fullmatch(r'items_\d+|tamal_suerte', stem):
        return 'items', stem
    if re.fullmatch(r'ground_var\d+', stem):
        return 'backgrounds', stem
    if stem.startswith('proj_'):
        return 'projectiles', stem
    return 'needs_review', snake(stem) or 'unnamed'


def propose(old):
    p = PurePosixPath(old)
    parent, name, stem, ext = p.parent.as_posix(), p.name, p.stem, p.suffix
    if old in MARKERS:
        return MARKERS[old]
    if old in ROOT_FILES | OUTPUTS or p.parts[0] in {'scripts', 'tests', 'odd'} or parent == 'tools/restructure':
        return old, 'Ubicación conservada.'
    if old in DOCS:
        return 'docs/' + DOCS[old], 'Documento en español, agrupado por finalidad.'
    if parent == 'tools' and name in TOOLS:
        return 'tools/' + TOOLS[name][0], 'Herramienta agrupada por finalidad; ver inventario de rutas.'
    if p.parts[0] == 'GDD_Brotato_completo':
        new = PurePosixPath('docs/gdd', *p.parts[1:-1], snake(stem) + ext.lower())
        return new.as_posix(), 'GDD en español; se conserva la numeración.'
    if parent == 'shots':
        return f'captures/{snake(stem)}{ext.lower()}', 'Captura de referencia visual; conservar el nombre si ya es snake_case.'
    if parent == 'assets/art':
        group = family(re.sub(r'_(?:walk[0-3]|attack[01])$', '', stem))
        if stem.startswith('prop_'):
            group = 'props'
        elif stem.startswith('proj_'):
            group = 'projectiles'
        if group:
            return f'assets/sprites/{group}/{name}', 'Sprite de juego; se conserva el ID y el fotograma.'
    if parent == 'assets/sprites':
        group, renamed = original(stem)
        reason = 'Original separado de los recursos de juego.' if group != 'needs_review' else 'needs_review: no se pudo identificar la función del original; propuesta provisional.'
        return f'source_art/sprites/{group}/{renamed}{ext.lower()}', reason
    if parent == 'assets/icons':
        sheet = stem in SHEETS
        expected = (2048, 2048) if sheet else (96, 96)
        with (ROOT / old).open('rb') as stream:
            header = stream.read(24)
        if header[:8] != b'\x89PNG\r\n\x1a\n' or struct.unpack('>II', header[16:24]) != expected:
            raise ValueError(f'Dimensiones inesperadas: {old}; se esperaba {expected}')
        return (f'source_art/icons/{SHEETS[stem]}.png', 'Hoja original de 2048 px.') if sheet else (f'assets/icons/weapons/{name}', 'Icono de arma de 96 px; ID intacto.')
    direct = {
        'assets/icons/hires': ('assets/icons/weapons_hires', 'Icono de arma de alta resolución; ID intacto.'),
        'assets/icons/stats': ('assets/icons/stats', 'Icono de estadística; ubicación conservada.'),
        'assets/items': ('assets/icons/items', 'Icono de ítem; ID intacto.'),
        'assets/upgrades': ('assets/icons/upgrades', 'Icono de mejora; ID intacto.'),
        'assets/fx': ('source_art/fx', 'Efecto original; mover antes que los efectos de juego.'),
        'assets/fx_game': ('assets/fx', 'Efecto de juego; destino sin .gdignore.'),
        'assets/audio': ('assets/audio/sfx', 'Efecto de sonido; no es música.'),
    }
    if parent in direct:
        folder, reason = direct[parent]
        return f'{folder}/{name}', reason
    if parent == 'assets/arena' and re.fullmatch(r'ground_var\d+', stem):
        return f'assets/backgrounds/{stem.replace("ground_var", "ground_")}{ext}', 'Suelo del juego.'
    if parent == 'assets/fonts':
        return f'assets/fonts/{snake(stem)}{ext.lower()}', 'Fuente o licencia; misma carpeta, nombre técnico normalizado.'
    if parent == 'assets/ui':
        if stem.startswith('button_') or stem in {'panel', 'title_plaque', 'marco_loteria', 'banderin_de_papel'}:
            renamed = PIECES.get(stem, stem)
            return f'assets/ui/skin/{renamed}{ext}', 'Pieza de la piel de la interfaz.'
        if re.fullmatch(r'card_frame_\d+|(?:' + '|'.join(HEROES) + r')_(?:card|portrait)', stem):
            return f'assets/ui/cards/{name}', 'Carta, retrato o marco de carta.'
    if parent == 'assets/ui/hud' and stem in HUD:
        return f'{parent}/{HUD[stem]}{ext}', 'Misma carpeta del HUD, nombre técnico en inglés.'
    if parent == 'assets/ui/shop' and stem in SHOP:
        return f'{parent}/{SHOP[stem]}{ext}', 'Misma carpeta de tienda, nombre técnico en inglés.'
    if parent == 'assets/ui/screens':
        renamed = {'resultado_derrota': 'defeat_result', 'resultado_victoria': 'victory_result'}.get(stem, stem.replace('ayuda_', 'help_'))
        return f'{parent}/{renamed}{ext}', 'Misma carpeta de pantallas; se conserva picante como término del juego.'
    if parent == 'referencias' and stem in BROTATO:
        return f'source_art/references/brotato/{BROTATO[stem]}{ext}', 'Captura de Brotato, no recurso de juego.'
    if parent == 'referencias/ui' and stem in MOCKUPS:
        reason = 'Maqueta de créditos obsoleta, conservada como referencia.' if stem == 'creditos' else 'Maqueta de interfaz.'
        return f'source_art/ui/mockups/{MOCKUPS[stem]}{ext}', reason
    if parent in {'referencias/ui', 'referencias/ui/piezas'}:
        renamed = PIECES.get(stem, stem.replace('tienda_', 'shop_', 1))
        if stem in PIECES or stem.startswith(('hud_', 'tienda_')):
            return f'source_art/ui/pieces/{renamed}{ext}', 'Pieza original de interfaz.'
    if '__pycache__' in p.parts or ext.lower() in {'.tmp', '.pyc', '.pyo'}:
        return f'captures/{snake(stem) or "unnamed"}{ext.lower()}', 'Temporal generado; destino provisional si se conserva.'
    raise ValueError(f'Ruta sin clasificación: {old}')


def tracked_files():
    raw = subprocess.check_output(['git', 'ls-files', '-z'], cwd=ROOT)
    return sorted(p for p in raw.decode('utf-8').split('\0') if p)


def split_sidecar(path):
    for ext in ('.import', '.uid'):
        if path.endswith(ext):
            return path.removesuffix(ext), ext
    return path, ''


def candidates(bases):
    result = {'referencias/ui/piezas/creditos_placa_integrante.png': 'Placa de integrante obsoleta.'}
    hashes = defaultdict(list)
    for old in bases:
        if old in MARKERS or old in OUTPUTS:
            continue
        path = ROOT / old
        if '__pycache__' in PurePosixPath(old).parts or path.suffix.lower() in {'.tmp', '.pyc', '.pyo'}:
            result[old] = 'Temporal generado.'
        elif not path.stat().st_size:
            result[old] = 'Archivo vacío (no marcador de Godot).'
        else:
            with path.open('rb') as stream:
                hashes[hashlib.file_digest(stream, 'sha256').hexdigest()].append(old)
    for identical in hashes.values():
        if len(identical) > 1:
            first, *duplicates = sorted(identical, key=lambda p: (p in result, p))
            for old in duplicates:
                result.setdefault(old, f'Idéntico byte a byte a {first}; verificar su función antes de borrar.')
    return result


def plan(paths):
    children = defaultdict(list)
    bases = []
    for old in paths:
        base, ext = split_sidecar(old)
        if ext:
            children[base].append((old, ext))
        else:
            bases.append(old)
    if set(children) - set(bases):
        raise ValueError(f'Sidecars sin recurso rastreado: {sorted(set(children) - set(bases))}')
    proposed = {old: propose(old) for old in bases}
    delete = candidates(bases)
    rows, collisions, used = {}, [], {}
    # Give unchanged paths first claim, and reserve the full asset/sidecar bundle together.
    for old in sorted(bases, key=lambda p: (proposed[p][0] != p, p)):
        destination, reason = proposed[old]
        new = destination
        bundle = [(old, ''), *children[old]]
        blockers = [used[new + ext] for _, ext in bundle if new + ext in used]
        number = 0
        while any(new + ext in used for _, ext in bundle):
            number += 1
            p = PurePosixPath(destination)
            new = (p.parent / f'needs_review_{number}' / p.name).as_posix()
        if number:
            collisions.append((old, destination, tuple(blockers), new))
            reason += ' needs_review: colisión; se separó la ruta sin cambiar el nombre ni el ID.'
        if old in delete:
            reason += ' Candidato a borrar (no se borra): ' + delete[old]
        for member, ext in bundle:
            target = new + ext
            kind = 'delete-candidate' if old in delete else 'keep' if member == target else 'move'
            rows[member] = Row(member, target, kind, f'Sidecar de {old}. {reason}' if ext else reason)
            used[target] = member
    return [rows[old] for old in paths], collisions


def allowed(path):
    p = PurePosixPath(path)
    parent = p.parent
    if re.fullmatch(r'needs_review_\d+', parent.name):
        parent = parent.parent
    base, _ = split_sidecar(path)
    return base in ROOT_FILES or parent.as_posix() in TARGET_DIRS or p.parts[0] in {'scripts', 'tests', 'odd'}


def validate(paths, rows):
    old = {row.old: row for row in rows}
    targets = {row.new for row in rows}
    checks = [
        ('Filas únicas, una por ruta de git', len(rows), len(paths) == len(rows) == len(old) and set(old) == set(paths)),
        ('Rutas rastreadas presentes en disco', len(paths), all((ROOT / p).is_file() for p in paths)),
        ('Destinos únicos', len(targets), len(targets) == len(rows)),
        ('Nombres ASCII, minúsculas, sin espacios ni acentos', len(rows), all(
            all(re.fullmatch(r'\.?[a-z0-9][a-z0-9_.]*', part) for part in PurePosixPath(p).parts) for p in targets)),
        ('Destinos dentro del árbol permitido', len(rows), all(allowed(p) for p in targets)),
    ]
    for suffix in ('.import', '.uid'):
        sidecars = [row for row in rows if row.old.endswith(suffix)]
        checks.append((f'Sidecars {suffix} emparejados', len(sidecars), all(
            row.new == old[row.old.removesuffix(suffix)].new + suffix for row in sidecars)))
    checks.append(('Intercambio FX y marcadores en sus destinos', len(MARKERS),
                   all(p not in targets for p in ('assets/fx/.gdignore', 'assets/sprites/.gdignore'))
                   and all(old[p].new == dest for p, (dest, _) in MARKERS.items())))
    for label, _, passed in checks:
        if not passed:
            raise ValueError(f'Falló la comprobación: {label}')
    return [(label, count) for label, count, _ in checks]


def old_references(rows):
    # Count every non-overlapping occurrence, not just lines. Include split path literals.
    prefixes = r'res://assets/|\b(?:assets/(?:art|sprites|icons|items|upgrades|ui|fx_game|fx|arena|audio|fonts)|referencias|shots|GDD_Brotato_completo|tools)(?=[/\s"\'`]|$)|["\']assets["\']\s*[,/]\s*["\'](?:art|sprites|icons|items|upgrades|ui|fx_game|fx|arena|audio|fonts)["\']|["\'](?:fx_game|fx)["\'](?=\s*/)'
    names = {PurePosixPath(row.old).name for row in rows if row.old != row.new and not split_sidecar(row.old)[1]}
    quoted = r'(?P<quote>["\'`])(?:' + '|'.join(re.escape(n) for n in sorted(names)) + r')(?P=quote)'
    pattern = re.compile(prefixes + '|' + quoted)
    for row in rows:
        if (PurePosixPath(row.old).suffix in {'.gd', '.godot', '.tscn', '.py', '.sh', '.md'}
                and row.old not in OUTPUTS and not row.old.startswith('tools/restructure/')):
            count = sum(1 for _ in pattern.finditer((ROOT / row.old).read_text(encoding='utf-8')))
            if count:
                yield row.old, count


def summary(rows, collisions, checks):
    text = ['# Resumen de equivalencias', '', 'Propuesta para revisión. No se movió ni borró ningún archivo.',
            '', '## Conteo por tipo', '']
    kinds = Counter(row.kind for row in rows)
    text.extend(f'- `{kind}`: {kinds[kind]}' for kind in ('move', 'keep', 'delete-candidate'))
    text.extend(['', '## Conteo por carpeta destino', ''])
    folders = Counter(PurePosixPath(row.new).parent.as_posix() for row in rows)
    text.extend(f'- `{folder}`: {count}' for folder, count in sorted(folders.items()))
    text.extend(['', '## Comprobaciones', ''])
    text.extend(f'- {label}: {count} (OK).' for label, count in checks)
    text.extend(['', '### Archivos `.uid`', ''])
    text.extend(f'- `{row.old}` → `{row.new}`' for row in rows if row.old.endswith('.uid'))
    text.extend(['', '## needs_review', ''])
    text.extend([f'- `{row.old}` → `{row.new}`: {row.reason}' for row in rows if 'needs_review:' in row.reason] or ['Ningún original sin clasificar.'])
    text.extend(['', '## Candidatos a borrar', ''])
    text.extend(f'- `{row.old}` → `{row.new}` (si se conserva): {row.reason}' for row in rows if row.kind == 'delete-candidate')
    text.extend(['', '## Colisiones', ''])
    text.extend([f'- `{old}` y {", ".join(f"`{p}`" for p in blockers)} reclamaban `{target}`; `{old}` se propone en `{resolved}`.'
                 for old, target, blockers, resolved in collisions] or ['Ninguna.'])
    root_docs = sum('/' not in row.old and row.old.endswith('.md') for row in rows)
    text.extend(['', '## Decisiones que tomé', '',
                 f'- Se contaron {root_docs} documentos Markdown en la raíz (el plan decía 14); se incluyeron todos.',
                 '- `referencias/ui/creditos.png` es obsoleto, pero se conserva como `source_art/ui/mockups/credits.png`. Su tipo es `move` porque cambia de ruta; no se propone borrarlo.',
                 '- Las capturas rastreadas, incluidas las variantes `Options*`, se conservan como referencias visuales; no se tratan como temporales por el solo hecho de haber sido generadas.',
                 '- `tools/run_smoke.sh` se conserva según el árbol del plan: no pertenece a una categoría de generación de recursos.',
                 '- Se renombraron las propuestas de archivos técnicos de HUD, tienda, pantallas, piel y fuentes sin cambiar sus subcarpetas existentes. Los nombres pedidos explícitamente para piezas fuente y capturas se conservan aunque tengan términos en español.',
                 '- La tabla incluye solo archivos ya rastreados: no se añaden filas para el README nuevo ni para `assets/audio/music/`.',
                 '- El `.gdignore` de FX pasa a la raíz de `source_art/`. Se conservan los marcadores anidados de originales, incluso los vacíos, y `captures/.gdignore` protege las capturas. En una futura ejecución, vaciar `assets/fx/` y `assets/sprites/` de originales y marcadores antes de trasladar recursos de juego.',
                 '- `assets/icon.png` sigue siendo el icono declarado en `project.godot`; se conserva junto a su `.import`.',
                 '', '## Rutas antiguas en código, pruebas, herramientas y documentos', '',
                 'Conteo léxico de prefijos, literales partidos y nombres antiguos entre comillas o acentos graves. Incluye menciones históricas y prefijos `res://assets/` que no necesariamente requieren reemplazo; no incluye sidecars.', ''])
    text.extend(f'- `{path}`: {count}' for path, count in old_references(rows))
    text.extend(['', '## Entradas y salidas de herramientas que hay que revisar', ''])
    text.extend(f'- `tools/{old}` → `tools/{new}`: {note}' for old, (new, note) in sorted(TOOLS.items()))
    return '\n'.join(text) + '\n'


def main():
    paths = tracked_files()
    rows, collisions = plan(paths)
    checks = validate(paths, rows)
    buffer = io.StringIO(newline='')
    writer = csv.writer(buffer, lineterminator='\n')
    writer.writerow(('old', 'new', 'kind', 'reason'))
    writer.writerows((row.old, row.new, row.kind, row.reason) for row in rows)
    output = buffer.getvalue()
    if len(list(csv.DictReader(io.StringIO(output)))) != len(paths):
        raise ValueError('El CSV serializado no contiene una fila por archivo rastreado.')
    report = summary(rows, collisions, checks)
    out = ROOT / 'docs/planes'
    out.mkdir(parents=True, exist_ok=True)
    (out / 'tabla_equivalencias.csv').write_text(output, encoding='utf-8', newline='\n')
    (out / 'tabla_resumen.md').write_text(report, encoding='utf-8', newline='\n')
    for label, count in checks:
        print(f'{label}: {count} (OK)')
    print(f'CSV: {len(rows)} filas; {dict(sorted(Counter(row.kind for row in rows).items()))}')
    print(f'Colisiones resueltas: {len(collisions)}')


if __name__ == '__main__':
    main()

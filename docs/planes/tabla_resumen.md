# Resumen de equivalencias

Registro histórico de la propuesta previa a la mudanza. Los conteos de ejecución figuran al final.

## Conteo por tipo

- `move`: 937
- `keep`: 60
- `delete-candidate`: 1

## Conteo por carpeta destino

- `.`: 4
- `assets`: 2
- `assets/audio/sfx`: 34
- `assets/backgrounds`: 8
- `assets/fonts`: 6
- `assets/fx`: 10
- `assets/icons/items`: 58
- `assets/icons/stats`: 32
- `assets/icons/upgrades`: 22
- `assets/icons/weapons`: 80
- `assets/icons/weapons_hires`: 80
- `assets/sprites/bosses`: 42
- `assets/sprites/enemies`: 90
- `assets/sprites/heroes`: 50
- `assets/sprites/projectiles`: 4
- `assets/sprites/props`: 6
- `assets/ui/cards`: 28
- `assets/ui/hud`: 22
- `assets/ui/screens`: 28
- `assets/ui/shop`: 38
- `assets/ui/skin`: 16
- `captures`: 117
- `docs`: 1
- `docs/gdd`: 1
- `docs/gdd/diagramas`: 42
- `docs/planes`: 3
- `docs/prompts`: 9
- `docs/proyecto`: 2
- `odd/tasks`: 1
- `scripts`: 4
- `source_art`: 1
- `source_art/fx`: 5
- `source_art/icons`: 8
- `source_art/references`: 1
- `source_art/references/brotato`: 8
- `source_art/sprites`: 1
- `source_art/sprites/backgrounds`: 4
- `source_art/sprites/bosses`: 9
- `source_art/sprites/enemies`: 18
- `source_art/sprites/heroes`: 20
- `source_art/sprites/items`: 5
- `source_art/sprites/projectiles`: 1
- `source_art/sprites/props`: 3
- `source_art/sprites/weapons`: 5
- `source_art/ui/mockups`: 14
- `source_art/ui/pieces`: 39
- `tests`: 4
- `tools`: 1
- `tools/audio`: 2
- `tools/fx`: 1
- `tools/icons`: 3
- `tools/sprites`: 4
- `tools/ui`: 1

## Comprobaciones

- Filas únicas, una por ruta de git: 998 (OK).
- Rutas rastreadas presentes en disco: 998 (OK).
- Destinos únicos: 998 (OK).
- Nombres ASCII, minúsculas, sin espacios ni acentos: 998 (OK).
- Destinos dentro del árbol permitido: 998 (OK).
- Sidecars .import emparejados: 352 (OK).
- Sidecars .uid emparejados: 4 (OK).
- Intercambio FX y marcadores en sus destinos: 4 (OK).

### Archivos `.uid`

- `scripts/data.gd.uid` → `scripts/data.gd.uid`
- `scripts/main.gd.uid` → `scripts/main.gd.uid`
- `tests/shot.gd.uid` → `tests/shot.gd.uid`
- `tests/smoke.gd.uid` → `tests/smoke.gd.uid`

## needs_review

Ningún original sin clasificar.

## Candidatos a borrar

- `referencias/ui/piezas/creditos_placa_integrante.png` → `source_art/ui/pieces/credits_member_plate.png` (si se conserva): Pieza original de interfaz. Candidato a borrar (no se borra): Placa de integrante obsoleta.

## Colisiones

Ninguna.

## Decisiones que tomé

- Se contaron 15 documentos Markdown en la raíz (el plan decía 14); se incluyeron todos.
- `referencias/ui/creditos.png` es obsoleto, pero se conserva como `source_art/ui/mockups/credits.png`. Su tipo es `move` porque cambia de ruta; no se propone borrarlo.
- Las capturas rastreadas, incluidas las variantes `Options*`, se conservan como referencias visuales; no se tratan como temporales por el solo hecho de haber sido generadas.
- `tools/run_smoke.sh` se conserva según el árbol del plan: no pertenece a una categoría de generación de recursos.
- Se renombraron las propuestas de archivos técnicos de HUD, tienda, pantallas, piel y fuentes sin cambiar sus subcarpetas existentes. Los nombres pedidos explícitamente para piezas fuente y capturas se conservan aunque tengan términos en español.
- La tabla incluye solo archivos ya rastreados: no se añaden filas para el README nuevo ni para `assets/audio/music/`.
- El `.gdignore` de FX pasa a la raíz de `source_art/`. Se conservan los marcadores anidados de originales, incluso los vacíos, y `captures/.gdignore` protege las capturas. En una futura ejecución, vaciar `assets/fx/` y `assets/sprites/` de originales y marcadores antes de trasladar recursos de juego.
- `assets/icon.png` sigue siendo el icono declarado en `project.godot`; se conserva junto a su `.import`.

## Rutas antiguas en código, pruebas, herramientas y documentos

Conteo léxico de prefijos, literales partidos y nombres antiguos entre comillas o acentos graves. Incluye menciones históricas y prefijos `res://assets/` que no necesariamente requieren reemplazo; no incluye sidecars.

- `DOCUMENTACION.md`: 54
- `Estilo_musical.md`: 11
- `GDD_Brotato_completo/GDD_Brotato.md`: 1
- `PLAN_ESTRUCTURA.md`: 52
- `PLAN_MEJORAS.md`: 1
- `PLAN_REFERENCIAS_BROTATO.md`: 3
- `PROMPTS_ANIMACION.md`: 22
- `PROMPTS_ARMAS.md`: 6
- `PROMPTS_ITEMS.md`: 34
- `PROMPTS_JEFES.md`: 14
- `PROMPTS_PENDIENTES.md`: 13
- `PROMPTS_SIN_ARMAS.md`: 9
- `PROMPTS_SPRITES.md`: 30
- `PROMPTS_UI.md`: 212
- `odd/tasks/brochacho.md`: 3
- `project.godot`: 1
- `scripts/main.gd`: 24
- `tests/shot.gd`: 5
- `tests/smoke.gd`: 27
- `tools/gen_prompts.py`: 14
- `tools/make_audio.py`: 3
- `tools/make_cursor_sfx.py`: 1
- `tools/make_icons.py`: 3
- `tools/make_item_icons.py`: 2
- `tools/make_walk.py`: 4
- `tools/prepare_extras.py`: 5
- `tools/prepare_fx.py`: 1
- `tools/prepare_sprites.py`: 24
- `tools/prepare_stat_icons.py`: 2
- `tools/prepare_ui.py`: 9
- `tools/run_smoke.sh`: 1

## Entradas y salidas de herramientas que hay que revisar

- `tools/gen_prompts.py` → `tools/sprites/generate_prompts.py`: Lee/reemplaza secciones de PROMPTS_ARMAS.md y escribe PROMPTS_ANIMACION.md; actualizar docs/prompts, rutas incluidas en los textos y cálculo de la raíz.
- `tools/make_audio.py` → `tools/audio/generate_audio.py`: Salida assets/audio: separar efectos (sfx/) de music.wav generado (music/); recalcular la raíz.
- `tools/make_cursor_sfx.py` → `tools/audio/generate_cursor_sfx.py`: Salida assets/audio → assets/audio/sfx; recalcular la raíz.
- `tools/make_icons.py` → `tools/icons/export_weapon_icons.py`: Lee weapons_<id>.png desde SRC de prepare_sprites y scripts/data.gd; actualizar import entre carpetas y SRC a source_art/sprites/weapons; salidas a weapons/ y weapons_hires/.
- `tools/make_item_icons.py` → `tools/icons/export_item_icons.py`: Lee items_N.png desde SRC de prepare_sprites y scripts/data.gd; actualizar imports entre carpetas (usa también make_icons), SRC a source_art/sprites/items y salida a assets/icons/items.
- `tools/make_walk.py` → `tools/sprites/generate_walk_frames.py`: Lee/escribe assets/art → assets/sprites por categoría; vista previa shots/walk_sheet.png → captures/walk_sheet.png; recalcular la raíz.
- `tools/prepare_extras.py` → `tools/sprites/prepare_ground_and_pickup.py`: Lee ground_varN.* y tamal_suerte.png de assets/sprites → source_art/sprites/backgrounds e items; salidas ground_N.png y tamal.png a assets/backgrounds y assets/icons/items; recalcular la raíz.
- `tools/prepare_fx.py` → `tools/fx/prepare_effects.py`: Lee assets/fx → source_art/fx; escribe assets/fx_game → assets/fx; recalcular la raíz.
- `tools/prepare_sprites.py` → `tools/sprites/prepare_sprites.py`: Lee assets/sprites → source_art/sprites (categorías y nombres nuevos); escribe assets/art → assets/sprites (categorías); recalcular la raíz.
- `tools/prepare_stat_icons.py` → `tools/icons/export_stat_icons.py`: Lee assets/icons/iconos_stats.png → source_art/icons/stat_icons_sheet.png; conserva assets/icons/stats como salida; recalcular la raíz.
- `tools/prepare_ui.py` → `tools/ui/prepare_ui.py`: Lee referencias/ui (incl. piezas), assets/sprites (retratos/cartas) y assets/icons (hojas de mejoras) → source_art/ui, source_art/sprites/heroes y source_art/icons; actualizar nombres y salidas de assets/ui y assets/icons/upgrades; recalcular la raíz.
- `tools/run_smoke.sh` → `tools/run_smoke.sh`: La ubicación y res://tests/smoke.gd no cambian; no requiere actualizar rutas propias.

## Estado: ejecutado

- Fecha: 2026-12-01.
- Archivos movidos: **938** (937 `move` y 1 `delete-candidate` que se conservó y se movió).
- Archivos conservados en su ruta: **60** (`keep`).
- Archivos eliminados: **0**. Se retiraron únicamente las carpetas antiguas que quedaron vacías.

### Capturas obsoletas eliminadas (18)

Se eliminaron del repositorio (siguen en el historial de git) las capturas que ningún modo de `tests/shot.gd` genera y que ningún documento cita: `bosses_art`, `items_icons`, `new_assets`, `prev_elote`, `prev_pastor`, `runner_strip`, `ui_badge_detail`, `walk_fallback_sources`, `walk_rb`, `walk_rb2`, `weapon_icons_1`, `weapon_icons_2`, y las de la pantalla de créditos, que ya no existe: `credits`, `ui_credits_720`, `ui_credits_1080`, `ui_credits_1260`, `overflow_credits_720` y `overflow_credits_1080`.

### Verificación del movimiento

- Importación desde cero (caché `.godot/` borrada) sin errores; las 1.403 pruebas pasan.
- Las capturas de las pantallas actuales (menú, selección de personaje, arma y picante, opciones, derrota) son idénticas píxel a píxel a las de antes del movimiento; las de victoria, pausa y varias de la tienda difieren menos de 0,5 % de píxeles (animación). Las demás diferencias son de capturas antiguas que el modo por defecto volvió a generar con el diseño actual.

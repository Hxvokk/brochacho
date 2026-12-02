# Propuesta de reestructuración de carpetas y nombres

> Plan histórico. La mudanza se ejecutó el 2026-12-01; consulta el [resumen](tabla_resumen.md#estado-ejecutado) y la [tabla de equivalencias](tabla_equivalencias.csv).

## Qué estaba mal antes de la mudanza
- **14 archivos `.md` sueltos en la raíz**, con nombres mezclados: `PROMPTS_UI.md` (`docs/prompts/ui.md`), `Estilo_musical.md` (`docs/prompts/musica.md`), `asignaci_n_y_r_brica_de_evaluaci_n.md` (`docs/proyecto/rubrica_evaluacion.md`) y `DOCUMENTACION.md` (`docs/documentacion.md`), entre otros.
- **`assets/sprites/` (`source_art/sprites/` para los originales)** mezclaba originales y trabajo ya procesado: nombres con espacios y mayúsculas, otros en inglés y otros en español. El juego cargaba desde `assets/art/` (ahora `assets/sprites/`, por categoría).
- **Íconos repartidos:** las armas y las mejoras estaban mezcladas en `assets/icons/`; los ítems en `assets/items/` (`assets/icons/items/`) y otras mejoras en `assets/upgrades/` (`assets/icons/upgrades/`). Las hojas FX originales estaban en `assets/fx/` (`source_art/fx/`) y las del juego en `assets/fx_game/` (`assets/fx/`).
- **Las referencias estaban en `referencias/` (`source_art/references/` y `source_art/ui/`)** y las capturas generadas en `shots/` (`captures/`).
- **`tools/`** mezcla scripts con nombres distintos para lo mismo (`prepare_*`, `make_*`, `gen_*`).

## Regla de nombres propuesta (para confirmar)
1. **Todo lo técnico en inglés:** carpetas, archivos de código, de arte y de audio, en minúsculas, con guion bajo, sin espacios ni acentos.
2. **Los nombres de contenido del juego siguen siendo los del juego, en español** (`latigo_churro`, `molcajete`, `cuchillas_gemelas`): son los ids del contenido, aparecen en los datos, en las partidas guardadas y en las pruebas. Sus archivos usan ese mismo id.
3. **Los documentos para personas, en español**, dentro de `docs/`, con nombres en minúsculas y sin acentos.

## Estructura destino

```
brochacho/
├─ project.godot  main.tscn  README.md        ← README nuevo: mapa corto del proyecto
├─ scripts/                                   ← código del juego (data.gd, main.gd)
├─ tests/                                     ← pruebas y capturas (smoke.gd, shot.gd)
├─ tools/                                     ← scripts de Python, agrupados por tarea
│  ├─ sprites/  ui/  audio/  icons/  fx/  run_smoke.sh
├─ assets/                                    ← SOLO lo que Godot carga en el juego
│  ├─ sprites/   heroes/  enemies/  bosses/  props/  projectiles/
│  ├─ icons/     weapons/  weapons_hires/  stats/  items/  upgrades/
│  ├─ ui/        skin/  hud/  shop/  screens/  cards/
│  ├─ fx/        (los efectos ya recortados)
│  ├─ backgrounds/   (los 4 suelos)
│  ├─ audio/     music/  sfx/
│  └─ fonts/
├─ source_art/                                ← originales de tus generadores (Godot no los importa)
│  ├─ sprites/   heroes/  enemies/  bosses/  props/  projectiles/  weapons/  items/  backgrounds/
│  ├─ ui/        mockups/  pieces/
│  ├─ fx/
│  └─ references/   (capturas de Brotato)
├─ docs/
│  ├─ documentacion.md
│  ├─ planes/    plan_mejoras.md  plan_estructura.md  plan_referencias_brotato.md
│  ├─ prompts/   ui.md  sprites.md  animacion.md  armas.md  items.md  jefes.md  musica.md  pendientes.md
│  ├─ gdd/       (GDD de Brotato y sus diagramas)
│  └─ proyecto/  rubrica_evaluacion.md  propuesta_de_mejoras.md
├─ captures/                                  ← capturas generadas por las pruebas
└─ odd/                                       ← seguimiento de tareas (se queda igual)
```

## Equivalencias principales

| Hoy | Después |
|---|---|
| `assets/art/<id>.png`, `<id>_walk0..3.png` | `assets/sprites/<heroes\|enemies\|bosses\|props\|projectiles>/` |
| `assets/sprites/*` (originales) | `source_art/sprites/…` (nombres sin espacios: `Zombie Normal.png` → `zombie.png`, `heroe_pastor.png` → `pastor_card_art.png`) |
| `assets/icons/<arma>.png` (96 px) y `hires/` | `assets/icons/weapons/` y `assets/icons/weapons_hires/` |
| `assets/icons/stats/`, `assets/items/`, `assets/upgrades/` | `assets/icons/stats/`, `assets/icons/items/`, `assets/icons/upgrades/` |
| `assets/fx_game/` y `assets/fx/` (originales) | `assets/fx/` y `source_art/fx/` |
| `assets/arena/ground_varN.png` | `assets/backgrounds/ground_N.png` |
| `assets/audio/*.wav` | `assets/audio/sfx/` (y las pistas nuevas en `assets/audio/music/`) |
| `assets/ui/{hud,shop,screens}`, tarjetas y retratos | `assets/ui/…`, con `cards/` para marcos, retratos e ilustraciones |
| `referencias/`, `referencias/ui/…` | `source_art/references/` y `source_art/ui/…` |
| `shots/` | `captures/` |
| Los 14 `.md` de la raíz | `docs/…` (ver árbol) |

## Cómo se haría (sin romper nada)
1. Una **tabla de equivalencias** (archivo de datos) con cada ruta vieja y su ruta nueva, revisada por vos antes de mover nada.
2. Mover con `git mv` (así se conserva el historial), siempre juntos el archivo y su `.import`.
3. Reemplazar las rutas en el código (`scripts/`), las pruebas, las herramientas y los documentos usando esa misma tabla.
4. Borrar la caché de importación de Godot y volver a importar.
5. Correr las **1.391 pruebas** y regenerar las capturas: se comparan píxel a píxel con las actuales; si alguna cambia, algo se rompió.
6. Todo en un puñado de commits; si algo sale mal, se revierte.
7. Actualizar los documentos de prompts para que digan **dónde dejar cada archivo nuevo** con las rutas nuevas.

## Riesgos y cuidados
- Es una operación mecánica pero toca **cientos de rutas**: por eso se hace sola, sin mezclarla con nuevas funciones, y con una tabla revisada.
- **No renombro ids de contenido** (armas, ítems, enemigos): cambiarlos rompería partidas guardadas y datos.
- Tus archivos originales (hojas de armas, ilustraciones, maquetas) **no se pierden**: solo se agrupan en `source_art/`.
- El momento ideal: **después de la tanda A** (para no cruzar cambios) y **antes de la B** (que trae muchos archivos nuevos), así lo nuevo ya cae en la carpeta correcta.

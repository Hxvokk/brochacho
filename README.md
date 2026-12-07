# Brochacho

Brochacho es un juego 2D de supervivencia por rondas con vista cenital, inspirado en Brotato. Elige un héroe de comida callejera mexicana, sobrevive a hordas de zombis en un mercado nocturno, y compra armas, objetos y mejoras entre rondas. Proyecto universitario hecho con **Godot 4.7.2** y GDScript.

## Qué incluye

- **5 héroes**, **40 armas** (cuerpo a cuerpo y a distancia) en **6 clases** con bonos al juntar 2, 4 o 6 armas, objetos, mejoras con rarezas y combinación y reciclaje de armas.
- **Dos modos:** Corto (10 rondas) y Estándar (20 rondas), con **6 niveles de picante** (dificultad).
- **Rondas de 60 s** y una ronda de jefe sin tiempo al final (en el modo Estándar, también en la ronda 10). **3 jefes** con ataques propios.
- Enemigos con distintos roles (corredor, hinchado, acorazado, escupidor, enjambre, costalero, embestidor, invocador), élites y presión de apariciones continua.
- Tienda con bloqueo y repetición de ofertas, economía de monedas, experiencia y mejoras al subir de nivel.
- Estadísticas persistentes, opciones (sonido, video, controles reasignables, jugabilidad) y apuntado automático o manual con el mouse.
- Música por pantalla y por ronda, efectos de sonido por familia de arma y arte con estilo de mercado mexicano.

## Controles

| Acción | Tecla |
| --- | --- |
| Mover | `W A S D` o flechas |
| Pausa | `Esc` o `P` |
| Repetir ofertas de la tienda | `R` |
| Pantalla completa | `F11` |

Las armas atacan solas. Con el apuntado manual (Opciones → Jugabilidad) apuntan al mouse. Las teclas se pueden reasignar en Opciones → Controles.

## Ejecutar el juego

**Requisito:** [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/) (versión estándar, no .NET).

```bash
git clone --branch ajustes-v3 --single-branch --depth 1 https://github.com/Hxvokk/brochacho.git
cd brochacho
godot --headless --path . --import   # solo la primera vez: importa los recursos
godot --path .                       # abre el juego
```

También puedes abrir `project.godot` desde el editor de Godot, importar y pulsar Play (más lento por el depurador).

Al iniciar, pulsa una tecla o haz clic. **Jugar** pide el modo (10 o 20 rondas) y después el personaje, el arma inicial y el picante.

## Ejecutable de Windows

Se exporta con el preset incluido (`export_presets.cfg`). Requiere las plantillas de exportación de Godot 4.7.2 (Editor → Administrar plantillas de exportación). Para ponerle el icono (`assets/icon.ico`) hace falta además [rcedit](https://github.com/electron/rcedit/releases) configurado en Editor Settings → Export → Windows → Rcedit.

```bash
godot --headless --path . --export-release Windows build/Brochacho.exe
```

El resultado es un solo archivo para Windows de 64 bits que se abre sin instalar nada. En macOS se ejecuta desde el código con Godot.

## Pruebas

```bash
bash tools/run_smoke.sh      # suite de pruebas automáticas (requiere Git Bash en Windows)
```

Resultado esperado: `CHECKS: ... passed, 0 failed`. Otras herramientas de prueba, que abren la ventana del juego:

- `godot --path . --script res://tests/shot.gd -- --<modo>`: genera las capturas de `captures/` y audita desbordes de texto. Los modos están al inicio de `tests/shot.gd`.
- `godot --path . --script res://tests/bench.gd -- --scenario <nombre>`: mide el rendimiento en combate (cuadros por segundo, llamadas de dibujo). Los escenarios y la forma de leerlos están en `docs/documentacion.md`.

## Documentación

La documentación técnica completa está en [`docs/documentacion.md`](docs/documentacion.md). Para generar el PDF en `build/documentacion.pdf`:

```bash
python -m pip install fpdf2 pillow
python tools/docs/build_pdf.py
```

## Carpetas

- `scripts/`: lógica del juego (`main.gd`, `data.gd`, `stats.gd`, `bindings.gd`, `combat_grid.gd`).
- `tests/`: pruebas automáticas (`smoke.gd`), capturas (`shot.gd`) y mediciones de rendimiento y simulaciones.
- `assets/`: recursos que carga Godot: `sprites/`, `icons/`, `ui/`, `fx/`, `backgrounds/`, `audio/` (`music/` y `sfx/`) y `fonts/`.
- `captures/`: capturas de pantalla generadas por las pruebas, usadas como evidencia en la documentación.
- `tools/`: herramientas de Python para preparar arte, iconos, efectos y audio (`sprites/`, `ui/`, `icons/`, `fx/`, `audio/`) y para generar el PDF (`docs/`); `run_smoke.sh` ejecuta la suite de pruebas. Algunas herramientas leen los originales de `source_art/`, que no se incluye en el repositorio.
- `docs/`: la documentación técnica (`documentacion.md`).

Los originales de arte y audio (`source_art/`) y el material de trabajo (prompts y planes) viven solo en el equipo del autor y no se versionan.

## Convenciones

Nombres técnicos en inglés y `snake_case`. Los identificadores de contenido se conservan en español (por ejemplo `latigo_churro` y `molcajete`). La documentación se escribe en español. Las pistas de música van en `assets/audio/music/` (OGG) y los efectos en `assets/audio/sfx/` (WAV).

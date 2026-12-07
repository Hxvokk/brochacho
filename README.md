# Brochacho

Brochacho es un juego de supervivencia por oleadas inspirado en Brotato. Elige un héroe de comida callejera mexicana, combate zombis y compra armas y mejoras entre rondas.

## Jugar y probar

Abre `project.godot` en Godot 4 y pulsa F6 desde `main.tscn` o F5 para ejecutar el proyecto. Desde Git Bash en Windows también puedes usar `cmd.exe //c "%USERPROFILE%\.godot-bin\godot-console.cmd --path ."` si tienes instalado ese lanzador.

Al iniciar, pulsa una tecla o haz clic. **Jugar** permite elegir 10 o 20 rondas antes de pasar a **ELIGE A TU BRO**. **Estadísticas** muestra los totales y el desglose de bajas; **Opciones → Controles** permite reasignar el teclado para un solo jugador.

Pruebas: `bash tools/run_smoke.sh`. Para regenerar y auditar las 18 capturas del menú y las pantallas nuevas: `godot --path . --script res://tests/shot.gd -- --frontend` (sin `--headless`).

## Documentación

La documentación técnica está en `docs/documentacion.md`. Para generar el PDF (portada, índice, números de página y capturas) en `build/documentacion.pdf`:

```bash
python -m pip install fpdf2 pillow
python tools/docs/build_pdf.py
```

## Carpetas

- `scripts/`, `tests/`: lógica del juego (incluye `stats.gd` y `bindings.gd`), pruebas y generación de capturas; las imágenes salen en `captures/`.
- `assets/`: recursos que carga Godot (`sprites/`, `icons/`, `ui/`, `fx/`, `backgrounds/`, `audio/`, `fonts/`).
- `source_art/`: originales de arte y referencias; Godot no los importa. No se versiona: vive solo en el disco del autor. `tools/` contiene las herramientas de preparación y las lee de esa carpeta.
- `docs/prompts/` y `docs/planes/`: material de trabajo local (prompts de arte y música, planes); tampoco se versionan. En el repositorio, `docs/` solo conserva `documentacion.md`; `gdd/` y `proyecto/` también son locales.
- `docs/`: documentación, planes, prompts, GDD y material del proyecto; `odd/` contiene el seguimiento de tareas.

Usa nombres técnicos en inglés y `snake_case`; conserva los IDs de contenido como `latigo_churro` y `molcajete`. Escribe la documentación en español. Guarda arte nuevo sin procesar en `source_art/` según las guías de [sprites](docs/prompts/sprites.md), [armas](docs/prompts/armas.md) e [interfaz](docs/prompts/ui.md). Guarda las pistas OGG en `assets/audio/music/` y los efectos WAV en `assets/audio/sfx/`; consulta la [guía de audio](docs/prompts/musica.md).

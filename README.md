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

## Descargar y jugar

1. Descarga **[Brochacho.exe](https://github.com/Hxvokk/brochacho/releases/latest/download/Brochacho.exe)** (Windows de 64 bits, 159 MB). Las versiones anteriores están en [Releases](https://github.com/Hxvokk/brochacho/releases).
2. Ábrelo con doble clic. No necesita instalar nada.

El repositorio es privado: para descargar el archivo hay que haber iniciado sesión en GitHub con una cuenta que tenga acceso.

Si Windows muestra «Windows protegió su PC» (el archivo no está firmado), pulsa **Más información** y después **Ejecutar de todos modos**.

Al iniciar, pulsa una tecla o haz clic. **Jugar** pide el modo (10 o 20 rondas) y después el personaje, el arma inicial y el picante.

En macOS o Linux el juego se ejecuta desde el código con [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/): `git clone --branch ajustes-v3 --single-branch --depth 1 https://github.com/Hxvokk/brochacho.git`, luego `godot --headless --path . --import` (solo la primera vez) y `godot --path .`.

## Exportar el ejecutable de Windows

Se exporta con el preset incluido (`export_presets.cfg`). Requiere las plantillas de exportación de Godot 4.7.2 (Editor → Administrar plantillas de exportación). Para ponerle el icono (`assets/icon.ico`) hace falta además [rcedit](https://github.com/electron/rcedit/releases) configurado en Editor Settings → Export → Windows → Rcedit.

```bash
godot --headless --path . --export-release Windows build/Brochacho.exe
```

El resultado es `build/Brochacho.exe`.

## Pruebas

```bash
bash tools/run_smoke.sh      # suite de pruebas automáticas (requiere Git Bash en Windows)
```

Resultado esperado: `CHECKS: ... passed, 0 failed`.

## Documentación

La documentación técnica completa está en [`docs/documentacion.md`](docs/documentacion.md).

## Carpetas

- `scripts/`: lógica del juego (`main.gd`, `data.gd`, `stats.gd`, `bindings.gd`, `combat_grid.gd`).
- `tests/`: pruebas automáticas (`smoke.gd`), capturas (`shot.gd`) y mediciones de rendimiento y simulaciones.
- `assets/`: recursos que carga Godot: `sprites/`, `icons/`, `ui/`, `fx/`, `backgrounds/`, `audio/` (`music/` y `sfx/`) y `fonts/`.
- `captures/`: capturas de pantalla generadas por las pruebas, usadas como evidencia en la documentación.
- `tools/`: herramientas de Python para preparar arte, iconos, efectos y audio (`sprites/`, `ui/`, `icons/`, `fx/`, `audio/`) y para generar el PDF (`docs/`); `run_smoke.sh` ejecuta la suite de pruebas. Algunas herramientas leen los originales de `source_art/`, que no se incluye en el repositorio.
- `docs/`: la documentación técnica (`documentacion.md`).

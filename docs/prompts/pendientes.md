# Checklist del arte pendiente

Estado: todo el arte está integrado, incluidos los zombis nuevos. Las variantes de selección ya están integradas y se reutilizan en Pausa; quedan pistas de música por añadir.

## Hecho (integrado e importado en Godot)
- [x] **Jefes y proyectiles** — [docs/prompts/jefes.md](jefes.md). Mariachi Zombi y Luchador Zombi con sprite, caminata y poses de ataque; Carnicero con poses de ataque; iconos de nota musical y estrella de lucha.
- [x] **Héroes sin arma dibujada** — [docs/prompts/sin_armas.md](sin_armas.md). Sus cuatro cuadros de caminata se generan con `tools/sprites/generate_walk_frames.py`; las hojas de caminata antiguas de los héroes ya no se usan.
- [x] **Iconos de objetos** — [docs/prompts/items.md](items.md). Los 28 iconos están en `assets/icons/items/`.
- [x] **Armas (40 iconos), zombis y caminatas** — [docs/prompts/armas.md](armas.md), [docs/prompts/sprites.md](sprites.md).
- [x] **Suelo de la arena** — [prompt de suelo](#suelo). 4 variaciones (`assets/backgrounds/ground_1.png` a `assets/backgrounds/ground_4.png`, preparadas con `tools/sprites/prepare_ground_and_pickup.py`); cada ronda elige una al azar sin repetir la anterior. Las más claras se oscurecen un poco por código para que zombis y proyectiles se lean bien.
- [x] **Tamal de curación** — [prompt de tamal](#tamal). Icono `assets/icons/items/tamal.png` (desde `source_art/sprites/items/tamal_suerte.png`), dibujado a 36 px con sombra. No es el icono de tienda `assets/icons/items/tamal_suerte.png`.

- [x] **3 zombis con comportamiento distinto** (costalero, embestidor, invocador) — sprites y caminatas integrados en `assets/sprites/enemies/`. Véanse [docs/prompts/sprites.md, sección 3c](sprites.md) y [docs/prompts/animacion.md, secciones 12 a 14](animacion.md).
- [x] **3 objetos destructibles** (caja, piñata, canasta) — [docs/prompts/sprites.md, sección 3d](sprites.md). Sprites estáticos integrados en `assets/sprites/props/`.

## Pendiente
- [ ] **Música nueva** — prompts en [docs/prompts/musica.md](musica.md). Añadir a `assets/audio/music/`: `music_lobby.ogg` (menú, ayuda, estadísticas y opciones del menú), `music.ogg` (rondas 1–9), `music_boss.ogg` (ronda 10), `jingle_defeat.ogg` y `jingle_victory.ogg` (una sola vez). Se admiten variantes `_var1` a `_var8` y formatos MP3/WAV. Selección (modo, bro, arma y Picante), Pausa y sus Opciones ya usan `music_select_weapon_var1.ogg` y `_var2.ogg`. Tienda y subida de nivel quedan en silencio.

El resto del arte está integrado. Los prompts de abajo se conservan como referencia.

## Otras tareas pausadas
- [ ] **Documentación** — `docs/documentacion.md` se actualiza al terminar el juego: integrantes, materia, grupo, fecha, resultados y capturas de las pruebas P1 a P17, y citas de Gemini, ChatGPT y Brotato.
- [ ] **Exportar el `.exe`** — requiere permiso para descargar las plantillas de Godot (~1 GB).
- [ ] **Prueba manual y ajustes de balance** — lista de observaciones del equipo.

## Suelo

Guarda el PNG en `assets/backgrounds/ground.png`. Se estira sobre toda la arena (632 × 504 px lógicos), no se repite como mosaico en el juego; el patrón sin costuras evita bordes marcados en el propio diseño.

```text
Create a seamless 512 × 512 square game texture, true top-down, for a dark Mexican market courtyard in a gritty graphic-novel world. Packed charcoal-brown dirt, sparse small dull stones, subtle dry scratches and slightly desaturated olive-gray tones. Use low contrast at small scale so bright gameplay indicators are easy to read. Edge-to-edge opaque PNG, evenly lit, with no objects, cast shadows, borders, text, perspective or visible seams.
```

## Tamal

Guarda un PNG transparente en `source_art/sprites/items/tamal_suerte.png` y prepara el icono de juego `assets/icons/items/tamal.png` con `tools/sprites/prepare_ground_and_pickup.py`. El juego lo muestra como un icono de 26 px; prioriza la silueta.

```text
Create one isolated 128 × 128 game pickup icon of a Mexican tamal wrapped in golden corn husk, tied with a bright green ribbon. Dark graphic-novel ink outlines, hard cel shading and a clear diagonal silhouette, readable at 24 pixels. Center the tamal with transparent margin. PNG with real alpha, no floor, cast shadow, text, border or background.
```

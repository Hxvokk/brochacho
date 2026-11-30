# Checklist del arte pendiente

Estado: todo el arte y la música pedidos están integrados. Solo quedan las tareas pausadas del final.

## Hecho (integrado e importado en Godot)
- [x] **Jefes y proyectiles** — [PROMPTS_JEFES.md](PROMPTS_JEFES.md). Mariachi Zombi y Luchador Zombi con sprite, caminata y poses de ataque; Carnicero con poses de ataque; iconos de nota musical y estrella de lucha.
- [x] **Héroes sin arma dibujada** — [PROMPTS_SIN_ARMAS.md](PROMPTS_SIN_ARMAS.md). Sus cuatro cuadros de caminata se generan con `tools/make_walk.py`; las hojas de caminata antiguas de los héroes ya no se usan.
- [x] **Iconos de objetos** — [PROMPTS_ITEMS.md](PROMPTS_ITEMS.md). Los 28 iconos están en `assets/items/`.
- [x] **Armas (40 iconos), zombis y caminatas** — [PROMPTS_ARMAS.md](PROMPTS_ARMAS.md), [PROMPTS_SPRITES.md](PROMPTS_SPRITES.md).
- [x] **Música** — [prompts de música](#música). 4 variaciones de menú (`music_menu_var1-4.wav`), 4 de combate (`music_var1-4.wav`) y 4 de jefe (`music_boss_var1-4.wav`). Cada menú, ronda y ronda 10 elige una al azar sin repetir la anterior, con un fundido corto; se cargan solo al sonar.
- [x] **Suelo de la arena** — [prompt de suelo](#suelo). 4 variaciones (`assets/arena/ground_var1-4.png`, preparadas con `tools/prepare_extras.py`); cada ronda elige una al azar sin repetir la anterior. Las más claras se oscurecen un poco por código para que zombis y proyectiles se lean bien.
- [x] **Tamal de curación** — [prompt de tamal](#tamal). Icono `assets/items/tamal.png` (desde `assets/sprites/tamal_suerte.png`), dibujado a 36 px con sombra. No es el icono de tienda `assets/items/tamal_suerte.png`.

## Pendiente
- [ ] **3 zombis nuevos** (acorazado, escupidor, enjambre) — sprites en [PROMPTS_SPRITES.md, sección 3b](PROMPTS_SPRITES.md) (`Zombie Acorazado.png`, `Zombie Escupidor.png`, `Zombie Enjambre.png`) y caminatas en [PROMPTS_ANIMACION.md, secciones 9 a 11](PROMPTS_ANIMACION.md) (`armored_walk.png`, `spitter_walk.png`, `swarm_walk.png`). Guárdalos en `assets/sprites/`. Las caminatas son opcionales: sin ellas se animan por código.
- [ ] **Música nueva** (menú, partida, jefes y tienda calmada) — prompts por definir; aún no hay pistas.

El resto del arte está integrado. Los prompts de abajo se conservan como referencia.

## Otras tareas pausadas
- [ ] **Documentación** — `DOCUMENTACION.md` se actualiza al terminar el juego: integrantes, materia, grupo, fecha, resultados y capturas de las pruebas P1 a P17, y citas de Gemini, ChatGPT y Brotato.
- [ ] **Exportar el `.exe`** — requiere permiso para descargar las plantillas de Godot (~1 GB).
- [ ] **Prueba manual y ajustes de balance** — lista de observaciones del equipo.

## Suelo

Guarda el PNG en `assets/arena/ground.png`. Se estira sobre toda la arena (632 × 504 px lógicos), no se repite como mosaico en el juego; el patrón sin costuras evita bordes marcados en el propio diseño.

```text
Create a seamless 512 × 512 square game texture, true top-down, for a dark Mexican market courtyard in a gritty graphic-novel world. Packed charcoal-brown dirt, sparse small dull stones, subtle dry scratches and slightly desaturated olive-gray tones. Use low contrast at small scale so bright gameplay indicators are easy to read. Edge-to-edge opaque PNG, evenly lit, with no objects, cast shadows, borders, text, perspective or visible seams.
```

## Música

Usa Suno, Udio o MusicFX. Exporta pistas instrumentales de bucle; guarda en `assets/audio/` como `music_menu.ogg`, `music.ogg` y `music_boss.ogg`. También admite los mismos nombres con `.mp3` (o `.wav`); el cargador da prioridad a OGG, luego MP3, luego WAV.

**Menú — `music_menu.ogg`**

```text
Create a seamless 45-second instrumental main-menu loop for Brochacho. Quiet acoustic guitar, restrained bolero rhythm, soft hand percussion, dark warm Mexican night-market atmosphere. Leave space for menu sounds. No voices, buildup, long fade or hard ending; match the first and last beats.
```

**Combate — `music.ogg`**

```text
Create a seamless 60-second instrumental arena loop for Brochacho. Driving muted acoustic guitars, dry hand percussion and a pulsing bass line with a tense Mexican night-market mood. Keep a clear rhythm and room for gameplay sound effects. No voices, dramatic pauses, fades or hard ending; match the first and last beats.
```

**Jefe — `music_boss.ogg`**

```text
Create a seamless 45-second instrumental boss-round loop for Brochacho. A dramatic low brass motif, sharply strummed acoustic guitar and syncopated percussion evoke a nighttime lucha libre show. Energetic but clear enough to hear game cues. No voices, fanfare ending, long fade or pauses; match the first and last beats.
```

## Tamal

Guarda un PNG transparente en `assets/items/tamal.png`. El juego lo muestra como un icono de 26 px; prioriza la silueta.

```text
Create one isolated 128 × 128 game pickup icon of a Mexican tamal wrapped in golden corn husk, tied with a bright green ribbon. Dark graphic-novel ink outlines, hard cel shading and a clear diagonal silhouette, readable at 24 pixels. Center the tamal with transparent margin. PNG with real alpha, no floor, cast shadow, text, border or background.
```

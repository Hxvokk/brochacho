# Análisis de estilo musical para videojuego

Referencia: `music_var4.wav`.

## Características del archivo

| Característica | Resultado reportado previamente |
|---|---|
| Formato | WAV |
| Duración | 1 minuto |
| Canales | Estéreo |
| Frecuencia de muestreo | 96 kHz |
| Profundidad de bits | 16 bits |

## 1. Análisis musical

- **Tempo:** aproximadamente 135 BPM, con posibilidad de interpretarse a medio tiempo (67.5 BPM).
- **Ritmo:** marcado, constante y con patrones repetitivos.
- **Bajos:** muy predominantes, con una fuerte presencia de frecuencias graves.
- **Intensidad:** comienza de manera progresiva durante los primeros 10 segundos y posteriormente mantiene una energía elevada y relativamente constante.
- **Estructura:** adecuada para acompañar secuencias de acción prolongadas.
- **Loop:** necesitaría un ajuste en la transición entre el final y el inicio para evitar un corte perceptible.

**Limitación:** estas son las estimaciones reportadas en la respuesta anterior, no verificadas nuevamente al preparar este documento. No se pudo confirmar mediante escucha directa el género, los instrumentos ni la identidad artística de la canción.

## 2. Prompt para generar música similar

Los elementos mexicanos y la atmósfera oscura son decisiones creativas basadas en la dirección artística del videojuego, no características confirmadas del WAV.

> High-energy instrumental video game combat soundtrack at 135 BPM, featuring powerful deep bass, punchy rhythmic percussion, repetitive and catchy musical motifs, and a driving groove. Dark, gritty, rebellious and energetic atmosphere with subtle Mexican musical influences. A raw, stylized graphic-novel aesthetic, combining traditional Mexican musical textures with modern aggressive production. Short progressive introduction followed by sustained intensity. Designed for fast-paced arena survival gameplay, with a seamless loop, no vocals and no abrupt transitions.

## 3. Prompt negativo

> No vocals, no lyrics, no spoken dialogue, no cheerful cartoon music, no generic cinematic orchestral music, no relaxing ambient sections, no excessive tempo changes, no long introductions, no fade-out, no abrupt ending.

Este prompt está pensado para música de combate con una identidad oscura, enérgica y mexicana. Es una propuesta inicial, no una reproducción fiel del estilo musical del archivo.

---

# Prompts para las pistas nuevas

Base: el análisis de `music_var4.wav` (≈135 BPM, graves dominantes, motivos repetitivos, intro progresiva de ~10 s y energía sostenida). Verificado en los archivos: todas las pistas actuales son estéreo, 96 kHz, 16 bits y de 45 a 60 s, y `music.wav` es la pista antigua (mono, 22 kHz, 13,7 s).

Cada pista conserva la misma identidad (graves pesados, motivos repetitivos, oscuro y rebelde, toques mexicanos) y cambia la energía según el momento del juego. Pide 3 o 4 variantes de cada una.

## Reglas para todas
- Duración de 60 s (la tienda, 45 s), instrumental, sin voces ni fade-out, con bucle sin costura.
- Si el generador deja un silencio o un corte al final, recorta en Audacity en un cruce por cero para que el final y el inicio encajen.
- Exporta a **OGG 44,1 kHz** (el cargador lo prioriza sobre WAV). A 96 kHz cada pista pesa ~23 MB en memoria.
- Normaliza todas al mismo nivel (por ejemplo -14 LUFS) antes de importarlas, para que el balance con los efectos sea parejo.

## Partida — `music_var1..4.ogg` (≈135 BPM)
```text
High-energy instrumental video game combat soundtrack at 135 BPM, powerful deep bass, punchy rhythmic percussion, repetitive catchy motifs and a driving groove. Dark, gritty, rebellious atmosphere with subtle Mexican influences: muted nylon guitar riffs and tight hand percussion over aggressive modern production. Short progressive intro of about 8 seconds, then sustained intensity. Made for fast-paced arena survival gameplay, 60 seconds, seamless loop, no vocals.
```
Variantes: cambia 135 por 128, 135, 140 y 145 BPM, y el instrumento principal (guitarra muteada, trompeta corta, bajo sintetizado, güiro y cajón).

## Lobby / menú — `music_menu_var1..4.ogg` (≈95 BPM)
```text
Mid-tempo instrumental menu loop at 95 BPM, deep warm bass, slow steady groove, soft hand percussion, a repeating dark nylon-guitar motif with subtle Mexican bolero feel. Same gritty graphic-novel mood as an action soundtrack but restrained and spacious, with room for menu sounds. Gentle 5-second intro, no big build-up, 60 seconds, seamless loop, no vocals.
```

## Jefes — `music_boss_var1..4.ogg` (≈150 BPM)
```text
Intense instrumental boss-fight soundtrack at 150 BPM, crushing deep bass, heavy driving drums, aggressive repetitive riff, menacing low brass stabs with a dark Mexican lucha libre flavor. Raw, gritty and rebellious, higher energy than normal combat from the first second, relentless until the end. Very short intro of 3 seconds, 60 seconds, seamless loop, no vocals, no fanfare ending.
```

## Tienda — `music_shop.ogg` (≈75 BPM, nueva)
```text
Calm instrumental shop loop at 75 BPM, soft deep bass, slow brushed percussion, warm nylon guitar and light marimba playing a simple repeating motif, quiet Mexican night-market mood with a dark undertone. Relaxed, no tension, no drums hits that stand out, no build-up. 45 seconds, seamless loop, no vocals.
```

## Prompt negativo (para todas)
```text
No vocals, no lyrics, no spoken dialogue, no cheerful cartoon music, no generic cinematic orchestral music, no chiptune or 8-bit sounds, no excessive tempo changes, no long introductions, no fade-out, no abrupt ending. (Tienda y lobby: además, no aggressive sections.)
```

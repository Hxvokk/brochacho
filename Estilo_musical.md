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

Este análisis se conserva como referencia de la energía buscada. Los prompts anteriores (de ChatGPT y de las rondas 1 y 2) se eliminaron.

---

# Prompts de música (ronda 3, dos por apartado)

Cada prompt apuesta por un género distinto. Todos son instrumentales, de 60 s y con bucle sin costura. La primera línea de cada bloque es la versión corta, por si el generador limita el campo de estilo.

## Reglas para todas
- Instrumental, sin fade-out, con final y principio que encajen. Si el generador deja un silencio al final, recorta en Audacity en un cruce por cero.
- Exporta a **OGG 44,1 kHz** (el cargador lo prioriza sobre WAV). A 96 kHz cada pista pesa ~23 MB en memoria.
- Normaliza todas al mismo nivel (por ejemplo -14 LUFS) antes de importarlas, para equilibrar música y efectos.
- Guarda en `assets/audio/` con los nombres indicados. La tienda no tiene música y queda en silencio.

**Prompt negativo (pégalo en el campo de exclusión si existe):**
```text
No vocals, no lyrics, no spoken dialogue, no cheerful cartoon music, no generic cinematic orchestral trailer music, no chiptune or 8-bit sounds, no long introductions, no fade-out, no abrupt ending.
```

## Lobby / menú — `music_menu_var1.ogg`, `music_menu_var2.ogg`

**Lobby A: bolero noir (≈72 BPM)**
```text
Short: dark bolero noir, 72 BPM, muted trumpet, upright bass, brushed drums, vibraphone, smoky, instrumental loop.
Instrumental menu loop at 72 BPM. Smoky Mexican bolero-noir for a zombie-apocalypse cantina: muted trumpet playing a slow minor-key melody, deep upright bass, soft brushed drums, vibraphone chords, faint room reverb. Moody and elegant, restrained, plenty of space for menu sounds. 60 seconds, seamless loop, no vocals, no fade-out.
```

**Lobby B: lowrider funk (≈100 BPM)**
```text
Short: chicano lowrider funk, 100 BPM, rubbery bass, warm Rhodes, congas, wah guitar, dark chill, instrumental loop.
Instrumental menu loop at 100 BPM. Chicano lowrider groove with a dark undertone: rubbery bass line, warm Rhodes electric piano chords, congas and shaker, subtle wah guitar licks, vinyl texture. Laid-back and confident, low energy, bass-forward. 60 seconds, seamless loop, no vocals, no fade-out.
```

## Partida — `music_var1.ogg`, `music_var2.ogg`

**Partida A: tribal guarachero (≈132 BPM)**
```text
Short: tribal guarachero, 132 BPM, tribal drums, heavy sub bass, aggressive synth riff, whistle stabs, instrumental loop.
Instrumental arena-combat loop at 132 BPM. Mexican tribal guarachero electronic style: fast layered tribal drums and congas, heavy sub-bass, a catchy aggressive synth riff repeating every 2 bars, sharp whistle and brass-synth stabs. Hypnotic, relentless, dark and rebellious. 4-second intro, then constant intensity. 60 seconds, seamless loop, no vocals, no fade-out.
```

**Partida B: thrash-surf (≈150 BPM)**
```text
Short: dark thrash surf rock, 150 BPM, fast picked reverb guitar, punchy bass, driving drums, instrumental loop.
Instrumental arena-combat loop at 150 BPM. Dark thrash-surf rock: fast double-picked reverb guitar melody in a minor key, punchy overdriven bass, driving snare-heavy drums, occasional mariachi-trumpet stab. Fast, aggressive and catchy, like a chase in a desert at night. 6-second build, then constant intensity. 60 seconds, seamless loop, no vocals, no fade-out.
```

## Jefes — dos por jefe

Cada jefe tiene su propio tema. Los archivos se llaman `music_boss_<jefe>_var1/2.ogg`. Hoy el juego solo entiende `music_boss_varN`, así que al integrar las pistas hay que añadir la selección por jefe en el código.

### Zombi Carnicero — `music_boss_carnicero_var1/2.ogg`

**Carnicero A: vals de matadero (≈110 BPM, 3/4)**
```text
Short: dark carnival waltz metal, 110 BPM, 3/4, distorted tuba, heavy toms, metallic chops, accordion, instrumental loop.
Instrumental boss-fight loop at 110 BPM in 3/4. A grotesque slaughterhouse waltz: distorted tuba and down-tuned guitar playing a heavy waltz riff, pounding floor toms, metallic cleaver-chop percussion, a warped accordion melody on top. Heavy, menacing and relentless from the first second. 60 seconds, seamless loop, no vocals, no fade-out.
```

**Carnicero B: hip-hop pesado (≈70 BPM a medio tiempo)**
```text
Short: heavy half-time hip-hop boss theme, 70 BPM, huge 808 bass, chains, cleaver hits, low brass, instrumental loop.
Instrumental boss-fight loop at 70 BPM felt in half-time. Crushing hip-hop trap-metal: huge distorted 808 bass, slow hard snare, rattling chains and meat-cleaver chop percussion, low brass stabs. Cold, brutal and slow, a giant approaching. 60 seconds, seamless loop, no vocals, no fade-out.
```

### Mariachi Zombi — `music_boss_mariachi_var1/2.ogg`

**Mariachi A: danza macabra con órgano (≈140 BPM)**
```text
Short: macabre mariachi with pipe organ, 140 BPM, trumpets, violins, church organ, heavy drums, instrumental loop.
Instrumental boss-fight loop at 140 BPM. Danse macabre played by an undead mariachi band: fast minor-key trumpet melody, tremolo violins, a church pipe organ holding dark chords, guitarrón bass, heavy driving drums. Theatrical, gothic and urgent. 60 seconds, seamless loop, no vocals, no fade-out.
```

**Mariachi B: ska-punk con metales (≈175 BPM)**
```text
Short: mariachi ska-punk, 175 BPM, upstroke guitar, fast trumpets and trombone, punk drums, instrumental loop.
Instrumental boss-fight loop at 175 BPM. Mariachi ska-punk: fast guitar upstrokes, trumpet and trombone melody lines, bouncing walking bass, fast punk drum beat, a repeating horn riff. Chaotic and frantic but catchy, a cursed fiesta that will not stop. 60 seconds, seamless loop, no vocals, no fade-out.
```

### Luchador Zombi — `music_boss_luchador_var1/2.ogg`

**Luchador A: techno duro de ring (≈158 BPM)**
```text
Short: hard techno with trumpets, 158 BPM, pounding kick, distorted bass, brass stabs, instrumental loop.
Instrumental boss-fight loop at 158 BPM for a masked wrestler boss. Hard techno: pounding kick, distorted acid-style bass, aggressive Mexican trumpet stabs, rising snare rolls every 8 bars, metallic hits like a ring bell. Showy and relentless. 60 seconds, seamless loop, no vocals, no fade-out.
```

**Luchador B: funk-metal (≈128 BPM)**
```text
Short: funk metal, 128 BPM, slap bass, wah guitar riffs, horn section, tight drums, instrumental loop.
Instrumental boss-fight loop at 128 BPM. Funk-metal: slap bass playing a groovy repeating line, heavy wah-wah guitar riffs, tight punchy horn section hits, congas and cowbell, big power-chord accents every 4 bars. Cocky and dangerous at once. 60 seconds, seamless loop, no vocals, no fade-out.
```

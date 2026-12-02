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
- Guarda en `assets/audio/music/` con los nombres indicados. La tienda no tiene música y queda en silencio.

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

---

# Música de pantallas, jingles y efecto de cursor (ronda 4)

Esta tanda es para las pantallas fuera de la partida. La música de partida y de jefes sigue en las secciones anteriores de este archivo.

## Dónde suena cada pista

| Pista | Cuándo suena | Archivo | Tipo |
|---|---|---|---|
| Lobby | Menú de inicio (también créditos y cómo jugar) | `assets/audio/music/music_lobby.ogg` | Bucle |
| Selección | Elige personaje, elige arma y elige tu picante | `assets/audio/music/music_select.ogg` | Bucle |
| Menú / opciones | Menú de pausa (Esc) y pantalla de opciones | `assets/audio/music/music_menu.ogg` | Bucle |
| Derrota | Al morir (pantalla de fin de partida) | `assets/audio/music/jingle_defeat.ogg` | Una sola vez (sin bucle) |
| Victoria | Al ganar la partida | `assets/audio/music/jingle_victory.ogg` | Una sola vez (sin bucle) |

La tienda sigue en silencio, como acordamos. Puedes dar dos variantes por pista (`music_lobby_var1.ogg`, `music_lobby_var2.ogg`, etc.) y el juego elegirá una al azar; con un solo archivo también funciona.

## Reglas para todas
- Instrumental, sin voces. Formato **OGG 44,1 kHz** (el cargador lo prioriza sobre WAV) y el mismo volumen entre pistas (por ejemplo -14 LUFS).
- Los **bucles** (lobby, selección, menú) deben empatar el final con el principio, sin silencio ni fade-out. Los **jingles** (derrota y victoria) no hacen bucle: terminan con un acorde final claro y un cierre natural de 1 a 2 segundos.
- Cada pista nueva se puede pedir en Suno, Udio o MusicFX.

**Prompt negativo para todas:**
```text
No vocals, no lyrics, no spoken dialogue, no cheerful cartoon music, no generic cinematic trailer music, no chiptune or 8-bit sounds, no fade-out on loops, no long silences.
```

## 1. Lobby → `music_lobby.ogg` (bucle, ≈100 BPM, 60 a 90 s)
Es el tema del juego: lo primero que se escucha. Debe tener personalidad y una melodía que se quede en la cabeza.
```text
Short: dark mariachi noir title theme, 100 BPM, nylon guitar, muted trumpet melody, guitarrón bass, soft hand percussion, instrumental loop.
Instrumental main-menu loop at 100 BPM for a Mexican street-food zombie survival game. A memorable minor-key melody played by a muted trumpet over fingerpicked nylon guitar and a deep guitarrón bass, light hand percussion and a distant string-light night-market atmosphere. Warm but dark and a little dangerous, confident, inviting the player to start. A short 4-second intro, then a steady groove with a clear melodic hook that repeats every 8 bars. 80 seconds, seamless loop, no vocals, no fade-out.
```

## 2. Selección de personaje, arma y picante → `music_select.ogg` (bucle, ≈125 BPM, 45 a 60 s)
Inspirada en las pantallas de selección de los juegos de pelea (como The King of Fighters): ritmo marcado y con energía, que da ganas de elegir. Tiene que dejar espacio para el sonido del cursor.
```text
Short: fighting game character select theme, 125 BPM, funk rock groove, brass stabs, slap bass, tight drums, mariachi trumpet hits, instrumental loop.
Instrumental character-select loop at 125 BPM, in the spirit of a classic fighting-game roster screen but with a Mexican flavor: a tight funk-rock drum groove, slap bass line, punchy brass and mariachi trumpet stabs, a short repeating guitar riff. High anticipation, confident and energetic, with a clear steady beat and open space in the mid frequencies so small UI sounds stay audible. No long build-ups. 50 seconds, seamless loop, no vocals, no fade-out.
```

## 3. Menú y opciones → `music_menu.ogg` (bucle, ≈80 BPM, 45 a 60 s)
Tranquila y de fondo: suena mientras pausas o ajustas el volumen, así que no debe cansar ni tapar los sonidos de prueba.
```text
Short: calm lo-fi bolero, 80 BPM, soft nylon guitar, marimba, upright bass, brushed drums, instrumental loop.
Calm instrumental loop at 80 BPM for a pause and options menu: a slow bolero feel with soft nylon guitar chords, a gentle marimba melody, upright bass and brushed drums, a quiet nighttime cantina mood with a slightly dark undertone. Very low intensity, no sudden hits, no strong lead melody, plenty of space. 50 seconds, seamless loop, no vocals, no fade-out.
```

## 4. Derrota → `jingle_defeat.ogg` (una vez, 6 a 8 s)
```text
Short: sad defeat jingle, slow descending trumpet, low tuba, guitar strum, 6 seconds, no loop.
A short defeat stinger of about 7 seconds for a zombie survival game: a slow, mournful descending muted-trumpet phrase in a minor key, a low tuba note, a final slow guitar strum and a deep drum hit, then a short decaying tail. Dark and dramatic but not comedic. Starts immediately with no intro, ends on a clear final note. No vocals, not a loop.
```

## 5. Victoria → `jingle_victory.ogg` (una vez, 8 a 10 s)
```text
Short: triumphant mariachi victory fanfare, trumpets, guitarrón, guitar, 9 seconds, no loop.
A short victory stinger of about 9 seconds for a zombie survival game: a bright, triumphant mariachi fanfare with a rising trumpet melody, strummed guitars, guitarrón bass and a snare roll leading to a big final chord with cymbal crash and a short ringing tail. Proud, heroic and celebratory. Starts immediately with no intro, ends on a clear final chord. No vocals, not a loop.
```

## 6. Efecto de cursor (como en The King of Fighters)

Al mover el cursor entre personajes, armas y niveles de picante debe sonar un efecto corto y nítido. Es un efecto, no música: se crea con un generador de sonidos (por ejemplo ElevenLabs *Sound Effects*, o [jsfxr](https://sfxr.me/) con la opción *Blip/Select*).

**Archivos** (carpeta `assets/audio/sfx/`, WAV mono 44,1 kHz):

| Archivo | Cuándo suena | Duración |
|---|---|---|
| `assets/audio/sfx/cursor.wav` | Al mover el cursor (personaje, arma, nivel de picante) | 70 a 120 ms |
| `assets/audio/sfx/confirm.wav` | Al confirmar (opcional) | 200 a 350 ms |
| `assets/audio/sfx/back.wav` | Al volver atrás (opcional) | 120 a 200 ms |

**Prompts para un generador de efectos de sonido:**
```text
cursor.wav: A very short crisp UI cursor-move sound for a fighting-game character select screen, in the style of The King of Fighters: a bright metallic "tick" with a tiny rising pitch and a faint whoosh, 90 milliseconds, dry with no reverb tail, mono, peak around -12 dB, clean start and end.
```
```text
confirm.wav: A short satisfying UI confirm sound for a fighting-game character select screen: a punchy metallic hit with a quick rising two-note chime and a short shimmer, 300 milliseconds, dry, mono, peak around -10 dB.
```
```text
back.wav: A short UI cancel sound: a soft descending two-note blip with a light metallic click, 150 milliseconds, dry, mono, peak around -14 dB.
```

Mientras llegan tus archivos, el juego usa un `assets/audio/sfx/cursor.wav` provisional generado por código (un blip ascendente breve) para que ya se oiga el efecto.

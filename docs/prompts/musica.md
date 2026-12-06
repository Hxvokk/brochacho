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

## Lobby / menú — `music_menu_var1.ogg`, `music_menu_var2.ogg` (nombres históricos)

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
| Lobby | Menú principal, Cómo jugar, Estadísticas y Opciones del menú | `assets/audio/music/music_lobby.ogg` | Bucle |
| Selección | Modo, bro, arma y Picante | `music_select_weapon_var1.ogg` y `music_select_weapon_var2.ogg` | Bucle |
| Pausa y sus opciones | Menú de pausa (Esc) y Opciones abiertas desde Pausa | Las mismas variantes de selección | Bucle |
| Derrota | Al morir (pantalla de fin de partida) | `assets/audio/music/jingle_defeat.ogg` | Una sola vez (sin bucle) |
| Victoria | Al ganar la partida | `assets/audio/music/jingle_victory.ogg` | Una sola vez (sin bucle) |

La tienda sigue en silencio, como acordamos. Puedes dar dos variantes por pista (`music_lobby_var1.ogg`, `music_lobby_var2.ogg`, etc.) y el juego elegirá una al azar; con un solo archivo también funciona.

## Reglas para todas
- Instrumental, sin voces. Formato **OGG 44,1 kHz** (el cargador lo prioriza sobre WAV) y el mismo volumen entre pistas (por ejemplo -14 LUFS).
- Los **bucles** (lobby y selección) deben empatar el final con el principio, sin silencio ni fade-out. Los **jingles** (derrota y victoria) no hacen bucle: terminan con un acorde final claro y un cierre natural de 1 a 2 segundos.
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

## 2. Selección de personaje, arma y picante → `music_select.ogg` (reemplazada)
Prompt histórico: esta pista ya no se usa; ver la selección compartida de la tanda ampliada.
Inspirada en las pantallas de selección de los juegos de pelea (como The King of Fighters): ritmo marcado y con energía, que da ganas de elegir. Tiene que dejar espacio para el sonido del cursor.
```text
Short: fighting game character select theme, 125 BPM, funk rock groove, brass stabs, slap bass, tight drums, mariachi trumpet hits, instrumental loop.
Instrumental character-select loop at 125 BPM, in the spirit of a classic fighting-game roster screen but with a Mexican flavor: a tight funk-rock drum groove, slap bass line, punchy brass and mariachi trumpet stabs, a short repeating guitar riff. High anticipation, confident and energetic, with a clear steady beat and open space in the mid frequencies so small UI sounds stay audible. No long build-ups. 50 seconds, seamless loop, no vocals, no fade-out.
```

## 3. Menú y opciones → `music_menu.ogg` (reemplazada)
Prompt histórico: Pausa y sus opciones usan la pista de selección compartida de la tanda ampliada.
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

---

# Ronda 5: música del plan de mejoras (nombres y carpetas nuevos)

Esta tanda reemplaza los pedidos anteriores de música (ya no hay que usar los prompts de las rondas 1 a 4). Sigue tu lista del plan de mejoras: cada apartado con su propio tono y sin reciclar prompts.

**Carpeta de destino de TODAS las pistas:** `assets/audio/music/` (formato OGG, 44,1 kHz, mismo nivel entre pistas, por ejemplo -14 LUFS).
**Sonidos y efectos (WAV, no música):** `assets/audio/sfx/`.
**Los originales de tus generadores** (si quieres guardarlos en WAV o MP3 antes de convertir): `source_art/audio/` (esa carpeta la creo yo cuando la necesites).

## Qué pista suena y dónde

| Pista | Cuándo suena | Archivo | Tipo |
|---|---|---|---|
| Introducción | Cinemática de inicio (parte tranquila) | `music_intro.ogg` | Una vez (~45 s) |
| Lobby | Menú principal, Cómo jugar, Estadísticas y Opciones del menú | `music_lobby.ogg` | Bucle (~2 min) |
| Selección compartida | Modo, bro, arma y Picante; una variante por entrada al grupo, sin cortes entre pantallas | `music_select_weapon_var1.ogg` y `music_select_weapon_var2.ogg` | Bucle (~60 s) |
| Combate | Rondas normales (5 a 7 temas que rotan) | `music_var1.ogg` … `music_var7.ogg` | Bucle (~90 s) |
| Jefes | Ronda de jefe (2 por jefe) | `music_boss_carnicero_var1.ogg` y `_var2`, `music_boss_mariachi_var1` y `_var2`, `music_boss_luchador_var1` y `_var2` | Bucle (~90 s) |
| Pausa y sus opciones | Una variante al entrar en Pausa, sin reiniciar al abrir o cerrar Opciones (incluido Controles) | Las mismas variantes de `music_select_weapon` | Bucle (~60 s) |
| Victoria | Al ganar | `jingle_victory.ogg` | Una vez (~10 s) |
| Derrota | Al morir | `jingle_defeat.ogg` | Una vez (~8 s) |
| Tienda | Sin música | (no lleva archivo) | — |

Si solo hay un archivo de combate (`music_var1.ogg`), suena siempre ese; con varios, el juego elige uno por ronda sin repetir el anterior. Si falta una pista, se usa la genérica o queda en silencio.

**Una nota técnica sobre la introducción y el lobby:** tu propuesta era una sola pista de ~3 minutos que sube poco a poco. Para que el menú no vuelva a empezar «en silencio» cada vez que regresas de otra pantalla, la dividimos en dos archivos del mismo tempo y tonalidad: `music_intro.ogg` (la subida) y `music_lobby.ogg` (el bucle que sostiene el ambiente). Si los generas juntos y los cortas, el empalme es imperceptible.

**Reglas de todos los prompts:** instrumental, sin voces, sin fade-out en los bucles (el final empata con el inicio), con tema oscuro y de mercado nocturno mexicano.

**Prompt negativo (pégalo donde exista el campo de exclusión):**
```text
No vocals, no lyrics, no spoken dialogue, no cheerful cartoon music, no generic cinematic trailer music, no chiptune or 8-bit sounds, no fade-out on loops, no long silences, no sudden loud hits in menu tracks.
```

## 1. Introducción → `music_intro.ogg` (≈45 s, una vez)
**Referencia de estilo (decisión del usuario):** el lobby de Forza Horizon 5, «Encanto» de Urbandawn: electrónica cálida y de ritmo medio, con guitarra y percusión latinas, pads suaves, ambiente de verano y de fiesta de noche. Escúchala como guía de ambiente, no como melodía a copiar: los prompts describen el estilo con palabras y no nombran a ningún artista (los generadores no los admiten o los ignoran). La introducción y el lobby son la misma canción dividida, a **100 BPM en La menor**.
```text
Short: warm Latin electronic downtempo intro, 100 BPM, A minor, soft pads, nylon guitar plucks, light hand percussion fading in, atmospheric, instrumental.
A 45-second instrumental intro in a warm Mexican-flavored electronic downtempo style, for a game main menu at night. It begins with a soft airy pad and a distant crowd-and-breeze texture, then a gently plucked nylon guitar motif enters, followed by light hand percussion, shakers and a mellow sub bass that grows every 8 bars. A subtle marimba shimmer and a vinyl-like warmth. Hopeful, a little mysterious, relaxed and cool, never aggressive. It ends exactly on the downbeat of a steady groove at 100 BPM in A minor, ready to continue into a lobby loop. No vocals, no sudden loud hits.
```

## 2. Lobby → `music_lobby.ogg` (bucle, ≈2 min)
Mismo estilo de referencia (lobby de Forza Horizon 5, «Encanto»): groove tranquilo y cálido que invita a quedarse en el menú.
```text
Short: warm Latin electronic chill groove, 100 BPM, A minor, nylon guitar, marimba, mellow bass, congas and shakers, soft pads, instrumental loop.
A 2-minute seamless instrumental loop that continues from a slow-building intro at 100 BPM in A minor. A confident, sunny-at-night Latin electronic groove: a deep rounded bass line, crisp but soft electronic drums with congas, shakers and finger snaps, a fingerpicked nylon guitar riff, a bright marimba melody, warm analog pads and occasional light trumpet or flute accents. The arrangement evolves every 16 bars (an instrument drops out, a new counter-melody appears) so it never feels repetitive over several minutes. Chill, stylish, festive without being loud. The last bar leads naturally back to the first bar. No vocals, no fade-out.
```

## 3. Selección de modo → `music_select_mode.ogg` (reemplazada)
Prompt histórico: ya no se necesita una pista independiente; ver la sección 5.
```text
Short: calm lo-fi cantina, 88 BPM, D minor, soft nylon guitar, brushed drums, warm upright bass, instrumental loop.
A calm 60-second instrumental loop at 88 BPM in D minor for a mode-selection menu: soft fingerpicked nylon guitar, brushed drums, warm upright bass, a faint vibraphone shimmer. Relaxed and unhurried, no peaks, no strong lead melody. Seamless loop, no vocals, no fade-out.
```

## 4. Selección de personaje → `music_select_character.ogg` (reemplazada)
Prompt histórico: ya no se necesita una pista independiente; ver la sección 5.
```text
Short: calm lo-fi cantina variation, 88 BPM, D minor, nylon guitar with marimba, brushed drums, upright bass, instrumental loop.
The same calm feel as a lo-fi cantina track at 88 BPM in D minor, but a slightly warmer variation for a character-selection menu: nylon guitar playing a gentle theme with a soft marimba doubling it, brushed drums, upright bass, a touch of accordion pad. Light and inviting with no aggressive peaks. 60 seconds, seamless loop, no vocals, no fade-out.
```

## 5. Selección compartida → `music_select_weapon_var1.ogg` y `music_select_weapon_var2.ogg` (≈60 s cada una)
Las dos variantes de esta pista se usan en todo el recorrido de selección y también en Pausa y sus opciones.
```text
Short: calm lo-fi cantina variation with a bit more tension, 88 BPM, D minor, muted guitar, rim clicks, upright bass, instrumental loop.
A third calm variation at 88 BPM in D minor with slightly more focus and anticipation for choosing weapons and difficulty: muted palm-muted guitar pattern, soft rim-click percussion, upright bass, a low string pad, a short repeating motif every 4 bars. Still restrained, no loud hits. 60 seconds, seamless loop, no vocals, no fade-out.
```

## 6. Combate → `music_var1.ogg` … `music_var7.ogg` (≈90 s cada una)
Pide 5 a 7 temas de acción con ritmo constante y energía de supervivencia. Todos a **128 a 145 BPM**, graves marcados, distintos entre sí en género. Cada prompt va a un archivo.

**`music_var1.ogg`: cumbia-punk**
```text
Short: cumbia punk combat loop, 140 BPM, distorted bass riff, güiro, driving drums, short accordion stabs, instrumental.
A 90-second seamless instrumental combat loop at 140 BPM in E minor: fast cumbia-punk with a heavy distorted bass riff, a cumbia güiro pattern, driving drums and short accordion stabs on the off-beats. Relentless survival energy, steady intensity, no breakdowns. No vocals, no fade-out.
```
**`music_var2.ogg`: guarachero tribal**
```text
Short: tribal guarachero combat loop, 132 BPM, tribal drums, sub bass, aggressive synth riff, instrumental.
A 90-second seamless instrumental combat loop at 132 BPM in F# minor in tribal guarachero style: layered tribal drums and congas, heavy sub-bass, a repeating aggressive synth riff every 2 bars, whistle stabs. Hypnotic and relentless. No vocals, no fade-out.
```
**`music_var3.ogg`: thrash-surf**
```text
Short: dark thrash surf combat loop, 150 BPM, fast reverb guitar, punchy bass, snare-heavy drums, instrumental.
A 90-second seamless instrumental combat loop at 150 BPM in B minor: dark thrash-surf rock with a fast double-picked reverb guitar melody, punchy overdriven bass and snare-heavy drums, an occasional mariachi-trumpet stab. Chase-in-the-desert energy. No vocals, no fade-out.
```
**`music_var4.ogg`: norteño industrial**
```text
Short: industrial norteño combat loop, 135 BPM, accordion riff, bajo sexto, hard kick, instrumental.
A 90-second seamless instrumental combat loop at 135 BPM in G minor: industrial norteño with a gritty accordion riff, bajo sexto rhythm, a hard four-on-the-floor kick and metallic percussion hits. Heavy and mechanical, steady intensity. No vocals, no fade-out.
```
**`music_var5.ogg`: funk-metal**
```text
Short: funk metal combat loop, 128 BPM, slap bass, wah guitar riffs, horn hits, tight drums, instrumental.
A 90-second seamless instrumental combat loop at 128 BPM in D minor: funk-metal with groovy slap bass, heavy wah guitar riffs, punchy horn section hits and tight drums. Cocky, dangerous and driving. No vocals, no fade-out.
```
**`music_var6.ogg`: mariachi-ska**
```text
Short: mariachi ska combat loop, 142 BPM, upstroke guitar, trumpets and trombone, punk drums, instrumental.
A 90-second seamless instrumental combat loop at 142 BPM in A minor: mariachi ska with fast guitar upstrokes, trumpet and trombone melody lines, a bouncing walking bass and a fast punk drum beat. Frantic but catchy. No vocals, no fade-out.
```
**`music_var7.ogg`: trap-cumbia oscura**
```text
Short: dark trap cumbia combat loop, 138 BPM, 808 bass, rolling hi-hats, accordion hook, instrumental.
A 90-second seamless instrumental combat loop at 138 BPM in C minor: dark trap-cumbia with a huge 808 bass line, rolling hi-hats, cumbia percussion and a haunting accordion hook. Hypnotic and heavy. No vocals, no fade-out.
```

## 7. Jefes → 2 pistas por jefe
Cada jefe tiene dos enfoques: la `_var1` es **pesada y tensa**, la `_var2` es **frenética, de presión máxima**.

**Carnicero** (brutal, lento, pesado) → `music_boss_carnicero_var1.ogg` y `music_boss_carnicero_var2.ogg`
```text
var1: Short: crushing slaughterhouse march, 90 BPM, down-tuned guitar, tuba, anvil and cleaver percussion, instrumental. A 90-second seamless instrumental boss loop at 90 BPM in C minor: a slow, crushing industrial march with down-tuned guitar riff, low tuba, anvil and meat-cleaver percussion hits and dissonant brass stabs. Menacing, heavy, relentless. No vocals, no fade-out.
```
```text
var2: Short: frantic butcher chase, 150 BPM, distorted bass, double-kick drums, brass stabs, metallic percussion, instrumental. A 90-second seamless instrumental boss loop at 150 BPM in C minor: the same slaughterhouse world but at maximum pressure, with a fast distorted bass riff, double-kick drums, shrill brass stabs and rapid metallic chops. Chaotic and relentless. No vocals, no fade-out.
```

**Mariachi Zombi** (ataque musical, radial y espiral) → `music_boss_mariachi_var1.ogg` y `music_boss_mariachi_var2.ogg`
```text
var1: Short: macabre mariachi with pipe organ, 120 BPM, trumpets, violins, church organ, heavy drums, instrumental. A 90-second seamless instrumental boss loop at 120 BPM in E minor: a danse macabre played by an undead mariachi band, with a slow minor-key trumpet melody, tremolo violins, a church pipe organ holding dark chords and heavy drums. Theatrical, gothic and tense. No vocals, no fade-out.
```
```text
var2: Short: frantic mariachi ska-metal, 175 BPM, fast trumpets, violins, distorted guitars, punk drums, instrumental. A 90-second seamless instrumental boss loop at 175 BPM in E minor: frantic mariachi with fast trumpet runs, tremolo violins, distorted guitars doubling the melody and punk drums. A cursed fiesta at full speed. No vocals, no fade-out.
```

**Luchador Zombi** (salto, embestidas, espectáculo) → `music_boss_luchador_var1.ogg` y `music_boss_luchador_var2.ogg`
```text
var1: Short: grinding wrestling-ring theme, 100 BPM, heavy riff, stomping drums, brass hits, organ, instrumental. A 90-second seamless instrumental boss loop at 100 BPM in D minor: a heavy ring-entrance march with a grinding guitar riff, stomping drums, brass hits and a menacing organ. Showy and dangerous. No vocals, no fade-out.
```
```text
var2: Short: hard techno wrestling, 158 BPM, pounding kick, distorted acid bass, trumpet stabs, snare rolls, instrumental. A 90-second seamless instrumental boss loop at 158 BPM in D minor: hard techno with a pounding kick, distorted acid-style bass, aggressive Mexican trumpet stabs, rising snare rolls every 8 bars and metallic bell-like hits. Relentless. No vocals, no fade-out.
```

## 8. Menú y opciones → `music_menu.ogg` (reemplazada)
Prompt histórico: ya no se necesita ni se registra esta pista. Pausa y sus opciones comparten la pista de selección de la sección 5.
```text
Short: ambient lo-fi bolero for settings menus, 78 BPM, soft nylon guitar, marimba, soft pad, instrumental loop.
A calm, discreet 60-second instrumental loop at 78 BPM in G minor for pause, options and keybind screens: soft nylon guitar chords, a gentle marimba, a quiet low pad and brushed percussion. Very low intensity, no sudden hits, no strong lead melody, so it never competes with reading menus or hearing test sounds. Seamless loop, no vocals, no fade-out.
```

## 9. Victoria → `jingle_victory.ogg` (una vez, ≈10 s)
```text
Short: heroic mariachi victory fanfare, trumpets, guitarrón, guitar, snare roll to a big final chord, 10 seconds, no loop.
A 10-second victory stinger for a zombie survival game: a bright, heroic mariachi fanfare with a rising trumpet melody over strummed guitars and guitarrón, a snare roll leading to a big final chord with a cymbal crash and a short ringing tail. Proud and celebratory. Starts immediately, ends on a clear final chord. No vocals, not a loop.
```

## 10. Derrota → `jingle_defeat.ogg` (una vez, ≈8 s)
```text
Short: somber defeat stinger, descending trumpet, low tuba, slow guitar strum, deep drum, 8 seconds, no loop.
An 8-second defeat stinger: a slow mournful descending muted-trumpet phrase in a minor key, a low tuba note, a final slow guitar strum and a deep drum hit, then a short decaying tail. Dark and dramatic, not comedic. Starts immediately, ends on a clear final note. No vocals, not a loop.
```

## Lista de control

| Archivo | Hecho |
|---|---|
| `assets/audio/music/music_intro.ogg` | ⏳ |
| `assets/audio/music/music_lobby.ogg` | ⏳ |
| `assets/audio/music/music_select_weapon_var1.ogg`, `music_select_weapon_var2.ogg` | ✓ |
| `assets/audio/music/music_var1.ogg` a `music_var7.ogg` (5 a 7) | ⏳ |
| `assets/audio/music/music_boss_carnicero_var1.ogg`, `_var2.ogg` | ⏳ |
| `assets/audio/music/music_boss_mariachi_var1.ogg`, `_var2.ogg` | ⏳ |
| `assets/audio/music/music_boss_luchador_var1.ogg`, `_var2.ogg` | ⏳ |
| `assets/audio/music/jingle_victory.ogg` | ⏳ |
| `assets/audio/music/jingle_defeat.ogg` | ⏳ |

**Nota:** `music_intro` todavía no está en el código (llega con la cinemática de inicio). Los demás nombres ya los reconoce el juego. Los jingles se buscan en la misma carpeta de música.

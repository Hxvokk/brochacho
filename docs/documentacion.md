# Documentación Técnica — Brochacho

> Completa los campos marcados con `[...]` y agrega tus capturas en `captures/` antes de exportar a PDF.

## 1. Datos Generales
- **Videojuego:** Brochacho
- **Integrantes:** [...]
- **Materia y grupo:** [...]
- **Fecha de entrega:** [...]

## 2. Presentación y Descripción
**Brochacho** es un juego de supervivencia por rondas, inspirado en *Brotato*, visto desde arriba. El jugador controla un guerrero de comida mexicana que pelea contra oleadas de zombis. El estilo visual es oscuro y maduro (cómic oscuro).

- **Objetivo general:** sobrevivir 10 rondas y enfrentarse al jefe final.
- **Objetivos específicos:** moverse esquivando enemigos, recoger fichas doradas, elegir mejoras al subir de nivel y comprar objetos, combinar armas repetidas o reciclarlas entre rondas.
- **Cómo se juega:** el jugador solo se mueve; las armas apuntan al enemigo más cercano y atacan solas.
- **Experiencia buscada:** partidas cortas (unos 5 min), con decisiones de construcción de personaje tanto al subir de nivel como en la tienda.
- **Historia:** una plaga zombi invadió la ciudad. El Taco al Pastor y sus compañeros, guerreros de la comida callejera, resisten hasta que aparece el Zombi Carnicero.
- **Portada y menú:** la portada se muestra una vez por inicio del juego; cualquier tecla o clic continúa al menú. El menú ofrece JUGAR (enfocado al entrar), CÓMO JUGAR, OPCIONES, ESTADÍSTICAS y SALIR, con una placa de mejor puntuación. `python tools/ui/prepare_ui.py --frontend` prepara el arte; `godot --path . --script res://tests/shot.gd -- --frontend` captura y audita las nueve pantallas a 1080p y 720p.
- **Tienda:** cabecera de mercado, cartas de pergamino por rareza, precios dorados y ranuras visibles. `python tools/ui/prepare_ui.py --shop` genera las 19 piezas; si falta alguna, se conserva la interfaz plana. Usa `tests/shot.gd -- --shop` para capturar la tienda completa a 1080p y 720p.
- **Cómo jugar y Pausa:** seis instrucciones ilustradas y una pausa con columnas de acciones, armas y estadísticas. `python tools/ui/prepare_ui.py --screens` genera los iconos; `tests/shot.gd -- --ui` captura ambas pantallas a 1080p y 720p.
- **Listones e iconos de armas:** los títulos siguen la curva del listón. Las vistas grandes usan iconos de 256×256 con mipmaps (`python -B tools/icons/export_weapon_icons.py --hires`); las pequeñas conservan los de 96×96.
- **ELIGE A TU BRO, arma inicial y Picante:** cartas de lotería, fichas de estadísticas y seis niveles de Picante en una sola fila. `python tools/ui/prepare_ui.py --picante` genera los seis emblemas; `tests/shot.gd -- --ui` captura las tres pantallas a 1080p y 720p.
- **Ilustraciones de héroes:** el menú y la selección usan `assets/ui/cards/<id>_card.png`, con respaldo al retrato y luego al sprite del juego. `python tools/ui/prepare_ui.py --heroes` genera las cinco cartas de 520×780 desde `source_art/sprites/heroes/<id>_card_art.png` sin modificar los originales.
- **Marcos de mejora I–IV:** `python tools/ui/prepare_ui.py --card-frames` corta la hoja original y prepara cuatro marcos de 360×540 en `assets/ui/cards/`; si falta uno, se dibuja la tarjeta anterior.
- **Texturas de interfaz:** `python tools/ui/prepare_ui.py` prepara las piezas de `source_art/ui/pieces/`. Con `--new-upgrades` genera `salsa`, `monedero` y `paso_ligero` a 256×256 en `assets/icons/upgrades/` sin modificar los originales. `python tools/icons/export_stat_icons.py` corta la hoja de 16 en `assets/icons/stats/<stat_id>.png`; si falta un archivo, solo se muestra el texto. Usa `-- --levelup-cards` con `tests/shot.gd` para capturar cartas, tienda y pausa en ambas resoluciones.
- **Efectos de armas:** `python tools/fx/prepare_effects.py` genera las texturas de juego en `assets/fx/`; Godot ignora los originales de `source_art/fx/`. Las hojas `<nombre>_<n>f.png` tienen `n` celdas cuadradas en una fila; `trail.png` es una sola imagen. Importa los PNG generados en Godot. Si falta una textura, se conserva su dibujo por código cuando existe. `-- --weapon-anim` captura los efectos; añade `--before` para capturar el dibujo de respaldo.

- **Derrota y victoria:** carta del héroe, resumen ilustrado y acciones para continuar o volver al menú. `python tools/ui/prepare_ui.py --results` genera los emblemas y `tests/shot.gd -- --results` captura ambas pantallas a 1080p y 720p.
- **Desbordamiento de texto:** `bash tools/run_smoke.sh` mide el texto visible y sus marcos con 2 px de tolerancia en 1080p y 720p. `tests/shot.gd -- --overflow` captura los casos con contenido largo.

**Personajes jugables (5)**

Las cintas de selección y de la carta del menú tienen una cara de pergamino más grande y elevada, separada de los pies del personaje y del borde inferior. La cinta del héroe 1 dice «El Taco» (su nombre completo, Taco al Pastor, sigue en la historia y las estadísticas). Los cinco nombres, incluido «La Quesadilla», caben en una sola línea en Nunito negrita, con tinta oscura, un contorno crema fino y una curva suave. El ajuste mide los límites de los glifos girados para mantenerlos íntegramente dentro del pergamino. La vista previa y las pantallas de resultado conservan su tipografía. `tests/shot.gd -- --selector` captura y audita la selección a 720p, 1080p y 1260p y la carta del menú a 720p y 1080p. Añade `--before` para guardar las capturas de comparación de 1080p por separado.

| Personaje | Característica | Arma preseleccionada |
|---|---|---|
| 🌮 Taco al Pastor | Equilibrado | Cuchillo de Trompo |
| 🌯 Burrito Tanque | +30 vida, −15% velocidad, regenera 1/s | Sartén de Hierro |
| 🥖 Churro Veloz | +25% velocidad, +10% vel. ataque, −20 vida | Cuchillas Gemelas |
| 🌽 Elote Francotirador | +25% daño a distancia | Dagas de Mazorca |
| 🧀 Quesadilla Curativa | Regenera 3 vida/s, −10% daño | Espátula |

**Enemigos:** Zombi (básico), Corredor (rápido, más frecuente desde la ronda 3), Hinchado (resistente y lento, desde la ronda 4), Zombi Enjambre (grupos de tres, desde la ronda 3), Zombi Escupidor (ataque a distancia, desde la ronda 4) y Zombi Acorazado (resiste el empuje, desde la ronda 5). Hay tres jefes: Zombi Carnicero (cuerpo a cuerpo), Mariachi Zombi (a distancia) y Luchador Zombi (saltos y carreras). Al empezar la partida se eligen los jefes menos enfrentados, con desempate al azar: uno para la ronda 10 en corta y dos distintos para las rondas 10 y 20 en estándar. Cada jefe se registra solo al comenzar su ronda.
El **Costalero** (ronda 3, máx. 1) huye con el botín y escapa a los 14 s (al huir elige entre 16 direcciones la que más lo aleja del héroe sin acercarse a las paredes, rodea al héroe si queda acorralado y gira como máximo 6 rad/s, con +12 % de velocidad si el héroe está a menos de 120 unidades); el **Embestidor** (ronda 5, máx. 3) avisa con un carril rojo antes de cargar; el **Invocador** (ronda 7, máx. 2) mantiene distancia e invoca pares de zombis Enjambre anunciados con una X.

**Armas (40)**  
Cada personaje tiene 8 armas propias: 4 cuerpo a cuerpo y 4 a distancia. El jugador elige con cuál empezar; el arma de la tabla queda preseleccionada. La ficha compara el daño, la recarga, el alcance y los efectos especiales. Entre rondas la tienda ofrece solo armas de ese personaje, además de 32 objetos inspirados en la comida callejera, el tianguis y la lucha libre. La mayoría intercambia una ventaja por una desventaja. Cada arma tiene un nivel de I a IV, identificado por el marco y la insignia en su icono.

El listado completo está en [Lista de armas](prompts/armas.md#lista-de-armas). Entre los efectos especiales están el golpe de 360° del Trompo Giratorio, el aturdimiento del Escudo con Picos, la explosión amplia del Cañón de Arroz, la explosión del Lanzapiñas al primer impacto (60 px de radio, sin perforación), la ida y vuelta del Boomerang de Churro, la quemadura de la Plancha Caliente, la ralentización de la Pistola de Queso Fundido y la curación de los Frascos de Salsa al acertar.

**Animación de armas:** los sprites de las armas equipadas se dibujan en posiciones separadas alrededor del personaje. Las armas cuerpo a cuerpo barren un arco con una estela; las de distancia retroceden al disparar y emiten un destello. La captura `captures/weapons.png` muestra ambos ataques a la vez.

**Escenario:** arena de 2000×1500 unidades, con una diagonal de 2500. A 1920×1080 la cámara sigue al jugador a escala 1:1 sin mostrar fuera del marco. En Opciones (también desde pausa), `view` guarda «Seguir al jugador» (`follow`, predeterminado) o «Mapa completo» (`full`, ajuste original de ≈1326×995 px con HUD a los lados). Tiene un borde de piedra y una viñeta; las variantes del suelo se dibujan en cuatro piezas reflejadas. Si no hay variantes, se usa `assets/backgrounds/ground.png` o el suelo procedural.

## 3. Reglas y Mecánicas
- **Objetivo del jugador:** sobrevivir las 10 rondas de forma predeterminada (`short`). `main.set_mode("standard")` configura la próxima partida para 20 rondas, sin selector por ahora.
- **Ganar:** derrotar al jefe de la última ronda. En `standard`, hay dos jefes distintos en las rondas 10 y 20, ambas sin cronómetro; después del primero la partida continúa. En Picante 4 y 5, el jefe intermedio trae 3 y 5 escoltas extra, respectivamente. **Perder:** que la vida llegue a 0.
- **Balance de `standard`:** estira la curva de enemigos a 20 rondas y mantiene el bono de vida cuadrático de hasta 0,25 veces la vida base. Precios, XP y recolección se ajustan a la duración.
- **Estadísticas persistentes:** `main.stats.snapshot()` devuelve una copia de los totales, bajas por enemigo, récords y encuentros por jefe (`bosses_faced`) en `user://stats.json`. El tiempo refleja la simulación activa de combate; la distancia mide píxeles recorridos. Se guarda al iniciar una ronda de jefe, cerrar una ronda, ganar, perder y salir. Un archivo ausente o ilegible se trata como vacío; los archivos antiguos conservan sus estadísticas y empiezan con cero encuentros por jefe. Abre **Estadísticas** en el menú para ver los totales. La primera fila abre el desglose por enemigo: cada barra es relativa al enemigo con más bajas; el total se muestra aparte.
- **Rondas:** las rondas normales duran 60 s; solo derrotar al jefe cierra una ronda de jefe. Los refuerzos aparecen a 450–1000 unidades del jugador si hay un punto válido, con una X de aviso de 0,6 s. Al cerrar la ronda se resuelven las mejoras y se abre la tienda o se muestra la victoria.
- **Avisos de ronda:** «RONDA N» y «¡RONDA COMPLETADA!» aparecen brevemente sin interceptar controles. En la ronda 10, «¡JEFE!» se acompaña de una sacudida del campo de batalla.
- **Presión:** el director genera plazas por segundo sin esperar a que mueran enemigos. Conserva el ritmo, vida, daño y velocidad de las rondas 1–3; después añade hasta +28 % de plazas, ×3,2 a los PS de ronda, +0,45 al multiplicador de daño y +28 % de velocidad. Desde la ronda 4, el Corredor crece menos en PS y el Hinchado, el Acorazado y el Embestidor crecen más. Las hordas conservan su ráfaga y su pausa. Las rondas de jefe mantienen sus escoltas iniciales (incluidas las adicionales de Picante 4–5 en la ronda intermedia). El goteo de refuerzos con ×2,5 PS consume el 40 % de su presupuesto anterior (`BOSS_TRICKLE_MULT = 0,4` sobre el ritmo especial del jefe; no afecta a rondas cronometradas).
- **Apuntado contra jefes:** en Automático, cada arma a distancia prioriza al jefe si está a su alcance. Los disparos no explosivos dirigidos al jefe atraviesan zombis sin dañarlos durante la ida; los explosivos detonan en el primer contacto. El cuerpo a cuerpo conserva su selección habitual.
- **Escupidor:** avanza a 100 unidades/s (como el resto de rondas, escala con la presión) hasta 450 unidades del héroe y se mantiene entre 380 y 450 cuando tiene espacio, siempre dentro de la cámara (media pantalla: 960×540), así que nunca dispara desde fuera de la vista. Si el héroe se acerca a menos de 260 unidades huye con la misma dirección inteligente del Costalero sin dejar de disparar en su cadencia, y vuelve a mantener la distancia cuando el héroe queda a más de 330. Medición (`tests/flee_sim.gd`, héroe persiguiendo 30 s desde el centro, una pared y una esquina): el Costalero pasaba 75 %/100 %/100 % del tiempo a menos de 60 unidades de un borde y ahora 0 %/1,3 %/2,2 %; el Escupidor pasaba 70 %/100 %/100 % (quieto hasta 29,6 s) y ahora 0 %/1,6 %/2,6 %. El primer escupitajo sale 0,9 s después de entrar en rango; luego dispara cada 2,4 s en Suave, con 0,1 s menos por nivel de Picante hasta 1,9 s. La garganta brilla y una línea indica la dirección del disparo durante 0,45 s. El ácido verde vuela a 240 unidades/s, deja una estela y una salpicadura breve que no inflige daño adicional; el daño por impacto y el DPS sostenido no cambian. Medición (`tests/spitter_probe.gd`, 40 apariciones normales, héroe quieto, Suave): antes tardaba 10,7 s de media en disparar (llegaba a 230 unidades a 55 unidades/s y esperaba una cadencia completa); ahora tarda 3,35 s.
- **Topes y Picante:** a partir de 120 plazas ocupadas (70 en jefe), las nuevas apariciones conservan su especie y reciben ×1,8 PS y ×1,35 daño. A 300, contando también los avisos, cada plaza refuerza a un enemigo presente (preferentemente de la misma especie, nunca al jefe): ×1,25 PS y ×1,2 daño una vez; las siguientes restauran hasta un 15 % de PS, sin superar su máximo. **Picante 0 · Suave** es el predeterminado.

  | Picante | Nivel | Vida | Daño | Cantidad | Zombis élite | Vida del jefe | Objetos del mapa | Probabilidad de tamales |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 0 | Suave | ×1 | ×1 | ×1 | — | ×1 | ×1 | ×1 |
  | 1 | Jalapeño | ×1,25 | ×1,25 | ×1,20 | — | ×1,02 | ×0,85 | ×1 |
  | 2 | Serrano | ×1,50 | ×1,50 | ×1,40 | Cada 10 desde ronda 3 | ×1,04 | ×0,7 | ×1 |
  | 3 | De árbol | ×1,75 | ×1,75 | ×1,60 | Cada 8 desde ronda 3 | ×1,06 | ×0,5 | ×1 |
  | 4 | Habanero | ×2 | ×2 | ×1,80 | Cada 6 desde ronda 3 | ×1,08 | ×0 | ×0,5 |
  | 5 | Reaper | ×2,50 | ×2,25 | ×2 | Cada 4 desde ronda 2 | ×1,10 | ×0 | ×0 |

  La cadencia cuenta apariciones normales, no al jefe ni a las invocaciones. El zombi élite es más grande, tiene un tinte violeta, multiplica por 2,5 sus PS y por 1,5 su daño, y suelta una ficha con el doble de monedas y XP. Las seis escoltas iniciales del jefe se mantienen. Desde la ronda 4, cada nivel de Picante añade peso acumulativo a un enemigo existente, en este orden: Corredor, Escupidor, Acorazado, Embestidor e Invocador. El Embestidor (Picante 4–5) y el Invocador (5) pueden aparecer una ronda equivalente antes, sin cambiar sus topes.
- **Jefes:** la ronda 10 anuncia «¡JEFE!: <nombre>». Los avisos rojos marcan carriles o zonas fijadas; hay al menos 0,6 s para reaccionar. El **Carnicero** avisa la embestida durante 0,8 s, fija un tajo de área durante 1 s e invoca a tres zombis cada 8 s. El **Mariachi** busca distancia, lanza un anillo de 14 notas lentas, toca una espiral durante 3 s y apunta un abanico de tres notas. El **Luchador** fija la zona de aterrizaje durante 1 s, salta y crea un anillo de choque en expansión; también encadena tres carreras cortas con avisos independientes, sin agarres.
- **Vida y furia de jefes:** PS = el mayor de (DPS esperado por ronda × duración objetivo) o (102 × PS de un Hinchado no élite de esa ronda en Suave), multiplicado por Picante e identidad (Carnicero ×1, Mariachi ×0,96, Luchador ×1,04). `Data` calibra 1295 DPS en ronda 10 y un 12 % más en ronda 20; los objetivos base son 30 s en corta, 26 s en el intermedio y 44 s sobre el DPS esperado en la final estándar. No son cronómetros. Bajo 40 % de PS se recuperan antes, el Mariachi añade un anillo desfasado y el Luchador añade estrellas. Se mantienen el daño de los ataques, la Armadura y los 0,5 s de invulnerabilidad.
- **HUD:** los paneles ilustrados muestran vida, nivel, XP, monedas (con `x2: N` si hay reserva) y puntos; a la derecha se ven la cuenta regresiva, el Picante y la cadena de diez rondas. En la última ronda se muestra «JEFE», con su barra de vida y aviso de Furia. Si falta una textura, se usa el HUD anterior.
- **Pausa:** se activa también al perder el foco de la ventana durante una ronda. Permite continuar, abrir Opciones, reiniciar desde la ronda 1 con el mismo personaje, arma inicial y Picante, o volver al menú principal. Muestra armas equipadas, estadísticas y Picante. La velocidad se puede elegir entre 1x, 1.5x y 2x y vuelve a 1x al iniciar o terminar una partida o al volver al menú.
- **Animaciones y efectos de armas:** las armas flotan alrededor del personaje y apuntan hacia su objetivo. Las ligeras dan estocadas, las pesadas hacen barridos con una estela breve y las de 360° giran alrededor del personaje. Las armas a distancia retroceden al disparar, con un destello corto, proyectiles de estela corta y chispas al impactar. Los golpes iluminan al enemigo de blanco y lo agrandan por un instante; los críticos añaden chispas amarillas y una cifra mayor. Solo los barridos que aciertan usan el sonido de barrido y una sacudida leve; las explosiones conservan su sacudida y añaden un anillo con humo oscuro. No cambia el momento ni el alcance del daño. La pausa y la congelación de impacto detienen los efectos, con un máximo de 200 partículas activas y sin sangre.
- **Combate:** los críticos duplican el daño directo del golpe y se muestran en amarillo, grandes y con «!». La curación instantánea se muestra en verde con «+N». Se mantienen hasta 64 números o avisos flotantes. El robo de vida da una probabilidad por golpe válido de recuperar 1 PS. Tras recibir daño de contacto hay 0,5 s de invulnerabilidad. Con armadura no negativa el daño se multiplica por `15 / (15 + armadura)`; la negativa aumenta el daño (−15 armadura implica ×1,5).
- **Botín:** cada baja deja una ficha dorada con valores independientes de monedas y XP. A partir de 40 fichas, el botín nuevo se suma a la más cercana si está a 56 px o menos; a partir de 80 se suma a la más cercana sin límite de distancia. El tamaño crece por tramos de valor, el halo indica XP y los tamales no se fusionan. El imán de monedas y XP atrae a 480 px/s desde `96 × máx(0,1; 1 + bono de alcance)` px: 96 px de base, 113,28 px con Nopal (+18 %) y 192 px con +100 %. En **Pausa → Secundaria**, «Rango de recolección» muestra el radio en píxeles. Al terminar la ronda, las monedas no recogidas pasan a la reserva: esta puede duplicar el valor en monedas de futuras fichas hasta agotarse, sin modificar la XP. La cosecha multiplica el cobro total y conserva las fracciones.
- **Recolección:** al completar una ronda, un valor positivo otorga esa cantidad de monedas y de XP, sin usar reserva ni multiplicadores de recogida. Después del pago, sube un 5 % redondeado hacia arriba (20 → 21 → 23); se reinicia con la partida. El aviso y la tienda muestran «+N recolección».
- **Objetos destructibles:** en las rondas 1–9, la base es `2 + piso(ronda / 3)`, multiplicada por Picante y redondeada al entero más cercano (los medios suben y el mínimo es uno salvo multiplicador cero). No hay objetos en la ronda 10. Las cajas, piñatas y canastas se anuncian con X verdes escalonadas (entre 0 y 1,5 s): cada X pulsa 1 s y luego aparece el objeto con una transición de 0,25 s. La pausa congela el aviso y los avisos anteriores se descartan al reiniciar. Ya revelados, no bloquean el paso y son objetivos si no hay enemigos al alcance. Al romperlos sueltan fichas; las piñatas y canastas también pueden soltar tamales según Picante.
- **Tamal:** los enemigos normales pueden soltarlo al morir (6,5 % de base, ajustable en código y con un pequeño bono por suerte). Cura el 15 % de los PS máximos sin superarlos. Hay hasta tres en el suelo; los no recogidos desaparecen al acabar la ronda.
- **Experiencia y niveles:** la ficha de un zombi o corredor da 1 XP, la de un hinchado da 3, las de élite dan el doble y la de un jefe da 25. La XP que queda en el suelo se cobra automáticamente al cerrar la ronda. El bono de experiencia multiplica la XP de ambas recogidas por `máx(0, 1 + bono)`; la XP sobrante se conserva. El umbral es `12 + 10 × nivel` (22, 32, 42… XP). Cada nivel da +1 PS máximo y una elección; durante la ronda aparece «¡MÁS NIVEL!» y suena el clic existente.
- **Mejoras de nivel:** en «¡SUBISTE DE NIVEL!» elige una carta de lotería con clic, foco o teclas **1–4**; se muestra el cambio de cada estadística y se resuelve un nivel pendiente a la vez. **Repetir** cuesta 3 monedas al abrir cada elección y sube de una en una después de cada pago (3, 4, 5…); si no alcanza, conserva las opciones y el precio. Mejorar I–IV (gris, azul, morado y rojo) multiplica el bono por 1–4. La rareza depende de la ronda y la suerte; el nivel IV aparece desde la ronda 8.
  Cada carta usa `assets/icons/upgrades/<id>.png` si existe; de lo contrario muestra el emoji de la mejora.
- **Tienda:** cuatro ofertas distintas de armas propias u objetos. Haz clic en una tarjeta para comprarla. **Bloquear** conserva la oferta, posición y precio al repetir o pasar a la siguiente tienda; no devuelve monedas gastadas. **Repetir** (**R**, reasignable) cambia las demás ofertas. El botón muestra el precio actual: 3, 4, 5… monedas, igual que las mejoras. Cada tienda nueva vuelve a 3. **Ir** empieza la siguiente ronda. Se pueden equipar hasta seis armas. Las tarjetas y el detalle de armas indican la clase; el panel de armas muestra las clases equipadas, su conteo y sus bonos activos. Los objetos se apilan salvo los de límite explícito; Agua de Jamaica se consume al comprarla.
- **Niveles de armas:** I (gris), II (azul), III (morado) y IV (naranja). El arma inicial es de nivel I. En las rondas 1 a 3 casi todas las armas de tienda son I; en el modo corto pueden salir III desde la ronda 4 y IV desde la 6. El modo estándar estira esa progresión a 20 rondas; la suerte aumenta levemente los niveles superiores. Por nivel, el daño se multiplica por ×1 / ×1,6 / ×2,4 / ×3,6, la recarga por ×1 / ×0,92 / ×0,85 / ×0,78 y el precio base por ×1 / ×1,9 / ×3 / ×4,6 (redondeado antes del ajuste por ronda). Los niveles III y IV tienen +10 % de alcance. Por cada nivel después de I, se añade un 25 % de la duración base de aturdimiento, quemadura y ralentización, o de la curación base. No cambian los proyectiles por disparo ni la perforación.
- Las ofertas de armas muestran su clase centrada con un icono. La ficha de inventario usa el marco de la tienda; **Cancelar** o **Esc** cierran la ficha sin cambios.
- **Combinar:** en la tienda, pulsa un arma equipada y elige **Combinar**. Se consumen dos copias de la misma arma y nivel para producir una del siguiente nivel en el primer hueco del par; se libera el otro. El nivel IV no se combina. Con seis armas, la compra de una copia compatible combina automáticamente; sin pareja, no se cobra.
- **Reciclar:** en el mismo menú, **Reciclar +N monedas** libera el hueco y devuelve el 50 % del precio pagado, redondeado hacia abajo, con mínimo de 1 moneda. Para un arma inicial o combinada se usa el precio nominal de su nivel al obtenerla. No se puede reciclar la última arma.
- **Rareza de objetos:** común (gris claro), raro (azul), épico (morado) y legendario (naranja), con precios base de 15/30/50/80 monedas. Armas y objetos suben un 8 % del precio base por ronda. Las rondas posteriores y la suerte mejoran la frecuencia de rarezas superiores; para el cálculo la suerte se limita entre −25 % y +100 %.
- **Estadísticas:** en tienda y pausa se consultan **Principal** (nivel, PS máximos, recuperación, daños, velocidad de ataque, crítico) y **Secundaria** (robo de vida, armadura, esquiva, velocidad, alcance de recolección, cosecha, recolección, experiencia y suerte). Verde indica positivo, rojo negativo y blanco neutro. **Esquiva** evita el daño sin activar invulnerabilidad, con un máximo del 60 % por golpe. Los bonos de clase se suman a los valores de estas pestañas; en pausa también se muestra el resumen de clases activas.

**Probabilidades de nivel (%), sin suerte, partida corta.** Cada columna muestra I / II / III / IV por oferta (redondeados). Antes, la mejora usaba el nivel del personaje; la columna anterior compara el nivel del mismo número, no una probabilidad fija de esa ronda.

| Ronda | Mejora antes (nivel) | Mejora ahora | Arma antes | Arma ahora |
|---:|---|---|---|---|
| 1 | 73,5 / 19,0 / 5,0 / 2,5 | 95,0 / 4,5 / 0,5 / 0,0 | 96,5 / 3,5 / 0,0 / 0,0 | 96,5 / 3,5 / 0,0 / 0,0 |
| 2 | 73,5 / 19,0 / 5,0 / 2,5 | 93,1 / 5,8 / 1,1 / 0,0 | 96,5 / 3,5 / 0,0 / 0,0 | 96,5 / 3,5 / 0,0 / 0,0 |
| 3 | 70,3 / 20,3 / 6,2 / 3,1 | 91,2 / 7,1 / 1,7 / 0,0 | 96,5 / 3,5 / 0,0 / 0,0 | 96,5 / 3,5 / 0,0 / 0,0 |
| 4 | 67,2 / 21,6 / 7,4 / 3,8 | 89,3 / 8,4 / 2,3 / 0,0 | 90,4 / 7,3 / 2,1 / 0,1 | 92,9 / 6,0 / 1,1 / 0,0 |
| 5 | 64,1 / 22,9 / 8,6 / 4,5 | 87,4 / 9,7 / 2,9 / 0,0 | 84,1 / 11,1 / 4,3 / 0,6 | 89,4 / 8,5 / 2,1 / 0,0 |
| 6 | 60,9 / 24,2 / 9,8 / 5,1 | 85,5 / 11,0 / 3,5 / 0,0 | 77,4 / 14,9 / 6,4 / 1,3 | 85,7 / 11,0 / 3,2 / 0,1 |
| 7 | 57,8 / 25,5 / 11,0 / 5,8 | 83,6 / 12,3 / 4,1 / 0,0 | 70,5 / 18,6 / 8,6 / 2,3 | 81,9 / 13,5 / 4,3 / 0,3 |
| 8 | 54,6 / 26,8 / 12,2 / 6,4 | 81,3 / 13,6 / 4,7 / 0,4 | 63,3 / 22,4 / 10,7 / 3,6 | 78,0 / 16,0 / 5,4 / 0,6 |
| 9 | 51,4 / 28,1 / 13,4 / 7,1 | 79,0 / 14,9 / 5,3 / 0,8 | 55,8 / 26,2 / 12,9 / 5,1 | 73,9 / 18,5 / 6,4 / 1,2 |
| 10 | 48,3 / 29,4 / 14,6 / 7,7 | 76,7 / 16,2 / 5,9 / 1,2 | 48,0 / 30,0 / 15,0 / 7,0 | 69,7 / 21,0 / 7,5 / 1,8 |

**Clases de armas.** Cada arma tiene una clase. Las fichas de tienda y pausa, las tarjetas de tienda y el detalle del arma muestran el icono ilustrado junto al nombre. La vista previa de selección también lo muestra; si el PNG no está disponible, se conserva solo el nombre, sin emoji. Exporta los seis iconos de 128×128 desde la hoja de 3×2 `source_art/ui/pieces/class_icons.jpg` con `python -B tools/icons/export_class_icons.py`; se guardan en `assets/icons/classes/`. Se cuentan las ranuras equipadas: dos copias cuentan como dos, pero al combinarlas queda una. Con una sola arma no hay bono. Solo se aplica el mayor umbral alcanzado por clase; los umbrales no se acumulan. Las fichas de tienda muestran el conteo de ranuras por clase (por ejemplo, `2/6`); en pausa solo aparecen las clases con bono activo. Ambas usan fichas oscuras con texto claro y el bono en dorado, con el icono de la estadística si está disponible. Para revisar las capturas a 720p, 1080p y 1260p: `godot --path . --script res://tests/shot.gd -- --weapon-classes`.

| Clase | Estadística | 2 armas | 4 armas | 6 armas |
|---|---|---:|---:|---:|
| Utensilios | Daño cuerpo a cuerpo | +6 % | +12 % | +20 % |
| Picantes | Crítico | +4 % | +8 % | +12 % |
| Callejeras | Daño a distancia | +6 % | +12 % | +20 % |
| Pesadas | Armadura | +2 | +4 | +7 |
| Curativas | Regeneración | +1 PS/s | +2 PS/s | +3 PS/s |
| Veloces | Velocidad de ataque | +5 % | +10 % | +16 % |

**Catálogo de mejoras de nivel** (valores de Mejorar I)

| Mejora | Bono |
|---|---|
| Guantes de Cocina | +5 % daño |
| Pulmones de Fuego | +1 recuperación de PS |
| Mirilla de Chile | +3 % probabilidad de crítico |
| Delantal Reforzado | +1 armadura |
| Botas del Tianguis | +4 % velocidad |
| Canasto Imantado | +10 % alcance de recolección |
| Caldo de Guardia | +6 PS máximos |
| Batidor Relámpago | +5 % velocidad de ataque |
| Salsa Colmillo | +3 % robo de vida |
| Mandil con Bolsillo | +5 % cosecha |
| Paso Ligero | +3 % esquiva |

**Catálogo de objetos**

| Objeto | Rareza | Efectos por compra |
|---|---|---|
| Aguacate | Común | +15 PS máximos |
| Salsa Picosa | Común | +15 % daño; -2 armadura |
| Taco de Café | Común | +10 % velocidad; -4 PS máximos |
| Refresco | Común | +15 % vel. de ataque; -8 % alcance de recolección |
| Horchata | Común | +2 PS/s de recuperación; -5 % suerte |
| Agua de Jamaica | Común | Cura toda la vida; se consume |
| Cilantro | Común | +10 % daño a distancia; -5 % daño cuerpo a cuerpo |
| Nopal | Común | +18 % alcance de recolección; -5 % velocidad |
| Chile Habanero | Raro | +10 % crítico; -6 PS máximos |
| Tortilla Blindada | Raro | +7 armadura; -8 % vel. de ataque |
| Máscara de Luchador | Raro | +9 armadura; -8 % velocidad |
| Salsa Verde | Raro | +9 % robo de vida; -7 % daño a distancia |
| Piloncillo | Raro | +16 % experiencia; -3 armadura |
| Tejolote | Raro | +22 % daño cuerpo a cuerpo; -5 % crítico |
| Bolsa del Mandado | Raro | +25 % alcance de recolección; +10 % cosecha; -7 % velocidad |
| Sal de Chile | Raro | +20 % daño a distancia; -0,5 PS/s de recuperación |
| Costal de Maíz | Raro | +8 recolección; -4 % velocidad |
| Capa de Luchador | Raro | +8 % esquiva; -2 armadura |
| Tamal de la Suerte | Épico | +20 % suerte; +8 monedas al comprar; máx. 3 |
| Piñata | Épico | +12 % alcance de recolección; 20 % de soltar 1 moneda extra por baja; máx. 1 |
| Molcajete | Épico | +35 % daño cuerpo a cuerpo; -12 % vel. de ataque; máx. 3 |
| Comal de Barro | Épico | +12 armadura; +8 PS máximos; -12 % velocidad; máx. 3 |
| Chocolate de Mesa | Épico | +17 % robo de vida; -8 % crítico; máx. 3 |
| Mole Negro | Épico | +26 % daño; -12 % daño a distancia |
| Canasta del Tianguis | Épico | +32 % cosecha; +22 % alcance de recolección; -10 % vel. de ataque; máx. 3 |
| Café de Olla | Épico | +26 % vel. de ataque; -1 PS/s de recuperación |
| Alacena | Épico | +14 recolección; -8 % vel. de ataque; máx. 2 |
| Zapatos de Baile | Épico | +14 % esquiva; -10 % daño; máx. 2 |
| Cinturón de Campeón | Legendario | +24 % crítico; +18 PS máximos; -15 % velocidad; máx. 2 |
| Metate Ancestral | Legendario | +20 armadura; +25 % daño; -25 % alcance de recolección; máx. 2 |
| Alebrije de Mercado | Legendario | +42 % suerte; +32 % experiencia; -1,5 PS/s de recuperación; máx. 2 |
| Caja de Propinas | Legendario | +55 % cosecha; -6 armadura; máx. 2 |

- **Puntuación:** +10 por enemigo, +500 por el jefe, +1 por moneda, +100 × número de ronda al completarla. Se guarda la mejor puntuación. El resumen final muestra ronda, bajas, monedas ganadas, nivel y récord.
- **Impactos:** solo la muerte de un jefe detiene la simulación y el reloj durante 40 ms, como máximo una vez cada 1,5 s de simulación activa. Los críticos y las muertes de élites no detienen el reloj. La pausa o un cambio de estado cancela el efecto pendiente. Los sonidos de impacto, baja, disparo y barrido varían el tono hasta ±6 %.

## 4. Requisitos y Herramientas
- **Equipo:** PC con Windows 10/11, tarjeta gráfica con soporte Vulkan u OpenGL 3.3; 4 GB de RAM.
- **Motor:** Godot Engine 4.7.2 estable (versión estándar, sin .NET).
- **Lenguaje:** GDScript.
- **Recursos gráficos:** sprites de personajes y enemigos generados con IA (ChatGPT) por el equipo, recortados y reducidos con `tools/sprites/prepare_sprites.py` (Python + Pillow). Las fichas doradas se dibujan por código. Los 40 iconos de armas se exportan con `tools/icons/export_weapon_icons.py`; si falta un PNG, el juego usa el emoji.
- **Música** (bus Música): coloca las pistas en `assets/audio/music/` como `<nombre>.ogg` o `<nombre>_var1.ogg` hasta `_var10`. Godot las descubre al iniciar. Por nombre se prefiere OGG, luego MP3, luego WAV. En rondas normales, las variantes numeradas de `music` se reproducen en orden, saltando los números ausentes y volviendo a la primera cuando se agotan. El ciclo vuelve a empezar en la ronda 11 del modo de 20 rondas y al reiniciar la partida. Con siete variantes, las rondas 8 y 9 usan `music_var1` y `music_var2`. `music` sin número solo se usa si no hay variantes numeradas. Las rondas 10 y 20 conservan la música de jefe. Los grupos de jefe, menú y selección conservan sus bolsas independientes: se usa cada pista antes de barajar de nuevo, sin repetir la última pista al cruzar de bolsa si hay más de una. Al volver de pausa se retoman la pista y la posición de la ronda. Al cambiar de pista entre pantallas se hace un fundido; si la pista efectiva es la misma, no se reinicia.

  | Pantalla | Grupo de pistas | Alternativa si falta |
  |---|---|---|
  | Menú, Cómo jugar, Estadísticas (resumen y detalle) y Opciones del menú | `music_lobby` | Silencio |
  | Selección de modo, bro, arma y Picante | `music_select_weapon` (`_var1` / `_var2`) | Silencio |
  | Portada inicial | `music_intro` | Silencio |
  | Pausa y Opciones abiertas desde Pausa | `music_select_weapon` (`_var1` / `_var2`) | Silencio |
  | Rondas normales | `music` | Silencio |
  | Zombi Carnicero | `music_boss_carnicero` | `music_boss` |
  | Mariachi Zombi | `music_boss_mariachi` | `music_boss` |
  | Luchador Zombi | `music_boss_luchador` | `music_boss` |
  | Jefe: grupo compartido | `music_boss` | `music`, luego silencio |
  | Tienda y subida de nivel | Ninguno | Silencio |
  | Derrota | `jingle_defeat` | Pitido de derrota |
  | Victoria | `jingle_victory` | Pitido de victoria |

  Al ir y volver entre el menú y las pantallas de selección, cada grupo reanuda la misma variante desde la posición guardada. Cómo jugar, Estadísticas y Opciones del menú no interrumpen la pista del menú. Al empezar una partida se descartan esas posiciones. La pausa usa el grupo de selección y abrir o cerrar sus Opciones no lo interrumpe. Al volver con Esc, P o Continuar, la pista de combate o jefe de esa ronda se reanuda con un fundido desde la posición guardada. Los jingles suenan una sola vez y la pantalla queda en silencio al terminar.
- **Efectos de selección** (bus Efectos): `cursor.wav` suena al cambiar de tarjeta, `confirm.wav` al avanzar y `back.wav` al volver. En personaje y arma, las teclas numéricas eligen la tarjeta en orden (desde 1); en picante, el número coincide con el nivel (0–5). Los WAV incluidos son provisionales, creados con `tools/audio/generate_cursor_sfx.py`. Para reemplazarlos, guarda tus WAV con esos mismos nombres en `assets/audio/sfx/` y deja que Godot los reimporte.
- **Audio y efectos de armas** (bus Efectos): cada arma tiene una familia de ataque. Una descarga pide un solo sonido aunque lance varios proyectiles. El Trompo suena al iniciar su giro; los barridos suenan al conectar. El rodillo conserva su animación de estocada, pero suena contundente.

  | Familia | Muestra | Intervalo mínimo / nivel inicial | Armas |
  |---|---|---:|---|
  | C | `thrust_light.wav` | 90 ms / -16 dB | `cuchillo`, `cuchillas_gemelas`, `latigo_churro`, `katana_caramelo`, `garras_canela`, `dagas_mazorca`, `tenedor_parrilla` |
  | B | `swing.wav` | 100 ms / -15 dB | `machete_adobo`, `trompo_giratorio`, `hoz_maiz` |
  | G | `melee_heavy.wav` | 130 ms / -14 dB | `hacha_carnicero`, `sarten`, `martillo_molcajete`, `rodillo`, `escudo_picos`, `maza_espinosa`, `garrote_mazorca`, `espatula`, `cucharon`, `plancha_caliente` |
  | L | `throw_light.wav` | 105 ms / -16 dB | `dardos_cilantro`, `shuriken_azucar`, `dardos_canela`, `boomerang_churro`, `ballesta_ligera`, `ballesta_nopales` |
  | D | `shoot.wav` | 105 ms / -16 dB | `ametralladora_frijoles`, `ametralladora_granos`, `pistola_mazorca`, `pistola_queso` |
  | H | `launch_heavy.wav` | 140 ms / -14 dB | `pinas`, `bomba_salsa_roja`, `escopeta_tortillas`, `frijolera`, `canon_arroz`, `lanzaollas`, `rifle_elote`, `lanzagranadas_palomitas`, `frascos_salsa`, `lanzaquesos` |
  | X | `explosion.wav` | 150 ms / −11 dB | `pinas`, `bomba_salsa_roja`, `canon_arroz`, `lanzaollas`, `lanzagranadas_palomitas`, `frascos_salsa` |
  | I | `hit.wav` / `impact_crit.wav` | 85 / 125 ms; −16 / −12 dB | Impactos de todas las armas: el crítico sustituye al sonido normal. |

  Hay **12 voces**: 4 exclusivas para interfaz, daño al jugador y avisos, 6 ordinarias de combate y 2 reservadas para detonaciones y críticos. Cada familia puede ocupar hasta dos voces simultáneas; C, L y D ocupan una como máximo. La prioridad es **explosión > crítico > baja > ataque pesado > ataque común > impacto normal**. Cada fotograma agrupa solicitudes del mismo sonido; una explosión no añade los impactos normales de sus víctimas. El sonido de baja (`zombie_die.wav`, 60 ms, −15 dB) no se superpone a un crítico letal. Los sonidos descartados no se aplazan ni cancelan daño o efectos visuales.

  Con `n` armas equipadas, el volumen de combate ordinario baja `min(6, 10 × log10(n))` dB (0, 3,01 y 6 dB para 1, 2 y 6 armas). Las detonaciones y los críticos bajan como máximo 2 dB, y la interfaz y avisos no cambian. Si el arma supera 4 ataques/s, su ataque baja 3 dB adicionales; si supera 7/s, baja 5 dB en vez de 3. Las señales frecuentes varían el tono ±6 %. El limitador mantiene el techo de −2 dB.

  Las estocadas mantienen el corte pequeño orientado en la punta. Los lanzamientos ligeros tienen destellos y estelas más tenues y finos; las armas pesadas muestran destellos más anchos y estelas más gruesas. El primer impacto contundente destaca por tamaño; el crítico conserva su tinte dorado y su escala. Los seis proyectiles explosivos detonan en el primer contacto, una sola vez por proyectil, con la lámina existente o su anillo de respaldo. Lanzapiñas tiene radio de 60 px y no perfora. Fallar y agotar el alcance no provoca una detonación.

- **Tipografía:** Bangers para títulos y Nunito para el cuerpo de la interfaz. Ambas son SIL Open Font License 1.1; consulta [licencia de Bangers](../assets/fonts/bangers_ofl.txt) y [licencia de Nunito](../assets/fonts/nunito_ofl.txt). Si falta una fuente, se usa la de Godot.
- **Herramientas:** Godot, winget (instalación), asistente de IA para generar el código, ChatGPT para los sprites, Python 3 para los scripts de audio y sprites, Windows Terminal.

## 5. Controles
| Control | Acción |
|---|---|
| W A S D o flechas | Mover al personaje |
| Apuntado automático (predeterminado) | Las armas apuntan y atacan solas. Las armas a distancia priorizan al jefe si está al alcance; en los demás casos se conserva el apuntado habitual. |
| Apuntado manual (mouse) | Mueve el mouse para orientar las armas y la mira. Los ataques siguen su cadencia sin hacer clic; las armas a distancia solo disparan si hay un enemigo u objeto al alcance. |
| P o Esc | Abrir la pausa o continuar durante una ronda |
| Esc | Atrás en la selección, Estadísticas, Opciones y Cómo jugar. En Controles, cancela primero la captura de una tecla. No hace nada en el menú principal. Desde Opciones abiertas en pausa, vuelve a Pausa. |
| F11 | Alternar el modo de pantalla completa |
| R | Repetir ofertas solo en tienda; se reasigna en **Controles → REPETIR TIENDA** |
| Opciones (menú principal o pausa) | **Sonido:** volumen general, música y efectos. **Video:** pantalla completa, resolución, límite de FPS y Mostrar FPS. **Jugabilidad:** vista de la arena y **Apuntado** (Automático / Manual (mouse)). En Manual la mira sustituye al cursor durante la ronda; el cursor vuelve al pausar y en los menús. Estos ajustes se aplican al instante y se guardan en `user://settings.cfg`. **Controles:** pulsa la tecla en pantalla y luego la nueva tecla; **Restablecer** recupera los valores originales. Las filas miden 58 px y van en una lista con barra de desplazamiento temática que solo aparece si no caben (rueda del ratón o foco del teclado). Solo hay un jugador; los cambios se guardan en `user://bindings.json`. |
| Clic del ratón | Navegar por el menú, elegir personaje, arma y Picante, elegir o repetir mejoras de nivel, comprar, bloquear o repetir ofertas, elegir un arma equipada para combinarla o reciclarla, cambiar de pestaña y avanzar de ronda; en pausa, continuar, reiniciar, volver al menú o ajustar la velocidad |

Los controles de movimiento, pausa y repetición en tienda usan `InputMap`. `main.bindings.set_key(acción, tecla)` cambia la tecla primaria y, si pertenece a otra acción, intercambia las dos teclas. `reset_defaults()` recupera WASD/flechas, Esc/P y R. Se guardan en `user://bindings.json`; Esc para volver y F11 para pantalla completa mantienen su función. En Controles se edita la tecla primaria; la alternativa se consulta al pasar el cursor sobre la tecla.

El **Volumen general** ajusta toda la mezcla; Música y Efectos conservan sus niveles relativos. En **Video**, elige **30, 60, 120 FPS** o **Sin límite** (predeterminado) y activa **Mostrar FPS** para ver el contador en la esquina inferior derecha tanto en partida como en los menús. VSync queda desactivado y la calidad de efectos mantiene su valor predeterminado (Alto). Las siguientes calidades son presupuestos internos, no opciones del menú.

| Calidad de efectos | Partículas | Estelas de proyectil | Piezas de confeti | Detalles de explosión y números de daño |
|---|---:|---:|---:|---|
| Bajo | 60 | 16 | 12 | Sin anillo secundario ni humo del dibujo procedural; los números duran la mitad |
| Medio | 120 | 32 | 24 | Detalles completos y duración normal |
| Alto (predeterminado) | 200 | 48 | 32 | Detalles completos y duración normal |

La deformación por impacto, los sprites de tajo y fogonazo, y el efecto principal de la explosión se mantienen en todos los niveles.

Los doce iconos de **Estadísticas → Zombis eliminados** usan los sprites de pie del juego. `python tools/ui/prepare_ui.py --enemy-portraits` regenera solo esos iconos.

## 6. Preparación e Instalación
1. Instalar Godot: abrir PowerShell y ejecutar `winget install GodotEngine.GodotEngine`.
2. Copiar la carpeta `brochacho` (con `project.godot`, `main.tscn`, `scripts/`) a la PC.
3. No requiere más dependencias ni configuración.

## 7. Manual de Ejecución
1. Abrir Godot. En el Administrador de Proyectos pulsar **Importar**, elegir `project.godot` de la carpeta del juego y pulsar **Importar y editar**.
2. Pulsar **F5** (o el botón ▶ arriba a la derecha).
3. Pulsa cualquier tecla o haz clic para entrar al menú. Consulta **Cómo jugar** o pulsa **Jugar**, elige **Corto** (10 rondas) o **Estándar** (20 rondas) y pulsa **Siguiente**.
4. Escoge uno de los cinco personajes o pulsa **Al azar**. Pasa el cursor por un retrato para ver sus bonos y sus armas; pulsa **Continuar** para confirmar el personaje seleccionado.
5. Escoge una de las ocho armas iniciales (o conserva la preseleccionada), revisa su ficha y pulsa **Continuar**.
6. En **ELIGE TU PICANTE**, escoge uno de los seis niveles con el ratón, las flechas o el mando. Las teclas **0–5** eligen directamente. Pulsa **¡Empezar!** para iniciar la ronda 1. Cada paso tiene un botón **Atrás**.
7. Para reiniciar con las mismas opciones, abre la pausa y pulsa **Reiniciar**. Para salir, pulsa **Salir** desde el menú principal o cierra la ventana.

## 8. Tabla de Características y Mecánicas

| # | Característica / mecánica | Resultado esperado |
|---|---|---|
| 1 | Menú y selección de partida | **Jugar** abre cuatro pasos con botón **Atrás**: modo (Corto, 10 rondas; Estándar, 20), personaje (5 retratos y **Al azar**), arma inicial y Picante. El menú también muestra la mejor puntuación, la ayuda y **Salir** |
| 2 | Movimiento con WASD/flechas | El personaje se mueve en 8 direcciones sin salir de la arena |
| 3 | Ataque automático (40 armas; 8 por personaje) | Cada personaje empieza con una de sus ocho armas, elegida antes de la ronda 1; las armas atacan sin pulsar nada, con apuntado automático (prioridad de jefe a distancia) o manual |
| 4 | Enemigos que persiguen | Una X roja anuncia su aparición dentro de la arena antes de que persigan al jugador |
| 5 | Daño y vida | Al tocar un enemigo baja la barra de vida; con 0 se pierde |
| 6 | Monedas | Los enemigos sueltan fichas y su parte de monedas aumenta el saldo al recogerlas |
| 7 | 10 rondas con temporizador | Al acabar el tiempo, tras resolver las mejoras pendientes se abre la tienda o se gana si era la ronda 10 |
| 8 | Tienda por personaje | Cuatro ofertas distintas de armas propias y objetos con rareza. Comprar descuenta monedas; hay hasta 6 armas equipadas. Repetir cambia las ofertas libres; las bloqueadas conservan precio y posición |
| 9 | Jefe final | Un jefe aleatorio por partida, solo en la ronda 10 con seis escoltas; ataques anunciados en rojo, barra de PS con nombre y Furia |
| 10 | Puntuación y mejor puntuación | Se muestra al terminar la partida y se conserva entre partidas |
| 11 | Pausa interactiva | P/Esc congela y reanuda el juego; el panel muestra armas, las pestañas Principal y Secundaria, y botones de partida y velocidad |
| 12 | Arena delimitada | El suelo texturizado y el borde de piedra delimitan el mapa; «Mapa completo» muestra toda la arena |
| 13 | HUD y progreso | Se ven PS numéricos, LV.N con barra de XP, monedas, ronda, temporizador, Picante y marcadores de las diez rondas |
| 14 | Escalado y hordas | Aumentan las apariciones y el daño; las rondas 3, 6 y 9 tienen una horda temprana y el jefe trae escoltas |
| 15 | Animación de armas equipadas | Los sprites apuntan al enemigo; cada golpe deja una estela y cada disparo produce retroceso y destello. |
| 16 | Proyectiles e impactos | Se ven proyectiles con rastro, un búmeran que gira, chispas al acertar y ondas expansivas con sacudida leve. |
| 17 | Picante 0–5 y zombis élite | Los niveles superiores aumentan vida, daño y apariciones. Hay élites desde la ronda 3 en Picante 2–4 y desde la ronda 2 en Picante 5. |
| 18 | Experiencia y niveles | Las fichas llenan la barra de XP según su valor y la bonificación; cada nivel da +1 PS máximo. |
| 19 | Elección de mejora | Antes de la tienda hay una pantalla por nivel pendiente, cuatro tarjetas distintas y repetición con costo en monedas. |
| 20 | Niveles de armas | Cuatro niveles con marcos e insignias en tienda y armas equipadas; la pausa muestra las insignias. El nivel cambia las estadísticas y el precio. |
| 21 | Combinar armas | Dos copias del mismo nivel (I–III) suben un nivel y liberan un espacio. Al comprar con seis armas, se combina automáticamente si hay pareja. |
| 22 | Reciclar armas | Devuelve la mitad del precio, con mínimo de una moneda; la última arma está protegida. |
| 23 | Opciones persistentes | Los buses Música y Efectos se ajustan por separado; F11 y el interruptor cambian la pantalla completa. Los valores se recuperan al iniciar. |
| 24 | Avisos y números flotantes | Se anuncian el inicio y el fin de la ronda y la llegada del jefe. Críticos amarillos con «!» y curaciones verdes con «+N». |
| 25 | Tamales | Al recogerlos recuperas hasta el 15 % de los PS máximos. Como máximo hay tres simultáneamente. |
| 26 | Pausa por pérdida de foco | Abre la pausa solo si hay una ronda en curso y no se reanuda automáticamente. |
| 27 | Presentación | Tipografía con licencia OFL, título e icono de Brochacho y música en bucle. |
| 28 | Patrones y proyectiles del jefe | Embestidas, golpes de área, notas, estrellas y ondas de choque; el daño respeta Armadura e invulnerabilidad |

## 9. Documentación de Pruebas

**Herramientas y dispositivo (todas):** Godot 4.7.2, Windows [versión], PC [modelo].
**Resultado obtenido / Estado / Evidencia:** completar tras ejecutar cada prueba. `tests/smoke.gd` ya verificó automáticamente la lógica (ver P12).

### P1 — Inicio del videojuego
- **Objetivo:** comprobar que el juego abre y muestra el menú.
- **Condición inicial:** proyecto importado en Godot.
- **Procedimiento:** 1) Abrir el proyecto. 2) Pulsar F5.
- **Esperado:** ventana con título BROCHACHO, botones **Jugar**, **Cómo jugar** y **Salir**, y mejor puntuación. **Cómo jugar** abre una ayuda que se cierra con **Atrás**.
- **Obtenido / Estado / Captura:** [...] (referencia: `captures/menu.png`)

### P2 — Selección de personaje, arma y Picante
- **Objetivo:** iniciar una partida con la configuración elegida.
- **Condición inicial:** menú abierto.
- **Procedimiento:** 1) Pulsar **Jugar** e inspeccionar un retrato. 2) Elegir personaje o **Al azar**. 3) Pulsar **Continuar** y elegir un arma. 4) Pulsar **Continuar**, seleccionar Picante 2 y usar **Atrás** para comprobar que el arma sigue seleccionada. 5) Avanzar de nuevo y pulsar **¡Empezar!**.
- **Esperado:** no se puede continuar sin personaje. Al completar los tres pasos comienza la ronda 1 con el personaje y arma elegidos; el HUD y la pausa muestran **Picante 2 · Serrano**.
- **Obtenido / Estado / Captura:** [...] (referencias: `captures/select_character.png`, `captures/select_weapon.png`, `captures/select_danger.png`, `captures/select_danger_720.png`, `captures/hud_picante_3.png`)

### P3 — Movimiento
- **Objetivo:** verificar los controles de movimiento.
- **Condición inicial:** partida en curso.
- **Procedimiento:** 1) Pulsar W, A, S, D y luego las flechas. 2) Mantener una dirección hasta llegar al borde.
- **Esperado:** el personaje se mueve en cada dirección y se detiene antes del borde de piedra.
- **Obtenido / Estado / Captura:** [...]

### P4 — Ataque automático
- **Objetivo:** comprobar que las armas atacan solas.
- **Condición inicial:** ronda 1, enemigos presentes.
- **Procedimiento:** 1) No pulsar ningún botón de ataque. 2) Acercar un enemigo al personaje.
- **Esperado:** el arma ataca y aparecen números de daño sobre el enemigo hasta eliminarlo.
- **Obtenido / Estado / Captura:** [...]

### P5 — Daño al jugador y derrota
- **Objetivo:** verificar la condición de derrota.
- **Condición inicial:** partida en curso.
- **Procedimiento:** 1) Dejar que los enemigos toquen al personaje sin moverse. 2) Observar la barra de vida.
- **Esperado:** la vida baja con cada golpe; al llegar a 0 aparece "Te comieron en la ronda N" con puntuación.
- **Obtenido / Estado / Captura:** [...]

### P6 — Monedas
- **Objetivo:** verificar la recolección.
- **Procedimiento:** 1) Matar un enemigo. 2) Acercarse a la moneda.
- **Esperado:** la moneda se atrae al jugador y el contador 💰 aumenta.
- **Obtenido / Estado / Captura:** [...]

### P7 — Fin de ronda y tienda
- **Objetivo:** verificar el cambio de pantalla.
- **Procedimiento:** 1) Sobrevivir hasta que el temporizador llegue a 0.
- **Esperado:** desaparecen los enemigos y se abre la tienda con 4 ofertas (referencia: `captures/shop.png`), inmediatamente si no hay mejoras pendientes o después de elegirlas.
- **Obtenido / Estado / Captura:** [...]

### P8 — Compras, bloqueos y repetición
- **Objetivo:** verificar precios, inventario y persistencia de ofertas.
- **Condición inicial:** tienda abierta.
- **Procedimiento:** 1) Comprar un objeto y revisar su cantidad, su tooltip y las dos pestañas de estadísticas. 2) Intentar comprar sin dinero. 3) Bloquear una oferta, pulsar **Repetir** y comparar las cuatro tarjetas. 4) Pulsar **Ir** y acabar la ronda.
- **Esperado:** la compra descuenta el precio y deja la tarjeta vendida; sin dinero aparece «No te alcanza el dinero.» y no se compra. Repetir cambia las tarjetas libres y encarece la siguiente repetición. La oferta bloqueada conserva posición y precio, también en la tienda siguiente.
- **Evidencia visual:** `captures/shop.png`, `captures/shop_secondary.png`.

### P9 — Jefe y victoria
- **Objetivo:** verificar la condición de victoria.
- **Procedimiento:** 1) Llegar a la ronda 10. 2) Sobrevivir hasta que acabe el tiempo.
- **Esperado:** aparece el Habanero Gigante con barra de vida; al terminar el tiempo se muestra "¡Ganaste!".
- **Obtenido / Estado / Captura:** [...]

### P10 — Pausa
- **Procedimiento:** 1) Pulsar P durante una ronda. 2) Pulsar P otra vez.
- **Esperado:** el juego se congela y muestra armas, estadísticas y los botones de pausa. P/Esc reanuda la partida (referencia: `captures/pause.png`).
- **Obtenido / Estado / Captura:** [...]

### P11 — Puntuación
- **Procedimiento:** 1) Terminar una partida. 2) Volver al menú.
- **Esperado:** se muestra la puntuación y "Mejor puntuación" en el menú.
- **Obtenido / Estado / Captura:** [...]

### P12 — Prueba automática de la lógica (`tests/smoke.gd`)
- **Objetivo:** verificar sin interfaz que el juego completo funciona.
- **Herramientas:** Godot 4.7.2 en modo headless.
- **Procedimiento:** en la carpeta del proyecto ejecutar
  `godot --headless --path . --script res://tests/smoke.gd`
- **Esperado:** `RESULT: 0 failures`.
- **Obtenido:** `RESULT: 0 failures`. Comprueba: 5 personajes con 8 armas propias (4+4), todas las combinaciones de personaje y arma inicial, el flujo de selección, y la salud, daño y frecuencia de aparición por Picante, incluidos los élites; los 5 completan las 10 rondas; cada una de las 40 armas mata enemigos por sí sola; las ofertas respetan al personaje; los efectos especiales, la derrota y las reglas de compra funcionan. También verifica los límites de la arena, la entrada de enemigos, el escalado, las hordas, los escoltas y los controles de pausa. Las pruebas de tienda cubren las cuatro rarezas, los 28 objetos, sus modificadores y límites, las tiradas reproducibles y la persistencia de los bloqueos. Las pruebas de combate y recolección comprueban crítico, armadura, robo de vida, alcance y cosecha.
- **Estado:** satisfactoria.
- **Errores encontrados y correcciones:** al hacer la prueba se corrigieron (1) un fallo de orden al cargar la escena y (2) el texto de las tarjetas, que se cortaba y mostraba los emojis muy pequeños.

### Medición de rendimiento en combate

Desde la raíz, con ventana visible, sin el editor y con el juego enfocado:

```bash
godot --path . --script res://tests/bench.gd -- --scenario dense_round --software-stress
godot --path . --script res://tests/bench.gd -- --scenario boss_mariachi --software-stress
```

En Git Bash también puedes usar `cmd.exe //c "%USERPROFILE%\.godot-bin\godot-console.cmd --path . --script res://tests/bench.gd -- --scenario dense_round --software-stress"`. Escenarios: `dense_round` (seis armas, hasta 300 enemigos), `explosives_chain`, `elite_soft_cap` y `elite_hard_cap` (arrancan con 120 y 300 reforzados artificialmente), `boss_mariachi`, `boss_carnicero` y `boss_luchador` (con escoltas reales). Por defecto funciona a 1920 × 1080, sin límite de FPS y sin VSync; `--software-stress` usa 2560 × 1440 nativo, no un renderizador por software. `--cold` omite la preparación previa de recursos. `--cap-120` sirve para comparar cómo se reparte el tiempo entre cuadros bajo ese límite; no mide el techo de FPS.

Cada cuadro avanza un paso fijo de 1/60 s. Los primeros ocho segundos del informe son 480 pasos solicitados, no ocho segundos de reloj. `frame_ms` es el tiempo entre cuadros completos; **8,33 ms** es el presupuesto de 120 FPS y **16,67 ms** el de 60 FPS. Compara promedio, p95, p99, máximo, llamadas de dibujo y el máximo de cada bloque de 60 cuadros. `achievable_fps` es `1000 / promedio`, no una garantía de estabilidad. `script_draw_ms` y `update_ms` son cronómetros directos; los monitores internos `process_ms` y `physics_ms` se actualizan a otra cadencia y no deben sumarse ni leerse como medición instantánea de cada cuadro. El tiempo GPU del viewport depende del controlador. `hitstop_s` es la pausa **de simulación**, no pérdida de FPS: un crítico sobre un élite o jefe aplica 40 ms de pausa intencional. Los patrones del Mariachi registran cuadros de inicio y balas hostiles; el tercero puede comenzar después del corte inicial de ocho segundos.

`real_play` usa la escena de producción, compra y elige mejoras por los controles normales, inyecta acciones de movimiento y mide 180 s de reloj con audio, autoapuntado y el contador a 120 FPS. Su progreso depende de la supervivencia; no salta rondas. Usa `--manual --seconds=780` si quieres jugar tú hasta el jefe y comparar el mismo recorrido. Mantén el foco en la ventana. Para separar modo local de depuración, ventana y salida de audio:

```bash
godot --path . --script res://tests/real_play.gd -- --fullscreen
godot --debug --path . --script res://tests/real_play.gd -- --fullscreen
godot --headless --path . --script res://tests/real_play.gd -- --seconds=70
```

Añade `--vsync` solo si quieres probarlo activado. Headless emplea audio Dummy y no mide render. El modo `canvas_items` conserva el lienzo lógico de 1920 × 1080 y dibuja a la resolución física (`keep` mantiene 16:9). En ventana, el selector limita la resolución al área útil de la pantalla: el preset de 2560 × 1440 puede resultar menor por la barra de tareas. Usa pantalla completa para medir exactamente 2560 × 1440 en un monitor de ese tamaño. Ningún benchmark sustituye `bash tools/run_smoke.sh`.

#### Referencia: RTX 5070 Ti, Forward+, Godot 4.7.2

Cada celda de tiempos indica **promedio / p99 / máximo (ms)**. FPS y llamadas de dibujo son valores medios. El máximo incluye el primer cuadro de combate.

| Escenario | Resolución | ms antes → después | FPS antes → después | Draw calls antes → después |
|---|---|---|---|---|
| Densa | 1440p | 10,41 / 16,99 / 64,99 → 4,16 / 9,45 / 28,03 | 96 → 241 | 1729 → 1126 |
| Densa | 1080p | 10,47 / 17,58 / 71,99 → 4,18 / 10,70 / 39,22 | 96 → 239 | 1729 → 1126 |
| Explosivos | 1440p | 8,18 / 18,04 / 78,84 → 4,87 / 12,46 / 31,53 | 122 → 205 | 1391 → 1168 |
| Explosivos | 1080p | 8,20 / 17,25 / 81,55 → 4,83 / 11,99 / 23,36 | 122 → 207 | 1391 → 1168 |
| Mariachi | 1440p | 2,30 / 10,27 / 57,22 → 1,39 / 7,11 / 21,93 | 435 → 722 | 440 → 354 |
| Mariachi | 1080p | 2,31 / 10,48 / 57,34 → 1,40 / 7,12 / 29,24 | 433 → 717 | 440 → 354 |
| Carnicero | 1440p | 1,59 / 9,42 / 65,81 → 1,33 / 5,48 / 28,92 | 630 → 753 | 316 → 316 |
| Carnicero | 1080p | 1,63 / 11,32 / 58,15 → 1,36 / 7,11 / 33,13 | 614 → 737 | 316 → 316 |
| Luchador | 1440p | 1,59 / 8,08 / 58,84 → 1,39 / 8,15 / 23,43 | 629 → 719 | 315 → 314 |
| Luchador | 1080p | 1,60 / 9,49 / 65,84 → 1,41 / 9,24 / 25,66 | 625 → 711 | 315 → 314 |
| 120 élites iniciales | 1440p | — → 3,14 / 10,39 / 42,20 | — → 318 | — → 743 |
| 300 élites iniciales | 1440p | — → 6,10 / 11,39 / 68,44 | — → 164 | — → 1452 |

Mariachi a 1440p: primeros 480 cuadros **1,70 / 14,02 / 57,22 → 1,18 / 7,62 / 21,93 ms**; resto **2,70 / 10,08 / 17,91 → 1,52 / 7,01 / 13,64 ms**. El anillo radial empezó en el cuadro 205, la espiral en el 334 y las tres notas en el 618; se observaron 31 balas hostiles en los primeros 480 cuadros y 39 en total, antes y después. Preparar los recursos redujo `start_wave` de 34,61 a 1,02 ms: el suelo ocupaba 30,88 ms y la carga de música 2,77 ms antes de la preparación. Una repetición registró una compilación de pipeline de Canvas durante el primer bloque, pero el monitor da un recuento, no una duración: no permite atribuir todo el pico restante a compilación.

Los élites reutilizan el mismo dibujo con tinte (sin aura, barra adicional, nodo ni sonido de conversión). El refuerzo al techo recorre las reservas cuando llega una oportunidad de aparición, no cada cuadro. En el caso denso tomó 0,186 ms para 13 llamadas en el octavo bloque; aplicar 300 refuerzos de golpe costó ~23 ms, un pico artificial de inicialización. Antes de quitar el `hitstop` de los críticos, la carga de 300 élites acumuló 2,26 s de congelación en 20 s solicitados, independientemente del tiempo de render.

Con `--debug --cap-120` (depurador local, no F5) los tres jefes promediaron ~8,33 ms; p99 entre 9,19 y 9,24 ms. En `real_play` a 1440p, WASAPI (latencia reportada de 10 ms), ambas ejecuciones de 180 s se mantuvieron habitualmente en 8,33 ms por cuadro en combate. La ejecución local con depuración llegó a ronda 3, 201 enemigos, seis voces SFX simultáneas, 25 nodos de combate y 106,7 → 128,3 MiB de memoria estática; los picos mayores de 80 ms coincidieron con transiciones. Sin depuración llegó a ronda 2 con dos reinicios, y la memoria subió por escalones de 105,2 a 215,3 MiB; no se observó crecimiento sostenido de nodos ni caída progresiva en los tramos de combate medidos. Hubo 39 avisos de compilación al iniciar con `--debug`, ninguno durante la partida medida. La prueba no alcanzó el jefe por la ruta larga ni mide underruns del dispositivo de audio.

### Rendimiento: ejecutar sin el editor

1. Ejecuta `godot --path .` (o `cmd.exe //c "%USERPROFILE%\.godot-bin\godot-console.cmd --path ."`) y compara la misma ronda, armas y resolución con F5. En F5, desactiva **Embed Game** y la visualización de colisiones/navegación; deja el perfilador detenido al medir. Un `--debug` local no reproduce el editor, su depurador remoto ni la composición de una ventana embebida. Si la prueba cambia, guarda el registro de **Output**, la resolución real y el estado de VSync junto al contador de FPS.
2. Para comparar con una compilación sin depuración: **Editor → Manage Export Templates**, instala las plantillas para tu versión de Godot; luego **Project → Export**, añade **Windows Desktop** y exporta sin **Export With Debug** a una carpeta fuera del repositorio. Con ese preset guardado también puedes usar `godot --headless --path . --export-release "Windows Desktop" "C:/ruta/fuera-del-repo/Brochacho.exe"`. No se encontró la plantilla Windows release 4.7.2 en la máquina de las pruebas; no se midió un exportado.

En la RTX 5070 Ti con Forward+, subir de 1080p a 1440p aumentó el GPU del escenario denso optimizado de 0,083 a 0,124 ms, pero el cuadro se mantuvo cerca de 4,2 ms: el costo investigado fue principalmente de preparación de dibujo en CPU. La arena y la pista de la siguiente ronda se preparan desde la tienda; la preparación puede seguir apareciendo como un pico al **entrar** a la tienda, no al comenzar a pelear. El test sintético aún muestra algunos picos; no demuestra que hayan desaparecido los tirones específicos de F5.

### P13 — Experiencia y elección de mejoras
- **Procedimiento:** en una partida, derrota enemigos, acércate a sus fichas y gana dos niveles en una misma ronda. Al terminar, intenta **Repetir** sin saldo y elige una tarjeta en cada pantalla. En la ronda siguiente revisa el nivel y, desde pausa, reinicia.
- **Esperado:** fichas atraídas, barra con progreso real y +1 PS máximo por nivel; cuatro tarjetas distintas, rechazo de repetición sin cargo y una elección exacta por nivel antes de la tienda. Se conserva el nivel entre rondas y se vuelve a LV.1 al reiniciar.
- **Jefe intermedio y final:** en estándar, derrotar al jefe de la ronda 10 conserva las elecciones pendientes y luego abre la tienda. Derrotar al jefe final (ronda 10 en corto o 20 en estándar) lleva directamente a victoria: se contabilizan monedas, XP y puntuación de la ronda, pero se descartan las elecciones pendientes.
- **Evidencia automática:** la prueba de progresión con semilla `7328` verifica que las elecciones anteriores se consumen una vez y en orden, y que la última ronda no abre una pantalla de mejoras. Véanse `captures/game.png` y `captures/levelup.png`.

### P14 — Combinar y reciclar armas
- **Objetivo:** verificar niveles, orden del inventario y cambios de saldo.
- **Condición inicial:** en la tienda, con dos copias del mismo nivel inferior a IV y al menos un arma adicional.
- **Procedimiento:** 1) Pulsa una copia y revisa su ficha (ver `captures/shop_combine.png`). 2) Pulsa **Combinar**. 3) Pulsa el arma adicional, anota el reembolso y pulsa **Reciclar**. 4) Intenta reciclar la última arma.
- **Esperado:** el arma combinada sube un nivel en la primera posición del par, sin reordenar el resto. Reciclar suma la cantidad indicada y libera un hueco. La última arma no se retira ni cambia el saldo.

### P15 — Opciones, guardado y pantalla completa
- **Pasos:** abre Opciones, pon Música en 0 %, Efectos en 37 % y activa pantalla completa. Cierra y abre el juego. Pulsa F11 y entra a Opciones desde la pausa.
- **Esperado:** la música queda silenciada sin silenciar los efectos; se conservan los valores al reiniciar. F11 cambia el modo y «Atrás» vuelve a pausa sin reanudar la partida.
- **Evidencia:** `tests/smoke.gd` comprueba persistencia con un archivo temporal; `captures/options.png` muestra los controles.

### P16 — Tamales y recuperación
- **Pasos:** en una ronda, recibe daño y recoge un Tamal. En la prueba automática, fuerza cinco caídas sin recogerlas.
- **Esperado:** curación del 15 % de los PS máximos, limitada a la vida que falte, con «+N» verde. Solo quedan tres Tamales en el suelo y se descartan al completar la ronda.
- **Evidencia:** `tests/smoke.gd` comprueba curación, límite y descarte; `captures/game.png` muestra el icono y los números de combate.

### P17 — Jefes y patrones de ataque
- **Pasos:** inicia partidas con varias semillas. Fuerza cada jefe en una partida separada y avanza a la ronda 10. Esquiva las zonas rojas y observa los patrones al bajar del 40 % de PS.
- **Esperado:** no aparece ningún jefe en las rondas 1 a 9. Solo aparece el elegido en la 10; su nombre y PS son visibles. Todos los ataques tienen aviso, respetan el área indicada y escalan con Picante. Un personaje de nivel 10 con cinco armas puede derrotar a cualquiera; un personaje débil que no esquiva cae.
- **Evidencia:** `tests/smoke.gd`; `captures/boss_carnicero.png`, `captures/boss_mariachi.png`, `captures/boss_luchador.png`.

## 10. Alcances y Limitaciones
- Una sola arena. El audio incluido es sintético (estilo retro), sin música ni efectos profesionales; se pueden añadir bucles dedicados (véase [docs/prompts/pendientes.md](prompts/pendientes.md)).
- Todos los personajes y enemigos tienen sprites generados con IA (ChatGPT y Gemini). Los cinco héroes se usan sin arma dibujada (`<id>_sinarma.png`), porque las armas equipadas se dibujan aparte y animadas. Los ciclos de caminata de cuatro cuadros de los héroes salen de `tools/sprites/generate_walk_frames.py` (balanceo de piernas y rebote del torso), y los de los zombis y jefes se recortan de las hojas generadas con IA con `tools/sprites/prepare_sprites.py`, que separa cuadros por huecos de alfa o por componentes conectados.
- Los tres jefes (Carnicero, Mariachi Zombi y Luchador Zombi) tienen sprite, caminata, poses de ataque y proyectiles propios (nota musical y estrella de lucha). Los 28 objetos originales y las 40 armas tienen iconos generados con IA; los cuatro objetos nuevos usan emojis. Las fichas y algunos efectos se dibujan por código.
- Solo teclado para moverse; no hay control de gamepad. El volumen y la pantalla completa se ajustan en Opciones.
- No hay bonos de conjunto por usar armas repetidas. No se compran armas de otros personajes; se pueden equipar hasta 6.
- Solo se probó en Windows.
- El balance de dificultad no se probó con jugadores reales; [anotar aquí lo que observen].

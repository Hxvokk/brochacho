# Brochacho

**Documentación técnica del videojuego**

![Pantalla de presentación de Brochacho](../captures/intro_splash_1080.png)

**Videojuego:** Brochacho

**Equipo e integrantes:** **[POR COMPLETAR: integrantes]**

**Materia y grupo:** **[POR COMPLETAR: materia y grupo]**

**Fecha de entrega:** **[POR COMPLETAR: fecha de entrega]**

**Versión documentada:** rama `ajustes-v3` del repositorio https://github.com/Hxvokk/brochacho (Godot 4.7.2)

## Índice

- [Introducción](#introducción)
- [Objetivo del documento](#objetivo-del-documento)
- [1. Datos Generales](#1-datos-generales)
- [2. Concepto y Propósito](#2-concepto-y-propósito)
- [3. Diseño del Juego](#3-diseño-del-juego)
- [4. Requisitos Técnicos y Herramientas](#4-requisitos-técnicos-y-herramientas)
- [5. Controles e Interacción](#5-controles-e-interacción)
- [6. Preparación e Instalación](#6-preparación-e-instalación)
- [7. Guía de Ejecución](#7-guía-de-ejecución)
- [8. Matriz de Características y Mecánicas](#8-matriz-de-características-y-mecánicas)
- [9. Documentación de Pruebas](#9-documentación-de-pruebas)
- [10. Limitaciones y Trabajo Pendiente](#10-limitaciones-y-trabajo-pendiente)
- [Proceso de desarrollo](#proceso-de-desarrollo)
- [Conclusiones](#conclusiones)
- [Capturas por tomar manualmente](#capturas-por-tomar-manualmente)
- [Antes de entregar](#antes-de-entregar)

## Introducción

**Brochacho** es un videojuego de supervivencia por rondas con vista desde arriba, inspirado en *Brotato*. El jugador controla a un guerrero de comida callejera mexicana que resiste oleadas de zombis en un mercado nocturno. Entre rondas compra armas y objetos, sube de nivel y elige mejoras hasta enfrentarse a un jefe final.

El juego está hecho en **Godot 4.7.2** con **GDScript**. Tiene cinco personajes, 40 armas, 32 objetos, 11 mejoras de nivel, nueve tipos de zombi, tres jefes, seis niveles de dificultad (Picante) y dos modos de partida.

## Objetivo del documento

Este documento permite que una persona ajena al equipo pueda:

1. Conocer el concepto, las reglas, las mecánicas y los controles del videojuego.
2. Preparar el equipo, instalar Godot y ejecutar el juego sin ayuda.
3. Comprobar cada característica comprometida en la [matriz de características](#8-matriz-de-características-y-mecánicas) mediante las [pruebas documentadas](#9-documentación-de-pruebas).

## 1. Datos Generales

| Dato | Valor |
|---|---|
| Nombre del videojuego | Brochacho |
| Integrantes del equipo | **[POR COMPLETAR: integrantes]** |
| Materia y grupo | **[POR COMPLETAR: materia y grupo]** |
| Fecha de entrega | **[POR COMPLETAR: fecha de entrega]** |
| Género | Supervivencia por rondas (*arena shooter* con ataque automático) |
| Plataforma | PC con Windows (proyecto de Godot 4.7.2) |
| Jugadores | Uno |

**Presentación general.** Una plaga zombi invadió el mercado nocturno. El Taco, El Burrito, El Churro, El Elote y La Quesadilla defienden el tianguis. Cada ronda dura un minuto: las armas atacan solas y el jugador se concentra en moverse, esquivar y recoger fichas doradas. Entre rondas se construye el personaje en la tienda. La partida se gana al derrotar al jefe final.

![Menú principal](../captures/main_menu_v3_1080.png)

*Figura 1. Menú principal: JUGAR, CÓMO JUGAR, OPCIONES, ESTADÍSTICAS, SALIR y la placa de mejor puntuación.*

## 2. Concepto y Propósito

- **Idea principal y temática:** supervivencia contra hordas con estética de lotería, papel picado y mercado mexicano. Héroes, armas y objetos son comida callejera, utensilios de cocina y elementos de lucha libre.
- **Objetivo general:** desarrollar un videojuego completo y jugable en Godot, con un ciclo de combate, progresión, tienda, jefes, menús, opciones y pruebas automatizadas.
- **Objetivos específicos:**
  1. Programar movimiento, ataque automático y apuntado manual opcional.
  2. Implementar rondas cronometradas, enemigos con roles distintos y tres jefes con ataques anunciados.
  3. Implementar la economía de monedas, la experiencia, las mejoras de nivel y la tienda con combinación y reciclaje de armas.
  4. Ofrecer seis niveles de dificultad y dos modos de partida.
  5. Integrar arte, interfaz, música y efectos de sonido propios del proyecto.
  6. Verificar la lógica con una batería automática de pruebas.
- **¿De qué trata?** De sobrevivir 10 o 20 rondas contra zombis cada vez más numerosos y fuertes, y vencer al jefe final.
- **¿Cuál es su propósito?** Entretener con partidas cortas y rejugables, y demostrar los conocimientos de diseño y programación de videojuegos del equipo.
- **¿Cómo se juega?** El jugador solo mueve al personaje; las armas apuntan y atacan solas. Recoge fichas para obtener monedas y experiencia, elige mejoras al subir de nivel y compra armas u objetos entre rondas.
- **Experiencia buscada:** tensión creciente dentro de cada minuto de combate y decisiones de construcción del personaje entre rondas. Una partida corta dura unos 12–15 minutos.

## 3. Diseño del Juego

### 3.1 Historia y ambientación

La acción ocurre en una sola arena de 2000 × 1500 unidades: el suelo de un mercado nocturno con borde de piedra y cuatro variantes de terreno. La cámara sigue al jugador; la opción «Mapa completo» muestra toda la arena. La interfaz usa cartas de lotería, listones y papel picado.

### 3.2 Personajes

| Personaje (nombre completo) | Ventajas y desventajas | Arma preseleccionada |
|---|---|---|
| El Taco (Taco al Pastor) | Versátil: sin ventajas ni penalizaciones | Cuchillo de Trompo |
| El Burrito (Burrito Tanque) | +30 PS máximos, −15 % velocidad, regenera 1 PS/s | Sartén de Hierro |
| El Churro (Churro Veloz) | +25 % velocidad, +10 % velocidad de ataque, −20 PS máximos | Cuchillas Gemelas |
| El Elote (Elote Francotirador) | +25 % daño a distancia | Dagas de Mazorca |
| La Quesadilla (Quesadilla Curativa) | Regenera 3 PS/s, −10 % daño | Espátula |

Cada personaje empieza con 50 PS base (más su bonificación), 10 monedas y una de sus ocho armas propias (cuatro cuerpo a cuerpo y cuatro a distancia).

### 3.3 Enemigos

| Enemigo | Rol | Aparece desde |
|---|---|---|
| Zombi | Básico, persigue al jugador | Ronda 1 |
| Corredor | Rápido y frágil | Ronda 2 |
| Zombi Enjambre | Grupos de tres zombis pequeños | Ronda 3 |
| Zombi Costalero | No ataca: huye con el botín y escapa a los 14 s; si muere suelta 8 monedas (máx. 1 vivo) | Ronda 3 |
| Hinchado | Lento y resistente | Ronda 4 |
| Zombi Escupidor | A distancia: mantiene 380–450 unidades, avisa 0,45 s y escupe ácido; huye si el jugador se acerca | Ronda 4 |
| Zombi Acorazado | Resiste el empuje (recibe el 25 %) | Ronda 5 |
| Zombi Embestidor | Marca un carril rojo y carga (máx. 3 vivos) | Ronda 5 |
| Zombi Invocador | Mantiene distancia e invoca pares de Enjambre anunciados con una X (máx. 2 vivos) | Ronda 7 |

Las rondas indicadas son del modo Corto; el modo Estándar estira la misma curva a 20 rondas. Las rondas 3, 6 y 9 (5, 12 y 18 en Estándar) empiezan con una horda extra. Cada aparición se anuncia con una **X roja** durante 0,6 s, entre 450 y 1000 unidades del jugador.

**Zombis élite:** más grandes y con tinte violeta; ×2,5 PS, ×1,5 daño y su ficha vale el doble. Aparecen según el Picante (tabla 3.6).

**Presión de aparición:** el director genera enemigos de forma continua sin esperar a que mueran los anteriores. A partir de **120** enemigos vivos (**70** en rondas de jefe), las nuevas apariciones se convierten en élites de presión (×1,8 PS, ×1,35 daño). El tope absoluto es **300** (contando avisos): al llegar a él, cada nueva aparición refuerza a un enemigo existente (×1,25 PS y ×1,2 daño una vez; después restaura hasta un 15 % de PS).

### 3.4 Jefes

En el modo Corto hay un jefe en la ronda 10. En Estándar hay dos jefes distintos, en las rondas 10 y 20. Al empezar la partida se eligen los jefes **menos enfrentados** según las estadísticas guardadas (desempate al azar), para rotar entre los tres. Las rondas de jefe **no tienen cronómetro**: terminan al derrotar al jefe. Empiezan con seis escoltas (más 3 o 5 en el jefe intermedio con Picante 4 o 5).

| Jefe | Ataques (todos con aviso rojo de al menos 0,6 s) |
|---|---|
| Zombi Carnicero | Embestida en carril (aviso 0,8 s), tajo de área (aviso 1 s) e invocación de tres zombis cada 8 s |
| Mariachi Zombi | Mantiene distancia; anillo de 14 notas, espiral de 3 s y abanico de tres notas |
| Luchador Zombi | Salto con zona de aterrizaje marcada (1 s) y onda de choque; tres carreras cortas encadenadas |

Por debajo del 40 % de vida entran en **Furia**: se recuperan antes entre ataques y el Mariachi y el Luchador añaden proyectiles. La vida del jefe se calcula a partir del daño por segundo esperado del jugador para que el combate dure unos 30 s en el modo Corto.

### 3.5 Objetivos del jugador, reglas y condiciones de victoria y derrota

- **Ganar:** derrotar al jefe de la última ronda (10 en Corto, 20 en Estándar). Aparece la pantalla **¡VICTORIA!**.
- **Perder:** quedarse sin vida (PS = 0). Aparece la pantalla **¡HAS CAÍDO!**.
- **Rondas:** las rondas normales duran **60 s**. Al terminar el tiempo desaparecen los enemigos y se resuelven las mejoras pendientes antes de abrir la tienda.
- **Daño recibido:** el contacto con zombis y sus proyectiles quita vida; después de un golpe hay 0,5 s de invulnerabilidad. La armadura reduce el daño con el factor `15 / (15 + armadura)`; la esquiva evita un golpe (máximo 60 %).
- **Armas:** hasta seis equipadas. Atacan solas a su cadencia. Los críticos duplican el daño y se muestran en amarillo con «!».

### 3.6 Dificultad (Picante) y modos

| Picante | Nombre | Vida / daño enemigo | Cantidad | Zombis élite | Objetos del mapa | Tamales |
|---|---|---|---|---|---|---|
| 0 | Suave (predeterminado) | ×1 / ×1 | ×1 | No | ×1 | ×1 |
| 1 | Jalapeño | ×1,25 / ×1,25 | ×1,2 | No | ×0,85 | ×1 |
| 2 | Serrano | ×1,5 / ×1,5 | ×1,4 | 1 de cada 10 desde ronda 3 | ×0,7 | ×1 |
| 3 | De árbol | ×1,75 / ×1,75 | ×1,6 | 1 de cada 8 desde ronda 3 | ×0,5 | ×1 |
| 4 | Habanero | ×2 / ×2 | ×1,8 | 1 de cada 6 desde ronda 3 | ×0 | ×0,5 |
| 5 | Reaper | ×2,5 / ×2,25 | ×2 | 1 de cada 4 desde ronda 2 | ×0 | ×0 |

**Modos:** **Corto** (10 rondas, un jefe) y **Estándar** (20 rondas, jefes en las rondas 10 y 20). En Estándar el umbral de experiencia es un 25 % mayor y la curva de enemigos, precios y rarezas se estira a 20 rondas.

### 3.7 Acciones e interacciones disponibles

| Sistema | Reglas |
|---|---|
| Fichas doradas | Cada baja deja una ficha con monedas y experiencia (XP). Se atraen a 480 px/s dentro de un radio de 96 px (ampliable con «alcance de recolección»). Con 40 fichas o más en el suelo, las nuevas se fusionan con una cercana (56 px); con 80 o más, con la más cercana. |
| Reserva de monedas | Las monedas no recogidas al terminar la ronda pasan a una reserva que duplica las monedas de fichas futuras hasta agotarse. El HUD muestra `x2: N`. |
| Recolección | Objetos como Costal de Maíz dan monedas y XP al terminar cada ronda; el pago crece un 5 % por ronda en Corto. |
| Experiencia | Umbral de nivel `12 + 10 × nivel` (22, 32, 42… XP). Cada nivel da +1 PS máximo, el aviso «¡MÁS NIVEL!» y una elección de mejora al terminar la ronda. |
| Mejoras de nivel | Cuatro cartas distintas entre 11 mejoras (daño, regeneración, crítico, armadura, velocidad, recolección, PS, velocidad de ataque, robo de vida, cosecha, esquiva), con nivel I–IV que multiplica el bono ×1–×4. **Repetir** cuesta 3, 4, 5… monedas y vuelve a 3 en cada nueva elección. |
| Tienda | Cuatro ofertas (armas del personaje u objetos). **Bloquear** conserva una oferta; **Repetir** (botón o **R**) cuesta 3, 4, 5… y vuelve a 3 en cada tienda nueva. Precios: objetos 15/30/50/80 según rareza; todo sube un 8 % por ronda. Sin saldo aparece un aviso y no se cobra. |
| Niveles de arma | I (gris), II (azul), III (morado), IV (naranja). Daño ×1/×1,6/×2,4/×3,6 y recarga ×1/×0,92/×0,85/×0,78. |
| Combinar | Dos copias de la misma arma y nivel (I–III) se convierten en una del nivel siguiente. Con seis armas, comprar una copia compatible combina automáticamente. |
| Reciclar | Retira un arma y devuelve el 50 % de lo pagado (mínimo 1 moneda). La última arma no se puede reciclar. |
| Clases de armas | Cada arma pertenece a una de seis clases. Con 2, 4 o 6 armas de la misma clase se activa un bono (tabla 3.8). |
| Objetos destructibles | Cajas, canastas y piñatas aparecen anunciadas con X verdes en rondas normales; al romperlas sueltan fichas y, a veces, tamales. |
| Tamales | Curan el 15 % de los PS máximos. Hay como máximo tres en el suelo y desaparecen al terminar la ronda. |

**Probabilidades por oferta (modo Corto, sin suerte).** La suerte mejora ligeramente las rarezas altas.

| Ronda | Mejora de nivel I / II / III / IV (%) | Arma de tienda I / II / III / IV (%) | Objeto común / raro / épico / legendario (%) |
|---:|---|---|---|
| 1 | 95,0 / 4,5 / 0,5 / 0 | 96,5 / 3,5 / 0 / 0 | 71 / 20 / 7 / 2 |
| 5 | 87,4 / 9,7 / 2,9 / 0 | 89,4 / 8,5 / 2,1 / 0 | 59 / 24 / 12 / 5 |
| 8 | 81,3 / 13,6 / 4,7 / 0,4 | 78,0 / 16,0 / 5,4 / 0,6 | 51 / 28 / 15 / 6 |
| 10 | 76,7 / 16,2 / 5,9 / 1,2 | 69,7 / 21,0 / 7,5 / 1,8 | 44 / 30 / 18 / 8 |

### 3.8 Armas, clases y objetos

Hay **40 armas** (ocho por personaje). Algunas tienen efectos especiales: giro de 360° (Trompo Giratorio), aturdimiento (Escudo con Picos), explosiones (Lanzapiñas, Bomba de Salsa Roja, Cañón de Arroz, Lanzaollas, Lanzagranadas de Palomitas, Frascos de Salsa), búmeran (Boomerang de Churro), quemadura (Plancha Caliente), ralentización (Pistola de Queso Fundido), perforación (Ballesta Ligera, Rifle de Elote, Lanzaquesos) y curación al acertar (Frascos de Salsa).

| Clase | Estadística | 2 armas | 4 armas | 6 armas |
|---|---|---:|---:|---:|
| Utensilios | Daño cuerpo a cuerpo | +6 % | +12 % | +20 % |
| Picantes | Crítico | +4 % | +8 % | +12 % |
| Callejeras | Daño a distancia | +6 % | +12 % | +20 % |
| Pesadas | Armadura | +2 | +4 | +7 |
| Curativas | Regeneración | +1 PS/s | +2 PS/s | +3 PS/s |
| Veloces | Velocidad de ataque | +5 % | +10 % | +16 % |

Solo se aplica el umbral más alto alcanzado por clase. Hay **32 objetos** (8 comunes, 10 raros, 10 épicos y 4 legendarios); la mayoría combina una ventaja con una desventaja, por ejemplo Salsa Picosa (+15 % daño, −2 armadura) o Metate Ancestral (+20 armadura, +25 % daño, −25 % alcance de recolección, máximo 2).

### 3.9 Puntuación y progresión

- +10 puntos por zombi, +500 por jefe, +1 por cada moneda recogida durante la ronda y +100 × número de ronda al completarla.
- La **mejor puntuación** se guarda y se muestra en el menú principal y en el resumen final.
- El resumen final muestra la ronda alcanzada, los zombis eliminados, las monedas ganadas, el nivel final, el Picante y la mejor puntuación.
- **Estadísticas** (menú principal) acumula datos de todas las partidas: zombis eliminados (con desglose por tipo), tiempo jugado, mayor tiempo sobrevivido, rondas jugadas, ganadas y perdidas, daño infligido, distancia recorrida, dinero obtenido y gastado, y repeticiones en tienda y en mejoras.

![Combate en una ronda normal](../captures/game_combat.png)

*Figura 2. Combate: HUD de vida, nivel, XP y monedas (arriba a la izquierda), ronda y cuenta regresiva (arriba a la derecha), avisos de aparición (X roja) y carril de un Embestidor.*

![Enemigos especiales y objetos destructibles](../captures/game_new_enemies.png)

*Figura 3. Enemigos especiales, carril de carga y objetos destructibles.*

### 3.10 Audio

- **Música por pantalla:** portada (`music_intro`), menú y pantallas del menú (`music_lobby`), selección y pausa (`music_select_weapon`), diez variantes de combate (`music_var1`–`music_var10`) que cambian por ronda, una pista propia por jefe y *jingles* de victoria y derrota. La tienda y la subida de nivel son silenciosas.
- Los grupos con varias variantes se reproducen en orden aleatorio sin repetir la última pista. Al volver de la pausa se retoma la pista de combate en la misma posición.
- **Efectos:** familias de sonido por tipo de arma (estocada, barrido, golpe pesado, lanzamiento ligero, disparo, lanzamiento pesado, explosión e impacto), sonidos de interfaz (cursor, confirmar, volver) y avisos. Una mezcla de 12 voces prioriza explosiones y críticos y baja el volumen cuando hay muchas armas para evitar saturación.

## 4. Requisitos Técnicos y Herramientas

| Requisito | Detalle |
|---|---|
| Equipo | PC con teclado y ratón; tarjeta gráfica compatible con Vulkan (renderizador Forward+ de Godot); 4 GB de RAM o más; ~1 GB libre para Godot y el proyecto |
| Sistema operativo | Windows 10 u 11 de 64 bits (probado en Windows 11, compilación 26300) |
| Motor | Godot Engine **4.7.2** estable, versión estándar (sin .NET) |
| Lenguaje | GDScript (juego y pruebas) |
| Herramientas de recursos | Python 3.13 con Pillow, numpy, scipy y soundfile (scripts de `tools/`); solo hacen falta para regenerar arte o audio |
| Control de versiones | git 2.56 y GitHub |
| Pruebas | `tests/smoke.gd` (batería automática), `tests/shot.gd` (capturas), `tests/bench.gd` y `tests/real_play.gd` (rendimiento), `tests/flee_sim.gd` y `tests/spitter_probe.gd` (simulaciones de IA); Git Bash para `tools/run_smoke.sh` |
| Documentación | Python con fpdf2 para generar el PDF (`tools/docs/build_pdf.py`) |
| Recursos | Sprites, iconos e interfaz generados con IA a partir de prompts del equipo y procesados con los scripts de `tools/`; música OGG y efectos WAV en `assets/audio/`; fuentes Bangers y Nunito (licencia SIL Open Font License 1.1, en `assets/fonts/`) |

## 5. Controles e Interacción

| Tecla o dispositivo | Acción |
|---|---|
| **W A S D** o **flechas** | Mover al personaje en ocho direcciones |
| (ninguna) | Las armas apuntan y atacan solas (apuntado **Automático**, predeterminado) |
| **Ratón** (apuntado **Manual**) | Con *Opciones → Jugabilidad → Apuntado → Manual (mouse)*, las armas apuntan hacia la mira; siguen atacando sin hacer clic |
| **Esc** o **P** | Pausar o continuar durante una ronda |
| **Esc** | Volver atrás en selección, Opciones, Estadísticas y Cómo jugar; cerrar la ficha de un arma en la tienda |
| **R** | Repetir las ofertas de la tienda (solo en la tienda) |
| **1–4** | Elegir una carta en «¡SUBISTE DE NIVEL!» |
| **1–5** / **1–8** | Elegir personaje o arma inicial en la selección |
| **0–5** | Elegir el nivel de Picante |
| **F11** | Alternar pantalla completa |
| **Flechas + Enter/Espacio** | Moverse entre botones y activarlos en los menús |
| **Clic izquierdo** | Usar cualquier botón: menús, cartas, compras, bloquear, repetir, combinar, reciclar, pestañas y velocidad de juego |
| Cualquier tecla o clic | Continuar desde la portada |

Movimiento, pausa y repetir tienda son **reasignables** en *Opciones → Controles*: se pulsa la tecla en pantalla y luego la nueva tecla; **Restablecer** recupera los valores originales. Si la tecla ya está asignada a otra acción, ambas se intercambian.

![Opciones de controles](../captures/options_controls_1080.png)

*Figura 4. Opciones → Controles, con la acción Pausa esperando una tecla («PULSA UNA TECLA…»).*

## 6. Preparación e Instalación

1. **Instalar git** (si no está instalado): descargarlo de https://git-scm.com/download/win o, en PowerShell, ejecutar `winget install Git.Git`. La instalación incluye **Git Bash**, necesario para las pruebas automáticas.
2. **Instalar Godot 4.7.2 estándar:** descargar *Godot Engine 4.7.2 – Windows 64 bits* (no la versión .NET) desde https://godotengine.org/download/archive/ y descomprimirlo, o ejecutar `winget install GodotEngine.GodotEngine`. Comprobar la versión en una terminal:

   ```bash
   godot --version
   ```

   Debe mostrar `4.7.2.stable.official…`. Si `godot` no se reconoce, usar la ruta completa del ejecutable, por ejemplo `"C:/Godot/Godot_v4.7.2-stable_win64.exe"`, en lugar de `godot` en todos los comandos.
3. **Descargar el proyecto** en la carpeta deseada:

   ```bash
   git clone -b ajustes-v3 https://github.com/Hxvokk/brochacho.git
   cd brochacho
   ```

   La carpeta debe contener `project.godot`, `main.tscn`, `scripts/`, `assets/` y `tests/`. Sin git, se puede usar *Code → Download ZIP* en GitHub (con la rama `ajustes-v3` seleccionada) y descomprimir el archivo.
4. **Importar los recursos la primera vez** (crea la carpeta `.godot/`; tarda uno o dos minutos):

   ```bash
   godot --headless --path . --import
   ```

5. No requiere más dependencias ni configuración. Python solo se necesita para regenerar arte o el PDF de esta documentación.

**Datos guardados.** Opciones, controles, estadísticas y mejor puntuación se guardan en `%APPDATA%\Godot\app_userdata\Brochacho\` (`settings.cfg`, `bindings.json`, `stats.json`, `best.cfg`). Para empezar desde cero se puede borrar esa carpeta con el juego cerrado.

## 7. Guía de Ejecución

**Opción A: desde la terminal** (en la carpeta `brochacho`):

```bash
godot --path .
```

**Opción B: desde el editor:** abrir Godot, pulsar **Importar**, elegir el archivo `project.godot` de la carpeta, pulsar **Importar y editar** y después **F5** (o el botón triangular de reproducir, en la esquina superior derecha).

**Cómo iniciar una partida:**

1. Se abre una ventana de 1280 × 720 con la portada: el título **BROCHACHO** y el letrero parpadeante **PULSA PARA CONTINUAR** (figura de la portada). Suena la música de introducción. **Así se confirma que el juego se ejecutó correctamente.**
2. Pulsar cualquier tecla o hacer clic. Aparece el **menú principal** (figura 1) con **JUGAR** resaltado.
3. Pulsar **JUGAR**. En **ELIGE TU MODO** seleccionar **MODO CORTO** (10 rondas) o **MODO ESTÁNDAR** (20 rondas) y pulsar **SIGUIENTE**.
4. En **ELIGE A TU BRO** hacer clic en uno de los cinco personajes (o **ALEATORIO**) y pulsar **SIGUIENTE**.
5. En **ELIGE TU ARMA INICIAL** elegir una de las ocho armas (la recomendada viene preseleccionada) y pulsar **COMENZAR**.
6. En **ELIGE TU PICANTE** elegir un nivel (0 · Suave es el predeterminado) y pulsar **EMPEZAR**. Comienza la ronda 1: aparece el aviso «RONDA 1», el personaje está en el centro y la cuenta regresiva empieza en 60.

Cada pantalla de selección tiene **ATRÁS** (o **Esc**) para volver al paso anterior.

**Salir o reiniciar:**

- **Reiniciar la partida:** pulsar **Esc** o **P** y elegir **REINICIAR**: empieza de nuevo en la ronda 1 con el mismo personaje, arma y Picante.
- **Volver al menú:** en la pausa, **MENÚ PRINCIPAL**.
- **Tras ganar o perder:** **REINTENTAR** (derrota, misma configuración), **JUGAR DE NUEVO** (victoria, vuelve a la selección) o **MENÚ PRINCIPAL**.
- **Salir del juego:** **SALIR** en el menú principal, o cerrar la ventana.

![Selección de modo](../captures/mode_select_1080.png)

*Figura 5. ELIGE TU MODO: Corto (10 rondas) y Estándar (20 rondas).*

![Selección de personaje](../captures/ui_character_select_1080.png)

*Figura 6. ELIGE A TU BRO: cinco personajes y el botón ALEATORIO.*

![Selección de arma inicial](../captures/ui_weapon_select_1080.png)

*Figura 7. ELIGE TU ARMA INICIAL: ocho armas propias y su ficha (daño, recarga, alcance y clase).*

![Selección de Picante](../captures/ui_picante_select_1080.png)

*Figura 8. ELIGE TU PICANTE: seis niveles de dificultad con su descripción.*

## 8. Matriz de Características y Mecánicas

Todas las filas pueden comprobarse en una demostración de 10 a 15 minutos en modo Corto, Picante 0. Las filas 24 y 25 requieren llegar a la ronda 10 (unos 10 minutos de juego); se recomienda tener una partida avanzada en pausa para la demostración. La columna «Prueba» remite a la ficha de la sección 9.

| # | Característica / Mecánica | Descripción (¿qué debe hacer?) | Resultado esperado | Prueba |
|---:|---|---|---|---|
| 1 | Inicio y portada | Abrir el juego muestra la portada; una tecla o clic continúa | Portada con «PULSA PARA CONTINUAR» y música; al pulsar aparece el menú | PR-01 |
| 2 | Menú principal | Ofrecer JUGAR, CÓMO JUGAR, OPCIONES, ESTADÍSTICAS y SALIR | Los cinco botones funcionan; se ve la mejor puntuación; SALIR cierra el juego | PR-01 |
| 3 | Cómo jugar | Explicar el juego en seis pasos ilustrados | Se ven las seis instrucciones; ATRÁS o Esc vuelven al menú | PR-02 |
| 4 | Selección de modo | Elegir Corto (10 rondas) o Estándar (20) | La carta elegida queda marcada como SELECCIONADO y SIGUIENTE avanza | PR-03 |
| 5 | Selección de personaje | Elegir uno de cinco héroes o ALEATORIO | Se muestran sus estadísticas; sin elegir, SIGUIENTE está desactivado | PR-03 |
| 6 | Selección de arma inicial | Elegir una de las ocho armas del personaje | La ficha muestra daño, recarga, alcance y clase; la partida empieza con esa arma | PR-03 |
| 7 | Selección de Picante | Elegir dificultad 0–5 (clic o teclas 0–5) | La partida empieza con ese Picante; la pausa lo muestra | PR-03 |
| 8 | Movimiento | Mover al personaje con WASD o flechas | Se mueve en ocho direcciones y no sale de la arena | PR-04 |
| 9 | HUD | Mostrar vida, nivel, XP, monedas, ronda y tiempo | Los valores cambian al recibir daño, recoger fichas y pasar el tiempo | PR-04 |
| 10 | Ataque automático | Las armas atacan solas al enemigo más cercano | Sin pulsar nada, aparecen números de daño y los zombis mueren | PR-05 |
| 11 | Apuntado manual | Opción para apuntar con el ratón | Aparece una mira; las armas atacan hacia el cursor | PR-06 |
| 12 | Enemigos y avisos | Anunciar cada aparición y perseguir al jugador | Una X roja aparece antes de cada zombi; los zombis persiguen al jugador | PR-07 |
| 13 | Enemigos especiales | Roles distintos según la ronda | En las rondas 3–5 aparecen Costalero (huye), Escupidor (dispara) y Embestidor (carril rojo) | PR-07 |
| 14 | Daño, vida y derrota | Perder vida al ser tocado; perder con 0 PS | La barra de vida baja; con 0 PS aparece «¡HAS CAÍDO!» con resumen | PR-08 |
| 15 | Fichas: monedas y XP | Recoger fichas doradas al acercarse | La ficha se atrae; suben las monedas y la barra de XP | PR-09 |
| 16 | Subida de nivel | Ganar un nivel al llenar la barra de XP | Aparece «¡MÁS NIVEL!»; el nivel sube y los PS máximos aumentan en 1 | PR-10 |
| 17 | Elección de mejora | Elegir una de cuatro cartas al terminar la ronda | Pantalla «¡SUBISTE DE NIVEL!»; la mejora cambia la estadística; Repetir cuesta 3, 4, 5… | PR-10 |
| 18 | Rondas de 60 s | Terminar la ronda al acabar el tiempo | «¡RONDA COMPLETADA!»; se abre la elección de mejora o la tienda | PR-11 |
| 19 | Tienda: comprar | Comprar armas u objetos con monedas | Se descuenta el precio; sin saldo aparece un aviso y no se compra | PR-11 |
| 20 | Tienda: repetir y bloquear | Cambiar ofertas (botón o R) y conservar una | Repetir cuesta 3, 4, 5… y vuelve a 3 en la siguiente tienda; la oferta bloqueada permanece | PR-12 |
| 21 | Combinar armas | Unir dos copias iguales | Queda una sola arma del nivel siguiente y se libera un espacio | PR-13 |
| 22 | Reciclar armas | Vender un arma equipada | Suma la mitad del precio pagado; la última arma no se puede reciclar | PR-13 |
| 23 | Clases de armas | Bonos por 2/4/6 armas de la misma clase | La franja de clases muestra el conteo y el bono activo; la estadística cambia | PR-14 |
| 24 | Jefe final | En la ronda 10 aparece un jefe con ataques anunciados | Aviso «¡JEFE!: nombre», barra de vida del jefe, zonas rojas antes de cada ataque | PR-17 |
| 25 | Victoria | Ganar al derrotar al jefe final | Pantalla «¡VICTORIA!» con resumen y JUGAR DE NUEVO / MENÚ PRINCIPAL | PR-17 |
| 26 | Objetos destructibles y tamales | Romper cajas, canastas y piñatas; curarse con tamales | Los objetos sueltan fichas; el tamal cura y muestra «+N» en verde | PR-15 |
| 27 | Picante y zombis élite | Más dificultad y élites en Picante 2+ | Desde la ronda 3 aparecen zombis violetas más grandes que sueltan fichas dobles | PR-16 |
| 28 | Puntuación | Sumar puntos y guardar la mejor puntuación | El resumen muestra la mejor puntuación y el menú la conserva al reiniciar el juego | PR-18 |
| 29 | Pausa | Congelar el juego y ofrecer acciones | Esc/P congelan la ronda; CONTINUAR, REINICIAR, OPCIONES, MENÚ PRINCIPAL y velocidad 1x/1.5x/2x funcionan | PR-19 |
| 30 | Opciones de sonido y video | Ajustar volúmenes, pantalla completa, resolución, FPS | Los cambios se aplican al instante y se conservan al reiniciar el juego | PR-20 |
| 31 | Controles reasignables | Cambiar teclas de movimiento, pausa y repetir | La nueva tecla funciona en la partida; Restablecer vuelve a WASD/Esc/R | PR-21 |
| 32 | Estadísticas | Consultar totales de todas las partidas | Resumen con 12 datos y desglose de zombis eliminados por tipo | PR-22 |
| 33 | Música y efectos | Música distinta por pantalla y sonidos de acciones | Cambia la música entre portada, menú, selección, combate y jefe; suenan ataques e interfaz | PR-23 |

## 9. Documentación de Pruebas

### 9.1 Condiciones comunes

- **Equipo de desarrollo y pruebas automáticas (E-1):** PC con Windows 11 (compilación 26300), tarjeta NVIDIA RTX 5070 Ti, Godot 4.7.2.stable.official.ed1daf0bf, Git Bash 5.3, Python 3.13.
- **Equipo de pruebas manuales (E-2):** **[POR COMPLETAR: equipo de pruebas manuales (modelo, Windows, monitor)]**, teclado y ratón, Godot 4.7.2.
- **Preparación general de las pruebas manuales:** proyecto instalado según la sección 6, juego cerrado antes de empezar, volumen del equipo audible y, salvo que se indique otra cosa, opciones predeterminadas (ventana 1280 × 720, apuntado Automático, controles predeterminados).
- **Evidencia automática:** la batería `bash tools/run_smoke.sh` se ejecutó el 2026-12-06 sobre esta versión con resultado **CHECKS: 2159 passed, 0 failed** y **RESULT: 0 failures** (ficha PR-24). Cada ficha cita los nombres exactos de las comprobaciones relacionadas, tal como aparecen en el registro.
- **Capturas:** las figuras se generaron con `tests/shot.gd`, que prepara cada pantalla por código; algunos valores (por ejemplo, el resumen de victoria o los totales de Estadísticas) son datos de ejemplo del script. Las capturas de partidas reales están en [Capturas por tomar manualmente](#capturas-por-tomar-manualmente).
- **Regla de registro:** en las pruebas manuales, «Resultado obtenido» y «Estado» se llenan solo después de ejecutar la prueba. Si el resultado no coincide, se marca como parcial o no satisfactoria y se registra la corrección.

### PR-01 Inicio del videojuego y menú principal

| Campo | Información |
|---|---|
| **ID de prueba** | PR-01 |
| **Nombre de la prueba** | Inicio del videojuego, portada y menú principal |
| **Objetivo** | Comprobar que el juego abre, muestra la portada y llega al menú principal con todas sus opciones |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Proyecto importado (sección 6, paso 4); juego cerrado |
| **Procedimiento paso a paso** | 1. Abrir una terminal en la carpeta `brochacho`.<br>2. Ejecutar `godot --path .`.<br>3. Esperar la portada y escuchar la música.<br>4. Pulsar la barra espaciadora.<br>5. Observar el menú y la placa MEJOR PUNTUACIÓN.<br>6. Pulsar la flecha abajo y comprobar que el resaltado pasa a CÓMO JUGAR.<br>7. Hacer clic en SALIR. |
| **Resultado esperado** | Ventana de 1280 × 720 con BROCHACHO y «PULSA PARA CONTINUAR» parpadeando. Tras pulsar, el menú muestra JUGAR (resaltado), CÓMO JUGAR, OPCIONES, ESTADÍSTICAS y SALIR. SALIR cierra la ventana sin errores. |
| **Resultado obtenido** | Evidencia automática (2026-12-06): pasan «T29: scene starts at the intro», «intro continues to the menu», «T29: click continues and clears intro music», «JUGAR has focus when the menu opens», «down from JUGAR moves to CÓMO JUGAR» y «best score plate shows the current score». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura de la portada y figura 1 (`captures/intro_splash_1080.png`, `captures/main_menu_v3_1080.png`) |
| **Observaciones, errores y correcciones** | Al hacer la prueba automática por primera vez se corrigió un fallo de orden al cargar la escena. Esc en la portada continúa al menú sin activar ningún botón («T29: Escape continues from intro without activating a menu item»). |

### PR-02 Pantalla Cómo jugar

| Campo | Información |
|---|---|
| **ID de prueba** | PR-02 |
| **Nombre de la prueba** | Ayuda «Cómo jugar» |
| **Objetivo** | Verificar que la ayuda explica el juego y permite volver al menú |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Menú principal abierto |
| **Procedimiento paso a paso** | 1. Hacer clic en CÓMO JUGAR.<br>2. Leer las seis instrucciones numeradas.<br>3. Pulsar Esc.<br>4. Volver a abrir CÓMO JUGAR y pulsar ATRÁS. |
| **Resultado esperado** | Se ven seis instrucciones con icono (moverse, ataque automático, fichas, subir de nivel, tienda, sobrevivir 10 rondas). Esc y ATRÁS vuelven al menú; la música del menú no se reinicia. |
| **Resultado obtenido** | Evidencia automática: pasan «help displays six numbered lessons with ordered icons and focused back», «S34: Escape matches Atrás once from help» y «Lobby music continues through HowTo → help». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 9 (`captures/ui_help_1080.png`) |
| **Observaciones, errores y correcciones** | La ayuda dice «Sobrevive 10 rondas» también en modo Estándar (20 rondas); ver sección 10. |

![Cómo jugar](../captures/ui_help_1080.png)

*Figura 9. CÓMO JUGAR: seis instrucciones ilustradas.*

### PR-03 Selección de modo, personaje, arma y Picante

| Campo | Información |
|---|---|
| **ID de prueba** | PR-03 |
| **Nombre de la prueba** | Flujo de selección antes de la partida |
| **Objetivo** | Comprobar que la partida empieza con el modo, personaje, arma y Picante elegidos, y que ATRÁS conserva las elecciones |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Menú principal abierto |
| **Procedimiento paso a paso** | 1. Pulsar JUGAR, elegir MODO CORTO y pulsar SIGUIENTE.<br>2. Sin elegir personaje, comprobar que SIGUIENTE está desactivado.<br>3. Elegir El Churro y revisar sus estadísticas; pulsar SIGUIENTE.<br>4. Elegir Látigo de Churro y revisar su ficha; pulsar COMENZAR.<br>5. Pulsar la tecla 2 (Serrano); pulsar ATRÁS y comprobar que Látigo de Churro sigue elegido.<br>6. Pulsar COMENZAR y luego EMPEZAR.<br>7. Pulsar Esc y leer la línea de resumen de la pausa. |
| **Resultado esperado** | Comienza la ronda 1 con El Churro y el Látigo de Churro. La pausa muestra «Churro Veloz / RONDA 01 / Picante 2 · Serrano». |
| **Resultado obtenido** | Evidencia automática: pasan «T29: Play opens mode selection», «T29: short mode confirms to character selection», «T29: standard mode confirms to character selection», «T29: character Escape returns to mode», «danger screen builds six choices», «churro starts with latigo_churro» y «pause subtitle shows the selected Picante number, name and score». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figuras 5, 6, 7 y 8 |
| **Observaciones, errores y correcciones** | Los nombres largos de las cartas (por ejemplo «La Quesadilla») se salían del listón; se agrandó la placa y se ajustó la tipografía para que quepan en una línea (capturas `selectorafter.png`, `menuafter.png`). |

### PR-04 Movimiento, límites de la arena y HUD

| Campo | Información |
|---|---|
| **ID de prueba** | PR-04 |
| **Nombre de la prueba** | Movimiento del personaje y lectura del HUD |
| **Objetivo** | Verificar el movimiento en ocho direcciones, los límites de la arena y que el HUD refleja el estado |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado |
| **Condiciones iniciales** | Partida nueva en modo Corto, Picante 0, ronda 1 |
| **Procedimiento paso a paso** | 1. Pulsar W, A, S y D por separado, y luego W+D.<br>2. Repetir con las flechas.<br>3. Mantener D hasta llegar al borde derecho.<br>4. Observar la cuenta regresiva y el texto «RONDA 1».<br>5. Dejar que un zombi toque al personaje y observar la vida.<br>6. Recoger una ficha y observar monedas y XP. |
| **Resultado esperado** | El personaje se mueve en cada dirección y en diagonal, se detiene en el borde de piedra y la cámara lo sigue. La cuenta regresiva baja desde 60, la vida baja con el golpe y las monedas y la XP suben al recoger la ficha. |
| **Resultado obtenido** | Evidencia automática: pasan «T28 preserve: WASD and arrow bindings move at the old speed», «follow camera tracks the player at unit zoom and clamps at the outer frame without moving the HUD», «HUD ribbon, ceiling countdown and boss text» y «HUD health and XP widths handle zero, partial, full and clamped fill». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 2 (`captures/game_combat.png`); borde de la arena en `captures/game_edge.png` |
| **Observaciones, errores y correcciones** | La arena se amplió a 2000 × 1500 con cámara que sigue al jugador; antes las entidades se veían demasiado pequeñas. |

### PR-05 Ataque automático

| Campo | Información |
|---|---|
| **ID de prueba** | PR-05 |
| **Nombre de la prueba** | Ataque automático de las armas |
| **Objetivo** | Comprobar que las armas atacan sin intervención del jugador |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado |
| **Condiciones iniciales** | Ronda 1 en curso con El Taco y Cuchillo de Trompo; apuntado Automático |
| **Procedimiento paso a paso** | 1. No pulsar ninguna tecla de ataque.<br>2. Acercarse a un zombi.<br>3. Observar el arma y los números sobre el zombi.<br>4. Esperar a que muera y observar la ficha que suelta. |
| **Resultado esperado** | El arma se orienta al zombi más cercano y lo golpea con una estela; aparecen números de daño (amarillos con «!» si es crítico) y el zombi muere dejando una ficha dorada. |
| **Resultado obtenido** | Evidencia automática: pasan las 40 comprobaciones «weapon <id> kills enemies» (una por arma), «auto hides crosshair and still targets the nearest enemy» y «critical hits show doubled damage and an exclamation». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 2; `captures/weapon_fx_slash.png` y `captures/weapon_fx_explosion.png` |
| **Observaciones, errores y correcciones** | Las armas a distancia no alcanzaban al jefe porque los zombis cercanos absorbían los disparos; ahora priorizan al jefe si está a su alcance y los disparos no explosivos lo atraviesan hasta él. |

### PR-06 Apuntado manual con ratón

| Campo | Información |
|---|---|
| **ID de prueba** | PR-06 |
| **Nombre de la prueba** | Opción de apuntado manual |
| **Objetivo** | Verificar que el jugador puede apuntar con el ratón y que el ajuste se guarda |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Menú principal abierto |
| **Procedimiento paso a paso** | 1. Abrir OPCIONES → JUGABILIDAD.<br>2. En «Apuntado» elegir «Manual (mouse)» y pulsar ATRÁS.<br>3. Empezar una partida con El Elote y la Pistola de Mazorca (arma a distancia).<br>4. Mover el ratón alrededor del personaje con zombis cerca.<br>5. Pulsar Esc y comprobar que vuelve el cursor normal.<br>6. Cerrar y abrir el juego y revisar la opción. |
| **Resultado esperado** | Durante la ronda aparece una mira en lugar del cursor y las armas disparan hacia ella sin hacer clic (solo si hay un objetivo al alcance). En pausa y menús vuelve el cursor. La opción sigue en «Manual (mouse)» al reiniciar el juego. |
| **Resultado obtenido** | Evidencia automática: pasan «Jugabilidad offers automatic aim by default and manual mouse aim», «manual bullet and melee arc follow cursor rather than nearest enemy», «manual mode exposes aim direction and crosshair state» y «manual aim persists alongside other settings». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 10 (`captures/options_gameplay_aim_1080.png`) |
| **Observaciones, errores y correcciones** | Sin incidencias registradas. |

![Opciones de jugabilidad](../captures/options_gameplay_aim_1080.png)

*Figura 10. Opciones → Jugabilidad: vista de la arena y apuntado Automático / Manual (mouse).*

### PR-07 Enemigos, avisos de aparición y enemigos especiales

| Campo | Información |
|---|---|
| **ID de prueba** | PR-07 |
| **Nombre de la prueba** | Aparición y comportamiento de enemigos |
| **Objetivo** | Comprobar los avisos de aparición, la persecución y los roles de los enemigos especiales |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Partida en modo Corto, Picante 0, con El Burrito (más resistente) |
| **Procedimiento paso a paso** | 1. En la ronda 1, observar las X rojas antes de cada zombi.<br>2. Comprobar que los zombis persiguen al personaje.<br>3. Jugar hasta la ronda 3 y buscar al Costalero (zombi con costal que huye).<br>4. En las rondas 4–5, observar al Escupidor (brilla y lanza ácido verde) y al Embestidor (marca un carril rojo y carga).<br>5. Esquivar la carga saliendo del carril. |
| **Resultado esperado** | Cada zombi aparece después de su X roja, lejos del jugador. El Costalero huye y escapa si no se le alcanza; el Escupidor dispara desde dentro de la pantalla; el Embestidor solo daña dentro de su carril. |
| **Resultado obtenido** | Evidencia automática: pasan «random enemies spawn at least 60 from the walls and 450–1000 from the player», «round pools introduce swarm at 3, spitter at 4 and armored at 5 exactly once», «T26 looter flees, wanders, escapes without rewards and drops 8 coins/3 XP on death», «T26 charger locks its lane, sweeps once, respects dodge/iframes, recovers and cools down», «T26 summoner holds its band and warns before spawning scaled, capped, independent summons» y «spitter in range telegraphs then fires its first glob after 0.8-1.0 s at danger 0». Simulación `tests/spitter_probe.gd` (2026-12-06, 40 apariciones, Picante 0): primer disparo a los 3,35 s de media y 0 disparos desde fuera de la pantalla. Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figuras 2 y 3; `captures/spitter_ground1.png` |
| **Observaciones, errores y correcciones** | **Escupidor que casi no atacaba:** antes tardaba 10,7 s de media en disparar, porque se acercaba a 230 unidades a 55 unidades/s y esperaba una cadencia completa. Se cambió a 100 unidades/s, distancia de 380–450 dentro de la cámara y primer disparo 0,9 s después de entrar en rango: ahora 3,35 s. **Costalero y Escupidor atrapados en las paredes:** al huir pasaban el 75 %/100 %/100 % del tiempo junto a un borde (centro/pared/esquina). Se añadió una dirección de huida que evita las paredes; `tests/flee_sim.gd` (2026-12-06) mide 0 %/1,3 %/2,2 % para el Costalero y 0 %/1,6 %/2,6 % para el Escupidor. |

### PR-08 Daño, vida y derrota

| Campo | Información |
|---|---|
| **ID de prueba** | PR-08 |
| **Nombre de la prueba** | Condición de derrota |
| **Objetivo** | Verificar que el jugador pierde vida al ser golpeado y pierde la partida con 0 PS |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Partida nueva con El Churro (menos vida), Picante 5 · Reaper |
| **Procedimiento paso a paso** | 1. Empezar la ronda 1 y no moverse.<br>2. Observar la barra de vida en cada golpe.<br>3. Esperar a que la vida llegue a 0.<br>4. Leer el resumen.<br>5. Pulsar REINTENTAR y comprobar el personaje, el arma y el Picante.<br>6. Perder de nuevo y pulsar MENÚ PRINCIPAL. |
| **Resultado esperado** | La vida baja con cada contacto (con una breve invulnerabilidad entre golpes). Con 0 PS aparece «¡HAS CAÍDO!» con la ronda alcanzada, zombis eliminados, monedas, nivel, Picante y mejor puntuación, y suena el *jingle* de derrota. REINTENTAR repite la configuración; MENÚ PRINCIPAL vuelve al menú. |
| **Resultado obtenido** | Evidencia automática: pasan «larger player and normal zombie make contact at 32 units but not 38», «enemy note damage respects armor and applies invulnerability», «boss: boss mechanics defeat the stationary level-one build» y «S33: jingle_defeat fades combat, plays once without beep, then stays silent». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 11 (`captures/derrota_1080p.png`, valores de ejemplo) |
| **Observaciones, errores y correcciones** | Sin incidencias registradas. |

![Pantalla de derrota](../captures/derrota_1080p.png)

*Figura 11. Pantalla «¡HAS CAÍDO!» con resumen y botones REINTENTAR y MENÚ PRINCIPAL (valores de ejemplo).*

### PR-09 Fichas doradas: monedas, experiencia y reserva

| Campo | Información |
|---|---|
| **ID de prueba** | PR-09 |
| **Nombre de la prueba** | Recolección de fichas y reserva de monedas |
| **Objetivo** | Verificar que las fichas dan monedas y XP, que se atraen al jugador y que las no recogidas pasan a la reserva |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado |
| **Condiciones iniciales** | Ronda 1 en curso, 10 monedas |
| **Procedimiento paso a paso** | 1. Eliminar un zombi y anotar las monedas del HUD.<br>2. Acercarse a la ficha sin tocarla y observar cómo se atrae.<br>3. Comprobar el aumento de monedas y de la barra de XP.<br>4. Dejar varias fichas sin recoger hasta que acabe la ronda.<br>5. En la ronda 2, revisar `x2: N` junto a las monedas y recoger una ficha. |
| **Resultado esperado** | La ficha se mueve hacia el personaje al entrar en su radio; las monedas y la XP aumentan. Las fichas no recogidas se convierten en reserva; en la ronda siguiente cada ficha recogida da monedas dobles hasta agotar la reserva. |
| **Resultado obtenido** | Evidencia automática: pasan «pickup range attracts the orb without awarding distant loot», «bloater death drops one orb worth 3 coins and 3 XP», «coin gain multiplies coin pickup», «HUD only shows a positive coin reserve» y «restart from pause clears the reserve». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 12 (`captures/game_coin_reserve.png`) |
| **Observaciones, errores y correcciones** | **Demasiadas fichas en pantalla:** en rondas densas se acumulaban cientos de fichas. Se añadió la fusión: con 40 fichas o más, las nuevas se suman a una cercana (56 px), y con 80 a la más cercana. La fusión no tiene una comprobación automática específica; debe verificarse a mano en una ronda avanzada. Recoger monedas no produce sonido para no saturar la mezcla («picking up a coin plays no sound»). |

![Reserva de monedas](../captures/game_coin_reserve.png)

*Figura 12. HUD con reserva de monedas (`x2: 19`) al inicio de la ronda 2.*

### PR-10 Experiencia, nivel y elección de mejoras

| Campo | Información |
|---|---|
| **ID de prueba** | PR-10 |
| **Nombre de la prueba** | Subida de nivel y elección de mejora |
| **Objetivo** | Comprobar la barra de XP, la subida de nivel y la pantalla de mejoras con su costo de repetición |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Partida nueva, modo Corto, Picante 0 |
| **Procedimiento paso a paso** | 1. Recoger fichas hasta llenar la barra (22 XP para el nivel 2).<br>2. Observar «¡MÁS NIVEL!» sobre el personaje y el nivel del HUD.<br>3. Al terminar la ronda, observar «¡SUBISTE DE NIVEL!» y el contador «1 DE N».<br>4. Pulsar REPETIR y comprobar que cuesta 3 y luego 4 monedas.<br>5. Pulsar la tecla 1 para elegir la primera carta.<br>6. Revisar en la tienda la estadística mejorada (pestaña Principal o Secundaria). |
| **Resultado esperado** | El nivel sube y los PS máximos aumentan en 1. Hay una pantalla por nivel pendiente con cuatro cartas distintas. Repetir cobra 3, 4, 5… monedas; sin saldo no cobra y muestra «No te alcanza para repetir.». La estadística cambia según la carta elegida. |
| **Resultado obtenido** | Evidencia automática: pasan «run starts at level 1 with zero XP», «level-up costs 3/4/5 and R does nothing there», «each queued level-up resets the reroll cost», «poor reroll preserves coins, queue and offers and shows the error», «the level-up reroll button charges and refreshes without consuming a choice», «choosing applies exact stats and resets the next screen's cost» y «default run reaches at least LV.6 by round 10». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 13 (`captures/levelup_cards_1080.png`) |
| **Observaciones, errores y correcciones** | Las mejoras de nivel IV salían demasiado pronto; se bajaron las probabilidades (tabla de la sección 3.7) y el nivel IV aparece desde la ronda 8. El costo de repetir era fijo; ahora sube 3, 4, 5… y vuelve a 3 en cada elección. |

![Subida de nivel](../captures/levelup_cards_1080.png)

*Figura 13. «¡SUBISTE DE NIVEL!»: cuatro cartas con su nivel (I–IV), el cambio de estadística y REPETIR · 3 MONEDAS.*

### PR-11 Fin de ronda y compras en la tienda

| Campo | Información |
|---|---|
| **ID de prueba** | PR-11 |
| **Nombre de la prueba** | Cierre de ronda de 60 s y compra |
| **Objetivo** | Verificar el cierre de la ronda, la apertura de la tienda y las reglas de compra |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, ratón |
| **Condiciones iniciales** | Ronda 1 en curso |
| **Procedimiento paso a paso** | 1. Sobrevivir hasta que la cuenta llegue a 0.<br>2. Observar «¡RONDA COMPLETADA!» y la desaparición de los enemigos.<br>3. Resolver las mejoras pendientes, si las hay.<br>4. En «TIENDA (RONDA 1)», anotar las monedas y comprar la oferta más barata.<br>5. Intentar comprar una oferta más cara que el saldo restante.<br>6. Pulsar «Ir (Ronda 2)». |
| **Resultado esperado** | La tienda muestra cuatro ofertas con rareza o nivel y precio. La compra descuenta el precio exacto y la carta queda vendida; el arma aparece en «Armas (n/6)» o el objeto en «Objetos». Sin saldo aparece «No te alcanza el dinero.» y no cambia nada. «Ir» empieza la ronda 2 con 60 s. |
| **Resultado obtenido** | Evidencia automática: pasan «uncollected Tamales expire and completion banner survives the transition», «standard midpoint choice proceeds to the shop», «affordable shop price stays bright and unaffordable price dims with a red amount», las 32 comprobaciones «<objeto>: buys and stacks exact mods or consumes immediately» y «T28: a rejected shop reroll leaves the wallet and stats unchanged». Partidas simuladas sin interfaz: los cinco personajes ganan la ronda 10 («pastor: wins after wave 10» y equivalentes). Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 14 (`captures/shop_showcase_1080.png`) |
| **Observaciones, errores y correcciones** | El texto de las tarjetas se cortaba y los emojis se veían muy pequeños; se rediseñó la tienda con cartas ilustradas y una auditoría automática de desbordamiento de texto a 720p y 1080p («text overflow …»). |

![Tienda](../captures/shop_showcase_1080.png)

*Figura 14. Tienda: cuatro ofertas por rareza, Bloquear, precios, estadísticas, objetos, armas (6/6) e «Ir (Ronda 4)». Captura anterior a la tecla R: el botón ahora dice «REPETIR (R) - N».*

### PR-12 Repetir y bloquear ofertas

| Campo | Información |
|---|---|
| **ID de prueba** | PR-12 |
| **Nombre de la prueba** | Repetición con costo creciente y bloqueo de ofertas |
| **Objetivo** | Comprobar el costo de Repetir, la tecla R y la conservación de ofertas bloqueadas |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Tienda abierta con al menos 15 monedas |
| **Procedimiento paso a paso** | 1. Pulsar «Bloquear» en la primera oferta.<br>2. Pulsar «REPETIR (R) - 3».<br>3. Comprobar que el botón ahora indica 4 y que la primera oferta no cambió.<br>4. Pulsar la tecla R.<br>5. Pulsar «Ir», terminar la ronda y volver a la tienda. |
| **Resultado esperado** | Cada repetición cobra 3, 4, 5… y cambia solo las ofertas libres. La oferta bloqueada conserva posición y precio, también en la tienda siguiente. En la nueva tienda, Repetir vuelve a costar 3. |
| **Resultado obtenido** | Evidencia automática: pasan «locked card survives paid reroll», «unlocked offers change on reroll», «reroll cost increases», «R and click share shop pricing and preserve locked offers», «unaffordable R preserves shop state and reports the error», «R does not reroll in combat», «locked offer carries to next round without refund» y «lock button reflects the locked offer». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 14 |
| **Observaciones, errores y correcciones** | Se añadió la tecla R (reasignable) y se unificó el costo de repetir con el de las mejoras de nivel. |

### PR-13 Combinar y reciclar armas

| Campo | Información |
|---|---|
| **ID de prueba** | PR-13 |
| **Nombre de la prueba** | Combinación y reciclaje de armas |
| **Objetivo** | Verificar los niveles de arma, el orden del inventario y el cambio de saldo |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, ratón |
| **Condiciones iniciales** | Tienda abierta con dos copias de la misma arma y nivel (I–III) y al menos otra arma |
| **Procedimiento paso a paso** | 1. Hacer clic en una de las copias en «Armas».<br>2. En la ficha, pulsar «Combinar».<br>3. Hacer clic en otra arma, anotar el reembolso de «Reciclar +N monedas» y pulsarlo.<br>4. Reciclar hasta dejar una sola arma e intentar reciclarla.<br>5. Abrir una ficha y pulsar «Cancelar» (o Esc). |
| **Resultado esperado** | La combinación deja una sola arma del nivel siguiente en la posición de la primera copia y libera un espacio. Reciclar suma la cantidad indicada (50 % de lo pagado, mínimo 1). La última arma no se puede reciclar. Cancelar cierra la ficha sin cambios. |
| **Resultado obtenido** | Evidencia automática: pasan «buying matching duplicate enables combine», «combine frees a slot and preserves order», «combining from later slot upgrades earlier slot to III without reordering», «matching seventh weapon auto-combines and charges once», «tier IV never merges, including at full capacity», «recycle pays floor of half actual tier purchase price, minimum one» y «starter begins at I and last weapon cannot be recycled». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 15 (`captures/shop_combine.png`) |
| **Observaciones, errores y correcciones** | Sin incidencias registradas. |

![Combinar y reciclar](../captures/shop_combine.png)

*Figura 15. Ficha de un arma equipada con Combinar, «Reciclar +43 monedas» y Cancelar.*

### PR-14 Clases de armas

| Campo | Información |
|---|---|
| **ID de prueba** | PR-14 |
| **Nombre de la prueba** | Bonos de clase por 2, 4 y 6 armas |
| **Objetivo** | Comprobar que las clases se cuentan y que su bono modifica las estadísticas |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, ratón |
| **Condiciones iniciales** | Tienda abierta con El Taco y el Cuchillo de Trompo (Utensilios) |
| **Procedimiento paso a paso** | 1. Revisar la franja «CLASES» de la tienda (Utensilios 1/6).<br>2. Comprar otra arma de la clase Utensilios (por ejemplo, Trompo Giratorio).<br>3. Revisar la franja: «UTENSILIOS 2/6, +6,0 % Daño c. a c.».<br>4. Revisar «Daño cuerpo a cuerpo» en la pestaña Principal.<br>5. Pausar en la siguiente ronda y revisar «CLASES ACTIVAS». |
| **Resultado esperado** | Con dos armas de una clase se activa su bono y la estadística sube en la cantidad indicada; la pausa lista la clase activa. Con una sola arma no hay bono. |
| **Resultado obtenido** | Evidencia automática: pasan «T25: six classes have metadata and exact, ascending 2/4/6 bonuses», «T25: all six effective stats follow the highest tier at 1–6 slots including duplicates and at-cap auto-combine», «T25: shop card, tooltip, detail, Clases strip and effective stats expose the class and bonus» y «T25: pause lists the active class bonus». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figuras 16 y 23 (`captures/shop_classes.png`, `captures/pause_classes.png`) |
| **Observaciones, errores y correcciones** | Los emojis de clase se reemplazaron por iconos ilustrados y se centraron las fichas de clase. |

![Clases en la tienda](../captures/shop_classes.png)

*Figura 16. Franja de clases de la tienda con cuatro bonos activos (2/6).*

### PR-15 Objetos destructibles y tamales

| Campo | Información |
|---|---|
| **ID de prueba** | PR-15 |
| **Nombre de la prueba** | Objetos del mapa y curación con tamales |
| **Objetivo** | Verificar los avisos y el botín de los objetos destructibles y la curación del tamal |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado |
| **Condiciones iniciales** | Partida en Picante 0, ronda 1 o posterior, con la vida por debajo del máximo |
| **Procedimiento paso a paso** | 1. Observar las X verdes que anuncian cajas, canastas o piñatas.<br>2. Acercarse a un objeto para que las armas lo rompan.<br>3. Recoger las fichas que suelta.<br>4. Si cae un tamal (de canastas, piñatas o zombis), recogerlo y observar la vida. |
| **Resultado esperado** | Cada objeto aparece después de su X verde y suelta fichas al romperse. El tamal cura el 15 % de los PS máximos sin superar el máximo y muestra «+N» en verde. Nunca hay más de tres tamales en el suelo. No aparecen objetos en la ronda del jefe. |
| **Resultado obtenido** | Evidencia automática: pasan «props: count by round, no boss-round props», «props: warning», «props: loot», «five guaranteed drops stop at three Tamales», «Tamal recovery clamps to missing health», «uncollected Tamales expire and completion banner survives the transition» y «S41: effective enemy tamal chance preserves base and luck scaling, halves at 4 and stops at 5». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 17 (`captures/game_prop_loot.png`); `captures/props_telegraph_0.png` y `captures/pickup_tamal.png` |
| **Observaciones, errores y correcciones** | Sin incidencias registradas. |

![Objetos destructibles](../captures/game_prop_loot.png)

*Figura 17. Piñata y canasta con su vida, y fichas soltadas al romper un objeto.*

### PR-16 Picante y zombis élite

| Campo | Información |
|---|---|
| **ID de prueba** | PR-16 |
| **Nombre de la prueba** | Dificultad por Picante y zombis élite |
| **Objetivo** | Comprobar que un Picante alto aumenta la dificultad y genera zombis élite |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado |
| **Condiciones iniciales** | Partida nueva en Picante 3 · De árbol con El Burrito |
| **Procedimiento paso a paso** | 1. Jugar las rondas 1 y 2 y comprobar que no hay élites.<br>2. En la ronda 3, buscar zombis más grandes con tinte violeta.<br>3. Eliminar uno y comparar el tamaño de su ficha.<br>4. Pausar y leer «Picante 3 · De árbol». |
| **Resultado esperado** | Desde la ronda 3, uno de cada ocho zombis es élite: más grande, violeta, más resistente, y su ficha da el doble de monedas y XP. |
| **Resultado obtenido** | Evidencia automática: pasan «Peligro 0 has no elites in round 1» y equivalentes, «Peligro 1 elite cadence in round 3» y equivalentes, «Peligro 0 scales enemy HP and contact damage» y equivalentes, «elite drops one orb with double coins», «elite orb also grants double XP» y «short: two seconds above old cap add same-type pressure elites (44/44)». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 8; `captures/hud_picante_3.png` |
| **Observaciones, errores y correcciones** | **Congelamiento por impactos:** cada crítico sobre un élite detenía el juego 40 ms; con 300 élites se acumulaban 2,26 s de congelación en 20 s. Ahora solo la muerte de un jefe detiene el juego (40 ms, como máximo una vez cada 1,5 s); la comprobación «300 elites and six weapons at 100% crit: all 1200 steps advance; frozen time -0.000000s (expected 0)» pasa. |

### PR-17 Jefe final y victoria

| Campo | Información |
|---|---|
| **ID de prueba** | PR-17 |
| **Nombre de la prueba** | Ronda de jefe, patrones de ataque y condición de victoria |
| **Objetivo** | Verificar la aparición del jefe, sus avisos, su barra de vida y la pantalla de victoria |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Partida en modo Corto, Picante 0, que llegue a la ronda 10 (unos 10 minutos de juego) |
| **Procedimiento paso a paso** | 1. Completar la ronda 9 y pulsar «Ir (Ronda 10)».<br>2. Observar el aviso «¡JEFE!: <nombre>», el texto JEFE en lugar de la cuenta regresiva y la barra de vida del jefe.<br>3. Observar las zonas rojas antes de cada ataque y salir de ellas.<br>4. Bajar la vida del jefe por debajo del 40 % y observar la Furia.<br>5. Derrotar al jefe.<br>6. Leer el resumen y pulsar MENÚ PRINCIPAL. |
| **Resultado esperado** | No aparece ningún jefe en las rondas 1–9. En la ronda 10 aparece un jefe con seis escoltas; la ronda no termina por tiempo. Cada ataque se anuncia en rojo al menos 0,6 s antes. Al derrotarlo aparece «¡VICTORIA!» con confeti, resumen y *jingle*. |
| **Resultado obtenido** | Evidencia automática: pasan «round ten follows its round banner with the named boss warning», «boss: distinct attacks all cycle with at least 0.6 s warning» (y Mariachi y Luchador), «cleaver cannot damage during its one-second warning», «boss: endgame build with defensive investment wins (38.82s, boss -16.0 PS, player 73.0 PS)» (y Mariachi y Luchador), «short final boss skips pending upgrades and scores its rewards before victory», «S33: jingle_victory fades combat, plays once without beep, then stays silent» y las cinco de «boss variety». Duración simulada del combate en Picante 0, modo Corto: Carnicero 30,42 s, Mariachi 29,20 s y Luchador 31,63 s. Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figuras 18 a 21 (`captures/boss_intro.png`, `captures/boss_carnicero.png`, `captures/boss_mariachi.png`, `captures/boss_luchador.png`) y figura 22 (`captures/victoria_1080p.png`, valores de ejemplo) |
| **Observaciones, errores y correcciones** | **Jefe derrotado en 3 segundos:** con seis armas de nivel alto el jefe moría casi al instante. Su vida se calcula ahora a partir del daño por segundo esperado (≈1295 en la ronda 10) para un combate de unos 30 s. **Se repetía siempre el mismo jefe:** ahora se elige el menos enfrentado según las estadísticas guardadas. **Etiquetas de ataque sobre el jefe:** se quitaron los textos de ataque (EMBESTIDA, SALTO DE LUCHA); quedan los avisos rojos en el suelo. Las capturas de los jefes se regeneraron después de ese cambio con `tests/shot.gd -- --bosses`. |

![Aviso de jefe](../captures/boss_intro.png)

*Figura 18. Inicio de la ronda 10: aviso «¡JEFE!: ZOMBI CARNICERO» y barra de vida del jefe arriba a la derecha.*

![Zombi Carnicero](../captures/boss_carnicero.png)

*Figura 19. Zombi Carnicero anunciando su embestida con un carril rojo.*

![Mariachi Zombi](../captures/boss_mariachi.png)

*Figura 20. Mariachi Zombi lanzando un anillo de notas.*

![Luchador Zombi](../captures/boss_luchador.png)

*Figura 21. Luchador Zombi marcando la zona de aterrizaje de su salto.*

![Pantalla de victoria](../captures/victoria_1080p.png)

*Figura 22. Pantalla «¡VICTORIA!» con resumen, JUGAR DE NUEVO y MENÚ PRINCIPAL (valores de ejemplo).*

### PR-18 Puntuación y mejor puntuación

| Campo | Información |
|---|---|
| **ID de prueba** | PR-18 |
| **Nombre de la prueba** | Sistema de puntuación |
| **Objetivo** | Comprobar que la puntuación se acumula y que la mejor puntuación se guarda entre sesiones |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Menú principal abierto; anotar la MEJOR PUNTUACIÓN actual |
| **Procedimiento paso a paso** | 1. Empezar una partida y eliminar algunos zombis.<br>2. Pausar y leer «PTS» en la línea de resumen.<br>3. Completar la ronda 1, volver a pausar y comparar (debe sumar 100).<br>4. Perder la partida y leer la mejor puntuación del resumen.<br>5. Cerrar el juego, abrirlo de nuevo y revisar la placa del menú. |
| **Resultado esperado** | Los puntos suben 10 por zombi, 1 por moneda recogida y 100 × ronda al completarla. Si se supera el récord, la nueva mejor puntuación aparece en el resumen y en el menú después de reiniciar el juego. |
| **Resultado obtenido** | Evidencia automática: pasan «best score plate shows the current score», «settings can load independently of the best score» y «short final boss skips pending upgrades and scores its rewards before victory». Partidas simuladas: «pastor: kills=1099 score=17273» y equivalentes para los cinco personajes. Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figuras 1, 11 y 22 |
| **Observaciones, errores y correcciones** | La puntuación actual no se muestra en el HUD de combate; se consulta en la pausa y en el resumen final. |

### PR-19 Pausa

| Campo | Información |
|---|---|
| **ID de prueba** | PR-19 |
| **Nombre de la prueba** | Menú de pausa y sus acciones |
| **Objetivo** | Verificar que la pausa congela la ronda y que sus botones funcionan |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Ronda en curso con enemigos en pantalla |
| **Procedimiento paso a paso** | 1. Pulsar P y comprobar que los enemigos y la cuenta se detienen.<br>2. Revisar armas, clases activas y las pestañas Principal y Secundaria.<br>3. Pulsar 2x y luego CONTINUAR; observar la velocidad del juego.<br>4. Pausar con Esc y pulsar 1x y CONTINUAR.<br>5. Hacer clic fuera de la ventana del juego y volver.<br>6. Pausar y pulsar REINICIAR.<br>7. Pausar y pulsar MENÚ PRINCIPAL. |
| **Resultado esperado** | La pausa congela todo y muestra el resumen (personaje, ronda, Picante, puntos). 2x acelera el juego al continuar. Al perder el foco se abre la pausa y no se reanuda sola. REINICIAR empieza en la ronda 1 con la misma configuración y velocidad 1x. MENÚ PRINCIPAL vuelve al menú. |
| **Resultado obtenido** | Evidencia automática: pasan «focus loss during a wave opens pause», «focus loss does not pause the shop», «resuming removes the pause overlay immediately», «pause speed button sets 2x», «restart keeps the character and resets speed», «returning to menu resets speed», «pause opens options without resuming» y «closing options returns to pause». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 23 (`captures/pause_classes.png`) |
| **Observaciones, errores y correcciones** | La música de combate se reiniciaba al volver de la pausa; ahora se retoma la misma pista desde la posición guardada. |

![Pausa](../captures/pause_classes.png)

*Figura 23. Pausa: CONTINUAR, REINICIAR, OPCIONES, MENÚ PRINCIPAL, velocidad 1x/1.5x/2x, armas, clases activas y estadísticas.*

### PR-20 Opciones de sonido y video

| Campo | Información |
|---|---|
| **ID de prueba** | PR-20 |
| **Nombre de la prueba** | Opciones persistentes de sonido y video |
| **Objetivo** | Comprobar que los ajustes se aplican al instante y se conservan al reiniciar el juego |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón, altavoces o audífonos |
| **Condiciones iniciales** | Menú principal abierto |
| **Procedimiento paso a paso** | 1. Abrir OPCIONES → SONIDO; poner Música en 0 % y Efectos en 40 %.<br>2. Navegar por el menú y comprobar que no hay música pero sí sonidos de cursor.<br>3. En VIDEO, elegir 1920x1080, Límite de FPS 60 y activar Mostrar FPS.<br>4. Pulsar F11 dos veces.<br>5. Cerrar el juego, abrirlo y revisar los valores.<br>6. Restaurar Música al 70 %. |
| **Resultado esperado** | La música se silencia sin silenciar los efectos. La ventana cambia de tamaño y aparece el contador de FPS (abajo a la derecha). F11 alterna pantalla completa y, mientras está activa, el selector de resolución se desactiva. Todos los valores se conservan al reiniciar. |
| **Resultado obtenido** | Evidencia automática: pasan «zero mutes music and SFX retains an independent volume», «options build two percent sliders and fullscreen toggle», «resolution selector lists the four window sizes and selects 720p by default», «selected resolution persists and reloads», «F11 toggles fullscreen setting and updates the visible control», «fullscreen disables the resolution selector without discarding its saved choice», «A2: FPS dropdown applies every engine cap and defaults to uncapped» y «Mostrar FPS updates immediately, persists both states, survives screen changes and preserves Esc». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figuras 24 y 25 (`captures/options_sound_1080.png`, `captures/options_video_1080.png`) |
| **Observaciones, errores y correcciones** | Sin incidencias registradas. |

![Opciones de sonido](../captures/options_sound_1080.png)

*Figura 24. Opciones → Sonido: volumen general, música y efectos.*

![Opciones de video](../captures/options_video_1080.png)

*Figura 25. Opciones → Video: pantalla completa (F11), resolución, límite de FPS y Mostrar FPS.*

### PR-21 Controles reasignables

| Campo | Información |
|---|---|
| **ID de prueba** | PR-21 |
| **Nombre de la prueba** | Reasignación de teclas |
| **Objetivo** | Verificar que se puede cambiar una tecla, que funciona en la partida y que Restablecer recupera los valores |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, teclado y ratón |
| **Condiciones iniciales** | Controles predeterminados |
| **Procedimiento paso a paso** | 1. Abrir OPCIONES → CONTROLES.<br>2. Hacer clic en la tecla de «Arriba» (W) y pulsar I.<br>3. Hacer clic en la tecla de «Pausa», pulsar Esc y comprobar que se cancela sin cambios.<br>4. Empezar una partida y moverse hacia arriba con I.<br>5. Volver a CONTROLES y pulsar RESTABLECER. |
| **Resultado esperado** | La tecla muestra «PULSA UNA TECLA…» mientras espera. I mueve hacia arriba y W deja de hacerlo. Esc cancela la captura. RESTABLECER vuelve a W/S/A/D, Esc y R. Los cambios se guardan solos. |
| **Resultado obtenido** | Evidencia automática: pasan «T29: keycap shows listening prompt», «T29: Escape cancels listening without editing the binding», «T29: keycap writes through the binding API», «T28: rebinding changes movement and releases the old key», «T28: reset restores default actions», «T29: only single-player actions are editable» y «all six 58 px control rows sit inside the parchment at 720/1080/1260». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figura 4 (`captures/options_controls_1080.png`) |
| **Observaciones, errores y correcciones** | **Tabla de controles recortada:** al añadir «Repetir tienda», la sexta fila se salía del pergamino a 720p. Se compactaron las filas a 58 px y se añadió una lista con barra de desplazamiento que solo aparece si no caben. |

### PR-22 Estadísticas

| Campo | Información |
|---|---|
| **ID de prueba** | PR-22 |
| **Nombre de la prueba** | Pantalla de estadísticas acumuladas |
| **Objetivo** | Comprobar que las estadísticas se acumulan entre partidas y que el desglose funciona |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, ratón |
| **Condiciones iniciales** | Menú principal; anotar «ZOMBIS ELIMINADOS» y «RONDAS JUGADAS» en ESTADÍSTICAS |
| **Procedimiento paso a paso** | 1. Jugar y perder una partida.<br>2. Volver al menú y abrir ESTADÍSTICAS.<br>3. Comparar los valores con los anotados.<br>4. Hacer clic en la fila «ZOMBIS ELIMINADOS».<br>5. Pulsar Esc dos veces. |
| **Resultado esperado** | Los totales aumentan con la partida jugada. La primera fila abre «ZOMBIS ELIMINADOS» con una barra por cada uno de los 12 tipos (incluidos los jefes) y el total. Esc vuelve al resumen y luego al menú. |
| **Resultado obtenido** | Evidencia automática: pasan «T29: Statistics opens summary», «T29: kill summary reads lifetime snapshot», «T29: first row opens the complete kill detail and total», «T29: detail Escape returns to summary», «T29: summary Escape returns without changing counters» y «T28: corrupt stats reset to defaults». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Figuras 26 y 27 (`captures/stats_summary_1080.png`, `captures/stats_details_1080.png`, valores de ejemplo) |
| **Observaciones, errores y correcciones** | Los iconos del desglose se cambiaron por los sprites reales de cada enemigo. |

![Estadísticas](../captures/stats_summary_1080.png)

*Figura 26. Estadísticas: resumen de 12 datos acumulados (valores de ejemplo).*

![Zombis eliminados](../captures/stats_details_1080.png)

*Figura 27. Desglose de zombis eliminados por tipo (valores de ejemplo).*

### PR-23 Música y efectos de sonido

| Campo | Información |
|---|---|
| **ID de prueba** | PR-23 |
| **Nombre de la prueba** | Música por pantalla y efectos |
| **Objetivo** | Verificar que cada pantalla tiene su música y que las acciones suenan |
| **Materiales, herramientas y software (incluya versiones)** | E-2, Godot 4.7.2, altavoces o audífonos |
| **Condiciones iniciales** | Volúmenes en sus valores predeterminados; juego cerrado |
| **Procedimiento paso a paso** | 1. Abrir el juego y escuchar la música de la portada.<br>2. Entrar al menú y abrir y cerrar OPCIONES: la música del menú no se reinicia.<br>3. Pulsar JUGAR: cambia a la música de selección; al mover el cursor suena un clic.<br>4. Empezar la partida: suena una pista de combate y los ataques del arma.<br>5. Pausar: cambia a la música de selección; al continuar vuelve la pista de combate en el mismo punto.<br>6. Al terminar la ronda, comprobar que la tienda está en silencio. |
| **Resultado esperado** | Cada pantalla cambia de música con un fundido; las pistas no se reinician al ir y volver entre pantallas del mismo grupo. Las rondas siguientes usan otras variantes de combate. Suenan ataques, impactos, compras y avisos sin saturación. |
| **Resultado obtenido** | Evidencia automática: pasan «music catalog scans all thirteen supported stems», «T29: intro plays its own track when present», «Lobby music continues through Statistics → stats_summary», «A2: standard N=7 round 11 uses the expected track (music_var1.wav)», «A2: complete boss bags rotate without immediate repeats, including variant eight», «S33: shop and level-up are silent», «frequent effects sit below the music level» y «three seconds at six weapons saturates at eight combat voices without stealing UI (peak=8 limits=true)». Prueba manual: POR COMPLETAR POR EL EQUIPO (probar a mano). |
| **Estado** | [ ] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | No aplica captura; se recomienda grabar un video corto con audio |
| **Observaciones, errores y correcciones** | **Música repetida:** se escuchaba la misma pista varias veces seguidas. Se cambió a bolsas aleatorias que reproducen todas las variantes antes de repetir y nunca repiten la última; el combate usa una variante distinta por ronda. **Saturación con seis armas:** se limitó cada familia de sonido y se baja el volumen según el número de armas. |

### PR-24 Batería automática de pruebas (smoke test)

| Campo | Información |
|---|---|
| **ID de prueba** | PR-24 |
| **Nombre de la prueba** | Prueba automática de la lógica completa (`tests/smoke.gd`) |
| **Objetivo** | Verificar sin intervención humana las reglas, mecánicas, pantallas y audio del juego |
| **Materiales, herramientas y software (incluya versiones)** | E-1: Windows 11 (26300), Godot 4.7.2.stable.official.ed1daf0bf en modo *headless*, Git Bash 5.3.15 |
| **Condiciones iniciales** | Proyecto importado; sin otras instancias de Godot abiertas |
| **Procedimiento paso a paso** | 1. Abrir Git Bash en la carpeta `brochacho`.<br>2. Ejecutar `bash tools/run_smoke.sh`.<br>3. Esperar a que termine (varios minutos).<br>4. Leer las líneas `CHECKS` y `RESULT` y la ruta del registro. |
| **Resultado esperado** | `exit=0`, `CHECKS: N passed, 0 failed` y `RESULT: 0 failures`, sin `SCRIPT ERROR` ni `Parse Error`. |
| **Resultado obtenido** | 2026-12-06: `exit=0`, **`CHECKS: 2159 passed, 0 failed`**, **`RESULT: 0 failures`**. Cubre, entre otros: 5 personajes y 40 armas, todas las combinaciones de personaje y arma inicial, flujo de menús, Picante y élites, enemigos y jefes, tienda, rarezas, 32 objetos, combinar y reciclar, clases, experiencia y mejoras, pausa, opciones, controles, estadísticas, música, efectos y desbordamiento de texto a 720p, 1080p y 1260p. |
| **Estado** | [x] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Salida de `tools/run_smoke.sh` (registro temporal `brochacho_smoke.*` en la carpeta temporal del sistema) |
| **Observaciones, errores y correcciones** | El registro muestra advertencias «Loaded resource as image file, this will not work on export» de algunas texturas de interfaz; no afectan al juego dentro de Godot, pero deben corregirse antes de exportar un ejecutable (sección 10). En su primera versión, la prueba detectó un fallo de orden al cargar la escena y texto cortado en las tarjetas; ambos se corrigieron. |

### PR-25 Rendimiento en combate denso

| Campo | Información |
|---|---|
| **ID de prueba** | PR-25 |
| **Nombre de la prueba** | Medición de rendimiento con `tests/bench.gd` |
| **Objetivo** | Medir el tiempo por cuadro en las situaciones más exigentes y corregir los tirones |
| **Materiales, herramientas y software (incluya versiones)** | E-1: Windows 11, NVIDIA RTX 5070 Ti, renderizador Forward+, Godot 4.7.2, ventana a 1920 × 1080 y 2560 × 1440, sin VSync |
| **Condiciones iniciales** | Juego sin editor abierto, ventana visible y enfocada |
| **Procedimiento paso a paso** | 1. Ejecutar `godot --path . --script res://tests/bench.gd -- --scenario dense_round --software-stress` (seis armas, hasta 300 enemigos).<br>2. Repetir con `--scenario explosives_chain`, `boss_mariachi`, `boss_carnicero` y `boss_luchador`.<br>3. Anotar promedio, p99 y máximo de `frame_ms`, FPS y llamadas de dibujo. |
| **Resultado esperado** | Promedio por debajo de 8,33 ms (120 FPS) en todos los escenarios. |
| **Resultado obtenido** | Medición registrada durante el desarrollo (no repetida para este documento). Ronda densa a 1440p: 10,41 → **4,16 ms** de promedio (96 → 241 FPS; 1729 → 1126 llamadas de dibujo). Explosivos: 8,18 → 4,87 ms. Mariachi: 2,30 → 1,39 ms. Carnicero: 1,59 → 1,33 ms. Luchador: 1,59 → 1,39 ms. Con 300 élites iniciales: 6,10 ms (164 FPS). |
| **Estado** | [x] Satisfactoria <br> [ ] Parcialmente satisfactoria <br> [ ] No satisfactoria |
| **Evidencias** | Salida de consola de `tests/bench.gd` |
| **Observaciones, errores y correcciones** | **Tirones (*stutter*):** se debían al dibujo de sombras y proyectiles, al cálculo de colisiones y a la carga del suelo y la música al empezar la ronda. Se añadió caché de dibujo, recorte fuera de pantalla, una rejilla espacial de combate y la preparación de la siguiente ronda desde la tienda (`start_wave` bajó de 34,61 a 1,02 ms). Persisten picos aislados al entrar a la tienda. No se midió un ejecutable exportado. |

### 9.2 Cobertura de la matriz

Cada fila de la matriz (sección 8) indica en la columna «Prueba» la ficha que la comprueba: las 33 filas están cubiertas por PR-01 a PR-23. PR-24 (batería automática) y PR-25 (rendimiento) verifican de forma transversal todas las filas.

### 9.3 Resultados

- **Pruebas automáticas:** PR-24 satisfactoria (2159 comprobaciones, 0 fallos el 2026-12-06). PR-25 satisfactoria según la medición registrada. Las simulaciones de IA del Escupidor y del Costalero (PR-07) dieron los valores esperados.
- **Pruebas manuales:** PR-01 a PR-23 tienen evidencia automática equivalente, pero su ejecución a mano queda **por completar por el equipo** antes de la entrega.

## 10. Limitaciones y Trabajo Pendiente

- **Una sola arena** con cuatro variantes de suelo; no hay niveles distintos.
- **Solo teclado y ratón.** No se implementó ni probó el uso de control (gamepad).
- **Probado solo en Windows 11** y ejecutado desde el proyecto de Godot. No hay ejecutable exportado: faltan las plantillas de exportación 4.7.2 en el equipo de pruebas, y algunas texturas de interfaz se cargan como imagen directa (advertencia «this will not work on export»), lo que habría que corregir antes de exportar.
- **El jefe requiere unos 10 minutos de juego** en modo Corto; no hay un atajo de depuración para saltar a la ronda 10.
- La ayuda «Cómo jugar» dice «Sobrevive 10 rondas» también en el modo Estándar.
- La puntuación actual no aparece en el HUD de combate (solo en pausa y en el resumen).
- La calidad de efectos (Bajo / Medio / Alto) existe internamente, pero no está en el menú de opciones.
- Los sonidos de selección (`cursor.wav`, `confirm.wav`, `back.wav`) son provisionales, generados por script.
- El balance no se probó con jugadores externos al equipo.
- La fusión de fichas no tiene una prueba automática específica; se verifica a mano.
- La prueba de juego real (`tests/real_play.gd`) no llegó al jefe y no mide cortes del dispositivo de audio.
- Las herramientas de arte de `tools/` necesitan la carpeta `source_art/`, que no se versiona: solo se pueden regenerar recursos en la máquina del autor.

## Proceso de desarrollo

| Fase | Trabajo realizado |
|---|---|
| 1. Concepto | Idea de un *Brotato* con comida callejera mexicana; documento de diseño (GDD) con referencias de *Brotato*, lista de personajes, armas y objetos en `scripts/data.gd`. |
| 2. Prototipo | Movimiento, ataque automático, zombis que persiguen, monedas, rondas, tienda y jefe con figuras dibujadas por código. Primeras pruebas automáticas (`tests/smoke.gd`). |
| 3. Integración de arte | Sprites, iconos de armas y objetos, suelos y efectos generados con IA a partir de prompts escritos por el equipo; recorte, escalado y ciclos de caminata con scripts de Python (Pillow, numpy). |
| 4. Contenido y mecánicas | Rondas de 60 s, jefe sin cronómetro, enemigos especiales, objetos destructibles, tamales, experiencia y mejoras, niveles de arma, combinar y reciclar, clases, Picante y modo Estándar. |
| 5. Rediseño de interfaz | Estilo de mercado nocturno: cartas de lotería, listones, papel picado; portada, menú, selección de modo, estadísticas, opciones con pestañas y reasignación de teclas; auditoría automática de desbordamiento de texto. |
| 6. Audio | Música OGG por pantalla y por jefe, variantes de combate, *jingles*; efectos por familia de arma con reglas de mezcla; `tools/audio/` para generar efectos provisionales y convertir WAV a OGG (scipy, soundfile). |
| 7. Balance | Presión de aparición continua con topes, élites de presión, vida del jefe calibrada por daño esperado, rarezas y costos de repetir más moderados. |
| 8. Rendimiento | Medición con `tests/bench.gd` y `tests/real_play.gd`; caché de dibujo, recorte fuera de pantalla, rejilla espacial y preparación de recursos antes de la ronda; *hitstop* limitado a la muerte del jefe. |
| 9. Estructura y herramientas | Reorganización de carpetas (`assets/`, `scripts/`, `tests/`, `tools/`), originales de arte fuera del repositorio, nombres en `snake_case`, git y GitHub con ramas por etapa. |
| 10. Pruebas y documentación | Batería automática de 2159 comprobaciones, capturas generadas con `tests/shot.gd`, simulaciones de IA y esta documentación con su generador de PDF. |

**Herramientas utilizadas:** Godot 4.7.2 y GDScript; Python 3.13 con Pillow, numpy, scipy y soundfile para preparar arte y audio; git y GitHub; herramientas de IA para generar arte a partir de los prompts del equipo y como apoyo en la programación; la batería de pruebas `tests/smoke.gd` con `tools/run_smoke.sh`; fpdf2 para el PDF.

## Conclusiones

- Se cumplió el objetivo de un videojuego completo: menús, selección, combate con ataque automático, progresión, tienda, tres jefes, dos modos, seis dificultades, opciones, estadísticas y audio.
- Las pruebas automáticas fueron clave: 2159 comprobaciones permitieron cambiar balance, interfaz y audio sin romper reglas que ya funcionaban.
- Medir antes de corregir fue útil: las simulaciones del Escupidor y el Costalero, y el banco de rendimiento, mostraron problemas reales (3,35 s en lugar de 10,7 s para el primer disparo; 4,16 ms en lugar de 10,41 ms por cuadro) que no eran evidentes al jugar.
- Documentar errores y correcciones (jefe demasiado débil, congelamientos, música repetida, tabla recortada) ayudó a entender el impacto de cada decisión de diseño.
- Queda pendiente completar las pruebas manuales, exportar un ejecutable y probar el balance con jugadores externos.

## Capturas por tomar manualmente

Las figuras actuales provienen de `tests/shot.gd`. Para que las evidencias muestren partidas reales, el equipo debe tomar (por ejemplo, con **Win + Shift + S**) y guardar en `captures/`:

1. Portada y menú en el equipo E-2 (PR-01).
2. Apuntado manual con la mira visible en combate (PR-06).
3. Costalero, Escupidor y Embestidor durante una partida (PR-07).
4. Derrota real con su resumen (PR-08).
5. Fichas fusionadas en una ronda avanzada (PR-09).
6. Tamal recogido con el «+N» verde (PR-15).
7. Zombi élite violeta en Picante 3 (PR-16).
8. Jefe real en la ronda 10 y la victoria obtenida (PR-17).
9. Pantalla completa con el contador de FPS (PR-20).
10. Estadísticas después de jugar (PR-22).

## Antes de entregar

- [ ] Completar **integrantes**, **materia y grupo** y **fecha de entrega** (portada y sección 1).
- [ ] Completar el **equipo de pruebas manuales E-2** (sección 9.1).
- [ ] Ejecutar PR-01 a PR-23, escribir el **Resultado obtenido** real y marcar el **Estado**.
- [ ] Tomar las **capturas propias** de la lista anterior y añadirlas a las evidencias.
- [ ] Volver a ejecutar `bash tools/run_smoke.sh` y actualizar PR-24 si cambia el total.
- [ ] Revisar ortografía y redacción.
- [ ] Generar el PDF con `python tools/docs/build_pdf.py`, revisarlo e **imprimirlo** junto con la rúbrica.

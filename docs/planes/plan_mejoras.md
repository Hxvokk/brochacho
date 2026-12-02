# Plan de mejoras: viabilidad y orden de trabajo

Basado en `docs/proyecto/propuesta_de_mejoras.md` y en el estado real del código (Godot 4, `scripts/main.gd` de ~6.100 líneas, 1.391 pruebas automáticas). Esfuerzo: **S** = una tarea corta (≈1 commit), **M** = una tarea media (≈2 a 3 commits con diseño), **L** = varias tareas encadenadas.

## Resumen de viabilidad

| # | Propuesta | ¿Es posible? | Esfuerzo | Necesita de ti |
|---|---|---|---|---|
| 1a | Cinemática de inicio + «Pulsa para continuar» | Sí | M | Logo del estudio y la maqueta; música de ~3 min |
| 1b | Modo 10 rondas / 20 rondas con selector | Sí, con trabajo de balance | L | Maqueta del selector; decidir las reglas de jefe (ver sección 3) |
| 2a | Ajuste de picantes (curación y cajas en los dos más altos) | Sí | S | Confirmar los valores |
| 2b | Jefes en 10 y 20, frecuencia por picante | Sí | S a M | Decidir la tabla (ver sección 3) |
| 2c | Objetos con aviso previo (X verde) | Sí | S | Nada |
| 2d | Probabilidad de aparición de objetos según picante | Sí | S | Confirmar la tabla |
| 3a | Quitar «Créditos», botón «Salir», botón «Estadísticas» | Sí | S | Decidir qué pasa con los nombres del equipo |
| 3b | Sistema de estadísticas persistentes y su pantalla | Sí | M a L | Maqueta del panel y del desglose |
| 3c | Opciones por pestañas (Sonido, Video, Controles, Jugabilidad) | Sí | M | Maqueta |
| 3d | Rebinding de teclas (J1 y J2) | Sí, con refactor de entrada | M | Maqueta de la pestaña de controles |
| 3e | «Bug» de pantalla completa / ventana | **No hay bug en ventana independiente** (ver abajo) | S | Probar fuera del editor |
| 3f | Calidad gráfica que se aplique de verdad | Sí, con opciones que tengan efecto real | S a M | Elegir qué opciones |
| 4a | Volumen general + música + efectos | Sí | S | Nada |
| 4b | Música por sección (variantes y rotación) | Sí (el sistema ya existe), parte del código falta | S a M | Las pistas |
| 5 | Cooperativo local de 2 jugadores | Sí, pero es el cambio más grande | L (≈ la mitad del esfuerzo total) | Decisiones de reglas y maquetas |

## Lo que ya está hecho y no hay que repetir
- Vista del mapa: «Seguir al jugador» o «Mapa completo» (ya es una opción).
- Resolución de ventana y pantalla completa con F11 (funciona; ver 3e).
- Música por pantalla (lobby, selección, menú/opciones, combate, jefe), jingles de victoria y derrota, silencio en la tienda, y rotación por variantes de hasta 8 pistas por tipo.
- Eventos de aparición con X roja para enemigos.

## Comentarios punto por punto

### 1. Inicio y modos
- **Cinemática:** se puede hacer por código (logo, banderines, luces, texto parpadeante «Pulsa para continuar»), sin video. Si querés una animación ilustrada, hace falta arte (ver «Necesita de ti»).
- **Modo 20 rondas:** hoy `WAVES = 10` está en muchas partes (jefe, barra de progreso, crecimiento de enemigos, precios, XP y recolección). Pasarlo a 10 o 20 según el modo es posible, pero obliga a **rebalancear el escalado** (hoy la vida crece un 18 % por ronda: en la 20 sería excesiva), a **ampliar la barra de progreso del HUD** (20 nodos) y a rehacer las pruebas de equilibrio. Es la parte más delicada después del cooperativo.

### 2. Dificultad, jefes y objetos
- El daño **sí** escala con el picante (ya existe; el documento dice «por confirmar»). Se puede mostrar una tabla clara.
- «Menos curación» se implementa bajando la probabilidad de caída del tamal (0 % en el último picante).
- Sin cajas, piñatas ni canastas en los dos picantes más altos: es un valor en la tabla de picantes.
- **Jefes (propuesta mía):**

| Modo | Jefe | Regla |
|---|---|---|
| 10 rondas | Ronda 10 | Uno al azar |
| 20 rondas | Rondas 10 y 20 | Dos jefes **distintos** (nunca el mismo dos veces en la partida); en picante 4 y 5, el jefe de la ronda 10 llega con refuerzos extra |

- **Objetos (propuesta de tabla):** cantidad base por ronda ×1,0 (Suave), ×0,85, ×0,7, ×0,5 y 0 en los dos últimos. Cada objeto avisa con una X verde durante ≈1 s y después aparece.

### 3. Lobby y opciones
- **Créditos:** puedo quitar el botón y dejar el código sin usar. Pero me dijiste antes que querías los nombres del equipo: ¿los dejo dentro de «Opciones» (al final) o en «Estadísticas»?
- **Estadísticas:** todas las métricas propuestas se pueden medir. Cuesta lo mismo hacerlas todas que unas pocas, porque lo caro es guardar y mostrar. Se guardan en un archivo de usuario y sobreviven entre partidas.
- **Teclas:** hoy el movimiento lee las teclas WASD y flechas directamente. Para reasignarlas hay que pasar a acciones del `InputMap` de Godot; es un refactor acotado, pero afecta al código de movimiento, la pausa y los menús.
- **Pantalla completa / ventana:** lo probé en una ventana independiente: cambia de modo y recupera el tamaño al instante (modo 0 ↔ 3, 1280×720 ↔ 2560×1440). Lo que veías falla casi seguro por correr el juego **dentro del editor de Godot** (ventana embebida), o por una exportación vieja. Hay que probar con el juego exportado o con «Embed Game» desactivado.
- **Calidad gráfica:** como el juego es 2D, las opciones útiles son VSync, límite de FPS, sacudida de pantalla y cantidad de partículas y estelas. Ésas sí cambian lo que ocurre en pantalla. Recomiendo **mantener** el selector de resolución que pediste al principio: no estorba.

### 4. Audio
- **Volumen general:** se agrega un control sobre el canal principal de audio.
- **Selección con 3 variantes:** el juego ya cambia de pista por pantalla; hay que añadir 3 pistas (modo, personaje, arma) con el mismo tempo y tonalidad para que el fundido no se note. Es un cambio chico.
- **Combate de 5 a 7 pistas:** el sistema ya admite hasta 8 variantes del mismo tipo y elige una por ronda sin repetir la anterior.
- **Jefes con 2 pistas cada uno:** hoy hay una pista de jefe común. Falta el código de pista por jefe (el nombre sería `music_boss_<jefe>_var1/2`).
- **Prompts musicales nuevos:** los escribo al arrancar esta parte.

### 5. Cooperativo local (2 jugadores)
Es posible, pero no es una mejora más: toca casi todo.
- El estado de un jugador (vida, armas, ítems, monedas, XP, nivel) hoy vive en un solo bloque. Hay que pasar a **una lista de jugadores**, con monedas y XP separados como pedís.
- Enemigos y armas deben apuntar al jugador más cercano; la cámara sigue el punto medio y hay que limitar la distancia entre jugadores.
- La tienda, la subida de nivel y la muerte necesitan reglas propias (¿se compra por turnos o a la vez? ¿si uno muere, el otro sigue?).
- Entrada: dos esquemas de teclado y mandos, con mezcla posible.
- Hay que rehacer el HUD, la selección de personaje (bloqueando el elegido) y las pruebas automáticas.
- **Orden recomendado:** primero convertir todo a «lista de jugadores» con uno solo, sin cambiar el comportamiento (las pruebas me avisan si algo se rompe), y después agregar el segundo.

## Orden propuesto

1. **Tanda A (rápida, sin diseños nuevos):** tabla de picantes (curación y cajas), aviso con X verde para objetos, volumen general, opciones de calidad con efecto real, código de pista por jefe y 3 variantes de selección, quitar «Créditos» y poner «Salir». Después: los prompts de música nuevos.
2. **Tanda B (con maquetas tuyas):** estadísticas, opciones por pestañas con teclas reasignables, cinemática y pantalla de modos.
3. **Tanda C:** modo de 20 rondas (código y equilibrio).
4. **Tanda D (opcional, la más grande):** cooperativo para 2 jugadores.

Pendientes de la tanda actual (antes de arrancar): títulos curvos en las placas de nombre, nitidez del título y centrado vertical del número de la carta, y la decisión sobre las armas del Churro.

## Decisión: cooperativo local fuera de alcance

El modo cooperativo local de 2 jugadores (Tanda D) queda **fuera del alcance** del proyecto. Se pulen y completan el resto de apartados: estadísticas, opciones por pestañas con teclas reasignables, cinemática de inicio, selector de modo (10 y 20 rondas), modo de 20 rondas y rebalanceo, y la música.
Consecuencia: la pestaña de controles solo necesita las teclas de un jugador (las del "JUGADOR 2" de la maqueta se omiten).

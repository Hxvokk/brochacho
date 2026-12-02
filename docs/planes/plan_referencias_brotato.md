# Análisis de las referencias de Brotato y plan de implementación para Brochacho

Referencias analizadas (`source_art/references/brotato/`): partida (HUD), menú de pausa, tienda, selección de personaje, selección de arma inicial, selección de dificultad, subida de nivel y combinar/reciclar armas.

> Uso: solo como inspiración de diseño (distribución de la interfaz y reglas). No se copian sus imágenes, nombres ni textos. En la documentación se cita a Brotato como inspiración.

## 1. Qué tiene Brotato y qué conviene hacer en Brochacho

| # | Referencia | Qué muestra | Estado hoy en Brochacho | Recomendación | Dificultad |
|---|---|---|---|---|---|
| 1 | `in game` | HUD: barra de vida con números, barra de experiencia con nivel, contador de monedas, título "OLEADA 1" y temporizador grande; arena con borde y fondo oscuro fuera de ella | Barra de vida sin XP, ronda y tiempo en una línea, la arena ocupa toda la pantalla | **Sí**: reordenar HUD (vida, XP/nivel, monedas arriba a la izquierda, ronda y tiempo grande arriba al centro) y dibujar la arena con borde | Baja |
| 2 | `menu` (pausa) | Botones Continuar / Reiniciar / Terminar / Opciones / Volver al menú, velocidad de juego, lista de armas y objetos, panel de estadísticas, barra de progreso de oleadas | Solo pausa con texto | **Sí**: menú de pausa con Continuar, Reiniciar, Volver al menú, lista de armas y panel de estadísticas. **Opcional**: velocidad 1x/1.5x/2x y barra de progreso de rondas. **No**: Códice, Opciones avanzadas | Baja a media |
| 3 | `tienda` | 4 tarjetas con icono, nombre, etiquetas, estadísticas en verde/rojo y precio; botón **Bloquear** por tarjeta; **Repetir** con costo; inventario de objetos y armas; panel de estadísticas; botón "Ir (Oleada N)" | Tarjetas simples, reroll abajo, sin bloqueo ni estadísticas | **Sí**: es lo que más se nota. Tarjetas con tipo (cuerpo a cuerpo/distancia), números de daño, alcance y cadencia; **Bloquear**; panel de estadísticas; inventario de armas | Media |
| 4 | `seleccion de personajes` | Cuadrícula de retratos, vista grande con bonos y arma inicial, "Al azar" | 5 tarjetas simples | **Sí, versión corta**: tarjetas + panel grande con sprite, bonos y arma inicial. **Sí**: botón "Al azar". **No**: cuadrícula de 60 personajes, bloqueos, cooperativo, infinito | Baja a media |
| 5 | `seleccion de arma inicial` | Cuadrícula de armas, con panel de estadísticas del arma elegida | Arma inicial fija por personaje | **Sí** (es la opción A que quedó pendiente): elegir 1 de las 8 armas del personaje antes de la ronda 1, con su panel de estadísticas. Los iconos ya existen | Media |
| 6 | `seleccion de dificultad` | Peligro 0 a 5, con efectos | Una sola dificultad | **Sí, versión corta**: 3 niveles (Peligro 0, 1, 2) que suben vida y daño de enemigos y la cantidad de zombis. Fácil de explicar en la documentación | Baja |
| 7 | `seleccion de aumento de stats` | Al subir de nivel, elegir 1 de 4 mejoras de estadísticas; botón Repetir | Las mejoras solo se compran en la tienda | **Sí**: es el bucle central de Brotato. Los zombis sueltan experiencia, se sube de nivel y se elige 1 de 4 mejoras | Media |
| 8 | `opcion de combinar la misma arma` | Al tener armas repetidas: Combinar (sube de nivel) / Reciclar (+monedas) / Cancelar; bonos por etiqueta (2), (3)… | No hay | **Sí, versión corta**: Combinar dos iguales sube el arma a nivel II o III (más daño) y Reciclar devuelve monedas. **No**: bonos por etiquetas | Media a alta |

## 2. Qué NO recomiendo y por qué
- Códice, logros, desbloqueo de personajes, modo cooperativo, modo infinito, árboles neutrales, élites y hordas: mucho trabajo y no suman a la nota. Sí cuenta que lo documentado funcione.
- Muchas estadísticas (maldición, elemental, ingeniería, suerte…): con 7 o 8 basta para que el panel luzca y el código siga simple.
- Cambiar la cámara o la arena a algo no cuadrado.

## 3. Estadísticas propuestas para el panel
Vida máx., regeneración, daño %, daño cuerpo a cuerpo, daño a distancia, velocidad de ataque, probabilidad de crítico, armadura, velocidad de movimiento. Hoy ya existen 5 (vida, regeneración, daño, velocidad de ataque, velocidad); faltan **crítico** y **armadura**, que son sencillas.

## 4. Plan por etapas (de menor a mayor costo)

Cada etapa termina con la prueba automática en verde (`tests/smoke.gd`) y una captura revisada. Se actualiza `docs/documentacion.md` al cerrarla.

| Etapa | Contenido | Esfuerzo | Depende de |
|---|---|---|---|
| **E1. HUD y arena** | Nuevo HUD (vida con números, XP/nivel, monedas, ronda y tiempo), arena con borde, panel de pausa con botones y estadísticas | 1 sesión | nada |
| **E2. Selección de partida** | Pantalla de personaje con panel grande, "Al azar", elección del arma inicial (8 armas), elección de Peligro 0 a 2 | 1 a 2 sesiones | iconos de armas (ya están) |
| **E3. Tienda mejorada** | Tarjetas con tipo y estadísticas coloreadas, **Bloquear**, "Repetir" arriba con costo, inventario de armas, panel de estadísticas, "Ir (Ronda N)" | 1 a 2 sesiones | E1 (panel de estadísticas) |
| **E4. Experiencia y niveles** | Los zombis sueltan XP, barra de nivel, al subir elegir 1 de 4 mejoras (con repetir), nuevas estadísticas crítico y armadura | 1 a 2 sesiones | E1 |
| **E5. Combinar y reciclar** | Armas repetidas: Combinar a nivel II/III o Reciclar por monedas | 1 a 2 sesiones | E3 |
| **E6. Pulido** | Velocidad de juego, barra de progreso de rondas, tipografía y estilos de los paneles, sonidos de interfaz | 1 sesión | E1 a E5 |

**Orden recomendado:** E1, E3, E2, E4, E5 y E6. Si el tiempo se acaba, lo mínimo que más sube la nota de "Diseño y desarrollo" es E1, E2 y E3.

## 5. Recursos gráficos que podrías generar (opcional, sin violencia)
Ayudarían al aspecto, pero no son obligatorios, porque puedo dibujar los paneles con código:
1. Iconos de estadísticas, 9 en una hoja de 3×3: corazón, escudo, espada, arco, rayo, botas, ojo (crítico), regeneración y moneda.
2. Icono de moneda o "material" y de experiencia.
3. Fondo de la arena (textura de suelo oscuro) y fondo de los menús.
4. Retratos pequeños de cada personaje (puedo recortarlos de los sprites actuales).

Dime si quieres los prompts para Gemini o ChatGPT.

## 6. Decisiones que necesito de ti
1. ¿Hacemos E1 a E3 primero y vemos cuánto tiempo queda, o prefieres definir ya todo el alcance (E1 a E5)?
2. Arma inicial: ¿eliges entre las 8 del personaje (recomendado), o queda fija?
3. ¿Los iconos de estadísticas los generas tú o uso símbolos hechos por código?

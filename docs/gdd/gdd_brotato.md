# GDD de referencia: mecánicas de Brotato y adaptación al proyecto

## Contexto y estado actual
El proyecto es un roguelite de supervivencia cenital con temática de comida mexicana y estética de novela gráfica oscura. Taco al Pastor es uno de los personajes. Los sprites de personajes, enemigos y armas ya existen; no deben reemplazarse sin necesidad. Falta pulir animaciones de personajes y enemigos, diseño, animaciones y sonidos de armas, estadísticas de ítems, diseño visual y estadísticas de habilidades. Antes de modificar código, inspeccionar la implementación existente, identificar qué funciona y conservarlo. No asumir motor, arquitectura ni funcionalidades no verificadas. Los números y fórmulas propuestos aquí son ejemplos de balance, no requisitos ni una reproducción exacta del código de Brotato.

## 1. Bucle principal
Brotato combina movimiento manual, combate automático, supervivencia por tiempo, recolección, mejoras y economía. Las decisiones inmediatas son esquivar y posicionarse; entre oleadas, comprar y mejorar; a largo plazo, construir sinergias.

```mermaid
flowchart TD
 A[Personaje y arma inicial] --> B[Oleada]
 B --> C[Combatir, esquivar, recolectar]
 C --> D{Sobrevive?}
 D -->|No| E[Derrota]
 D -->|Sí| F[Recompensas y niveles]
 F --> G{Última oleada?}
 G -->|No| H[Tienda]
 H --> B
 G -->|Sí| I[Victoria o infinito]
```

## 2. Movimiento y control
Movimiento libre 360 grados con WASD, flechas o joystick; atacar al moverse o permanecer quieto; límites de arena; sin salto, dash, parry o resistencia como mecánicas centrales del juego base. Normalizar el vector para impedir ventaja diagonal, preservar intensidad analógica si corresponde. Velocidad final = velocidad base × (1 + velocidad porcentual/100). Posición += dirección × velocidad × deltaTime. Ejemplo base 200: -25% = 150; -10% = 180; 0% = 200; +10% = 220; +25% = 250; +50% = 300.

Estrategias: circular para agrupar enemigos, atravesar huecos antes de quedar rodeado, recorrer perímetro, volver por materiales. Los recursos obligan a asumir riesgos en lugar de correr siempre en círculos.

![Diagrama de movimiento](diagramas/02_movimiento_y_control.png)

## 3. Combate automático
Normalmente seis armas independientes, duplicables, con excepciones por personaje. Cada una tiene daño base, cooldown, alcance, crítico, multiplicador crítico, retroceso, escalado, clase, rareza, tipo de ataque y efectos. Seleccionar enemigo válido cercano al estar lista; orientar, animar, generar impacto/proyectil y reiniciar cooldown. Sin cooldown global. Brotato también permite apuntado manual opcional.

```pseudo
WeaponUpdate(dt):
  remaining -= dt
  if remaining > 0: return
  target = FindNearestEnemyWithinRange()
  if target == null: return
  ExecuteAttack(target)
  remaining = CalculateCooldown()
```

Cuerpo a cuerpo: barrido en arco y estocada lineal; registrar enemigos golpeados por ataque para no aplicar daño cada frame. Limpiar registro al iniciar ataque. Proyectiles: dirección, velocidad, daño, vida útil; normal desaparece al impactar; perforación atraviesa objetivos; rebote busca otro; explosión daña área; dispersión genera abanico. Posibles extensiones: retorno, daño periódico, cadenas, estructuras. Definir orden de rebote/perforación y evitar golpear repetidamente por error.

![Armas y patrones](diagramas/03_combate_automatico.png)

## 4. Estadísticas
| Estadística | Función |
|---|---|
| Vida máxima | Capacidad de salud |
| Regeneración | Curación pasiva periódica |
| Robo de vida | Probabilidad de curar un punto al impactar, con límite temporal |
| Daño % | Multiplicador general |
| Daño melee | Escalado cuerpo a cuerpo |
| Daño ranged | Escalado a distancia |
| Daño elemental | Escalado elemental |
| Velocidad de ataque | Frecuencia de ataques |
| Crítico | Probabilidad de crítico |
| Ingeniería | Potencia de estructuras |
| Alcance | Distancia de ataque |
| Armadura | Reduce daño |
| Esquiva | Probabilidad de evitar daño |
| Velocidad | Movimiento |
| Suerte | Botín y rareza |
| Recolección | Ingresos al final de oleada |

Daño simplificado: D = (B + M×sm + R×sr + E×se) × (1 + P/100). B es base; M/R/E estadísticas planas; sm/sr/se coeficientes; P daño porcentual. Ejemplo B=10, M=8, sm=1, P=25: 22.5 por golpe. Crítico 2×: 45. Con cooldown base 1 s y velocidad de ataque +20%, cooldown 0.833 s; con 10% crítico, DPS teórico 29.7. DPS = daño × (1 + probabilidad crítica × (multiplicador−1)) / cooldown. No incluye animaciones, fallos ni múltiples objetivos.

Cooldown = base/(1+velocidadAtaque/100), con límites para evitar cero. Para base 1 s: -50% = 2 s; 0% = 1 s; +50% = 0.67 s; +100% = 0.5 s; +200% = 0.33 s. Crítico total = clamp(crítico arma + crítico jugador, 0, 100). Tirar RNG por impacto elegible.

Armadura positiva: reducción = A/(15+A); daño recibido = daño original × (1−reducción). Armadura negativa requiere fórmula separada. Esquiva normalmente limitada a 60%, con excepciones. Regeneración favorece defensa; robo de vida favorece ataques rápidos y no equivale a porcentaje del daño.

| Armadura | Reducción | Daño de golpe de 30 |
|---:|---:|---:|
|0|0%|30|
|5|25%|22.5|
|10|40%|18|
|15|50%|15|
|30|66.7%|10|
|60|80%|6|

Estadísticas secundarias: radio de recolección, cantidad y velocidad de enemigos, experiencia, precios, tamaño y daño explosivo, perforación, rebotes, daño de perforación, curación de consumibles, multiplicador de materiales, cantidad de proyectiles, propagación de quemadura. Revisar cuáles ya existen y no añadir todas obligatoriamente.

## 5. Armas
| Tipo | Ventaja | Desventaja |
|---|---|---|
| Melee | Varios objetivos | Cercanía |
| Disparo rápido | DPS constante | Bajo daño individual |
| Pesado | Alto impacto | Cooldown largo |
| Dispersión | Grupos | Precisión |
| Explosivo | Área | Lentitud |
| Elemental | Daño sostenido | Eliminación tardía |
| Soporte | Utilidad | Menos daño |
| Ingeniería | Control territorial | Escalado especializado |

Cuatro niveles: I común (gris), II azul, III morado, IV rojo. Ejemplo daño/cooldown: 10/1.2, 15/1.1, 22/1, 32/0.9. Dos armas idénticas del mismo nivel se combinan en una superior y liberan espacio; cuatro I equivalen a una III, ocho I a una IV. Comparar beneficio de dos ciclos independientes frente a uno mejorado. Mejoras pueden modificar daño, cooldown, alcance, retroceso, crítico, escalado y efectos.

```mermaid
flowchart TD
 A[Arma I] --> C[Arma II]
 B[Arma I] --> C
 D[Arma I] --> F[Arma II]
 E[Arma I] --> F
 C --> G[Arma III]
 F --> G
```

Clases de referencia: Blade (melee/robo de vida), Gun (alcance), Heavy (daño), Precise (crítico), Primitive (vida), Medical (regeneración), Explosive (tamaño explosión), Support (recolección), Tool (ingeniería), Unarmed (esquiva). Propuestas temáticas: Utensilios, Picantes, Improvisadas, Callejeras, Pesadas, Curativas, Mecánicas. Ejemplo Utensilios: 1 arma sin bono, 2 a 6 armas otorgan +2 a +6 melee. Revisar las clases existentes antes de añadir nuevas.

### Pulido de armas existentes
Inventariar sprites, pivotes, orientación, escala, hitboxes, animación de preparación/impacto/recuperación, destellos, estelas, retroceso, proyectiles y sonidos. Sincronizar impacto real con frame de contacto. Evitar que el arma tape al personaje o que el efecto visual exceda la zona real. Cada arma debe tener identidad sonora y patrón reconocible; reutilizar animaciones cuando sea razonable.

## 6. Enemigos e IA
| Arquetipo | Comportamiento | Función |
|---|---|---|
| Básico | Persigue | Presión de multitud |
| Corredor | Persigue rápido | Castigar baja movilidad |
| Pesado | Lento y resistente | Bloquear rutas |
| Embestidor | Anticipa y carga | Reacción |
| Tirador | Mantiene distancia y dispara | Romper movimiento circular |
| Invocador | Genera enemigos | Prioridad |
| Soporte | Mejora aliados | Amenaza colectiva |
| Portador de botín | Huye | Riesgo/recompensa |

```mermaid
flowchart TD
 A[Aparición] --> B[Persecución]
 B --> C[Preparación]
 C --> D[Ataque]
 D --> E[Recuperación]
 E --> B
 B --> F[Recibir daño]
 F -->|Vivo| B
 F -->|Muerto| G[Botín]
```

Separación ligera: dirección hacia jugador + fuerza de separación + corrección de obstáculos. Evitar superposición total y bloqueos. Daño por contacto con invulnerabilidad temporal (ejemplo 0.4–0.6 s), parpadeo y feedback. Pulir sprites existentes con estados idle, movimiento, preparación, ataque, impacto y muerte según necesidad; anticipación visual clara y hitboxes coherentes.

## 7. Oleadas
Sobrevivir al temporizador, no necesariamente matar a todos. Referencia de duración: oleadas 1–9: 20,25,30,35,40,45,50,55,60 s; 10–19: 60 s; 20: 90 s. Total aproximado 17.5 minutos activos. Verificar variantes de versión y modo.

| Oleada | Propuesta |
|---|---|
|1|Básicos|
|2|Más básicos|
|3|Corredores|
|4|Pesados|
|5|Multitudes|
|6|Tiradores|
|7|Corredores y tiradores|
|8|Embestidores|
|9|Multitudes grandes|
|10|Mezcla intermedia|
|11|Élite/horda|
|12|Soporte|
|13|Resistentes|
|14|Invocadores|
|15|Élite/horda|
|16|Combinaciones peligrosas|
|17|Avanzados|
|18|Élite/horda|
|19|Multitud avanzada|
|20|Jefe y enemigos|

```json
{"wave":8,"duration":55,"maxAliveEnemies":80,"spawnGroups":[{"enemy":"basic","startTime":0,"endTime":55,"interval":2,"amount":4},{"enemy":"runner","startTime":10,"endTime":55,"interval":5,"amount":3},{"enemy":"charger","startTime":25,"endTime":50,"interval":8,"amount":2}]}
```

Apariciones distribuidas, indicadores rojos en suelo antes de activar enemigos, límites simultáneos, evitar aparición injusta sobre jugador. Vida final = (vida base + crecimiento × (oleada−1)) × dificultad; daño equivalente. Crecimiento por arquetipo; no incrementar velocidad sin control.

## 8. Élites, hordas y jefes
Horda comprueba daño de área; élite comprueba reacción y daño sostenido. Patrones: embestidas, radial, abanico, disparo dirigido, explosiones anticipadas, invocaciones, zonas persistentes. Fases propuestas: 100–75% básicos, 75–50% patrón nuevo, 50–25% combinaciones, 25–0% presión. Mantener advertencias legibles. En Brotato sobrevivir al final puede bastar sin matar al jefe; decidir si se conserva esa regla.

![Patrones de jefe](diagramas/08_elites_hordas_y_jefes.png)

## 9. Materiales, experiencia y economía
Eliminar enemigo → material en suelo → entrar en radio → atracción → dinero y experiencia. Ejemplo botín básico 1, corredor 1, tirador 2, pesado 3, invocador 5, portador 8, élite especial. Atracción rápida para recoger en movimiento. Los materiales abandonados pasan a reserva y se recuperan con recolecciones futuras: reserva 20, recoger uno da 2 y reduce reserva a 19; tras otros seis queda 13. Conservar valor al agrupar pickups.

Recolección positiva genera dinero y experiencia al final y crece aproximadamente 5% con redondeo hacia arriba en modo normal. Ejemplo empezando en 20: 20,21,23,25,27,29,31,33,35,37,39,41,44,47,50,53,56,59,62,66. Invertir temprano beneficia economía pero sacrifica poder inmediato. Ajustar junto a precios.

## 10. Experiencia y nivel
Al alcanzar umbral, subir nivel, conservar XP sobrante y registrar mejora pendiente sin interrumpir combate. Al terminar oleada mostrar normalmente cuatro opciones, resolver una por nivel pendiente. Ejemplo: +4 melee, +3% esquiva, +6 vida, +5% crítico. Umbral propuesto = 10+5(nivel−1)+0.5(nivel−1)^2. Definir rarezas, reroll y resolución de múltiples niveles.

## 11. Tienda
Comprar armas y objetos, consultar estadísticas e inventario, combinar, reciclar armas, bloquear ofertas, reroll, iniciar siguiente oleada. Sin límite de tiempo obligatorio. Ofertas ponderadas por oleada, rareza, suerte, armas y clases actuales, restricciones, objetos únicos. Mantener variedad. Reroll ilustrativo 5,8,11,14,17; bloquear conserva oferta entre rerolls y oleadas. Precio final = base × multiplicador oleada × rareza × modificador jugador. Ajustar inflación a ingresos.

Ejemplo tienda con 100 materiales: cuchillo 25 (+8 daño base), habanero 30 (+4 elemental), sartén 35 (+15 base), mandil 22 (+3 armadura, −2% velocidad). Alternativas: salsa 28 (+8% daño), limón 20 (+3 regeneración), molcajete 42 (+25 base), botas 25 (+5% velocidad). Validar fondos, capacidad y restricciones antes de cobrar; compra atómica; mostrar comparaciones y razón de bloqueo.

## 12. Ítems pasivos y builds
No ocupan espacios de armas. Tipos: estadístico, condicional, reactivo, ofensivo, económico, curativo, generador y modificador. Ejemplos: salsa +15% daño/−3 regeneración; molcajete +5 armadura/−8% velocidad; limón +10% velocidad ataque/−2 melee; bolsa +12 recolección/−5% daño. Acumulación ilimitada, limitada o única. No reemplazar ítems existentes: auditar cada uno, rareza, precio, ventajas, penalizaciones, sinergias, límites y utilidad por fase.

Eventos: OnWaveStart, OnWaveEnd, OnAttack, OnHit, OnCriticalHit, OnEnemyKilled, OnPlayerDamaged, OnPlayerDodge, OnMaterialCollected, OnConsumableCollected, OnLevelUp, OnItemPurchased, OnWeaponEquipped. Ejemplos: explosión al matar, daño extra al crítico, espinas al recibir daño, ingresos al finalizar, curación adicional. Evitar recursión infinita con etiquetas de origen y límites de activación.

## 13. Consumibles y botín
Consumibles curan; permitir que permanezcan cuando vida completa si encaja con el diseño. Tamal como posible curativo. Brotato tiene árboles destructibles; adaptación: cajas, canastas, piñatas, barriles y costales. Diferenciar de enemigos, recibir ataques, generar botín. Cajas especiales permiten conservar objeto o reciclar por dinero entre oleadas.

## 14. Personajes y habilidades
Personajes cambian reglas, no solo apariencia: estadísticas iniciales, ventajas, desventajas, armas iniciales, afinidades, restricciones y habilidades. Arquetipos: combatiente, tirador, tanque, veloz, comerciante, ingeniero, elementalista, berserker. Ejemplo no definitivo Taco al Pastor: 15 HP, 6 armas, +3 melee, +10% velocidad ataque, +5% robo vida, −3 ranged, −10% alcance; Furia del trompo: cada quinto ataque melee genera barrido. No sustituir diseño actual sin revisar.

### Pulido de habilidades existentes
Documentar cada habilidad: personaje, activación pasiva/activa/condicional, efecto, objetivo, área, duración, cooldown, escalado, coste si existe, límites, interacciones, icono, animación, VFX, SFX, señal de disponibilidad y descripción. Diseñar identidad visual coherente con novela gráfica. Diferenciar efectos amistosos y hostiles. Probar daño, frecuencia, utilidad contra grupos/jefes, sinergias y casos extremos. No imponer habilidades activas nuevas si el proyecto ya tiene otro modelo.

## 15. Dificultad y progresión
Propuesta peligro 0 estándar, 1 resistencia, 2 élites, 3 composiciones complejas, 4 agresividad, 5 jefes avanzados; no es tabla exacta de Brotato. Reiniciar nivel, armas, ítems, dinero, stats, oleada y vida en cada run; conservar desbloqueos, logros, récords y configuración. Preferir desbloqueos de posibilidades frente a aumentos permanentes obligatorios. Infinito opcional: escalar enemigos y registrar oleada máxima; balance separado para acumulación extrema.

## 16. Arena y cámara
Arena compacta, centro despejado, decoración perimetral de mercado, límites claros, evitar obstáculos excesivos. Cámara suave y limitada, visibilidad de jugador, amenazas, proyectiles, recursos e indicadores. Evitar zoom brusco. Suelo oscuro de bajo contraste para destacar señales de combate.

## 17. HUD
Vida actual/máxima, XP, nivel, materiales, oleada, temporizador, mejoras pendientes, números de daño y pausa. No saturar con todas las estadísticas durante combate. Mostrar estados de habilidades si procede.

![Boceto HUD y arena](diagramas/17_interfaz_hud.png)

## 18. Game feel
Golpe: destello breve; crítico: número destacado; muerte: partículas; daño jugador: parpadeo; curación: partículas verdes y sonido; aparición: marca de suelo; explosión: expansión; mejora: destello de rareza; vida crítica: indicador moderado. Sonidos cortantes para cuchillo, graves para molcajete, variación de tono, límites de voces y prioridades. Hitstop breve reservado para impactos importantes, no todos los golpes. Vibración de cámara moderada y configurable. Pulir animaciones existentes con anticipación, contacto y recuperación; comprobar que animaciones no alteren injustamente control o cooldown.

## 19. Arquitectura técnica
```mermaid
flowchart TD
 GM[Run Manager] --> WM[Wave Manager]
 GM --> SM[Shop Manager]
 GM --> PM[Progression Manager]
 WM --> ES[Enemy Spawner]
 ES --> EN[Enemy System]
 PL[Player Controller] --> ST[Stats System]
 PL --> WS[Weapon System]
 PL --> HE[Health System]
 WS --> CO[Combat System]
 ST --> CO
 CO --> EN
 EN --> MS[Material System]
 MS --> PM
 MS --> EC[Economy System]
 EC --> SM
 SM --> INV[Inventory System]
 INV --> ST
 INV --> WS
 CO --> EV[Event System]
 EV --> EF[Item Effect System]
 EF --> ST
 EF --> CO
```

Responsabilidades: Run controla estados; Player entrada y movimiento; Stats cálculo; Health daño/curación; Weapon ciclos; Combat resolución; Enemy IA; Spawner generación; Wave temporizador; Material recolección; Economy fondos; Progression XP; Shop ofertas; Inventory equipamiento; Item Effect efectos; Event comunicación; Save persistencia; Audio prioridades; Object Pool reutilización. Añadir sistema de habilidades si no existe. Adaptar a arquitectura actual sin refactor innecesario.

```mermaid
flowchart TD
 A[Menú] --> B[Personaje] --> C[Arma inicial] --> D[Preparar] --> E[Combate]
 E --> F{Resultado}
 F -->|Muere| G[Derrota]
 F -->|Sobrevive| H[Recompensas]
 H --> I{Última?}
 I -->|No| J[Mejoras] --> K[Tienda] --> E
 I -->|Sí| L[Victoria]
 L --> M[Infinito opcional] --> J
 G --> N[Resumen] --> A
 L --> N
```

En tienda detener combate, spawns y cooldowns; resolver transiciones una sola vez.

## 20. Diseño basado en datos
```json
{"id":"kitchen_knife","name":"Cuchillo de cocina","attackType":"melee_swing","classes":["utensil","precise"],"tiers":[{"tier":1,"baseDamage":8,"cooldown":1.2,"range":70,"criticalChance":5,"criticalMultiplier":2,"knockback":3,"scaling":{"meleeDamage":1},"basePrice":15},{"tier":2,"baseDamage":13,"cooldown":1.1,"range":75,"criticalChance":8,"criticalMultiplier":2,"knockback":4,"scaling":{"meleeDamage":1},"basePrice":30}]}
```
```json
{"id":"spicy_sauce","tier":2,"basePrice":25,"stackable":true,"maxStacks":5,"modifiers":[{"stat":"damagePercent","operation":"add","value":10},{"stat":"hpRegeneration","operation":"add","value":-2}],"effects":[],"tags":["offensive","elemental"]}
```
```json
{"id":"explosive_chili","tier":3,"basePrice":45,"stackable":false,"effects":[{"trigger":"onEnemyKilled","chance":0.15,"action":"spawnExplosion","parameters":{"baseDamage":15,"radius":100,"elementalScaling":0.5,"canTriggerOtherEffects":false}}]}
```
```json
{"id":"basic_enemy","behavior":"chase","baseHealth":10,"healthGrowth":3,"baseDamage":2,"damageGrowth":0.5,"movementSpeed":95,"contactDamage":true,"knockbackResistance":0.1,"materialDrop":1,"consumableDropChance":0.02}
```

Ejemplos, no sustituir datos existentes. Separar definiciones inmutables de estado de partida. Validar identificadores y referencias.

## 21. Optimización
Object pooling: activar entidad, usar, desactivar y reiniciar estado antes de reutilizar. Aplicar a enemigos, proyectiles, números, materiales, partículas, explosiones e indicadores. Seis armas × 150 enemigos × 60 FPS = 54,000 comprobaciones/s; buscar solo cuando lista, usar distancia cuadrada, cache y partición espacial si hace falta. Actualizar IA a intervalos controlados. Límites de prueba: 100 enemigos, 50 materiales visibles, 300 proyectiles, 60 números, 12–20 sonidos. Agrupar materiales sin perder valor. Medir antes de optimizar.

## 22. Balance
Daño → más muertes → más materiales → más compras → más daño. Equilibrar economía, supervivencia y presión. TTK aproximado = vida/DPS. No evaluar solo DPS individual.

| Arma | Daño | Cooldown | DPS | Objetivos |
|---|---:|---:|---:|---|
| Cuchillo |10|0.5|20|1–3|
| Sartén |25|1.5|16.7|1–5|
| Resortera |8|0.25|32|1|
| Bomba |40|2.5|16|Área|

Builds: melee (daño, velocidad, armadura), ranged (daño, alcance), crítico, tanque, esquiva, robo de vida, elemental, explosiva, ingeniería, economía. Probar múltiples semillas, dificultades, personajes y fases. Registrar daño por arma, materiales, compras, muertes, daño recibido, curación, tiempo de eliminación y causas de derrota. Ajustar ítems y habilidades existentes de forma iterativa.

## 23. Orden de implementación y revisión
- [ ] Auditar código, sprites, armas, ítems y habilidades existentes; identificar faltantes.
- [ ] Verificar movimiento, arena, cámara, ataque automático, vida, daño y muerte.
- [ ] Verificar spawns, temporizador, materiales, XP, HUD y transiciones.
- [ ] Verificar seis espacios, cooldown independiente, escalado, rareza, combinación y clases.
- [ ] Verificar tienda, compra, pasivos, reroll, bloqueo, eventos y sinergias.
- [ ] Pulir animaciones de personajes y enemigos existentes.
- [ ] Pulir armas existentes: animaciones, sonidos, VFX, hitboxes.
- [ ] Revisar stats de ítems, precios, rarezas y acumulación.
- [ ] Diseñar visualmente habilidades y pulir stats e interacciones.
- [ ] Verificar consumibles, destructibles, élites, hordas y jefe.
- [ ] Revisar dificultad, desbloqueos, resumen, audio, rendimiento y balance.

## 24. Alcance de referencia (no reemplaza contenido existente)
| Contenido | Prototipo | Primera versión | Ampliada |
|---|---:|---:|---|
| Personajes |1|3|10+|
| Armas |3|12|30+|
| Ítems |5|25|100+|
| Enemigos |2|8|20+|
| Oleadas |5|20|20 + infinito|
| Élites |0|2|6+|
| Jefes |0|1|3+|
| Arenas |1|1|Varias|
| Clases |2|5|10+|
| Dificultades |1|3|6|

## 25. Conservar y diferenciar
Conservar como referencia: combate automático, movimiento libre, oleadas, armas independientes, rarezas, combinación, tienda, materiales como XP/dinero, ventajas y penalizaciones, sinergias y desbloqueos. Diferenciar personajes, habilidades, armas, ítems, enemigos, jefes, escenarios, interfaz, música y sonidos. Ajustar fórmulas y balance mediante pruebas. No añadir dash, fabricación o múltiples monedas sin justificación.

## 26. Errores a evitar
1. Cooldown global compartido.
2. Spawns sin advertencia encima del jugador.
3. Enemigos idénticos en comportamiento.
4. Ítems siempre positivos sin decisiones.
5. Armas diferenciadas solo por daño.
6. Vida enemiga excesiva.
7. Esquiva permanente al 100%.
8. Economía sin límites.
9. Efectos recursivos infinitos.
10. Pérdida de materiales por límites técnicos.
11. Escenario que oculta amenazas.
12. Código central modificado por cada nuevo objeto.
13. Interrupciones constantes del combate.
14. Priorizar cantidad de contenido sobre diversión.

## Conclusión
El núcleo es movimiento y supervivencia, armas independientes, builds y economía limitada. El proyecto ya dispone de sprites y contenido: priorizar auditoría, pulido audiovisual y balance, no recreación. Las propuestas no son decisiones definitivas. No se ha inspeccionado el código ni los sprites actuales en esta conversación.

## Referencias y fotografías de referencia externas
Las capturas originales de la respuesta interactiva no están disponibles como archivos exportables. Estas páginas contienen capturas y referencias visuales del juego; los diagramas adjuntos son esquemas originales, no capturas de Brotato.
- [Capturas oficiales de Brotato en Steam](https://store.steampowered.com/app/1942280/Brotato/)
- [Wiki de Brotato](https://brotato.wiki.spellsandguns.com/)
- [Estadísticas](https://brotato.wiki.spellsandguns.com/Stats)
- [Armas](https://brotato.wiki.spellsandguns.com/Weapons)
- [Clases](https://brotato.wiki.spellsandguns.com/Weapon_Classes)
- [Materiales](https://brotato.wiki.spellsandguns.com/Materials)
- [Enemigos](https://brotato.wiki.spellsandguns.com/Enemies)
- [Tienda](https://brotato.wiki.spellsandguns.com/Shop)
- [Personajes](https://brotato.wiki.spellsandguns.com/Characters)
- [Game Design Lab](https://teemo.dev/game-design/brotato/wiki/)

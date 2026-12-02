# Propuesta de Mejoras y Nuevas Funcionalidades del Juego

## 1. Pantalla de inicio, cinemática y flujo de partida
* **Animación de entrada:** Al abrir el juego, mostrar una cinemática o animación inicial (similar a la introducción de *Brotato*) que presente el logo del estudio, elementos temáticos del juego y el aviso *"Pulsa para continuar"* antes de pasar a la interfaz del lobby.
* **Modos de juego (10 vs. 20 rondas):** Al pulsar *"Jugar"* y antes de entrar a la selección de personaje, abrir un selector para elegir entre **Modo Corto (10 rondas)** —ideal para partidas rápidas— o **Modo Estándar (20 rondas)**, al estilo clásico de *Brotato*.

---

## 2. Dificultades ("Picantes"), jefes y spawn de objetos
* **Ajuste de dificultades:** Revisar y equilibrar el escalado entre los niveles de picante (actualmente enfocado en cantidad y vida de enemigos, y por confirmar/ajustar en daño). En las dificultades más altas (penúltima y última), reducir la probabilidad/porcentaje de curación y desactivar el *spawn* de cajas del tesoro, piñatas y canastas de verduras.
* **Aparición y frecuencia de jefes:** En el modo de 10 rondas, el jefe aparece en la ronda 10 (ronda final). En el modo de 20 rondas, definir si aparece un jefe en la ronda 10 y otro en la 20, o cómo distribuirlos, considerando además cómo varía su frecuencia según el nivel de picante y cada cuántas rondas aparecen para evitar que se vuelva repetitivo, dado que el juego cuenta con solo 3 jefes.
* **Aparición telegrafiada de objetos:** En lugar de aparecer de golpe al iniciar la ronda, los objetos recolectables (piñata, canasta de verduras y caja del tesoro) deben anunciarse en el mapa con una señal visual previa (como una **X verde**), siguiendo la lógica de *Brotato*.
* **Escalado de probabilidad:** Vincular la probabilidad de *spawn* de estos objetos al nivel de picante seleccionado, reduciendo sus tasas conforme sube la dificultad. Definir una fórmula o tabla clara para balancearlo.

---

## 3. Interfaz del lobby y menú de opciones
* **Ajustes en el lobby:** Quitar el botón de *Créditos* (no requerido para el proyecto) para liberar espacio y colocar un botón de **Salir / Cerrar juego** al final, junto con un nuevo botón y panel de **Estadísticas (Stats)**.
* **Sección de estadísticas:** Incluir un resumen general y vistas detalladas (por ejemplo, al hacer clic en enemigos eliminados, desplegar un desglose por tipo de enemigo). Métricas propuestas:
  * Enemigos eliminados (total y por tipo).
  * Tiempo jugado y tiempo máximo sobrevivido.
  * Rondas jugadas, ganadas y perdidas.
  * Daño infligido y distancia recorrida.
  * Dinero obtenido y gastado.
  * Veces que se ha hecho *reroll* en tienda y en selección de habilidades.
* **Menú de opciones por pestañas:** Organizar la configuración en pestañas claras: **Sonido**, **Video**, **Controles / Keybinds** y, opcionalmente, **Jugabilidad** (por ejemplo, alternar entre cámara que sigue al jugador o vista completa del mapa, evaluando su viabilidad técnica).
* **Corrección de video y visualización:** Arreglar el bug de *Pantalla completa* / *Ventana* para que cambie el modo de visualización al instante, y asegurar que los cambios de calidad gráfica se apliquen de verdad en el renderizado y no solo en la interfaz. Tomando referencia de *Brotato* (que prioriza alternar entre pantalla completa y ventana sin selector de resolución), evaluar si conviene mantener esa simplicidad en lugar de exponer un selector de resolución.

---

## 4. Audio, música y prompts musicales por sección
* **Mezcla de sonido:** Implementar controles funcionales para **Volumen General**, **Música** y **Efectos (SFX)** (evaluando si vale la pena añadir *Ambiente* o dejarlo fuera por prioridad).
* **Prompts musicales diferenciados por apartado (sin reciclar los de pruebas anteriores):** Redactar *prompts* de música específicos y distintos según cada sección del juego, evitando reutilizar *prompts* genéricos o anteriores y adaptando el tono, la energía y el arreglo a lo que ocurre en cada pantalla:
  * **Cinemática inicial + Lobby (~3 min, subida progresiva):** Pista que arranca de forma contenida y atmosférica sin golpear desde el segundo uno, sumando capas y tensión/ritmo de manera gradual hasta sostener el lobby sin sentirse repetitiva a cada minuto.
  * **Selección de modo, personaje y armas (calmada + 3 variaciones):** Base musical tranquila, ligera y sin picos agresivos (para no saturar en menús rápidos), con 3 variantes sutiles de instrumentación o textura al pasar entre modo, personaje y armas.
  * **Combate en rondas (rotación de 5 a 7 pistas):** Conjunto de 5 a 7 temas de acción con ritmo constante y energía de supervivencia/oleadas para rotar durante la partida (10 o 20 rondas) sin hacer 10–20 pistas ni volver monótono el bucle.
  * **Tienda:** Sin música (mantener silencio musical durante la compra/gestión).
  * **Jefes (2 pistas por jefe):** Dos enfoques musicales distintos por cada uno de los 3 jefes (por ejemplo, una fase más tensa/pesada y otra más frenética o de presión máxima).
  * **Victoria y Derrota:** Una pista de cierre celebratoria/épica para la victoria y otra sobria, dramática o de cierre para la derrota, claramente diferenciadas entre sí.
  * **Menú de opciones / controles:** Pista ambiental o de fondo discreta y constante para navegar configuraciones, *keybinds* y ajustes sin competir con la lectura de menús.

---

## 5. Cooperativo local (máx. 2 jugadores)
* **Límite de 2 jugadores:** Limitar el cooperativo local a **2 jugadores como máximo** (en lugar de 4 como en *Brotato*), ya que el tamaño del mapa y el balanceo actual de enemigos y *spawns* harían que 4 jugadores requieran demasiados cambios estructurales.
* **Selección de personajes únicos (sin repetir):** No se permite que ambos jugadores elijan el mismo personaje. En cuanto un jugador selecciona un personaje, este queda bloqueado para el otro, obligándolo a elegir únicamente entre los personajes que sigan disponibles.
* **Botín y XP individuales (no compartidos):** Al estilo de *Brotato*, los enemigos eliminados sueltan monedas y XP sin importar cuál de los dos jugadores dio el golpe final, pero las monedas y la experiencia **no se comparten**: solo se suman al jugador que las recoja. Esto genera competencia directa por recoger recursos, el riesgo de que el otro jugador te "robe" bajas o botín, y una economía más exigente al momento de comprar respecto a jugar en solitario.
* **Adaptación de UI y sistemas:** Ajustar menús de selección de personajes, inventarios y HUD para dos jugadores.
* **Keybinds y controles:** Permitir configurar teclas separadas para **Jugador 1** y **Jugador 2** en un mismo teclado, y evaluar la viabilidad técnica de mezclar teclado y mando/control entre ambos jugadores.
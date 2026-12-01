# Referencias y prompts: UI, habilidades y efectos de armas

Las instrucciones están en español y los prompts en inglés, porque los generadores de imágenes lo entienden mejor.

**Para qué sirve este documento.** Una imagen generada o una captura de otro juego sirve de **referencia visual**. Yo la implemento después en Godot con estilos y texturas propias. No copies pantallas de otros juegos tal cual: úsalas para elegir composición, jerarquía y ritmo. Si quieres usar arte ajeno dentro del juego, que sea de paquetes con licencia libre (CC0), citados en la documentación.

---

## Estado de los diseños (actualizado)

| Pieza | Estado |
|---|---|
| Maquetas de pantalla (inicio x2, opciones, HUD, tienda, subida de nivel) | ✅ hechas, en `referencias/ui/` |
| Texturas de UI (panel, botón, banderín, marco de lotería) | ✅ hechas, en `referencias/ui/` |
| Íconos de mejora: guantes, pulmones, mirilla, delantal, botas, canasto, caldo, batidor | ✅ hechos, en `assets/upgrades/` |
| ~~Íconos de mejora: salsa colmillo, mandil con bolsillo, paso ligero~~ | ✅ integrados en `assets/upgrades/` |
| Marcos de tarjeta por nivel de mejora (I a IV) | ⏳ integración pendiente |
| ~~Íconos pequeños de estadística (hoja de 16)~~ | ✅ integrados en cartas de mejora, tienda y pausa |
| ~~Hojas de efectos de armas (`slash_6f`, `muzzle_4f`, `impact_5f`, `trail`, `explosion_6f`)~~ | ✅ integradas desde `assets/fx_game/` |

Lo tachado más abajo ya está hecho.

---

## 1. Dónde sacar referencias de UI

| Fuente | Qué buscar | Nota |
|---|---|---|
| [Game UI Database](https://www.gameuidatabase.com/) | Filtra por pantalla: *Main Menu*, *Options*, *HUD*, *Shop*, *Level Up*. | La mejor para ver cientos de juegos por tipo de pantalla. |
| [Interface In Game](https://interfaceingame.com/) | Capturas ordenadas por juego y por pantalla. | Buena para menús y tiendas. |
| Steam (capturas del juego) | Brotato, Vampire Survivors, Halls of Torment, Hades, Dead Cells, Loop Hero, Cult of the Lamb. | Son del mismo género o del mismo tono oscuro. Mira sobre todo la tienda de Brotato y el HUD de Vampire Survivors. |
| [Wiki de Brotato](https://brotato.wiki.spellsandguns.com/) | Capturas de tienda, personajes, estadísticas. | Para la distribución de la tienda y del panel de estadísticas. |
| Pinterest / Dribbble / Behance | Busca: `dark game UI`, `lotería card UI`, `Mexican folk art UI`, `lucha libre poster UI`, `papel picado game banner`. | Para el estilo mexicano que nos diferencia de Brotato. |
| [Kenney.nl](https://kenney.nl/assets) | *UI Pack*, *Game Icons*, *Particle Pack*. | Todo CC0: se puede usar en el juego sin pedir permiso. |
| [itch.io, assets gratuitos](https://itch.io/game-assets/free) | `UI`, `9-slice`, `skill icons`, `slash effects`. | Revisa la licencia de cada paquete. |
| [Lospec](https://lospec.com/palette-list) | Paletas pequeñas. | Para elegir 5 o 6 colores y no salirnos de ellos. |

**Qué mirar en cada referencia (checklist):**
1. ¿Se entiende en un segundo qué es lo principal de la pantalla?
2. ¿Cuántos colores usa y cuál es el de acento?
3. ¿Los botones tienen estados claros (normal, enfocado, presionado, desactivado)?
4. ¿El texto se lee sobre el fondo a 1280×720?
5. ¿Qué elemento decorativo le da identidad (marcos, texturas, tipografía)?

---

## 2. Dirección de arte propuesta para la UI de Brochacho

- **Base:** cómic oscuro de mercado nocturno. Fondos verde-azulado muy oscuro, acento dorado (ya lo usamos en el HUD).
- **Identidad mexicana, sin recargar:** marcos tipo carta de **lotería**, banderines de **papel picado** en la parte superior de los menús, etiquetas tipo **cartel de lucha libre** para los títulos y botones tipo **boleto/ficha**.
- **Tipografía:** título con la fuente de cómic que ya tenemos, texto con una fuente limpia. Evita más de dos fuentes.
- **Qué no hacer:** degradados brillantes, sombras suaves de aplicación móvil, bordes redondos de plantilla web.

---

## 3. Prompts de maquetas de pantalla

Pégalos en ChatGPT (o Midjourney/Gemini). Genera 3 variantes de cada uno y guarda las que más te gusten en una carpeta `referencias/ui/`. Sirven para decidir, no para el juego final.

**Prompt de estilo (pégalo primero):**
```
I'm designing the UI of "Brochacho", a dark top-down survival shooter (like Brotato) with Mexican street-food heroes fighting zombies. All UI mockups must share this style: dark graphic-novel look, deep teal-black backgrounds, gold accent color, hard-edged panels with thick dark outlines, subtle paper texture, small decorative touches inspired by lotería cards, papel picado banners and lucha libre posters. Readable at 1280x720. No photorealism, no glossy gradients, no mobile-app look, no real brand logos. 16:9 image, 1920x1080, UI only, no text other than the labels I give you.
Confirm and wait for the first screen.
```

**~~Pantalla de inicio~~** ✅ hecho (`referencias/ui/inicio_var1.png`, `inicio_var2.png`)
```
Screen 1: Main menu of Brochacho. Left side: a large framed lotería-card style panel with the hero "Taco al Pastor" illustration area (leave it as a placeholder silhouette). Right side: the game title "BROCHACHO" in a bold comic lettering on a lucha-libre-poster banner, and below it a vertical stack of 5 buttons labeled "Jugar", "Cómo jugar", "Opciones", "Créditos", "Salir". The first button is focused (gold outline, slightly larger). A thin papel picado banner runs along the top edge. A small "Mejor puntuación" label at the bottom. Dark market-at-night background, subtle vignette. Same style as defined.
```

**~~Pantalla de opciones~~** ✅ hecho (`referencias/ui/opciones.png`)
```
Screen 2: Options screen of Brochacho. A centered panel with a title banner "OPCIONES". Inside, grouped sections with small headers: "Audio" (two sliders: "Música" and "Efectos" with percentage readouts), "Pantalla" (a toggle "Pantalla completa (F11)", a dropdown "Resolución de ventana" showing 1280x720, a dropdown "Vista de la arena"), and a wide "Atrás" button at the bottom. Sliders and toggles have clear filled/empty states in gold. Same style as defined.
```

**~~HUD en partida~~** ✅ hecho (`referencias/ui/hud_ingame.png`)
```
Screen 3: In-game HUD of Brochacho over a dark dirt arena with a few zombie silhouettes. Top-left: a compact stack with a red health bar (52/52), a teal XP bar ("LV.3"), and a coin counter with a gold coin icon. Top-center or top-right: round label "RONDA 5" and a large countdown "51". A slim vertical progress strip of 10 dots on the right edge with a skull on the last dot. Everything semi-transparent dark panels with thin gold borders so the arena stays visible. Same style as defined.
```

**~~Tienda~~** ✅ hecho (`referencias/ui/tienda.png`)
```
Screen 4: Shop screen between rounds. Four item cards in a row (weapon icon on top, name, class tag, three stat lines, price button at the bottom), each with a "Bloquear" lock button under it. Right column: a statistics panel with tabs "Principal" and "Secundaria". Bottom: two panels "Objetos" and "Armas (4/6)" with small icon slots, and a "Clases" strip. Header with "TIENDA (RONDA 3)", coins and a "REPETIR - 4" reroll button. Rarity is shown by border color (gray, blue, purple, red). Same style as defined.
```

**~~Subida de nivel~~** ✅ hecho (`referencias/ui/level_up.png`)
```
Screen 5: Level-up screen with four vertical upgrade cards side by side (icon, title, one-line effect), the title "¡SUBISTE DE NIVEL!" on top, a small "Repetir" reroll button and a hint line at the bottom. Same style as defined.
```

---

## 4. Texturas de UI para implementar en Godot (9-slice)

Estas sí pueden usarse en el juego. Pídelas aparte, en PNG con fondo transparente.

**~~Panel~~** ✅ hecho (`referencias/ui/panel.png`)
```
A 9-slice friendly UI panel texture, 256x256, PNG with transparent background: dark teal-black filled rectangle with a thick dark outline, a thin inner gold line, subtle paper grain, and small ornate lotería-style corners. The center area must be a flat or very subtle texture so it can stretch. Corners and edges must be symmetric. No text, no shadow outside the shape.
```

**~~Botón (4 estados en una hoja)~~** ✅ hecho (`referencias/ui/botón.png`)
```
A sprite sheet of one UI button in 4 states stacked vertically on one 512x512 image, PNG with transparent background: normal, focused (gold outline, slightly brighter), pressed (darker, inset), disabled (desaturated). Ticket-stub / boleto shape with a small notch on each side, dark fill, thin gold border, flat center so it can stretch horizontally. No text.
```

**~~Banderín de papel picado (decoración superior)~~** ✅ hecho (`referencias/ui/banderin_de_papel.png`)
```
A tileable horizontal papel picado banner strip, 1024x96, PNG with transparent background: a line of cut-paper flags in muted red, green, gold and teal with simple cut-out patterns, hanging from a thin string, dark outlines, graphic-novel style. The left and right edges must connect seamlessly. No text.
```

**~~Marco de carta tipo lotería~~** ✅ hecho (`referencias/ui/marco_loteria.png`)
```
A lotería card frame, 512x768, PNG with transparent background: a rounded rectangular border in dark teal and gold with a numbered label area at the top-left (leave blank), a name banner area at the bottom (leave blank), and an empty transparent center. Decorative cut-corners, thin double outline, graphic-novel style. No text.
```

---

## 5. Mejoras al subir de nivel (las «habilidades» que se eligen)

Cada vez que subes de nivel eliges 1 de 4 mejoras permanentes para la partida (pantalla «¡Más nivel!»). Hoy cada una usa un emoji como ícono y una tarjeta lisa. Esta sección es el diseño visual de esas mejoras.

**Las 11 mejoras actuales** (la tabla es solo un resumen; los prompts completos para copiar y pegar están más abajo, uno por mejora). Cada ícono se guarda como `assets/upgrades/<id>.png`, 256×256, PNG con fondo transparente:

| id | Nombre | Efecto base | Idea de ícono |
|---|---|---|---|
| `guantes` | Guantes de Cocina | +5 % daño | Guante de cocina grueso en puño, acento rojo. |
| `pulmones` | Pulmones de Fuego | +1 regeneración | Pulmones con una llama dentro, acento naranja. |
| `mirilla` | Mirilla de Chile | +3 % crítico | Chile con una mirilla de francotirador, acento verde y rojo. |
| `delantal` | Delantal Reforzado | +1 armadura | Delantal con placas de metal remachadas, acento azul acero. |
| `botas` | Botas del Tianguis | +4 % velocidad | Botas gastadas con estela de polvo, acento marrón. |
| `canasto` | Canasto Imantado | +10 % alcance de recolección | Canasto de mimbre con un imán, acento rojo y azul. |
| `caldo` | Caldo de Guardia | +6 PS máximos | Olla humeante con un corazón en el vapor, acento naranja cálido. |
| `batidor` | Batidor Relámpago | +5 % velocidad de ataque | Batidor de cocina con un rayo, acento amarillo. |
| `salsa` | Salsa Colmillo | +3 % robo de vida | Frasco de salsa con un colmillo y una gota roja, acento rojo oscuro. |
| `monedero` | Mandil con Bolsillo | +5 % monedas | Mandil con un bolsillo lleno de monedas, acento dorado. |
| `paso_ligero` | Paso Ligero | +3 % esquiva | Zapatilla de baile con líneas de movimiento, acento celeste. |

**Prompt de estilo para los íconos (pégalo primero):**
```
I'm making upgrade icons for "Brochacho", a dark top-down survival shooter with Mexican street-food heroes. The icons are shown on level-up cards and must all share this style: dark graphic-novel look, bold black outlines, hard cel shading, one clear central object readable at 64x64, desaturated colors with ONE strong accent color per icon, a subtle dark circular badge behind the object with a thin gold rim. Square 256x256, PNG with transparent background, no text, no cast shadow outside the badge. I'll ask for them one at a time or in groups.
Confirm and wait.
```

**Prompts por ícono.** Cada uno está completo: pega primero el prompt de estilo de arriba (una sola vez por conversación), luego pega uno por uno estos. Guarda cada resultado con el nombre de archivo indicado en `assets/upgrades/`.

### ~~1. Guantes de Cocina~~ ✅ hecho (`assets/upgrades/guantes.png`)
```
Icon 1 of 11, "Guantes de Cocina": A heavy padded oven mitt clenched into a fist, quilted dark fabric with a worn red stripe and scorch marks. Accent color: red. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~2. Pulmones de Fuego~~ ✅ hecho (`assets/upgrades/pulmones.png`)
```
Icon 2 of 11, "Pulmones de Fuego": A pair of lungs with a bright flame burning in the middle between them, glowing orange cracks along the lung edges. Accent color: orange. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~3. Mirilla de Chile~~ ✅ hecho (`assets/upgrades/mirilla.png`)
```
Icon 3 of 11, "Mirilla de Chile": A red chili pepper with a thin sniper-scope crosshair circle drawn over it, green stem. Accent colors: red and green. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~4. Delantal Reforzado~~ ✅ hecho (`assets/upgrades/delantal.png`)
```
Icon 4 of 11, "Delantal Reforzado": A cook apron reinforced with riveted steel plates over the chest, leather straps, a few scratches. Accent color: steel blue-gray. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~5. Botas del Tianguis~~ ✅ hecho (`assets/upgrades/botas.png`)
```
Icon 5 of 11, "Botas del Tianguis": A pair of worn street-market boots with scuffed leather and a small cloud of dust trailing behind. Accent color: brown. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~6. Canasto Imantado~~ ✅ hecho (`assets/upgrades/canasto.png`)
```
Icon 6 of 11, "Canasto Imantado": A woven wicker basket with a big horseshoe magnet attached to its front, small gold coins being pulled toward it. Accent colors: red and blue. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~7. Caldo de Guardia~~ ✅ hecho (`assets/upgrades/caldo.png`)
```
Icon 7 of 11, "Caldo de Guardia": A steaming cooking pot full of broth, the steam curling into the shape of a heart. Accent color: warm orange. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~8. Batidor Relámpago~~ ✅ hecho (`assets/upgrades/batidor.png`)
```
Icon 8 of 11, "Batidor Relámpago": A metal whisk (kitchen batidor) with a yellow lightning bolt crossing through its wires. Accent color: yellow. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### 9. Salsa Colmillo → `salsa.png` ⏳ pendiente
```
Icon 9 of 11, "Salsa Colmillo": A glass bottle of dark red hot sauce with a sharp fang drawn on the label and one red drop falling from the tip. Accent color: dark red. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### 10. Mandil con Bolsillo → `monedero.png` ⏳ pendiente
```
Icon 10 of 11, "Mandil con Bolsillo": A small cook apron with a front pocket stuffed with gold coins, a few coins spilling out. Accent color: gold. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### 11. Paso Ligero → `paso_ligero.png` ⏳ pendiente
```
Icon 11 of 11, "Paso Ligero": A light dancing shoe in mid-step with three curved speed lines behind it. Accent color: light blue. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

**Si un resultado sale distinto al resto:** escribe `Redo it keeping exactly the same art style, outline weight, badge and palette as the previous icons.`

**Si sale con fondo:** escribe `Regenerate it with a fully transparent background (PNG with alpha channel).`

**Marco de tarjeta por nivel de mejora** ⏳ pendiente (las mejoras suben de nivel I a IV; el color indica el nivel, como las armas: I gris, II azul, III morado, IV rojo). Una sola hoja:
```
A sprite sheet of 4 level-up card frames, side by side on one 2048x768 image (each frame 512x768), PNG with transparent background. Same shape in all four: a tall rounded rectangle in dark teal-black with a thick dark outline, thin inner gold line, small lotería-style corner ornaments, an empty circular slot at the top for an icon, an empty banner area below it for the name and an empty area for the effect text. The only difference is the border color and glow: frame 1 gray, frame 2 blue, frame 3 purple, frame 4 red. Flat centers so text can sit on them. No text.
```

**Iconos pequeños de estadística** ⏳ pendiente (como en las referencias de Brotato: un icono de color junto a cada línea, tanto en la tarjeta de mejora como en el panel de estadísticas). Una sola hoja de 16 iconos, 4×4, cada uno de 128×128 en una imagen de 512×512, PNG con fondo transparente:
```
A sprite sheet of 16 small stat icons for a dark graphic-novel 2D game, arranged in a 4x4 grid on a 512x512 image (each cell 128x128), PNG with transparent background. Each icon is one simple bold symbol with a thick dark outline and flat cel shading, readable at 24x24, in its own color. Order left to right, top to bottom: 1 max health (green heart), 2 health regeneration (green heart with a plus), 3 life steal (red fang with a drop), 4 damage (red fist), 5 melee damage (white sword), 6 ranged damage (pink gun), 7 attack speed (hourglass), 8 critical chance (red star burst), 9 armor (yellow shield), 10 dodge (light-blue swirl of wind), 11 move speed (white winged boot), 12 pickup range (magnet), 13 coin gain (gold coin), 14 harvest (wheat ear), 15 experience (green star), 16 luck (white die). No text, no grid lines.
```

**Referencia clara de Brotato** (en `referencias/seleccion de aumento de stats.png`): la tarjeta pone el icono grande a la izquierda en un cuadro oscuro, el nombre y la palabra «Mejorar» en color a la derecha, y debajo la línea de efecto con un icono de estadística y el número en verde. Nuestras tarjetas seguirán esa jerarquía con la identidad propia de Brochacho.

**Qué haré con esto:** al recibir los íconos en `assets/upgrades/`, la tarjeta mostrará el PNG; mientras no existan, se queda el emoji actual como respaldo. Rediseñaré la tarjeta con jerarquía clara: ícono grande, nombre, insignia de nivel, el cambio de la estadística en grande y en color (verde si sube, rojo si baja) y el valor actual → nuevo.

---

## 5b. Habilidades de los personajes (idea aparte, no implementada)

**Estado actual:** los personajes solo tienen estadísticas distintas; **no hay habilidades**. El GDD de referencia pide que cada personaje cambie las reglas, no solo los números (sección 14). Propuesta de una habilidad pasiva por personaje, simple y con ícono:

| Personaje | Habilidad | Efecto propuesto |
|---|---|---|
| Taco al Pastor | **Furia del Trompo** | Cada quinto ataque cuerpo a cuerpo genera un barrido de 360° con el 60 % del daño. |
| Burrito Tanque | **Envoltura Blindada** | Al recibir daño, reduce el siguiente golpe un 30 % durante 1,5 s (enfriamiento de 8 s). |
| Churro Veloz | **Azúcar Fugaz** | Cada baja da +12 % de velocidad de movimiento durante 2 s (acumula hasta 3 veces). |
| Elote Francotirador | **Granos Perforantes** | Cada sexto disparo a distancia atraviesa 2 enemigos más y tiene crítico asegurado. |
| Quesadilla Curativa | **Queso Fundido** | Cada 10 s deja un charco de queso que cura un poco y ralentiza a los zombis que lo pisan. |

Cada habilidad necesita: un **ícono** (128×128), un **indicador en el HUD** (barra de carga o contador) y un **efecto visual y sonido breves** al activarse.

**Prompt de íconos (pega primero el de estilo de la sección 3, o este):**
```
I'm making skill icons for "Brochacho", a dark top-down survival shooter with Mexican street-food heroes. All icons share this style: dark graphic-novel look, bold black outlines, hard cel shading, a thick circular dark frame with a thin gold rim, one clear central symbol readable at 48x48, desaturated colors with one strong accent color per icon. Square 512x512, PNG with transparent background, no text.
Icon 1 "Furia del Trompo": a spinning al pastor spit (trompo) with a swirl of knife slashes around it, accent color orange-red.
Icon 2 "Envoltura Blindada": a burrito wrapped in a foil shield, accent color steel gray and gold.
Icon 3 "Azúcar Fugaz": a churro leaving a speed trail of cinnamon sugar sparks, accent color amber.
Icon 4 "Granos Perforantes": a corn kernel bullet piercing through three targets, accent color yellow.
Icon 5 "Queso Fundido": a puddle of melted cheese dripping from a quesadilla, accent color golden yellow.
```

---

## 6. Efectos y animaciones de armas

**Estado actual:** las armas ya tienen animación de golpe (cuerpo a cuerpo), retroceso y fogonazo (a distancia) hechas por código, pero son discretas y no tienen estela ni chispas de impacto propias. Opciones, de menos a más trabajo:

1. **Mínimo (solo sonido):** un sonido corto y bajo por arma, sin efectos visuales nuevos. Ya tenemos variación de tono y límite de voces.
2. **Medio (recomendado):** una **estela de golpe** para las armas cuerpo a cuerpo, un **fogonazo** y una **estela del proyectil** para las de distancia, y **chispas de impacto** comunes. Son 4 o 5 hojas de sprites reutilizables, no una por arma.
3. **Completo:** efecto propio por clase de arma (por ejemplo, gotas de queso para las Curativas, brasas para las Picantes).

**Dónde sacar efectos hechos:**
- [Kenney Particle Pack](https://kenney.nl/assets/particle-pack) (CC0): humo, chispas, estrellas.
- [itch.io, efectos de golpe y estelas](https://itch.io/game-assets/free/tag-vfx): busca `slash`, `hit effect`, `muzzle flash`, `impact`.
- Charla de referencia sobre "game feel": *Juice it or lose it* (Jan Willem Nijman) y *The art of screenshake* (Vlambeer), en YouTube.

**Carpeta y nombres de archivo.** Guarda todas las hojas en **`assets/fx/`** con estos nombres exactos. El número antes de la `f` es la cantidad de cuadros y es lo que el juego usará para cortar la hoja; cada cuadro es cuadrado y están todos en una sola fila:

| Archivo | Qué es | Formato | Dónde se usa |
|---|---|---|---|
| `assets/fx/slash_6f.png` | Estela de golpe cuerpo a cuerpo | 6 cuadros de 512×512 en una fila (3072×512) | Armas con golpe en arco (hacha, sartén, martillo…). Para estocadas y giros se reutiliza. |
| `assets/fx/muzzle_4f.png` | Fogonazo del arma a distancia | 4 cuadros de 512×512 en una fila (2048×512) | Todas las armas a distancia, en la punta del arma. |
| `assets/fx/impact_5f.png` | Impacto al golpear | 5 cuadros de 512×512 en una fila (2560×512) | Cuando un golpe o proyectil acierta a un enemigo. |
| `assets/fx/trail.png` | Estela del proyectil | 1 tira de 256×64 (no es una hoja) | Detrás de cada proyectil. |
| `assets/fx/explosion_6f.png` | Explosión pequeña | 6 cuadros de 512×512 en una fila (3072×512) | Armas explosivas (bomba de salsa, lanzagranadas…). |

Si el generador no respeta el tamaño exacto, no pasa nada: yo recorto y reescalo con una herramienta (`tools/prepare_fx.py`). Lo que importa es que los cuadros estén **en una sola fila, igual de anchos, con fondo transparente**. Si quieres una variante por clase de arma (por ejemplo, gotas de queso para las Curativas), repite el nombre con la clase: `slash_curativas_6f.png`, `impact_picantes_5f.png`. Mientras no existan los archivos, el juego sigue usando los efectos dibujados por código.

**Prompts para generar hojas de efectos (fondo transparente)** ⏳ pendiente (las animaciones y efectos por código ya están implementados; estas hojas son un extra opcional):

### 1. Estela de golpe cuerpo a cuerpo → `assets/fx/slash_6f.png`
```
A sprite sheet of a melee weapon slash effect for a dark graphic-novel 2D game: 6 frames in one horizontal row on a 3072x512 image, each frame 512x512, a bright white-and-pale-gold curved slash arc that appears, sweeps and fades, thin dark outline on the arc edges, no character, no weapon, transparent background (PNG with alpha), no text, no frame borders. Facing right.
```

### 2. Fogonazo del arma a distancia → `assets/fx/muzzle_4f.png`
```
A sprite sheet of a muzzle flash for a 2D top-down shooter: 4 frames in one horizontal row on a 2048x512 image, each frame 512x512, a short orange-yellow burst with a white core pointing right, hard-edged cel shading, transparent background (PNG with alpha), no text, no frame borders.
```

### 3. Impacto al golpear → `assets/fx/impact_5f.png`
```
A sprite sheet of a hit impact effect: 5 frames in one horizontal row on a 2560x512 image, each frame 512x512, a small star-shaped burst of white and yellow sparks that expands and fades, a few dark outlined shards, transparent background (PNG with alpha), no text, no frame borders.
```

### 4. Estela del proyectil → `assets/fx/trail.png`
```
A tileable projectile trail strip for a 2D game: 256x64 PNG with transparent background, a fading streak from solid warm white-yellow on the right to transparent on the left, slightly jagged edges, graphic-novel style, no text.
```

### 5. Explosión pequeña → `assets/fx/explosion_6f.png`
```
A sprite sheet of a small explosion for a dark graphic-novel 2D game: 6 frames in one horizontal row on a 3072x512 image, each frame 512x512, an orange-and-red fireball with dark smoke edges that expands then dissipates, hard cel shading, transparent background (PNG with alpha), no text, no frame borders.
```

**Dónde sacar sonidos de armas:**
- [Freesound](https://freesound.org/) (filtra por licencia CC0), [Kenney Audio](https://kenney.nl/assets?q=audio) y los paquetes gratuitos de [Sonniss GDC](https://sonniss.com/gameaudiogdc).
- [jsfxr](https://sfxr.me/) para sonidos retro cortos (es lo que usamos hoy).

---

## 7. Qué necesito que decidas

1. **Mejoras al subir de nivel:** ¿añadimos o quitamos alguna de las 11? Genera los íconos con la sección 5 y déjalos en `assets/upgrades/`.
2. **Efectos de armas:** ya están en marcha al estilo Brotato (estocada, golpe, giro, retroceso e impacto). Revisa el resultado y dime qué cambiarías.
3. **Habilidades de los personajes (5b):** solo si las quieres; no se hacen por ahora.
4. **Rediseño de UI:** cuando tengas 2 o 3 maquetas que te gusten, pásalas a la carpeta `referencias/ui/` y dime cuál es tu favorita. Yo la adapto a Godot: paneles de 9 cortes, botones con estados, banderín superior y reorganización del menú y de las opciones.

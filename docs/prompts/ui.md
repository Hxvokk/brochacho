# Referencias y prompts: UI, habilidades y efectos de armas

Las instrucciones están en español y los prompts en inglés, porque los generadores de imágenes lo entienden mejor.

**Para qué sirve este documento.** Una imagen generada o una captura de otro juego sirve de **referencia visual**. Yo la implemento después en Godot con estilos y texturas propias. No copies pantallas de otros juegos tal cual: úsalas para elegir composición, jerarquía y ritmo. Si quieres usar arte ajeno dentro del juego, que sea de paquetes con licencia libre (CC0), citados en la documentación.

---

## Estado de los diseños (actualizado)

| Pieza | Estado |
|---|---|
| Maquetas de pantalla (inicio x2, opciones, HUD, tienda, subida de nivel) | ✅ hechas, en `source_art/ui/mockups/` |
| Texturas de UI (panel, botón, banderín, marco de lotería) | ✅ hechas, en `source_art/ui/pieces/` |
| Íconos de mejora: guantes, pulmones, mirilla, delantal, botas, canasto, caldo, batidor | ✅ hechos, en `assets/icons/upgrades/` |
| ~~Íconos de mejora: salsa colmillo, mandil con bolsillo, paso ligero~~ | ✅ integrados en `assets/icons/upgrades/` |
| ~~Marcos de tarjeta por nivel de mejora (I a IV)~~ | ✅ integrados en `assets/ui/` |
| ~~Íconos pequeños de estadística (hoja de 16)~~ | ✅ integrados en cartas de mejora, tienda y pausa |
| ~~Hojas de efectos de armas (`slash_6f`, `muzzle_4f`, `impact_5f`, `trail`, `explosion_6f`)~~ | ✅ integradas desde `assets/fx/` |

Lo tachado más abajo ya está hecho. Las piezas del HUD y de la tienda (sección 8) también están hechas e integradas. La sección 9 registra las seis maquetas y sus piezas ya entregadas.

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

Pégalos en ChatGPT (o Midjourney/Gemini). Genera 3 variantes de cada uno y guarda las que más te gusten en una carpeta `source_art/ui/mockups/`. Sirven para decidir, no para el juego final.

**Prompt de estilo (pégalo primero):**
```
I'm designing the UI of "Brochacho", a dark top-down survival shooter (like Brotato) with Mexican street-food heroes fighting zombies. All UI mockups must share this style: dark graphic-novel look, deep teal-black backgrounds, gold accent color, hard-edged panels with thick dark outlines, subtle paper texture, small decorative touches inspired by lotería cards, papel picado banners and lucha libre posters. Readable at 1280x720. No photorealism, no glossy gradients, no mobile-app look, no real brand logos. 16:9 image, 1920x1080, UI only, no text other than the labels I give you.
Confirm and wait for the first screen.
```

**~~Pantalla de inicio~~** ✅ hecho (`source_art/ui/mockups/main_menu_v1.png`, `source_art/ui/mockups/main_menu_v2.png`)
```
Screen 1: Main menu of Brochacho. Left side: a large framed lotería-card style panel with the hero "Taco al Pastor" illustration area (leave it as a placeholder silhouette). Right side: the game title "BROCHACHO" in a bold comic lettering on a lucha-libre-poster banner, and below it a vertical stack of 5 buttons labeled "Jugar", "Cómo jugar", "Opciones", "Créditos", "Salir". The first button is focused (gold outline, slightly larger). A thin papel picado banner runs along the top edge. A small "Mejor puntuación" label at the bottom. Dark market-at-night background, subtle vignette. Same style as defined.
```

**~~Pantalla de opciones~~** ✅ hecho (`source_art/ui/mockups/options.png`)
```
Screen 2: Options screen of Brochacho. A centered panel with a title banner "OPCIONES". Inside, grouped sections with small headers: "Audio" (two sliders: "Música" and "Efectos" with percentage readouts), "Pantalla" (a toggle "Pantalla completa (F11)", a dropdown "Resolución de ventana" showing 1280x720, a dropdown "Vista de la arena"), and a wide "Atrás" button at the bottom. Sliders and toggles have clear filled/empty states in gold. Same style as defined.
```

**~~HUD en partida~~** ✅ hecho (`source_art/ui/mockups/hud.png`)
```
Screen 3: In-game HUD of Brochacho over a dark dirt arena with a few zombie silhouettes. Top-left: a compact stack with a red health bar (52/52), a teal XP bar ("LV.3"), and a coin counter with a gold coin icon. Top-center or top-right: round label "RONDA 5" and a large countdown "51". A slim vertical progress strip of 10 dots on the right edge with a skull on the last dot. Everything semi-transparent dark panels with thin gold borders so the arena stays visible. Same style as defined.
```

**~~Tienda~~** ✅ hecho (`source_art/ui/mockups/shop.png`)
```
Screen 4: Shop screen between rounds. Four item cards in a row (weapon icon on top, name, class tag, three stat lines, price button at the bottom), each with a "Bloquear" lock button under it. Right column: a statistics panel with tabs "Principal" and "Secundaria". Bottom: two panels "Objetos" and "Armas (4/6)" with small icon slots, and a "Clases" strip. Header with "TIENDA (RONDA 3)", coins and a "REPETIR - 4" reroll button. Rarity is shown by border color (gray, blue, purple, red). Same style as defined.
```

**~~Subida de nivel~~** ✅ hecho (`source_art/ui/mockups/level_up.png`)
```
Screen 5: Level-up screen with four vertical upgrade cards side by side (icon, title, one-line effect), the title "¡SUBISTE DE NIVEL!" on top, a small "Repetir" reroll button and a hint line at the bottom. Same style as defined.
```

---

## 4. Texturas de UI para implementar en Godot (9-slice)

Estas sí pueden usarse en el juego. Pídelas aparte, en PNG con fondo transparente.

**~~Panel~~** ✅ hecho (`source_art/ui/pieces/panel.png`)
```
A 9-slice friendly UI panel texture, 256x256, PNG with transparent background: dark teal-black filled rectangle with a thick dark outline, a thin inner gold line, subtle paper grain, and small ornate lotería-style corners. The center area must be a flat or very subtle texture so it can stretch. Corners and edges must be symmetric. No text, no shadow outside the shape.
```

**~~Botón (4 estados en una hoja)~~** ✅ hecho (`source_art/ui/pieces/button_states.png`)
```
A sprite sheet of one UI button in 4 states stacked vertically on one 512x512 image, PNG with transparent background: normal, focused (gold outline, slightly brighter), pressed (darker, inset), disabled (desaturated). Ticket-stub / boleto shape with a small notch on each side, dark fill, thin gold border, flat center so it can stretch horizontally. No text.
```

**~~Banderín de papel picado (decoración superior)~~** ✅ hecho (`source_art/ui/pieces/papel_picado_banner.png`)
```
A tileable horizontal papel picado banner strip, 1024x96, PNG with transparent background: a line of cut-paper flags in muted red, green, gold and teal with simple cut-out patterns, hanging from a thin string, dark outlines, graphic-novel style. The left and right edges must connect seamlessly. No text.
```

**~~Marco de carta tipo lotería~~** ✅ hecho (`source_art/ui/pieces/lottery_frame.png`)
```
A lotería card frame, 512x768, PNG with transparent background: a rounded rectangular border in dark teal and gold with a numbered label area at the top-left (leave blank), a name banner area at the bottom (leave blank), and an empty transparent center. Decorative cut-corners, thin double outline, graphic-novel style. No text.
```

---

## 5. Mejoras al subir de nivel (las «habilidades» que se eligen)

Cada vez que subes de nivel eliges 1 de 4 mejoras permanentes para la partida (pantalla «¡Más nivel!»). Hoy cada una usa un emoji como ícono y una tarjeta lisa. Esta sección es el diseño visual de esas mejoras.

**Las 11 mejoras actuales** (la tabla es solo un resumen; los prompts completos para copiar y pegar están más abajo, uno por mejora). Cada ícono se guarda como `assets/icons/upgrades/<id>.png`, 256×256, PNG con fondo transparente:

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

**Prompts por ícono.** Cada uno está completo: pega primero el prompt de estilo de arriba (una sola vez por conversación), luego pega uno por uno estos. Guarda cada resultado con el nombre de archivo indicado en `assets/icons/upgrades/`.

### ~~1. Guantes de Cocina~~ ✅ hecho (`assets/icons/upgrades/guantes.png`)
```
Icon 1 of 11, "Guantes de Cocina": A heavy padded oven mitt clenched into a fist, quilted dark fabric with a worn red stripe and scorch marks. Accent color: red. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~2. Pulmones de Fuego~~ ✅ hecho (`assets/icons/upgrades/pulmones.png`)
```
Icon 2 of 11, "Pulmones de Fuego": A pair of lungs with a bright flame burning in the middle between them, glowing orange cracks along the lung edges. Accent color: orange. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~3. Mirilla de Chile~~ ✅ hecho (`assets/icons/upgrades/mirilla.png`)
```
Icon 3 of 11, "Mirilla de Chile": A red chili pepper with a thin sniper-scope crosshair circle drawn over it, green stem. Accent colors: red and green. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~4. Delantal Reforzado~~ ✅ hecho (`assets/icons/upgrades/delantal.png`)
```
Icon 4 of 11, "Delantal Reforzado": A cook apron reinforced with riveted steel plates over the chest, leather straps, a few scratches. Accent color: steel blue-gray. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~5. Botas del Tianguis~~ ✅ hecho (`assets/icons/upgrades/botas.png`)
```
Icon 5 of 11, "Botas del Tianguis": A pair of worn street-market boots with scuffed leather and a small cloud of dust trailing behind. Accent color: brown. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~6. Canasto Imantado~~ ✅ hecho (`assets/icons/upgrades/canasto.png`)
```
Icon 6 of 11, "Canasto Imantado": A woven wicker basket with a big horseshoe magnet attached to its front, small gold coins being pulled toward it. Accent colors: red and blue. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~7. Caldo de Guardia~~ ✅ hecho (`assets/icons/upgrades/caldo.png`)
```
Icon 7 of 11, "Caldo de Guardia": A steaming cooking pot full of broth, the steam curling into the shape of a heart. Accent color: warm orange. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~8. Batidor Relámpago~~ ✅ hecho (`assets/icons/upgrades/batidor.png`)
```
Icon 8 of 11, "Batidor Relámpago": A metal whisk (kitchen batidor) with a yellow lightning bolt crossing through its wires. Accent color: yellow. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~9. Salsa Colmillo~~ ✅ hecho (`assets/icons/upgrades/salsa.png`)
```
Icon 9 of 11, "Salsa Colmillo": A glass bottle of dark red hot sauce with a sharp fang drawn on the label and one red drop falling from the tip. Accent color: dark red. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~10. Mandil con Bolsillo~~ ✅ hecho (`assets/icons/upgrades/monedero.png`)
```
Icon 10 of 11, "Mandil con Bolsillo": A small cook apron with a front pocket stuffed with gold coins, a few coins spilling out. Accent color: gold. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

### ~~11. Paso Ligero~~ ✅ hecho (`assets/icons/upgrades/paso_ligero.png`)
```
Icon 11 of 11, "Paso Ligero": A light dancing shoe in mid-step with three curved speed lines behind it. Accent color: light blue. One central object only, thick dark outline, hard cel shading, dark circular badge behind it with a thin gold rim, readable at 64x64. Square 256x256, PNG with transparent background, no text. Same style as defined.
```

**Si un resultado sale distinto al resto:** escribe `Redo it keeping exactly the same art style, outline weight, badge and palette as the previous icons.`

**Si sale con fondo:** escribe `Regenerate it with a fully transparent background (PNG with alpha channel).`

**~~Marco de tarjeta por nivel de mejora~~** ✅ hecho (`source_art/ui/pieces/level_card_frames.png`, ya usado en las tarjetas) (las mejoras suben de nivel I a IV; el color indica el nivel, como las armas: I gris, II azul, III morado, IV rojo). Una sola hoja:
```
A sprite sheet of 4 level-up card frames, side by side on one 2048x768 image (each frame 512x768), PNG with transparent background. Same shape in all four: a tall rounded rectangle in dark teal-black with a thick dark outline, thin inner gold line, small lotería-style corner ornaments, an empty circular slot at the top for an icon, an empty banner area below it for the name and an empty area for the effect text. The only difference is the border color and glow: frame 1 gray, frame 2 blue, frame 3 purple, frame 4 red. Flat centers so text can sit on them. No text.
```

**~~Iconos pequeños de estadística~~** ✅ hecho (`source_art/icons/stat_icons_sheet.png`, ya usados en cartas, tienda y pausa) (como en las referencias de Brotato: un icono de color junto a cada línea, tanto en la tarjeta de mejora como en el panel de estadísticas). Una sola hoja de 16 iconos, 4×4, cada uno de 128×128 en una imagen de 512×512, PNG con fondo transparente:
```
A sprite sheet of 16 small stat icons for a dark graphic-novel 2D game, arranged in a 4x4 grid on a 512x512 image (each cell 128x128), PNG with transparent background. Each icon is one simple bold symbol with a thick dark outline and flat cel shading, readable at 24x24, in its own color. Order left to right, top to bottom: 1 max health (green heart), 2 health regeneration (green heart with a plus), 3 life steal (red fang with a drop), 4 damage (red fist), 5 melee damage (white sword), 6 ranged damage (pink gun), 7 attack speed (hourglass), 8 critical chance (red star burst), 9 armor (yellow shield), 10 dodge (light-blue swirl of wind), 11 move speed (white winged boot), 12 pickup range (magnet), 13 coin gain (gold coin), 14 harvest (wheat ear), 15 experience (green star), 16 luck (white die). No text, no grid lines.
```

**Referencia clara de Brotato** (en `source_art/references/brotato/levelup_select.png`): la tarjeta pone el icono grande a la izquierda en un cuadro oscuro, el nombre y la palabra «Mejorar» en color a la derecha, y debajo la línea de efecto con un icono de estadística y el número en verde. Nuestras tarjetas seguirán esa jerarquía con la identidad propia de Brochacho.

**Qué haré con esto:** al recibir los íconos en `assets/icons/upgrades/`, la tarjeta mostrará el PNG; mientras no existan, se queda el emoji actual como respaldo. Rediseñaré la tarjeta con jerarquía clara: ícono grande, nombre, insignia de nivel, el cambio de la estadística en grande y en color (verde si sube, rojo si baja) y el valor actual → nuevo.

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

**Carpeta y nombres de archivo.** Guarda todas las hojas en **`source_art/fx/`** con estos nombres exactos. El número antes de la `f` es la cantidad de cuadros y es lo que el juego usará para cortar la hoja; cada cuadro es cuadrado y están todos en una sola fila:

| Archivo | Qué es | Formato | Dónde se usa |
|---|---|---|---|
| `source_art/fx/slash_6f.png` | Estela de golpe cuerpo a cuerpo | 6 cuadros de 512×512 en una fila (3072×512) | Armas con golpe en arco (hacha, sartén, martillo…). Para estocadas y giros se reutiliza. |
| `source_art/fx/muzzle_4f.png` | Fogonazo del arma a distancia | 4 cuadros de 512×512 en una fila (2048×512) | Todas las armas a distancia, en la punta del arma. |
| `source_art/fx/impact_5f.png` | Impacto al golpear | 5 cuadros de 512×512 en una fila (2560×512) | Cuando un golpe o proyectil acierta a un enemigo. |
| `source_art/fx/trail.png` | Estela del proyectil | 1 tira de 256×64 (no es una hoja) | Detrás de cada proyectil. |
| `source_art/fx/explosion_6f.png` | Explosión pequeña | 6 cuadros de 512×512 en una fila (3072×512) | Armas explosivas (bomba de salsa, lanzagranadas…). |

Si el generador no respeta el tamaño exacto, no pasa nada: yo recorto y reescalo con una herramienta (`tools/fx/prepare_effects.py`). Lo que importa es que los cuadros estén **en una sola fila, igual de anchos, con fondo transparente**. Si quieres una variante por clase de arma (por ejemplo, gotas de queso para las Curativas), repite el nombre con la clase: `slash_curativas_6f.png`, `impact_picantes_5f.png`. Mientras no existan los archivos, el juego sigue usando los efectos dibujados por código.

**~~Prompts para generar hojas de efectos (fondo transparente)~~** ✅ hechas (`assets/fx/`, ya integradas) (las animaciones y efectos por código ya están implementados; estas hojas son un extra opcional):

### ~~1. Estela de golpe cuerpo a cuerpo~~ ✅ hecho (`source_art/fx/slash_6f.png`)
```
A sprite sheet of a melee weapon slash effect for a dark graphic-novel 2D game: 6 frames in one horizontal row on a 3072x512 image, each frame 512x512, a bright white-and-pale-gold curved slash arc that appears, sweeps and fades, thin dark outline on the arc edges, no character, no weapon, transparent background (PNG with alpha), no text, no frame borders. Facing right.
```

### ~~2. Fogonazo del arma a distancia~~ ✅ hecho (`source_art/fx/muzzle_4f.png`)
```
A sprite sheet of a muzzle flash for a 2D top-down shooter: 4 frames in one horizontal row on a 2048x512 image, each frame 512x512, a short orange-yellow burst with a white core pointing right, hard-edged cel shading, transparent background (PNG with alpha), no text, no frame borders.
```

### ~~3. Impacto al golpear~~ ✅ hecho (`source_art/fx/impact_5f.png`)
```
A sprite sheet of a hit impact effect: 5 frames in one horizontal row on a 2560x512 image, each frame 512x512, a small star-shaped burst of white and yellow sparks that expands and fades, a few dark outlined shards, transparent background (PNG with alpha), no text, no frame borders.
```

### ~~4. Estela del proyectil~~ ✅ hecho (`source_art/fx/trail.png`)
```
A tileable projectile trail strip for a 2D game: 256x64 PNG with transparent background, a fading streak from solid warm white-yellow on the right to transparent on the left, slightly jagged edges, graphic-novel style, no text.
```

### ~~5. Explosión pequeña~~ ✅ hecho (`source_art/fx/explosion_6f.png`)
```
A sprite sheet of a small explosion for a dark graphic-novel 2D game: 6 frames in one horizontal row on a 3072x512 image, each frame 512x512, an orange-and-red fireball with dark smoke edges that expands then dissipates, hard cel shading, transparent background (PNG with alpha), no text, no frame borders.
```

**Dónde sacar sonidos de armas:**
- [Freesound](https://freesound.org/) (filtra por licencia CC0), [Kenney Audio](https://kenney.nl/assets?q=audio) y los paquetes gratuitos de [Sonniss GDC](https://sonniss.com/gameaudiogdc).
- [jsfxr](https://sfxr.me/) para sonidos retro cortos (es lo que usamos hoy).

---

## 7. Qué necesito que decidas

1. **Mejoras al subir de nivel:** ¿añadimos o quitamos alguna de las 11? Genera los íconos con la sección 5 y déjalos en `assets/icons/upgrades/`.
2. **Efectos de armas:** ya están en marcha al estilo Brotato (estocada, golpe, giro, retroceso e impacto). Revisa el resultado y dime qué cambiarías.
3. **Habilidades de los personajes (5b):** solo si las quieres; no se hacen por ahora.
4. **Rediseño de UI:** cuando tengas 2 o 3 maquetas que te gusten, pásalas a la carpeta `source_art/ui/mockups/` y dime cuál es tu favorita. Yo la adapto a Godot: paneles de 9 cortes, botones con estados, banderín superior y reorganización del menú y de las opciones.

---

## 8. Piezas sueltas del HUD y de la tienda

**Para qué sirve.** Tus maquetas `source_art/ui/mockups/hud.png` y `source_art/ui/mockups/shop.png` tienen todo pintado en una sola imagen. Para implementarlas necesito cada pieza por separado, vacía (sin textos ni valores), para que el juego ponga encima los números, nombres y barras de color. Generas cada pieza **adjuntando la maqueta correspondiente como referencia de estilo** y pegando el prompt de abajo.

**Cómo usarlo:**
1. Abre una conversación de ChatGPT nueva para el HUD y otra para la tienda (así mantiene el estilo).
2. En cada mensaje **adjunta la maqueta**: `source_art/ui/mockups/hud.png` para las piezas del HUD y `source_art/ui/mockups/shop.png` para las de la tienda.
3. Pega el prompt de la pieza (los prompts ya dicen «usa la imagen adjunta como referencia de estilo»).
4. Descarga en PNG con fondo transparente y guarda cada pieza en la carpeta **`source_art/ui/pieces/`** con el nombre exacto que dice el título.
5. Si el resultado trae fondo, escribe: *«Regenerate it with a fully transparent background (PNG with alpha channel).»* Si trae texto o números, escribe: *«Remove all text and numbers; leave the area empty.»* Si queda distinto al resto: *«Redo it keeping exactly the same style as the attached mockup and the previous pieces.»*

Los tamaños son orientativos: si salen de otro tamaño, yo los recorto y reescalo. Lo importante es que la pieza esté **sola, vacía, centrada y con fondo transparente**, y que las piezas «estirables» tengan el centro liso.

### Piezas del HUD (adjunta `source_art/ui/mockups/hud.png`)

### 1. Panel de vida, nivel y monedas → `source_art/ui/pieces/hud_panel_vida.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a wide rectangular HUD panel with a thick dark outline, a thin gold inner line, small riveted corner ornaments and a dark teal-black flat center. The center must be flat so it can stretch. Leave it completely empty (no bars, no icons, no text). Image size 1024x384 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 2. Marco de barra (vida y XP) → `source_art/ui/pieces/hud_barra_marco.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty horizontal bar frame: a dark inset trough with a thin gold rim and a dark outline, rounded ends, a slightly glossy inner border. The inside of the trough is empty and dark (the colored fill will be drawn by code). No text. Image size 1024x128 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 3. Ícono de vida → `source_art/ui/pieces/hud_corazon.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a single red heart with a small white-and-gold medical cross on its lower right, thick dark outline, hard cel shading, readable at 48x48. Image size 256x256 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 4. Ícono de moneda → `source_art/ui/pieces/hud_moneda.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a single gold coin seen slightly from the side, a simple embossed center mark, thick dark outline, hard cel shading, readable at 48x48. No skull, no text. Image size 256x256 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 5. Chapa de nivel → `source_art/ui/pieces/hud_chapa_nivel.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty teal badge plate that sits at the left end of the XP bar: a rounded rectangle in teal with a gold rim and dark outline, and a small gold-outlined star on its left side. Leave the right part empty and flat for the text "LV. 3" that code will draw. No text. Image size 384x160 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 6. Panel de ronda y cuenta regresiva → `source_art/ui/pieces/hud_panel_ronda.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a wide HUD panel with a thick dark outline, thin gold inner line, ornamental star-and-burst corners and dotted borders, and a flat dark teal-black center that can stretch. Leave the center empty and also leave the top-center area clean, since a ribbon banner will be placed over it. No text. Image size 1280x512 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 7. Listón de «RONDA» → `source_art/ui/pieces/hud_liston_ronda.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty curved ribbon banner in dark teal with a thin gold edge, folded tails on both sides, thick dark outline, hard cel shading. The central area is flat and empty for the text "RONDA 5" that code will draw. No text. Image size 768x256 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 8. Panel vertical de progreso → `source_art/ui/pieces/hud_cadena_panel.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a tall vertical HUD panel with a thick dark outline, thin gold inner line, small ornaments at the top and bottom, and a flat dark teal-black center that can stretch vertically. Leave it empty. No text. Image size 256x1280 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 9. Nodo de progreso vacío → `source_art/ui/pieces/hud_nodo_vacio.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: one empty round progress node: a dark circle with a thin gold ring and a thick dark outline, with short chain-link stubs above and below it. Flat dark center. Image size 192x192 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 10. Nodo de progreso completado → `source_art/ui/pieces/hud_nodo_lleno.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: one filled round progress node: same shape as the empty one but filled with warm glowing gold-cream, with short chain-link stubs above and below it. Image size 192x192 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 11. Calavera de «ronda final» → `source_art/ui/pieces/hud_calavera_final.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a small cream-colored skull with dark eye sockets and a thick dark outline, hard cel shading, readable at 48x48. No text. Image size 256x256 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### Piezas de la tienda (adjunta `source_art/ui/mockups/shop.png`)

### 1. Barra de cabecera de la tienda → `source_art/ui/pieces/shop_cabecera.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a very wide header bar with a thick dark outline, a thin gold inner line, a metal rim with rivets at the corners, and a flat dark teal-black center that can stretch horizontally. Leave it empty. No text. Image size 2048x320 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 2. Placa de título tipo pergamino → `source_art/ui/pieces/shop_titulo_pergamino.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty torn-edge parchment plate in cream paper color with a dark outline and small gold stars at both ends. The center is flat paper for the title text that code will draw. No text. Image size 1280x256 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 3. Botón dorado grande (SIGUIENTE RONDA y precios) → `source_art/ui/pieces/shop_boton_dorado.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty wide gold button plate with a thick dark outline, a lighter gold bevel, small star ornaments at both ends and rivets in the corners. Flat gold center so it can stretch horizontally. No text. Image size 1024x256 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 4. Botón de bronce (REPETIR) → `source_art/ui/pieces/shop_boton_bronce.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty wide bronze-orange button plate with a thick dark outline, a darker rim, riveted corners and a flat bronze center that can stretch horizontally. No text, no icons. Image size 768x224 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 5. Botón cuadrado para estadísticas → `source_art/ui/pieces/shop_boton_icono.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty square dark teal button with a thin gold rim and rounded corners, a thick dark outline, flat center. No icon, no text. Image size 256x256 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 6. Botón pequeño «Bloquear» → `source_art/ui/pieces/shop_boton_bloquear.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty small dark teal button with a thin gold rim, thick dark outline and rounded ends, a flat center that can stretch horizontally. Leave room at the left for a lock icon. No text, no icon. Image size 512x160 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 7. Ícono de candado → `source_art/ui/pieces/padlock_icon.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a small gold padlock, thick dark outline, hard cel shading, readable at 32x32. Image size 128x128 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 8. Carta de oferta: Común (gris) → `source_art/ui/pieces/shop_carta_comun.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a tall shop offer card frame, common rarity, gray: a gray metal outer frame with a thick dark outline, an upper inner area (empty, flat mid-gray) for the weapon icon, a small tab sticking out at the top center for the rarity word (empty), and a cream parchment lower area for the name and stat lines (empty). Rounded corners. No text, no icons. Image size 768x1152 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 9. Carta de oferta: Raro (azul) → `source_art/ui/pieces/shop_carta_raro.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: the same card frame as the common one, same shape and layout, but rare rarity: blue frame and a flat blue upper area. Empty tab, empty parchment lower area. No text, no icons. Image size 768x1152 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 10. Carta de oferta: Épico (morado) → `source_art/ui/pieces/shop_carta_epico.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: the same card frame as the common one, same shape and layout, but epic rarity: purple frame and a flat purple upper area. Empty tab, empty parchment lower area. No text, no icons. Image size 768x1152 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 11. Carta de oferta: Legendario (rojo) → `source_art/ui/pieces/shop_carta_legendaria.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: the same card frame as the common one, same shape and layout, but legendary rarity: red frame and a flat red upper area. Empty tab, empty parchment lower area. No text, no icons. Image size 768x1152 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 12. Placa de precio → `source_art/ui/pieces/shop_precio.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty gold price plate with a thick dark outline, a bevel and small corner rivets, flat gold center, slightly rounded rectangle that hangs from the bottom edge of a card. No text, no coin. Image size 512x192 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 13. Marco del panel de estadísticas → `source_art/ui/pieces/shop_panel_stats.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a large framed panel with an ornate gold-and-dark-teal frame, small skull ornaments in the four corners, a thick dark outline and a flat dark teal-black center that can stretch. Leave it empty. No tabs, no text. Image size 1024x1024 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 14. Pestaña activa → `source_art/ui/pieces/shop_pestana_activa.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty tab shape for a panel: gold-cream colored, rounded top corners, flat bottom edge that joins the panel, thick dark outline. No text. Image size 512x160 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 15. Pestaña inactiva → `source_art/ui/pieces/shop_pestana_inactiva.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty tab shape for a panel, same shape as the active tab but dark teal with a thin gold rim and dimmer, flat bottom edge, thick dark outline. No text. Image size 512x160 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 16. Panel de inventario (Objetos / Armas) → `source_art/ui/pieces/shop_panel_inventario.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: a wide rectangular panel with a thick dark outline, a thin gold inner line, small corner ornaments and a flat dark teal-black center that can stretch horizontally. Leave it empty. No text, no slots. Image size 1280x384 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 17. Ranura de inventario → `source_art/ui/pieces/shop_ranura.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: one empty square inventory slot: a dark inset square with a thin gold-brown rim and a thick dark outline, slightly rounded corners, flat dark center. No icon. Image size 192x192 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 18. Tira de clases → `source_art/ui/pieces/shop_tira_clases.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty wide strip panel with a thick dark outline, a thin gold line and flat dark teal-black center that can stretch horizontally, with small end caps. Leave it empty. No text, no chips. Image size 1280x192 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### 19. Chip de clase → `source_art/ui/pieces/shop_chip_clase.png`
```
Using the attached UI mockup as the exact style reference (same palette, outline weight, gold rim, hard-edged cel shading, riveted metal and paper texture), create ONLY this isolated UI piece: an empty small rounded tag (chip) in dark teal with a thin gold rim and a thick dark outline, flat center that can stretch horizontally. No text, no icon. Image size 384x128 pixels. PNG with a fully transparent background, nothing else in the image, no cast shadow outside the shape, no extra decorations.
```

### Lista de control

| Pieza | Archivo | Hecho |
|---|---|---|
| Panel de vida, nivel y monedas | `source_art/ui/pieces/hud_panel_vida.png` | ✅ |
| Marco de barra (vida y XP) | `source_art/ui/pieces/hud_barra_marco.png` | ✅ |
| Ícono de vida | `source_art/ui/pieces/hud_corazon.png` | ✅ |
| Ícono de moneda | `source_art/ui/pieces/hud_moneda.png` | ✅ |
| Chapa de nivel | `source_art/ui/pieces/hud_chapa_nivel.png` | ✅ |
| Panel de ronda y cuenta regresiva | `source_art/ui/pieces/hud_panel_ronda.png` | ✅ |
| Listón de «RONDA» | `source_art/ui/pieces/hud_liston_ronda.png` | ✅ |
| Panel vertical de progreso | `source_art/ui/pieces/hud_cadena_panel.png` | ✅ |
| Nodo de progreso vacío | `source_art/ui/pieces/hud_nodo_vacio.png` | ✅ |
| Nodo de progreso completado | `source_art/ui/pieces/hud_nodo_lleno.png` | ✅ |
| Calavera de «ronda final» | `source_art/ui/pieces/hud_calavera_final.png` | ✅ |
| Barra de cabecera de la tienda | `source_art/ui/pieces/shop_cabecera.png` | ✅ |
| Placa de título tipo pergamino | `source_art/ui/pieces/shop_titulo_pergamino.png` | ✅ |
| Botón dorado grande (SIGUIENTE RONDA y precios) | `source_art/ui/pieces/shop_boton_dorado.png` | ✅ |
| Botón de bronce (REPETIR) | `source_art/ui/pieces/shop_boton_bronce.png` | ✅ |
| Botón cuadrado para estadísticas (pieza disponible; sin atajo en la tienda) | `source_art/ui/pieces/shop_boton_icono.png` | ✅ |
| Botón pequeño «Bloquear» | `source_art/ui/pieces/shop_boton_bloquear.png` | ✅ |
| Ícono de candado | `source_art/ui/pieces/padlock_icon.png` | ✅ |
| Carta de oferta: Común (gris) | `source_art/ui/pieces/shop_carta_comun.png` | ✅ |
| Carta de oferta: Raro (azul) | `source_art/ui/pieces/shop_carta_raro.png` | ✅ |
| Carta de oferta: Épico (morado) | `source_art/ui/pieces/shop_carta_epico.png` | ✅ |
| Carta de oferta: Legendario (rojo) | `source_art/ui/pieces/shop_carta_legendaria.png` | ✅ |
| Placa de precio | `source_art/ui/pieces/shop_precio.png` | ✅ |
| Marco del panel de estadísticas | `source_art/ui/pieces/shop_panel_stats.png` | ✅ |
| Pestaña activa | `source_art/ui/pieces/shop_pestana_activa.png` | ✅ |
| Pestaña inactiva | `source_art/ui/pieces/shop_pestana_inactiva.png` | ✅ |
| Panel de inventario (Objetos / Armas) | `source_art/ui/pieces/shop_panel_inventario.png` | ✅ |
| Ranura de inventario | `source_art/ui/pieces/shop_ranura.png` | ✅ |
| Tira de clases | `source_art/ui/pieces/shop_tira_clases.png` | ✅ |
| Chip de clase | `source_art/ui/pieces/shop_chip_clase.png` | ✅ |

Cuando termines, avísame; las proceso con una herramienta (`tools/ui/prepare_ui.py`) y las uso para armar el HUD y la tienda. Con las piezas ya hechas puedo avanzar por partes: el HUD completo necesita las 11 primeras y la tienda las 19 siguientes. Mientras tanto, el trabajo sigue con las texturas que ya tenemos.

---

## 9. Seis pantallas: créditos, cómo jugar, elige personaje, elige arma, pausa y picante

Estas pantallas reutilizan piezas del inicio, el HUD y la tienda. Quedan aquí los prompts de las maquetas y de las piezas nuevas.

### Carpetas y nombres de archivo

| Qué | Carpeta | Archivos |
|---|---|---|
| Maquetas (una por pantalla) | `source_art/ui/mockups/` | `source_art/ui/mockups/credits.png`, `source_art/ui/mockups/how_to_play.png`, `source_art/ui/mockups/character_select.png`, `source_art/ui/mockups/weapon_select.png`, `source_art/ui/mockups/pause.png`, `source_art/ui/mockups/picante_select.png` |
| Piezas nuevas (pocas) | `source_art/ui/pieces/` | `source_art/ui/pieces/credits_member_plate.png`, `source_art/ui/pieces/how_to_play_icons.png`, `source_art/ui/pieces/picante_emblems.png` |

El nombre elegido para la pantalla es **ELIGE TU PICANTE** (`source_art/ui/mockups/picante_select.png`). La maqueta de personaje está en `source_art/ui/mockups/character_select.png`.

### Lo que NO tienes que volver a generar (ya existe y lo reutilizo)

Panel (`source_art/ui/pieces/panel.png`), botón con 4 estados, banderín de papel picado, marco de lotería, cartel del título, los 4 marcos de carta por nivel, la placa de precio, las ranuras, las pestañas, los chips, los íconos de estadística, el corazón y la moneda, y los retratos de los héroes.

### Prompt de estilo (adjunta `source_art/ui/mockups/main_menu_v1.png` y `source_art/ui/mockups/shop.png`, y pégalo primero)

```
I'm designing the remaining UI screens of "Brochacho", a dark top-down survival shooter with Mexican street-food heroes fighting zombies. I attached two finished mockups (main menu and shop). Every new screen must match them exactly in style: dark teal-black night-market backdrop, gold-and-dark-teal framed panels with riveted corners, cream parchment areas, red-and-gold title banners, a papel picado banner strip along the top, lotería-style cards, bold uppercase labels. 16:9 image, 1920x1080, UI only. Use only the Spanish labels I give you. Confirm and wait for the first screen.
```

### Maquetas de pantalla (cada una en la misma conversación, después del prompt de estilo)

#### ~~1. Créditos → `source_art/ui/mockups/credits.png`~~
Solo se mostrará la sección de integrantes.
```
Screen 1: Credits screen. A red-and-gold title banner "CRÉDITOS" at the top, the papel picado strip above it. In the center, one large framed parchment panel titled "INTEGRANTES" with a ribbon, containing a vertical list of 4 identical team member name plates (small lotería-style ticket plates with a number badge on the left and the placeholder text "NOMBRE DEL INTEGRANTE" and a small line "ROL" under it). A wide "ATRÁS" button at the bottom center. Dark night-market backdrop with string lights, vignette. Same style as defined.
```

#### ~~2. Cómo jugar → `source_art/ui/mockups/how_to_play.png`~~
```
Screen 2: How-to-play screen. Red-and-gold title banner "CÓMO JUGAR", papel picado strip on top. A large cream parchment panel in the center with six numbered rows, each row with a round icon on the left and one short line of text: 1 "MUÉVETE CON WASD O LAS FLECHAS", 2 "TUS ARMAS ATACAN SOLAS", 3 "RECOGE LAS FICHAS DORADAS: DAN MONEDAS Y EXPERIENCIA", 4 "SUBE DE NIVEL Y ELIGE UNA MEJORA", 5 "COMPRA ARMAS Y OBJETOS EN LA TIENDA", 6 "SOBREVIVE 10 RONDAS Y VENCE AL JEFE". A wide "ATRÁS" button at the bottom center. Same style as defined.
```

#### ~~3. Elige tu personaje → `source_art/ui/mockups/character_select.png`~~
```
Screen 3: Character select. Red-and-gold title banner "ELIGE TU PERSONAJE", papel picado strip on top. In the middle, a row of 5 tall lotería-style hero cards numbered 1 to 5 with name ribbons (EL TACO AL PASTOR, EL BURRITO TANQUE, EL CHURRO VELOZ, EL ELOTE FRANCOTIRADOR, LA QUESADILLA CURATIVA); the first card is selected: slightly raised with a gold glow, the others dimmer. Hero illustrations are placeholder dark silhouettes. Below the cards, a framed panel for the selected hero with a short description line and a row of four stat chips with small icons (health, speed, damage, armor). Bottom buttons: "ATRÁS" on the left, "ALEATORIO" in the middle and a large gold "SIGUIENTE" on the right. Same style as defined.
```

#### ~~4. Elige tu arma → `source_art/ui/mockups/weapon_select.png`~~
```
Screen 4: Starting weapon select. Red-and-gold title banner "ELIGE TU ARMA INICIAL", papel picado strip on top. Left two thirds: a grid of 8 weapon cards (2 rows of 4) in the gray common-rarity card style with a weapon icon in a square area, the weapon name on a parchment strip and a small type tag ("CUERPO A CUERPO" or "A DISTANCIA"); one card is selected with a gold glow. Right third: a framed panel titled with the selected weapon name, a larger icon, and four stat lines (damage, reload, range, class) with small icons. Bottom buttons: "ATRÁS" on the left and a large gold "COMENZAR" on the right. Same style as defined.
```

#### ~~5. Pausa → `source_art/ui/mockups/pause.png`~~
```
Screen 5: Pause menu over a dimmed dark arena (zombie silhouettes barely visible behind). A centered large framed panel with a ribbon banner "PAUSA". Left column: four stacked buttons "CONTINUAR" (focused, gold), "REINICIAR", "OPCIONES", "MENÚ PRINCIPAL", and below them a small label "VELOCIDAD DE JUEGO" with three chips "1x", "1.5x", "2x". Middle: a panel "ARMAS (4/6)" listing four weapons with small icons and names, and under it a strip "CLASES ACTIVAS". Right: a statistics panel with tabs "Principal" and "Secundaria" and rows with small icons. Footer text "P / ESC PARA CONTINUAR". Same style as defined.
```

#### ~~6. Elige tu picante (antes «Elige el peligro») → `source_art/ui/mockups/picante_select.png`~~
Ahora son **6 niveles** (del 0 al 5). Nombres: 0 Suave · 1 Jalapeño · 2 Serrano · 3 De árbol · 4 Habanero · 5 Reaper.
```
Screen 6: Difficulty select. Red-and-gold title banner "ELIGE TU PICANTE", papel picado strip on top. In the middle, a row of 6 tall narrow cards side by side for six heat levels, numbered 0 to 5, each with a big chili emblem on top, the level name on a ribbon (SUAVE, JALAPEÑO, SERRANO, DE ÁRBOL, HABANERO, REAPER) and three short placeholder lines of rules. Colors and glow grow in intensity from left to right: card 0 calm green, card 1 green-yellow, card 2 orange, card 3 red-orange, card 4 deep red with small flames, card 5 black-and-red with strong fire and a skull shape in the flames. Card 0 is selected (raised, gold glow), the others slightly dimmer. Below the row, a wide framed panel for the selected level with its description. Bottom buttons: "ATRÁS" on the left and a large gold "EMPEZAR" on the right. Same style as defined.
```

### Piezas nuevas (adjunta la maqueta de la pantalla que corresponda)

#### ~~7. Placa de integrante → `source_art/ui/pieces/credits_member_plate.png`~~
Adjunta `source_art/ui/mockups/credits.png`.
```
Using the attached mockup as the exact style reference, create ONLY this isolated UI piece: an empty wide name plate shaped like a small lotería ticket: cream parchment center, dark outline, thin gold border, a round numbered-badge area on the left (empty) and a flat stretchable center. Image size 1536x384 pixels. PNG with a fully transparent background, no text, nothing else in the image.
```

#### ~~8. Íconos de «cómo jugar» → `source_art/ui/pieces/how_to_play_icons.png`~~
Adjunta `source_art/ui/mockups/how_to_play.png`.
```
Using the attached mockup as the exact style reference, create ONLY a sprite sheet of 6 round icons for a how-to-play screen, arranged in a 3x2 grid on a 1536x1024 image (each cell 512x512), PNG with a fully transparent background, no text, thick dark outline, hard cel shading, one clear symbol per icon readable at 64x64. Order left to right, top to bottom: 1 four keyboard keys W A S D in a cross, 2 a crosshair over a zombie silhouette with small slash marks (auto attack), 3 a glowing gold token with sparkles (pickup), 4 a star with an upward arrow (level up), 5 a market stall with an awning (shop), 6 a large cream skull with a crown (final boss). Accent colors: gold, red, teal.
```

#### ~~9. Emblemas de los 6 niveles de picante → `source_art/ui/pieces/picante_emblems.png`~~
Adjunta `source_art/ui/mockups/picante_select.png`.
```
Using the attached mockup as the exact style reference, create ONLY a sprite sheet of 6 chili emblems for difficulty levels, arranged in a 3x2 grid on a 2304x1536 image (each cell 768x768), PNG with a fully transparent background, no text, thick dark outline, hard cel shading, each emblem readable at 96x96, growing in intensity in reading order (left to right, top to bottom): 1 a pale green sweet bell-pepper style chili, calm and clean (SUAVE); 2 a green jalapeño with a small leaf (JALAPEÑO); 3 a bright orange-green serrano chili (SERRANO); 4 a thin red chile de árbol with tiny sparks (DE ÁRBOL); 5 a deep red habanero with small flames at the tip (HABANERO); 6 a black-and-red Carolina Reaper style pepper engulfed in fire with a small skull shape in the flames (REAPER). Same style in all six.
```

### Lista de control

| Pieza | Archivo | Hecho |
|---|---|---|
| Maqueta de créditos | `source_art/ui/mockups/credits.png` | ✅ |
| Maqueta de cómo jugar | `source_art/ui/mockups/how_to_play.png` | ✅ |
| Maqueta de elige personaje | `source_art/ui/mockups/character_select.png` | ✅ |
| Maqueta de elige arma | `source_art/ui/mockups/weapon_select.png` | ✅ |
| Maqueta de pausa | `source_art/ui/mockups/pause.png` | ✅ |
| Maqueta de picante (antes peligro) | `source_art/ui/mockups/picante_select.png` | ✅ |
| Placa de integrante | `source_art/ui/pieces/credits_member_plate.png` | ✅ |
| Íconos de cómo jugar | `source_art/ui/pieces/how_to_play_icons.png` | ✅ |
| Emblemas de los 6 niveles de picante | `source_art/ui/pieces/picante_emblems.png` | ✅ |

---

## 10. Ideas para renombrar «Elige el peligro»

La pantalla tiene 3 niveles (0, 1 y 2) que suben la vida y el daño de los zombis, su cantidad y, en el más alto, activan los élites. Ideas que van con la temática de comida mexicana, zombis y lucha libre:

| # | Nombre de la pantalla | Nombres de los 3 niveles | Por qué encaja |
|---|---|---|---|
| 1 | **ELIGE TU PICANTE** | Suave · Picoso · Muy picoso | Es comida, se entiende al instante, y ya hay chiles y salsas en armas, ítems y mejoras. **Mi recomendación.** |
| 2 | **ELIGE TU SALSA** | Verde · Roja · Macha | Misma idea con salsas reales: de la más suave a la más fuerte. |
| 3 | **ELIGE TU FUNCIÓN** | Preliminar · Estelar · Máscara contra cabellera | Lucha libre: la función va subiendo hasta la lucha final de apuestas. |
| 4 | **ELIGE TU APUESTA** | Con suerte · Doble o nada · Todo o nada | Lotería y lucha de apuestas: más riesgo, más tensión. |
| 5 | **¿QUÉ TAN BRAVO?** | Mansito · Bravo · Bravísimo | Modismo mexicano para algo feroz o picante; suena a barrio. |
| 6 | **NIVEL DE INFESTACIÓN** | Brote · Plaga · Apocalipsis | Más directo y oscuro, centrado en los zombis. |
| 7 | **ELIGE TU HORDA** | Manada · Horda · Marabunta | Habla de lo que te va a perseguir. |

**Decisión tomada: «ELIGE TU PICANTE», ahora con 6 niveles (0 a 5): Suave · Jalapeño · Serrano · De árbol · Habanero · Reaper.** Qué cambia en el juego: el título de esta pantalla, los nombres de los tres niveles, el texto «Peligro N» del HUD y del menú de pausa (por ejemplo «Picante 1»), y la documentación. Las reglas de cada nivel no cambian.

---

## 11. Ilustraciones de los héroes para las cartas de lotería

**Por qué:** estas ilustraciones sustituyen el sprite del juego recortado por un retrato vertical, de frente y con el equipo visible, tanto en el menú como en la selección de personaje.

**Entregados:** cinco PNG transparentes de 1664×2496 (2:3) en `source_art/sprites/heroes/`, con nombres `<id>_card_art.png`:

| Héroe | Archivo | Adjunta como referencia de identidad |
|---|---|---|
| Taco al Pastor | `source_art/sprites/heroes/pastor_card_art.png` | `source_art/sprites/heroes/pastor.png` |
| Burrito Tanque | `source_art/sprites/heroes/burrito_card_art.png` | `source_art/sprites/heroes/burrito.png` |
| Churro Veloz | `source_art/sprites/heroes/churro_card_art.png` | `source_art/sprites/heroes/churro.png` |
| Elote Francotirador | `source_art/sprites/heroes/elote_card_art.png` | `source_art/sprites/heroes/elote.png` |
| Quesadilla Curativa | `source_art/sprites/heroes/quesadilla_card_art.png` | `source_art/sprites/heroes/quesadilla.png` |

**Cómo usarlo:** abre una conversación nueva, adjunta `source_art/ui/mockups/main_menu_v1.png` (para el estilo de la carta) y pega el prompt de estilo. Luego, para cada héroe, adjunta su sprite de la tabla y pega su prompt.

**Prompt de estilo (pégalo primero):**
```
I'm illustrating the 5 heroes of "Brochacho", a dark top-down survival shooter with Mexican street-food warriors. I attached the main menu mockup: each hero will appear on a tall lotería-style card. For every hero I'll attach the hero's existing game sprite: keep EXACTLY the same character design, colors, gear and face, and only redraw it as a large heroic card illustration seen FROM THE FRONT: dark graphic-novel look, bold black ink outlines, hard cel shading, dramatic rim lighting, gritty and serious (not cute). Vertical 1024x1536, PNG with a fully transparent background, a single character, nothing else, no text, no frame, no floor shadow. Composition rules for the card: the character fills most of the height, standing in a powerful, imposing FRONT-FACING pose, body and face looking straight at the viewer (not in three-quarter view and not in profile), a near-symmetrical stance with feet planted wide apart and chest out, holding its weapon clearly visible in front of the body, shot from a slightly low camera angle to look monumental, feet at about 85% of the height; keep the top-left corner area and the bottom 15% of the image empty of important details (a number badge and a name ribbon will cover them).
Confirm and wait for the first hero.
```

**~~Taco al Pastor → `source_art/sprites/heroes/pastor_card_art.png`~~**
```
Hero 1: "Taco al Pastor". Attach the Taco al Pastor sprite. Pose: facing the viewer straight on, legs wide apart, chest out, one scarred fist clenched at his side and the other hand holding a long trompo knife upright in front of his chest, the red bandana hanging down the front, glowing orange eyes staring at the viewer, an imposing symmetrical stance. Same style as defined.
```

**~~Burrito Tanque → `source_art/sprites/heroes/burrito_card_art.png`~~**
```
Hero 2: "Burrito Tanque". Attach the Burrito Tanque sprite. Pose: facing the viewer straight on like a wall, legs planted wide, a dented cast-iron pan held as a shield in front of one forearm, the other fist clenched at his side, riveted foil armor and pot-lid helmet with a narrow visor slit glowing from the eyes, an imposing symmetrical stance. Same style as defined.
```

**~~Churro Veloz → `source_art/sprites/heroes/churro_card_art.png`~~**
```
Hero 3: "Churro Veloz". Attach the Churro Veloz sprite. Pose: facing the viewer straight on, standing tall with legs apart, a short serrated blade in each hand crossed in an X in front of the chest, cinnamon-sugar sparks swirling around like smoke, black face wrap with sharp amber eyes staring at the viewer, an imposing symmetrical stance. Same style as defined.
```

**~~Elote Francotirador → `source_art/sprites/heroes/elote_card_art.png`~~**
```
Hero 4: "Elote Francotirador". Attach the Elote Francotirador sprite. Pose: facing the viewer straight on, standing firm with legs apart, a long improvised corn-cob rifle held diagonally across the chest with both hands, one eye behind a cracked tactical goggle, the husk hood and cloak spreading around the shoulders like a cape, an imposing symmetrical stance. Same style as defined.
```

**~~Quesadilla Curativa → `source_art/sprites/heroes/quesadilla_card_art.png`~~**
```
Hero 5: "Quesadilla Curativa". Attach the Quesadilla Curativa sprite. Pose: facing the viewer straight on, legs apart, one hand raising a sizzling cast-iron spatula like a sword at his side and the other hand holding up a glowing vial taken from the bandolier, melted cheese dripping like a golden beard, cracked respirator mask, medic cross on the breastplate, an imposing symmetrical stance. Same style as defined.
```

**Si algo sale mal:** si cambia el diseño del héroe, escribe *«Redo it keeping exactly the same design as the attached sprite.»* Si trae fondo, *«Regenerate it with a fully transparent background (PNG with alpha channel).»* Si sale de lado o en tres cuartos, escribe *«Redo it facing the viewer straight on, front view, symmetrical imposing stance.»* Si queda demasiado caricaturesco, *«Less cute, more gritty and serious, realistic proportions.»*

**Preparación:** `python tools/ui/prepare_ui.py --heroes` recorta y escala los originales para las cartas de selección y el menú rotativo. Si falta una carta, se usa el retrato anterior o el sprite del juego.

| Pieza | Hecho |
|---|---|
| `source_art/sprites/heroes/pastor_card_art.png` | ✅ |
| `source_art/sprites/heroes/burrito_card_art.png` | ✅ |
| `source_art/sprites/heroes/churro_card_art.png` | ✅ |
| `source_art/sprites/heroes/elote_card_art.png` | ✅ |
| `source_art/sprites/heroes/quesadilla_card_art.png` | ✅ |

---

## 12. Pantallas de fin de partida: derrota y victoria

Las pantallas de derrota y victoria comparten el nuevo estilo del mercado. Muestran lo mismo: cuántas rondas llegaste, las bajas, las monedas ganadas, el nivel final, el picante elegido y la mejor puntuación. Dos maquetas y una pieza nueva, siguiendo el método de siempre.

### Carpetas y nombres de archivo

| Qué | Carpeta | Archivo |
|---|---|---|
| Maqueta de derrota | `source_art/ui/mockups/` | `source_art/ui/mockups/defeat.png` |
| Maqueta de victoria | `source_art/ui/mockups/` | `source_art/ui/mockups/victory.png` |
| Emblemas del resultado | `source_art/ui/pieces/` | `source_art/ui/pieces/result_emblems.png` |

Se reutilizan los paneles, los botones, el listón, el banderín, las ranuras, los íconos de estadística y la carta de lotería de los héroes: no hay que generarlos otra vez.

### Prompt de estilo (adjunta `source_art/ui/mockups/pause.png` y `source_art/ui/mockups/main_menu_v1.png`, y pégalo primero)
```
I'm designing the end-of-run screens of "Brochacho", a dark top-down survival shooter with Mexican street-food heroes fighting zombies. I attached two finished mockups (pause menu and main menu). Both new screens must match them exactly in style: dark teal-black night-market backdrop with string lights, gold-and-dark-teal framed panels with riveted corners, cream parchment areas, red-and-gold curved ribbon title banners, a papel picado strip along the top, lotería-style hero card, bold uppercase labels. 16:9 image, 1920x1080, UI only. Use only the Spanish labels I give you. Confirm and wait for the first screen.
```

### ~~1. Derrota → `source_art/ui/mockups/defeat.png`~~
```
Screen 1: Defeat screen. A large curved red-and-gold ribbon banner "¡HAS CAÍDO!" at the top, the papel picado strip above it but desaturated and slightly torn, the whole scene darker and colder than the other screens with a faint cracked-glass vignette and a few zombie hands reaching in from the bottom corners. Left: a tall lotería-style hero card (placeholder dark silhouette of a hero) slightly tilted and washed out in gray with a small cracked skull stamp over a corner and a name ribbon "EL TACO AL PASTOR". Right: a framed parchment panel titled with a ribbon "RESUMEN" containing six rows with small icons and values: "RONDA ALCANZADA 7 / 10", "ZOMBIS ELIMINADOS 312", "MONEDAS GANADAS 845", "NIVEL FINAL 9", "PICANTE 3 · DE ÁRBOL", "MEJOR PUNTUACIÓN 8128". Under the panel two buttons: a large gold "REINTENTAR" and a dark "MENÚ PRINCIPAL". Same style as defined.
```

### ~~2. Victoria → `source_art/ui/mockups/victory.png`~~
```
Screen 2: Victory screen. A large curved red-and-gold ribbon banner "¡VICTORIA!" at the top with sparkles, the papel picado strip above it bright and colorful, warm golden light and confetti falling over the night-market backdrop. Left: a tall lotería-style hero card (placeholder dark silhouette of a hero) glowing with a gold frame, a small crown icon over a corner and a name ribbon "EL TACO AL PASTOR". Right: a framed parchment panel titled with a ribbon "RESUMEN" containing six rows with small icons and values: "RONDAS SUPERADAS 10 / 10", "ZOMBIS ELIMINADOS 640", "MONEDAS GANADAS 1620", "NIVEL FINAL 17", "PICANTE 3 · DE ÁRBOL", "MEJOR PUNTUACIÓN 12840". Under the panel two buttons: a large gold "JUGAR DE NUEVO" and a dark "MENÚ PRINCIPAL". Same style as defined.
```

### ~~3. Emblemas del resultado → `source_art/ui/pieces/result_emblems.png`~~
Adjunta `source_art/ui/mockups/defeat.png` y `source_art/ui/mockups/victory.png`.
```
Using the attached mockups as the exact style reference, create ONLY a sprite sheet of 2 emblems for the end-of-run screens, side by side on a 1536x768 image (each cell 768x768), PNG with a fully transparent background, no text, thick dark outline, hard cel shading, each readable at 128x128: 1 a cracked cream skull with a broken crown of thorns and a few small zombie hands around it, gray-teal and dim red accents (DEFEAT); 2 a golden trophy cup with a laurel wreath and a small crown on top, warm gold and red accents with a few sparkles (VICTORY). Same style in both.
```

### Lista de control

| Pieza | Archivo | Hecho |
|---|---|---|
| Maqueta de derrota | `source_art/ui/mockups/defeat.png` | ✅ |
| Maqueta de victoria | `source_art/ui/mockups/victory.png` | ✅ |
| Emblemas del resultado | `source_art/ui/pieces/result_emblems.png` | ✅ |

---

## 11b. Regenerar los héroes con el arma exacta del juego

**Decisión:** las ilustraciones de los héroes deben sostener **el mismo diseño de arma** que se ve en el juego (el ícono de esa arma). Hoy no coinciden: el Churro lleva dagas plateadas rectas y su ícono son dagas doradas con forma de churro; el Elote lleva un rifle en la carta, pero el arma que se le asignaba era otra.

**Qué arma lleva cada héroe en la carta** (la «arma insignia»: la que mejor lo representa; el jugador puede elegir cualquiera de sus 8 al empezar):

| Prioridad | Héroe | Arma que debe sostener | Ícono para adjuntar | Ilustración a reemplazar |
|---|---|---|---|---|
| 1 (no coincide) | Churro Veloz | Cuchillas Gemelas | `assets/icons/weapons_hires/cuchillas_gemelas.png` | `source_art/sprites/heroes/churro_card_art.png` |
| 2 (no coincide) | Elote Francotirador | Rifle de Elote | `assets/icons/weapons_hires/rifle_elote.png` | `source_art/sprites/heroes/elote_card_art.png` |
| 3 (parecido, no igual) | Taco al Pastor | Cuchillo de Trompo | `assets/icons/weapons_hires/cuchillo.png` | `source_art/sprites/heroes/pastor_card_art.png` |
| 4 (revisar) | Burrito Tanque | Sartén de Hierro | `assets/icons/weapons_hires/sarten.png` | `source_art/sprites/heroes/burrito_card_art.png` |
| 5 (revisar) | Quesadilla Curativa | Espátula | `assets/icons/weapons_hires/espatula.png` | `source_art/sprites/heroes/quesadilla_card_art.png` |

Empieza por el Churro y el Elote. Los otros tres solo si al compararlos con su ícono ves diferencias.

**Dónde guardar el resultado:** reemplaza el original `source_art/sprites/heroes/<id>_card_art.png` del héroe correspondiente. Mismo formato que antes: 1664×2496, PNG con fondo transparente.

**Cómo usarlo:** en la conversación donde hiciste los héroes (o una nueva con el prompt de estilo de la sección 11), adjunta **dos imágenes**: la ilustración actual del héroe y el ícono de su arma. Luego pega el prompt.

**Churro Veloz → `source_art/sprites/heroes/churro_card_art.png`**
```
Redraw the attached hero illustration (first image) with EXACTLY the same character, pose, framing, colors, lighting and style, changing ONLY the weapon: the two daggers he holds crossed in front of his chest must be exactly the weapon design shown in the second attached image (the "Cuchillas Gemelas" icon): two golden, ridged, churro-shaped daggers with wrapped handles and pointed tips, same shape, same golden-orange color, same details and the same wrapping. Keep the cinnamon-sugar sparks. Vertical 1664x2496, PNG with a fully transparent background, front view, no text, no frame.
```

**Elote Francotirador → `source_art/sprites/heroes/elote_card_art.png`**
```
Redraw the attached hero illustration (first image) with EXACTLY the same character, pose, framing, colors, lighting and style, changing ONLY the weapon: the rifle he holds diagonally across his chest must be exactly the weapon design shown in the second attached image (the "Rifle de Elote" icon): same shape, proportions, materials, colors, scope and details. Keep the husk cloak, the goggle and the bandolier. Vertical 1664x2496, PNG with a fully transparent background, front view, no text, no frame.
```

**Taco al Pastor → `source_art/sprites/heroes/pastor_card_art.png`**
```
Redraw the attached hero illustration (first image) with EXACTLY the same character, pose, framing, colors, lighting and style, changing ONLY the weapon: the knife he holds must be exactly the weapon design shown in the second attached image (the "Cuchillo de Trompo" icon): same blade shape and length, same bloodstains and scratches, same wrapped wooden handle and ring. Vertical 1664x2496, PNG with a fully transparent background, front view, no text, no frame.
```

**Burrito Tanque → `source_art/sprites/heroes/burrito_card_art.png`**
```
Redraw the attached hero illustration (first image) with EXACTLY the same character, pose, framing, colors, lighting and style, changing ONLY the weapon: the pan he holds as a shield must be exactly the design shown in the second attached image (the "Sartén de Hierro" icon): same dented cast-iron pan, same metal brackets, same spikes on the rim and the same handle with its ring. Vertical 1664x2496, PNG with a fully transparent background, front view, no text, no frame.
```

**Quesadilla Curativa → `source_art/sprites/heroes/quesadilla_card_art.png`**
```
Redraw the attached hero illustration (first image) with EXACTLY the same character, pose, framing, colors, lighting and style, changing ONLY the weapon: the spatula he raises must be exactly the design shown in the second attached image (the "Espátula" icon): same rectangular metal blade with its marks, same wrapped handle and ring. Vertical 1664x2496, PNG with a fully transparent background, front view, no text, no frame.
```

**Si el resultado cambia al personaje:** escribe *«The character changed. Keep EXACTLY the character from the first image and only replace the weapon with the one from the second image.»*

**Qué hago cuando los reemplaces:** vuelvo a generar las cartas con `tools/ui/prepare_ui.py --heroes` y reviso las capturas.

| Héroe | Hecho |
|---|---|
| Churro Veloz | ⏳ |
| Elote Francotirador | ⏳ |
| Taco al Pastor | ⏳ (si hace falta) |
| Burrito Tanque | ⏳ (si hace falta) |
| Quesadilla Curativa | ⏳ (si hace falta) |

---

## 13. Diseños para las tandas B y C: menú con estadísticas, cinemática, modos, estadísticas y opciones por pestañas

Son las pantallas nuevas del plan de mejoras. Mientras las diseñas, yo avanzo con el código de lo que no necesita diseño. Cada pantalla es **una maqueta** más **pocas piezas nuevas**; todo lo demás (paneles, botones, banderines, listones, tarjetas, ranuras, íconos de estadística) ya existe y se reutiliza.

El cooperativo de 2 jugadores queda **sin maquetas por ahora**: cuando decidamos hacerlo te escribo esos prompts.

### Carpetas y nombres de archivo

| Qué | Carpeta | Archivo |
|---|---|---|
| Maqueta del menú nuevo (5 botones, sin créditos) | `source_art/ui/mockups/` | `main_menu_v3.png` |
| Maqueta de la cinemática de inicio | `source_art/ui/mockups/` | `intro_splash.png` |
| Maqueta del selector de modo | `source_art/ui/mockups/` | `mode_select.png` |
| Maqueta de estadísticas (resumen) | `source_art/ui/mockups/` | `stats_summary.png` |
| Maqueta de estadísticas (desglose) | `source_art/ui/mockups/` | `stats_details.png` |
| Maquetas de opciones por pestañas | `source_art/ui/mockups/` | `options_sound.png`, `options_video.png`, `options_controls.png`, `options_gameplay.png` |
| Pieza: logo del estudio | `source_art/ui/pieces/` | `studio_logo.png` |
| Pieza: emblemas de modo (corto y estándar) | `source_art/ui/pieces/` | `mode_emblems.png` |
| Pieza: íconos de enemigos para el desglose | `source_art/ui/pieces/` | `enemy_icons.png` |
| Pieza: pestañas de opciones | `source_art/ui/pieces/` | `options_tab_active.png`, `options_tab_inactive.png` |
| Pieza: teclas para reasignar | `source_art/ui/pieces/` | `keycap.png`, `keycap_listening.png` |

### Prompt de estilo (adjunta `source_art/ui/mockups/main_menu_v1.png`, `pause.png` y `shop.png`, y pégalo primero)
```
I'm designing the remaining UI screens of "Brochacho", a dark top-down survival shooter with Mexican street-food heroes fighting zombies. I attached three finished mockups (main menu, pause menu, shop). Every new screen must match them exactly in style: dark teal-black night-market backdrop with string lights, gold-and-dark-teal framed panels with riveted corners, cream parchment areas, red-and-gold curved ribbon title banners, a papel picado strip along the top, bold uppercase labels, lotería-style cards. 16:9 image, 1920x1080, UI only. Use only the Spanish labels I give you. Confirm and wait for the first screen.
```

### Maquetas

#### 1. Menú principal nuevo → `source_art/ui/mockups/main_menu_v3.png`
```
Screen 1: Main menu with five buttons stacked on the right under the BROCHACHO title plaque: "JUGAR" (focused, gold glow), "CÓMO JUGAR", "OPCIONES", "ESTADÍSTICAS", "SALIR". On the left a tall lotería-style hero card with a placeholder dark silhouette and the name ribbon "EL TACO AL PASTOR". Small plate at the bottom right: "MEJOR PUNTUACIÓN: 0". Papel picado strip along the top, string lights, dark night-market backdrop. Same style as defined.
```

#### 2. Cinemática de inicio → `source_art/ui/mockups/intro_splash.png`
```
Screen 2: Intro splash screen shown when the game opens. Center: a studio logo placeholder emblem above the large BROCHACHO title plaque, glowing string lights, a few drifting papel picado flags and fireflies in a dark night-market square, silhouettes of zombies far in the background. At the bottom center, a small blinking-style prompt on a ribbon: "PULSA PARA CONTINUAR". No other buttons. Cinematic, atmospheric, a vignette on the edges. Same style as defined.
```

#### 3. Selector de modo → `source_art/ui/mockups/mode_select.png`
```
Screen 3: Game mode selection. A red-and-gold ribbon title "ELIGE TU MODO". Two large tall cards side by side: the left card "MODO CORTO" with a lightning bolt emblem and the lines "10 RONDAS" and "PARTIDAS RÁPIDAS", the right card "MODO ESTÁNDAR" with a crown-and-skull emblem and the lines "20 RONDAS" and "EL RETO COMPLETO" (the right card slightly more imposing). The left card is selected (raised with a gold glow). Below the cards a framed panel with one line of description. Bottom buttons: "ATRÁS" on the left and a large gold "SIGUIENTE" on the right. Same style as defined.
```

#### 4. Estadísticas, resumen → `source_art/ui/mockups/stats_summary.png`
```
Screen 4: Lifetime statistics summary. A red-and-gold ribbon title "ESTADÍSTICAS". A large framed parchment panel with a two-column list of rows, each with a small icon, a label and a value: "ZOMBIS ELIMINADOS 12 840 ›", "TIEMPO JUGADO 05:42:10", "MAYOR TIEMPO SOBREVIVIDO 21:30", "RONDAS JUGADAS 183", "RONDAS GANADAS 41", "RONDAS PERDIDAS 142", "DAÑO INFLIGIDO 4 920 311", "DISTANCIA RECORRIDA 52 km", "DINERO OBTENIDO 98 410", "DINERO GASTADO 91 230", "REROLLS EN TIENDA 322", "REROLLS DE MEJORAS 118". The first row ("ZOMBIS ELIMINADOS") shows a small "›" arrow to indicate it opens a detail view. Bottom: "ATRÁS" button. Same style as defined.
```

#### 5. Estadísticas, desglose → `source_art/ui/mockups/stats_details.png`
```
Screen 5: Kill breakdown by enemy type, opened from the statistics screen. Ribbon title "ZOMBIS ELIMINADOS". A framed parchment panel with a vertical list of 12 rows, each with a small enemy icon placeholder, the enemy name and a number with a thin proportion bar: ZOMBI, CORREDOR, HINCHADO, ACORAZADO, ESCUPIDOR, ENJAMBRE, COSTALERO, EMBESTIDOR, INVOCADOR, CARNICERO, MARIACHI ZOMBI, LUCHADOR ZOMBI. A total line at the bottom: "TOTAL 12 840". Bottom: "ATRÁS" button. Same style as defined.
```

#### 6. Opciones por pestañas → cuatro maquetas
Las cuatro comparten el marco: título «OPCIONES», una fila de 4 pestañas («SONIDO», «VIDEO», «CONTROLES», «JUGABILIDAD») sobre el panel, con la pestaña activa en crema y las demás oscuras, el botón «ATRÁS» abajo.

`source_art/ui/mockups/options_sound.png`
```
Screen 6a: Options screen with tabs. The "SONIDO" tab is active. Content: three labeled sliders "VOLUMEN GENERAL", "MÚSICA", "EFECTOS" each with a percentage readout. Same style as defined.
```
`source_art/ui/mockups/options_video.png`
```
Screen 6b: Options screen with tabs. The "VIDEO" tab is active. Content: a toggle "PANTALLA COMPLETA (F11)", dropdowns "RESOLUCIÓN DE VENTANA" and "LÍMITE DE FPS", toggles "VSYNC" and "SACUDIDA DE PANTALLA", and a dropdown "CALIDAD DE EFECTOS". Same style as defined.
```
`source_art/ui/mockups/options_controls.png`
```
Screen 6c: Options screen with tabs. The "CONTROLES" tab is active. Content: a keybinding table with two columns of player labels "JUGADOR 1" and "JUGADOR 2" and rows "ARRIBA", "ABAJO", "IZQUIERDA", "DERECHA", "PAUSA", each with a key-cap button showing the current key (W, S, A, D, P for player 1; arrow keys and a number-pad key for player 2). One key-cap is highlighted gold with the text "PULSA UNA TECLA..." to show the listening state. A "RESTABLECER" button at the bottom right. Same style as defined.
```
`source_art/ui/mockups/options_gameplay.png`
```
Screen 6d: Options screen with tabs. The "JUGABILIDAD" tab is active. Content: a dropdown "VISTA DE LA ARENA" with the options "SEGUIR AL JUGADOR" and "MAPA COMPLETO", and a toggle "MOSTRAR NÚMEROS DE DAÑO". Same style as defined.
```

### Piezas nuevas (adjunta la maqueta que corresponda)

#### 7. Logo del estudio → `source_art/ui/pieces/studio_logo.png`
Adjunta `intro_splash.png`. Dime el nombre del estudio y lo reemplazo en el prompt; mientras tanto usa «NOMBRE DEL ESTUDIO».
```
Using the attached mockup as the exact style reference, create ONLY a studio logo emblem: a compact badge combining a crossed spatula and chili pepper over a circular gold-and-dark-teal seal, with a small banner below that reads "NOMBRE DEL ESTUDIO". Thick dark outline, hard cel shading, readable at 256x256. Image size 1024x1024 pixels, PNG with a fully transparent background, nothing else in the image.
```

#### 8. Emblemas de modo → `source_art/ui/pieces/mode_emblems.png`
Adjunta `mode_select.png`.
```
Using the attached mockup as the exact style reference, create ONLY a sprite sheet of 2 emblems side by side on a 1536x768 image (each cell 768x768), PNG with a fully transparent background, no text, thick dark outline, hard cel shading, readable at 128x128: 1 a yellow-and-teal lightning bolt inside a small hourglass (SHORT MODE); 2 a golden crown over a cracked skull with two crossed spatulas (STANDARD MODE). Same style in both.
```

#### 9. Íconos de enemigos → `source_art/ui/pieces/enemy_icons.png`
Adjunta `stats_details.png`.
```
Using the attached mockup as the exact style reference, create ONLY a sprite sheet of 12 enemy portrait icons arranged in a 4x3 grid on a 2048x1536 image (each cell 512x512), PNG with a fully transparent background, no text, thick dark outline, hard cel shading, each readable at 48x48. Each icon is a tight bust portrait of one zombie in a dark graphic-novel style, in reading order: 1 normal gray-green zombie with torn clothes, 2 lean fast zombie in a hoodie, 3 huge swollen zombie with stitched belly, 4 zombie wearing a cooking pot helmet and a tray shield, 5 hunched spitter zombie with a glowing green throat, 6 tiny scrawny swarm zombie with oversized head, 7 thief zombie carrying a gold-filled burlap sack, 8 brute zombie with a bull-skull helmet, 9 curandero zombie with a skull staff and green ember, 10 giant undead butcher with iron mask and cleaver, 11 undead mariachi with a sombrero and cracked guitar, 12 undead lucha libre wrestler in a red-and-blue mask.
```

#### 10. Pestañas de opciones → `source_art/ui/pieces/options_tab_active.png` y `options_tab_inactive.png`
Adjunta `options_sound.png`.
```
Using the attached mockup as the exact style reference, create ONLY two separate empty tab shapes for a panel, each on its own 768x224 image: 1 an ACTIVE tab: cream parchment color, rounded top corners, flat bottom edge that joins the panel, thick dark outline, thin gold line; 2 an INACTIVE tab: dark teal with a thin gold rim, dimmer, same shape. PNG with a fully transparent background, no text, nothing else. Deliver them as two images.
```

#### 11. Teclas para reasignar → `source_art/ui/pieces/keycap.png` y `keycap_listening.png`
Adjunta `options_controls.png`.
```
Using the attached mockup as the exact style reference, create ONLY two separate empty key-cap buttons, each on its own 512x256 image: 1 a normal key cap: dark teal with a thin gold rim and a subtle bevel, flat center that can stretch; 2 a LISTENING key cap: same shape but warm gold fill with a soft glow, to show it is waiting for a key press. PNG with a fully transparent background, no text, nothing else. Deliver them as two images.
```

### Lista de control

| Pieza | Archivo | Hecho |
|---|---|---|
| Menú nuevo | `source_art/ui/mockups/main_menu_v3.png` | ⏳ |
| Cinemática | `source_art/ui/mockups/intro_splash.png` | ⏳ |
| Selector de modo | `source_art/ui/mockups/mode_select.png` | ⏳ |
| Estadísticas (resumen) | `source_art/ui/mockups/stats_summary.png` | ⏳ |
| Estadísticas (desglose) | `source_art/ui/mockups/stats_details.png` | ⏳ |
| Opciones: sonido | `source_art/ui/mockups/options_sound.png` | ⏳ |
| Opciones: video | `source_art/ui/mockups/options_video.png` | ⏳ |
| Opciones: controles | `source_art/ui/mockups/options_controls.png` | ⏳ |
| Opciones: jugabilidad | `source_art/ui/mockups/options_gameplay.png` | ⏳ |
| Logo del estudio | `source_art/ui/pieces/studio_logo.png` | ⏳ |
| Emblemas de modo | `source_art/ui/pieces/mode_emblems.png` | ⏳ |
| Íconos de enemigos | `source_art/ui/pieces/enemy_icons.png` | ⏳ |
| Pestañas | `source_art/ui/pieces/options_tab_active.png`, `options_tab_inactive.png` | ⏳ |
| Teclas | `source_art/ui/pieces/keycap.png`, `keycap_listening.png` | ⏳ |

# Iconos de objetos de Brochacho

Genera cuatro hojas con Gemini o ChatGPT. Pega cada prompt completo, preferiblemente en la conversación donde generaste las armas para conservar el estilo. Descarga cada PNG y guárdalo con la ruta indicada. Respeta el orden, los márgenes transparentes y la cuadrícula: tres hojas de 4×2 y una de 4×1, sin relleno.

Si el fondo no es transparente, pide: *"Regenerate it as a PNG with a real alpha channel and transparent gutters, keeping the exact grid and order."*

Con las cuatro hojas y Pillow disponible, ejecuta `python -B tools/icons/export_item_icons.py`. El script guarda 28 PNG de 96×96 en `assets/icons/items/`. Después vuelve a importar el proyecto en Godot. Mientras falten iconos individuales, el juego muestra emojis.

## Hoja 1 — `source_art/sprites/items/items_1.png`

```text
Create exactly 8 separate inventory icons for Brochacho, a Mexican street-food and market game. Use a dark, gritty graphic-novel style: bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn surfaces and a clear silhouette readable at 96 pixels. Keep it festive and nonviolent: no weapons, blood, gore, people, typography, brands, UI, frames or scenery.

Output one 2048x1024 PNG with a fully transparent background (real alpha, no checkerboard). Use exactly 4 columns × 2 rows of 512x512 cells. Center one object per cell, with at least 64 pixels of completely transparent padding on all sides. Nothing may cross a cell boundary. Use the exact order below, reading left to right and then top to bottom.

Row 1, column 1: a halved avocado with pit.
Row 1, column 2: a little bowl of fiery red salsa.
Row 1, column 3: a small coffee cup with a folded taco.
Row 1, column 4: a glass soda bottle with no label.
Row 2, column 1: a glass of cinnamon horchata.
Row 2, column 2: a glass of hibiscus agua fresca with ice.
Row 2, column 3: a tied bunch of fresh cilantro.
Row 2, column 4: a single broad cactus paddle.
```

Orden de salida: `aguacate.png`, `salsa_picosa.png`, `taco_cafe.png`, `refresco.png`, `horchata.png`, `agua_jamaica.png`, `cilantro.png`, `nopal.png`.

## Hoja 2 — `source_art/sprites/items/items_2.png`

```text
Create exactly 8 separate inventory icons for Brochacho, a Mexican street-food and market game. Use a dark, gritty graphic-novel style: bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn surfaces and a clear silhouette readable at 96 pixels. Keep it festive and nonviolent: no weapons, blood, gore, people, typography, brands, UI, frames or scenery.

Output one 2048x1024 PNG with a fully transparent background (real alpha, no checkerboard). Use exactly 4 columns × 2 rows of 512x512 cells. Center one object per cell, with at least 64 pixels of completely transparent padding on all sides. Nothing may cross a cell boundary. Use the exact order below, reading left to right and then top to bottom.

Row 1, column 1: an orange habanero pepper.
Row 1, column 2: a toasted tortilla in a small decorative steel rim.
Row 1, column 3: a folded emerald lucha libre mask.
Row 1, column 4: an open jar of green tomatillo salsa.
Row 2, column 1: a cone of dark unrefined cane sugar.
Row 2, column 2: a smooth stone pestle.
Row 2, column 3: a striped woven market tote.
Row 2, column 4: an unlabeled shaker of red chile-lime seasoning.
```

Orden de salida: `chile_habanero.png`, `tortilla_blindada.png`, `mascara_luchador.png`, `salsa_verde.png`, `piloncillo.png`, `tejolote.png`, `bolsa_mandado.png`, `tajin.png`.

## Hoja 3 — `source_art/sprites/items/items_3.png`

```text
Create exactly 8 separate inventory icons for Brochacho, a Mexican street-food and market game. Use a dark, gritty graphic-novel style: bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn surfaces and a clear silhouette readable at 96 pixels. Keep it festive and nonviolent: no weapons, blood, gore, people, typography, brands, UI, frames or scenery.

Output one 2048x1024 PNG with a fully transparent background (real alpha, no checkerboard). Use exactly 4 columns × 2 rows of 512x512 cells. Center one object per cell, with at least 64 pixels of completely transparent padding on all sides. Nothing may cross a cell boundary. Use the exact order below, reading left to right and then top to bottom.

Row 1, column 1: a tamal wrapped in a corn husk with a green ribbon.
Row 1, column 2: a five-point paper party piñata.
Row 1, column 3: a three-legged basalt mortar.
Row 1, column 4: a round worn clay griddle.
Row 2, column 1: a scored round disk of Mexican table chocolate.
Row 2, column 2: a bowl of dark mole with sesame seeds.
Row 2, column 3: a shallow wicker basket with produce.
Row 2, column 4: a terracotta mug of spiced coffee.
```

Orden de salida: `tamal_suerte.png`, `pinata.png`, `molcajete.png`, `comal.png`, `chocolate_mesa.png`, `mole_negro.png`, `canasta_tianguis.png`, `cafe_olla.png`.

## Hoja 4 — `source_art/sprites/items/items_4.png`

```text
Create exactly 4 separate inventory icons for Brochacho, a Mexican street-food and market game. Use a dark, gritty graphic-novel style: bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn surfaces and a clear silhouette readable at 96 pixels. Keep it festive and nonviolent: no weapons, blood, gore, people, typography, brands, UI, frames or scenery.

Output one 2048x512 PNG with a fully transparent background (real alpha, no checkerboard). Use exactly 4 columns × 1 row of 512x512 cells. Center one object per cell, with at least 64 pixels of completely transparent padding on all sides. Nothing may cross a cell boundary. Use the exact order below, reading left to right and then top to bottom.

Row 1, column 1: a gold-plated lucha libre championship belt.
Row 1, column 2: a weathered stone grinding slab and roller.
Row 1, column 3: a painted wooden alebrije lizard.
Row 1, column 4: a small wooden tip box full of brass coins.
```

Orden de salida: `cinturon_campeon.png`, `metate.png`, `alebrije.png`, `caja_propinas.png`.

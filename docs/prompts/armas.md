# Armas por personaje (8 cada uno: 4 cuerpo a cuerpo + 4 a distancia) y prompts de iconos

Total: 5 personajes × 8 armas = **40 armas** (20 cuerpo a cuerpo y 20 a distancia). Los efectos marcados con ⭐ requieren una mecánica nueva pequeña en el código; el resto usa lo que el juego ya tiene.

## Lista de armas

### 🌮 Taco al Pastor (equilibrado)
| Tipo | Arma | Idea |
|---|---|---|
| Melee | Cuchillo de Trompo | Rápido, alcance corto |
| Melee | Machete de Adobo | Daño medio, buen alcance |
| Melee | Trompo Giratorio ⭐ | Gira y golpea 360° alrededor |
| Melee | Hacha de Carnicero | Lento, daño alto |
| A distancia | Lanzapiñas | Proyectil que atraviesa enemigos |
| A distancia | Bomba de Salsa Roja | Explota en área |
| A distancia | Dardos de Cilantro | Cadencia alta, daño bajo |
| A distancia | Escopeta de Tortillas | 5 proyectiles en abanico |

### 🌯 Burrito Tanque (pesado)
| Tipo | Arma | Idea |
|---|---|---|
| Melee | Sartén de Hierro | Golpe amplio con empuje |
| Melee | Martillo de Molcajete | Muy lento, daño enorme |
| Melee | Rodillo de Acero | Alcance largo, daño medio |
| Melee | Escudo con Picos ⭐ | Golpe corto que además aturde |
| A distancia | Escopeta de Frijoles | 5 balines, corto alcance |
| A distancia | Cañón de Arroz ⭐ | Muy lento, daño enorme, explota |
| A distancia | Lanzaollas | Olla que explota en área |
| A distancia | Ametralladora de Frijoles | Ráfaga rápida, poco daño |

### 🥖 Churro Veloz (ágil)
| Tipo | Arma | Idea |
|---|---|---|
| Melee | Cuchillas Gemelas | Muy rápidas, daño bajo |
| Melee | Látigo de Churro | Alcance muy largo, arco angosto |
| Melee | Katana de Caramelo | Golpe rápido y limpio |
| Melee | Garras de Canela | Ráfaga cortísima, muy rápida |
| A distancia | Shuriken de Azúcar | 3 a la vez en abanico |
| A distancia | Dardos de Canela | Cadencia muy alta |
| A distancia | Boomerang de Churro ⭐ | Va y vuelve, pega dos veces |
| A distancia | Ballesta Ligera | Un tiro rápido que atraviesa |

### 🌽 Elote Francotirador
| Tipo | Arma | Idea |
|---|---|---|
| Melee | Maza Espinosa | Golpe pesado, lento y con mucho empuje |
| Melee | Dagas de Mazorca | Cortas y muy rápidas, daño bajo (arma inicial) |
| Melee | Hoz de Maíz | Arco amplio, daño medio |
| Melee | Garrote de Mazorca | Mucho empuje, velocidad media |
| A distancia | Rifle de Elote | Largo alcance, atraviesa |
| A distancia | Ametralladora de Granos | Ráfaga constante |
| A distancia | Lanzagranadas de Palomitas | Explota en área |
| A distancia | Pistola de Mazorca | Dos disparos rápidos, precisos |

### 🧀 Quesadilla Curativa (apoyo)
| Tipo | Arma | Idea |
|---|---|---|
| Melee | Espátula | Arco amplio |
| Melee | Cucharón Hirviente | Alcance largo |
| Melee | Tenedor de Parrilla | Atraviesa a varios en línea |
| Melee | Plancha Caliente ⭐ | Golpe amplio que deja a los enemigos quemándose |
| A distancia | Pistola de Queso Fundido ⭐ | Ralentiza a los enemigos |
| A distancia | Frascos de Salsa ⭐ | Explotan y curan un poco al jugador |
| A distancia | Ballesta de Nopales | Dispara espinas en abanico |
| A distancia | Lanzaquesos | Proyectil lento que atraviesa |

---

## Cómo pedirlos a ChatGPT (copiar y pegar)

Una imagen por personaje con sus **8 iconos en una cuadrícula de 4×2**: fila de arriba cuerpo a cuerpo, fila de abajo a distancia, en el mismo orden de las tablas. Yo los recorto en 40 iconos.

1. Abre la **misma conversación** que usaste para los sprites, para mantener el estilo oscuro.
2. Copia y pega el prompt completo de cada personaje. No hay nada que editar.
3. Descarga el PNG y guárdalo con la ruta y el nombre indicados abajo.

Si el resultado trae fondo, escribe: *"Regenerate it with a fully transparent background (PNG with alpha channel)."*
Si mezcla el orden o repite armas, escribe: *"Keep exactly the order I listed, left to right, each weapon different."*

---

## 1. Taco al Pastor
**Guardar como:** `source_art/sprites/weapons/weapons_pastor.png`

```
Create an icon sheet of 8 weapons for the game character "Taco al Pastor" in the same dark, gritty graphic-novel style as the characters (bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn and scarred look, Mexican street-food theme).

Layout: a grid of 4 columns x 2 rows on a single 2048x1024 image, each weapon in its own 512x512 cell, centered, with margin, same scale, no overlap, no grid lines, no text, no labels.
Top row (melee, left to right): 1) a taco-shop trompo knife, 2) an adobo-marinated machete, 3) a spinning trompo blade weapon with circular blades, 4) a heavy butcher's cleaver axe.
Bottom row (ranged, left to right): 5) a pineapple launcher, 6) a bomb made from a red salsa jar with a fuse, 7) a dart gun loaded with cilantro darts, 8) a sawed-off shotgun built from tortilla-press parts.
Each weapon is shown alone, diagonal angle, pointing up-right, made from kitchen and street-food elements turned into rugged, imposing weapons. Transparent background (PNG with alpha channel).
```

## 2. Burrito Tanque
**Guardar como:** `source_art/sprites/weapons/weapons_burrito.png`

```
Create an icon sheet of 8 weapons for the game character "Burrito Tanque" in the same dark, gritty graphic-novel style as the characters (bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn and scarred look, Mexican street-food theme).

Layout: a grid of 4 columns x 2 rows on a single 2048x1024 image, each weapon in its own 512x512 cell, centered, with margin, same scale, no overlap, no grid lines, no text, no labels.
Top row (melee, left to right): 1) a heavy cast-iron frying pan weapon, 2) a huge molcajete stone hammer, 3) a steel rolling pin club, 4) a spiked metal shield made from a pot lid.
Bottom row (ranged, left to right): 5) a bean shotgun with a wide barrel, 6) a massive rice cannon, 7) a pot launcher that throws explosive pots, 8) a rapid-fire bean machine gun.
Each weapon is shown alone, diagonal angle, pointing up-right, made from kitchen and street-food elements turned into rugged, imposing weapons. Transparent background (PNG with alpha channel).
```

## 3. Churro Veloz
**Guardar como:** `source_art/sprites/weapons/weapons_churro.png`

```
Create an icon sheet of 8 weapons for the game character "Churro Veloz" in the same dark, gritty graphic-novel style as the characters (bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn and scarred look, Mexican street-food theme).

Layout: a grid of 4 columns x 2 rows on a single 2048x1024 image, each weapon in its own 512x512 cell, centered, with margin, same scale, no overlap, no grid lines, no text, no labels.
Top row (melee, left to right): 1) twin short blades made from golden churros, 2) a long whip made from a twisted churro, 3) a katana with a caramel-glass blade, 4) claw gauntlets made of cinnamon sticks.
Bottom row (ranged, left to right): 5) sugar shuriken throwing stars, 6) a cinnamon-stick dart blower, 7) a boomerang shaped like a curved churro, 8) a light crossbow with churro bolts.
Each weapon is shown alone, diagonal angle, pointing up-right, made from kitchen and street-food elements turned into rugged, imposing weapons. Transparent background (PNG with alpha channel).
```

## 4. Elote Francotirador
**Guardar como:** `source_art/sprites/weapons/weapons_elote.png`

```
Create an icon sheet of 8 weapons for the game character "Elote Francotirador" in the same dark, gritty graphic-novel style as the characters (bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn and scarred look, Mexican street-food theme).

Layout: a grid of 4 columns x 2 rows on a single 2048x1024 image, each weapon in its own 512x512 cell, centered, with margin, same scale, no overlap, no grid lines, no text, no labels.
Top row (melee, left to right): 1) a spiked corn-cob mace on a chain, 2) a pair of serrated corn knives with knuckle guards, 3) a corn scythe with a broad curved blade, 4) a spiked corn-cob club.
Bottom row (ranged, left to right): 5) a long-barreled sniper rifle made from a corn cob, 6) a rapid-fire machine gun that shoots corn kernels, 7) a grenade launcher that shoots popcorn grenades, 8) a precise twin-barrel pistol built from small corn cobs.
Each weapon is shown alone, diagonal angle, pointing up-right, made from kitchen and street-food elements turned into rugged, imposing weapons. Transparent background (PNG with alpha channel).
```

## 5. Quesadilla Curativa
**Guardar como:** `source_art/sprites/weapons/weapons_quesadilla.png`

```
Create an icon sheet of 8 weapons for the game character "Quesadilla Curativa" in the same dark, gritty graphic-novel style as the characters (bold black ink outlines, hard cel shading, desaturated colors, strong contrast, worn and scarred look, Mexican street-food theme).

Layout: a grid of 4 columns x 2 rows on a single 2048x1024 image, each weapon in its own 512x512 cell, centered, with margin, same scale, no overlap, no grid lines, no text, no labels.
Top row (melee, left to right): 1) a broad kitchen spatula as a weapon, 2) a large boiling ladle weapon, 3) a long grill fork with three prongs, 4) a hot griddle plate used as a weapon with a glowing hot edge.
Bottom row (ranged, left to right): 5) a pistol that shoots melted cheese, 6) a bandolier throwing vials of green salsa, 7) a crossbow that fires nopal cactus spines, 8) a launcher that fires heavy cheese wheels.
Each weapon is shown alone, diagonal angle, pointing up-right, made from kitchen and street-food elements turned into rugged, imposing weapons. Transparent background (PNG with alpha channel).
```

---

## Si ChatGPT rechaza o mezcla los iconos
- Pídelos en dos imágenes de 4 (una con la fila de cuerpo a cuerpo y otra con la de distancia).
- Evita las palabras "blood", "kill" y "gun that shoots people". Ya usé "launcher" y "dart gun" en los prompts.

# Prompts para generar los sprites de Brochacho (ChatGPT) — estilo oscuro y maduro

Las instrucciones están en español y los prompts en inglés, porque los generadores de imágenes lo entienden mejor.

**Dirección de arte:** comida mexicana convertida en guerreros imponentes y curtidos, contra zombis en descomposición. Tono de cómic oscuro, estilo *graphic novel* o *dark fantasy 2D*. Nada de caritas tiernas ni colores pastel. Los personajes tienen cuerpos fuertes, miradas duras, cicatrices, armas y ropa desgastada.

## Reglas para que todo se vea consistente

1. **Haz todo en UNA sola conversación de ChatGPT.** Así recuerda el estilo. Empieza con el prompt de estilo (sección 1) y después pide cada personaje.
2. **Fondo transparente.** ChatGPT ya genera PNG con fondo transparente y cada prompt lo pide. Si algún resultado trae fondo, escribe: *"Regenerate it with a fully transparent background (PNG with alpha channel)."* Descarga siempre en PNG.
3. **Un personaje por imagen.** Es más fácil de recortar y salen mejor.
4. **Si uno sale distinto al resto,** pega esta frase: *"Redo it keeping exactly the same art style, line weight, lighting, palette and proportions as the previous characters."*
5. **Si te sale demasiado caricaturesco,** agrega: *"Less cute, more gritty and serious. Realistic proportions, no big cartoon eyes, no smiling."*
6. **Si ChatGPT rechaza algo por violento,** quita palabras como "blood", "scream", "feral", "predator", "skeletal", "spine", "bones" y "all fours". Describe al personaje como "a stylized video game enemy, fantasy horror look" y usa palabras de postura ("mid-sprint", "leaning forward", "aggressive stance"). No hace falta nada gráfico para que se vean amenazantes. Si aun así lo rechaza, pide primero el zombi normal ya aprobado y dile: *"Make a faster, leaner variant of this same zombie, mid-run."*
7. **Tamaño final:** pide imágenes cuadradas. Yo las reduzco a 64×64 o 96×96 en el juego, así que importa más la **silueta clara** que el detalle fino. Por eso los prompts piden contornos marcados y formas distinguibles.
8. **Guarda los archivos con estos nombres** (rutas relativas a la raíz del proyecto):

| Archivo | Qué es |
|---|---|
| `source_art/sprites/heroes/pastor.png` | Taco al Pastor |
| `source_art/sprites/heroes/burrito.png` | Burrito Tanque |
| `source_art/sprites/heroes/churro.png` | Churro Veloz |
| `source_art/sprites/heroes/elote.png` | Elote Francotirador |
| `source_art/sprites/heroes/quesadilla.png` | Quesadilla Curativa |
| `source_art/sprites/enemies/zombie.png` | Zombi normal |
| `source_art/sprites/enemies/runner.png` | Zombi rápido |
| `source_art/sprites/enemies/bloater.png` | Zombi gordo |
| `source_art/sprites/bosses/boss.png` | Zombi Carnicero |
| `source_art/sprites/enemies/armored.png` | Zombi acorazado (nuevo, sección 3b) |
| `source_art/sprites/enemies/spitter.png` | Zombi escupidor (nuevo, sección 3b) |
| `source_art/sprites/enemies/swarm.png` | Zombi de enjambre (nuevo, sección 3b) |
| `source_art/sprites/enemies/looter.png` | Zombi portador de botín (sección 3c) |
| `source_art/sprites/enemies/charger.png` | Zombi embestidor (sección 3c) |
| `source_art/sprites/enemies/summoner.png` | Zombi invocador (sección 3c) |
| `source_art/sprites/props/crate.png`, `source_art/sprites/props/pinata.png`, `source_art/sprites/props/basket.png` | Objetos destructibles (sección 3d) |
| `source_art/sprites/heroes/pastor_walk.png`, … | Hojas de caminata (sección 4, opcional) |

---

## 1. Prompt de estilo (pégalo primero)

```
I'm making a 2D top-down survival shooter called "Brochacho" (similar to Brotato) for a university project. I'll ask for several characters one at a time. They must ALL share exactly the same art style:

- Dark, gritty, mature graphic-novel look: bold black ink outlines, hard-edged cel shading, dramatic rim lighting, slightly desaturated colors with strong contrast
- Think "Mexican lucha libre meets post-apocalyptic zombie survivor"
- Characters are Mexican food items turned into tough, imposing warriors: muscular or heavy bodies, intimidating stance, hard serious or snarling expressions, scars, wraps, worn gear, small details
- NOT cute, NOT chibi, NOT kawaii: no big round cartoon eyes, no pastel colors, no smiling mascot look
- Proportions: stylized but powerful (broad shoulders, strong silhouette, readable at 64x64 pixels)
- Camera: 3/4 top-down view, full body visible, facing right
- Centered with margin around it, no cast shadow, no floor, no text, no border
- Transparent background (PNG with alpha channel)
- Square image, 1024x1024

Confirm you understood and wait for the first character.
```

---

## 2. Personajes jugables

### Taco al Pastor (personaje principal)
```
Character 1: "Taco al Pastor" — the hero. A towering, muscular anthropomorphic al pastor taco warrior. Two charred corn tortillas form a hard shell like a torso and head guard; glistening red-orange adobo-marinated pork, a roasting pineapple chunk, onion and cilantro spill from the top like a mane. Two scarred, veiny forearms with leather wrist wraps, a torn red bandana covering the lower face, narrow fierce eyes glowing faintly orange. A trompo knife strapped to the back. Heavy boots. Intimidating wide stance. Same style as defined. Transparent background (PNG with alpha channel).
```

### Burrito Tanque
```
Character 2: "Burrito Tanque" — the heavy tank. A massive burrito wrapped in a scorched flour tortilla bound with riveted metal straps and tin foil plating like armor, huge shoulders, thick arms in worn gauntlets, a dented cast-iron pan strapped on as a shield. A cracked pot-lid helmet with a visor slit showing hard, cold eyes. Slow, unstoppable, brutal. Same style as defined. Transparent background (PNG with alpha channel).
```

### Churro Veloz
```
Character 3: "Churro Veloz" — the assassin. A long, lean golden churro warrior with ridged muscular body, cinnamon-sugar dust trailing like smoke, black ninja-style face wrap leaving only sharp amber eyes, fingerless tactical gloves, two short serrated blades, lean crouched sprint pose with a lot of tension. Same style as defined. Transparent background (PNG with alpha channel).
```

### Elote Francotirador
```
Character 4: "Elote Francotirador" — the sniper. A tall, rugged elote (Mexican street corn) soldier: scarred yellow kernels with charred spots, husk shaped into a ragged hooded cloak, chili-powder stains, a cracked tactical goggle over one eye, a long-barreled improvised rifle made from a corn-on-the-cob stick and scrap metal. Cold, patient, deadly. Same style as defined. Transparent background (PNG with alpha channel).
```

### Quesadilla Curativa
```
Character 5: "Quesadilla Curativa" — the battle medic. A round folded quesadilla warrior, grilled crisp with dark char marks, melted cheese dripping like a golden beard, a worn medic cross painted on a patched tortilla breastplate, a bandolier of salsa-filled vials, a bandaged forearm, calm and hardened eyes behind a cracked respirator mask. Same style as defined. Transparent background (PNG with alpha channel).
```

---

## 3. Enemigos zombi

Todos con el mismo estilo oscuro. Que den miedo por la silueta, la postura y la putrefacción, no por sangre explícita.

### Zombi normal
```
Enemy 1: "Normal Zombie". Same dark graphic-novel style as the heroes. A gaunt, hunched shambling zombie, gray-green rotting skin with exposed veins, torn dirty clothes, sunken hollow eyes with a faint yellow glow, jaw hanging slightly open, arms outstretched forward with long broken nails, dragging walk pose. Menacing, decayed, no cartoon features. Transparent background (PNG with alpha channel).
```

### Zombi rápido
```
Enemy 2: "Fast Zombie". Same style as the other characters. A lean, wiry undead monster character for a video game, caught mid-sprint leaning far forward, long thin limbs, pale gray-blue skin, tattered hoodie and torn jeans, bright glowing white eyes, determined aggressive stance. Stylized video game enemy, fantasy horror look. Transparent background (PNG with alpha channel).
```

### Zombi gordo (tanque)
```
Enemy 3: "Fat Zombie" (bloater). Same style as the other characters. A huge swollen zombie with a bloated, stitched belly, sickly olive skin with dark veins, a small head, rusted chains and a torn butcher's apron, enormous heavy fists, slow and crushing. Imposing, grotesque but not gory. Transparent background (PNG with alpha channel).
```

### Jefe zombi
```
Enemy 4: "Zombie Boss". Same style as the other characters, but much larger and the most menacing. A giant undead butcher-chef towering and muscular, dark green rotting skin with surgical stitches, a rusted iron mask half-fused to the face, one glowing red eye, a torn bloodless apron, heavy chains over the shoulders, and a huge rusty meat cleaver. Overwhelming presence and a scary silhouette. Transparent background (PNG with alpha channel).
```

### 3b. Zombis nuevos (variaciones de los normales)

Tres zombis normales (no jefes) que complementan a Zombi, Corredor e Hinchado. Cada uno cumple un rol distinto y debe distinguirse **por silueta** a 64×64 y frente a los otros tres:

| Zombi | Rol en el juego | Silueta clave |
|---|---|---|
| Acorazado | Lento, mucha vida, resiste empuje: obliga a concentrar daño. | Ancho y cuadrado, casco de olla y escudo. |
| Escupidor | A distancia: lanza proyectiles lentos que se esquivan. | Encorvado, garganta hinchada, brazo hacia atrás. |
| Enjambre | Pequeño y frágil, llega en grupos: presiona el movimiento. | Mitad de tamaño, cabeza grande, postura de carrera. |

Usa la misma conversación de ChatGPT que el resto del arte (ya conoce el estilo). Mismo estilo oscuro, vista 3/4 desde arriba, mirando a la derecha, 1024×1024.

#### Zombi acorazado → `source_art/sprites/enemies/armored.png`
```
Enemy 5: "Armored Zombie". Same dark graphic-novel style as the other characters. A broad, stocky undead street-kitchen survivor wearing a battered cast-iron cooking pot as a helmet with a narrow eye slit, a dented metal tray lid strapped to one forearm as a shield, scrap-metal plates tied over the chest with rusted wire, gray-green rotting skin showing at the arms, heavy boots, slow stubborn forward stance leaning behind the shield. Wide square silhouette, clearly different from the swollen Fat Zombie: this one is armored and rigid, not bloated. Stylized video game enemy, fantasy horror look, nothing graphic. Transparent background (PNG with alpha channel).
```

#### Zombi escupidor → `source_art/sprites/enemies/spitter.png`
```
Enemy 6: "Spitter Zombie". Same style as the other characters. A hunched, thin undead creature with a swollen glowing green throat sack, dark olive skin with veins, tattered apron, one arm pulled back as if about to hurl a glob of toxic green slime from its open mouth, a small glowing green glob in front of it. Leaning back then forward, mid-throw pose, facing right. The green glow makes it readable at small size. Stylized video game enemy, fantasy horror look, nothing graphic. Transparent background (PNG with alpha channel).
```

#### Zombi de enjambre → `source_art/sprites/enemies/swarm.png`
```
Enemy 7: "Swarm Zombie". Same style as the other characters. A small, scrawny undead child-sized monster, about half the size of a normal zombie, oversized head, thin limbs, pale gray-purple skin, ragged oversized shirt, wide glowing yellow eyes, caught mid-run leaning forward with arms stretched ahead. Fast, fragile, built to come in groups; keep it menacing and not cute. Stylized video game enemy, fantasy horror look, nothing graphic. Transparent background (PNG with alpha channel).
```

Si alguno es rechazado, aplica la regla 6 (quitar palabras fuertes, describir la postura). Para el escupidor, si rechaza "toxic slime", prueba "glowing green energy orb".

### 3c. Zombis con comportamiento distinto (portador, embestidor, invocador)

Tres enemigos normales más, cada uno con una mecánica propia. Misma conversación de ChatGPT, mismo estilo oscuro, vista 3/4, mirando a la derecha, 1024×1024, fondo transparente. Deben distinguirse **por silueta** de los otros seis zombis.

| Zombi | Mecánica | Silueta clave |
|---|---|---|
| Costalero | Huye del jugador y suelta mucho botín si lo alcanzas. | Encorvado, costal enorme de monedas al hombro, postura de huida. |
| Embestidor | Avisa y carga en línea recta. | Cabeza baja con casco de cuernos, hombros anchos, postura de arrancada. |
| Invocador | Genera zombis pequeños y es prioridad. | Alto y delgado, báculo con cráneo, brasa verde flotando, velas. |

#### Zombi costalero → `source_art/sprites/enemies/looter.png`
```
Enemy 8: "Looter Zombie". Same dark graphic-novel style as the other characters. A hunched, wiry undead market thief mid-escape, leaning forward and glancing back, carrying a huge bulging burlap sack over one shoulder with a few golden coins spilling out and a faint gold glint, gray-green skin, torn dirty vest and rope belt, sunken yellow eyes, one hand clutching the sack tightly. Fast scurrying stance, readable silhouette dominated by the big sack. Stylized video game enemy, fantasy horror look, nothing graphic. Transparent background (PNG with alpha channel).
```

#### Zombi embestidor → `source_art/sprites/enemies/charger.png`
```
Enemy 9: "Charger Zombie". Same style as the other characters. A broad-shouldered, muscular undead brute in a crouched starting-to-charge pose, head lowered, wearing a crude horned helmet made from a bull skull strapped with rusted chains, torn leather harness, thick wrapped forearms, dark olive-gray skin, glowing orange eyes, one foot dug in as if about to sprint. Heavy, dangerous, readable silhouette with the horns forward. Stylized video game enemy, fantasy horror look, nothing graphic. Transparent background (PNG with alpha channel).
```

#### Zombi invocador → `source_art/sprites/enemies/summoner.png`
```
Enemy 10: "Summoner Zombie". Same style as the other characters. A tall, thin undead folk-healer (curandero) in a ragged poncho and wide hat, holding a gnarled staff topped with a small skull and hanging candles, a glowing green ember floating above the other open hand, pale gray-blue skin, hollow glowing green eyes, strings of dried herbs and charms around the neck. Calm, sinister, ritual stance. Clearly a support caster, silhouette dominated by the staff and the green glow. Stylized video game enemy, fantasy horror look, nothing graphic. Transparent background (PNG with alpha channel).
```

Si ChatGPT rechaza alguno, aplica la regla 6. Para el invocador, si rechaza «skull», usa «horned totem».

### 3d. Objetos destructibles (cajas de botín)

Objetos estáticos del escenario, sin animación. El jugador los golpea y sueltan botín. Misma conversación, estilo oscuro, vista 3/4 desde arriba, centrados, 1024×1024, fondo transparente. Deben distinguirse del suelo oscuro y de los zombis: usa un detalle de color cálido y legible.

#### Caja → `source_art/sprites/props/crate.png`
```
Destructible prop 1: "Loot Crate". Same dark graphic-novel style as the other assets. A battered wooden market crate with dark metal corner straps and rope handles, a few cracked planks, a small warm golden glow leaking from between the boards, stenciled faded Spanish lettering. Clear boxy silhouette, readable at 64x64. 3/4 top-down view, centered. No floor, no cast shadow, no text outside the crate. Transparent background (PNG with alpha channel).
```

#### Piñata → `source_art/sprites/props/pinata.png`
```
Destructible prop 2: "Piñata". Same dark graphic-novel style as the other assets. A donkey-shaped papier-mâché piñata hanging in a standing pose, scruffy fringe of muted red, green and gold paper, scuffed and slightly torn, a few small candies peeking out of a crack, a worn rope loop on top. Gritty and slightly menacing, not cute, not pastel. Clear silhouette readable at 64x64. 3/4 top-down view, centered. No floor, no cast shadow, no text. Transparent background (PNG with alpha channel).
```

#### Canasta → `source_art/sprites/props/basket.png`
```
Destructible prop 3: "Market Basket". Same dark graphic-novel style as the other assets. A large round woven wicker basket overflowing with produce: chilies, corn, limes and tomatoes, with a torn cloth cover and a warm highlight on the produce, worn handles. Gritty and readable, clear round silhouette at 64x64. 3/4 top-down view, centered. No floor, no cast shadow, no text. Transparent background (PNG with alpha channel).
```

---

## 4. Animación

Las caminatas de los zombis originales ya están integradas (hojas o cuadros de respaldo generados). Los prompts históricos siguen en [docs/prompts/animacion.md](animacion.md). Para Mariachi, Luchador y las poses especiales usa [docs/prompts/jefes.md](jefes.md); consulta el [checklist del arte pendiente](pendientes.md) antes de generar más imágenes.

---

## 5. Checklist antes de pasarme los archivos
- [ ] Los 5 héroes y los 4 zombis se ven del mismo estilo oscuro y maduro (más los 3 zombis nuevos de la sección 3b).
- [ ] Ninguno se ve tierno ni caricaturesco.
- [ ] La silueta se distingue bien aunque se reduzca a 64×64.
- [ ] Todos son PNG con fondo transparente.
- [ ] Los nombres coinciden con la tabla de arriba.
- [ ] Anotaste en la documentación que las imágenes fueron generadas con IA (ChatGPT).

Cuando los tengas, ponlos en las carpetas indicadas arriba y dime. Yo los integro, cambio los enemigos a zombis y actualizo la documentación.

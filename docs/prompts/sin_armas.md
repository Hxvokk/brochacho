# Sprites de personajes SIN armas (copiar y pegar)

**Para qué:** en el juego, las armas equipadas se dibujan por separado y animadas alrededor del personaje. Los sprites actuales traen armas dibujadas encima (cuchillo en la espalda, sartén, cuchillas, rifle, jeringa), así que se verían duplicadas.

**Qué necesitas hacer:** editar cada sprite para quitarle las armas y dejar todo lo demás igual.

## Cómo usarlo (3 pasos)
1. Abre ChatGPT o Gemini y **adjunta el PNG original** del personaje (el de `source_art/sprites/heroes/`, por ejemplo `source_art/sprites/heroes/pastor.png`).
2. Copia y pega el prompt completo de ese personaje. No hay nada que editar.
3. Descarga el PNG y guárdalo con la ruta y el nombre indicados en cada caso. **No borres los originales.**

Pedir que se *quite* un objeto no es violento, así que no debería haber problemas con el filtro. Si dice que no puede, prueba con la palabra `item` en vez de `weapon`.

Si el resultado trae fondo, escribe: *"Regenerate it with a fully transparent background (PNG with alpha channel)."*
Si el personaje cambia de diseño: *"The character changed. Keep EXACTLY the attached design, only remove the item."*

**No necesitas generar caminatas.** Yo genero la animación de caminar desde estos sprites con `tools/sprites/generate_walk_frames.py`.

---

## 1. Taco al Pastor
**Guardar como:** `source_art/sprites/heroes/pastor_unarmed.png`
```
Edit the attached image: remove the knife or sword with the ribbon strapped on the character's back, and remove nothing else. The hands stay as closed fists. Keep EXACTLY the same character, pose, size, colors, clothes, bandana, art style and proportions. Do not redraw or change the rest. Transparent background (PNG with alpha channel), no shadow, no text.
```

## 2. Burrito Tanque
**Guardar como:** `source_art/sprites/heroes/burrito_unarmed.png`
```
Edit the attached image: remove the round pan used as a shield and any item held or strapped on the character's body, and remove nothing else. The arms stay in a natural fist pose. Keep EXACTLY the same character, pose, size, colors, armor, helmet, art style and proportions. Do not redraw or change the rest. Transparent background (PNG with alpha channel), no shadow, no text.
```

## 3. Churro Veloz
**Guardar como:** `source_art/sprites/heroes/churro_unarmed.png`
```
Edit the attached image: remove the two blades held in the character's hands, and remove nothing else. The hands stay as closed fists. Keep EXACTLY the same character, crouched pose, size, colors, face wrap, sugar dust, art style and proportions. Do not redraw or change the rest. Transparent background (PNG with alpha channel), no shadow, no text.
```

## 4. Elote Francotirador
**Guardar como:** `source_art/sprites/heroes/elote_unarmed.png`
```
Edit the attached image: remove the long rifle the character is holding, and remove nothing else. The hands stay in a natural relaxed pose at the sides. Keep EXACTLY the same character, size, colors, hood, goggles, art style and proportions. Do not redraw or change the rest. Transparent background (PNG with alpha channel), no shadow, no text.
```

## 5. Quesadilla Curativa
**Guardar como:** `source_art/sprites/heroes/quesadilla_unarmed.png`
```
Edit the attached image: remove the syringe or vial held in the character's hand, and remove nothing else. The hand stays as a closed fist. Keep the belts, bandages and medical cross exactly. Keep EXACTLY the same character, pose, size, colors, mask, art style and proportions. Do not redraw or change the rest. Transparent background (PNG with alpha channel), no shadow, no text.
```

---

## Zombis y jefe
No hace falta cambiarlos. El jefe lleva un machete en la mano como parte de su diseño, y eso se queda.

## Cuando termines
Avísame. Hasta entonces el juego usa los sprites actuales, y el cambio es solo cambiar los archivos.

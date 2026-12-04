# Brochacho — Brotato-like game (university project)
Web game (HTML5 Canvas + vanilla JS, no deps). Graded by a feature table + technical doc (see docs/proyecto/rubrica_evaluacion.md).

## Specs
- S1: "un juego parecido a brotato pero con el nombre brochacho en el que un personaje sera un taco al pastor"
- S2: "no me quiero complicar mucho con el juego"
- S3: "unos 5 personajes, 10 rondas, al menos unas 6 armas melee y unas 6 a distancia"
- S4: "es simplemente documentar el juego y enseñar como funciona" -> technical doc per the assignment .md (10 sections, tests, feature table)

- S5: "creo que deberia haber al menos unas 8 por personaje. 4 de cuerpo a cuerpo y 4 de larga distancia" (weapons per character; list in docs/prompts/armas.md, tables under "Lista de armas")
- S6: "B: arma inicial fija + tienda con las de su personaje" (each character starts with a fixed weapon; the shop offers only that character's 8 weapons)
- S8: "ya agregue los walks y las armas en la carpeta de sprites. ... usemos las armas melee que me dio en la foto de weapons_elote.png" (user-supplied walk sheets and weapon icon sheets in assets/sprites/; Elote melee = what is drawn in weapons_elote.png: top row left to right = spiked corn-cob mace with chain, pair of knives, scythe, spiked corn club)
- S9: "todavia faltan mas de 10 dias para la entrega, implementemos todo" (all of docs/planes/plan_referencias_brotato.md stages E1-E6; arma inicial: elegir entre las 8 del personaje; iconos de stats por codigo)
- S10: "el mapa ocupa un diseño" (arena needs a visual design: bordered arena, ground texture/decals, HUD frame; optional image slot)
- S11: "tiene que aumentar la cantidad de enemigos o dificultad cuando se sube de ronda"
- S12: "hace falta quitar la arma que trae por defecto los personajes en su sprite del personaje y que solo aparezca la que tiene equipada/equipadas" (weapons are drawn separately; user will supply *_sinarma.png sprites, see docs/prompts/sin_armas.md; code uses <id>_sinarma art when present)
- S13: "las armas ocupan animacion tanto melees como a distancia"
- S14: "agregar y definir el diseño de items de compra (como en brotato por ejemplo)"
- S15: "No se que mas se te ocurra para implementar" (extras: volume settings, how-to-play, game speed, hit particles/screen shake, health pickups, boss intro, exe export)
- S16: "quiero agregar 2 bosses mas y actualizas los .md con los prompts que necesiten diseño, animaciones, etc" + "en la ronda 10, estaria muy desequilibrado que te aparezcan cada 3 rondas, pero el jefe tiene que ser desafiante cuando aparezca en la ronda 10 y agregarle ataques como estilo brotato." + "Mariachi Zombi + Luchador Zombi" (interpretation: 3 bosses total, ONE chosen at random per run appears in round 10; each with telegraphed Brotato-style attack patterns)
- S17: "ya agregue el icono del tamal, 4 variaciones del suelo, y las musicas, la del menu, la de partida y la de boss tienen 4 variaciones" (files in assets/sprites: ground_var1-3.png, ground_var4.jfif, tamal_suerte.png (= heal pickup icon); assets/audio: music_var1-4, music_menu_var1-4, music_boss_var1-4 .wav; documentation updates paused by the user until the game is finished)
- S7: weapon icons: user waits for Gemini quota; use emojis now, optional image later (field `icon` path, falls back to emoji)
- S18: "El mapa de debe ser mas grande, quiero que sea del mismo tamaño de brotato ... 2000 x 1500 unidades" + "prefiero que sea vea todo el mapa, si no me gusta se podria considerar despues implementar lo de la camara que siga al jugador"
- S19: "Hay que cambiar la duracion de las rondas a 1 minuto." + "la ronda del jefe no acaba hasta que lo mates"
- S20: "Quitar el sonido cuando recoges monedas"
- S21: "Equilibrar mejor el sonido de la musica y efectos mientras estas en el juego"
- S22: "En el menu de opciones poner una boton o algo en el que te deje cambiar la resolucion" + "prefiero la opcion b (mas brotato)" (base 16:9, 1920x1080 proposed)
- S23: "Estoy pensando en agregar 3 zombies mas (normales, pero variaciones que complementen a los que ya estan)" (acorazado, escupidor, enjambre; sprites + walks already in assets/sprites)
- S24: "elimina toda la musica actual" (done, tracked deletion); new music pending until the user finds tracks; shop and rounds stay silent
- S25: "el personaje y los zombies se ven muy chicos. salen muy pocos zombies, los zombies de enjambre tienen casi la misma velocidad que uno veloz." (follow-up to S18: user's own fallback "si no me gusta se podria considerar despues implementar lo de la camara que siga al jugador")
- S26: "como en brotato hay que implementar que las monedas que no recojan al final de ronda como que se te guarden y dependiendo la cantidad que se guardaron, la misma cantidad que agarres en la siguiente ronda te den x2 del valor."
- S27: "agregue una carpeta llamada gdd_brotato, analiza el .md y las fotos y diagramas para ver que podemos implementar y/o adaptar" (folder is `docs/gdd/`; analysis only, report before implementing)

- S28: "hagamos lo que conviene sumar entonces" with decisions: crates wait for art ("Esperar el arte primero"); three new enemies ("Los tres: portador, embestidor e invocador"); weapon classes now ("Ahora, despues de lo chico"); also harvesting income, dodge and game-feel polish from the GDD analysis (S27)

- S44: "ya agregue el diseño y dale" — tanda B/C: stats persistentes (user://), InputMap 1 jugador (reasignable), modos 10/20 rondas con 2 jefes distintos (rondas 10 y 20) y rebalanceo; coop local FUERA de alcance ("lo de el modo cooperativo local va a quedar fuera del alcance")
- S45: new screens from mockups in source_art/ui/mockups: main_menu_v3, intro_splash, mode_select, stats_summary, stats_details, options_{sound,video,controls,gameplay}; pieces in source_art/ui/pieces
## Tasks
- T1 (S1,S3) data.js: 5 characters, 6 melee, 6 ranged weapons, enemies, items — inline
- T2 (S1,S2) game.js: loop, movement, auto-aim, combat, waves (10), drops, shop, screens — inline
- T3 (S1) index.html/style.css UI + menu/character select — inline
- T4 (S4) smoke test (node) + docs/documentacion.md (sections 1-10, feature table, test cases) — inline

- T5 (S5-S7) per-character weapons: 40 weapons in data.gd, shop filtered by character, new effects, smoke tests, docs — worker (Godot project; checks: godot headless smoke)
- T6 (S8) integrate user walk sheets + weapon icon sheets; rename Elote melee weapons to match the image — worker
- T7 (S9-S11) E1: arena design + HUD + pause menu with stats + wave difficulty scaling
- T8 (S12,S13) weapon rendering and animations (melee swing, ranged aim/recoil/muzzle flash, projectile visuals), sinarma sprites
- T9 (S9) E2: character select panel, random, starting-weapon select, Peligro 0-2
- T10 (S9,S14) E3: item catalog + shop redesign (cards, lock, reroll, inventories, stats panel), crit/armor stats
- T11 (S9) E4: XP and level-up choose 1 of 4 stat upgrades
- T12 (S9) E5: combine/recycle duplicate weapons
- T13 (S15) E6 polish + extras
- T14 docs, exe export, final verification
- T15 (S16) 3 bosses with attack patterns (Carnicero, Mariachi Zombi, Luchador Zombi), random at round 10; docs/prompts/jefes.md + docs/prompts/pendientes.md index — worker
- T16 (S17) integrate ground variants, tamal pickup icon and music variants — worker
- T17 (S19,S20,S21,S24) 60 s rounds (boss round untimed), remove coin sfx, rebalance audio levels, music-free cleanup + tests
- T18 (S23) integrate 3 new zombies (art via prepare_sprites, ENEMIES, spawn mix, spitter ranged attack) + tests
- T19 (S22) 16:9 base resolution 1920x1080 and a resolution option in the options menu + tests
- T20 (S18) 2000x1500 arena fully visible (no camera), rescale spawns/ranges/ground + tests
- T21 (S25) follow-the-player camera (setting: follow / full map), bigger on-screen entities, more zombies, swarm slower than runner + tests
- T22 (S26) uncollected coins carry over and double the same amount picked up next round + tests
- T23 (S27) analyze `docs/gdd/` and report what to implement/adapt (read-only)

- T24 (S28) end-of-round harvesting income + dodge stat/items + game-feel polish (hitstop, pitch variation) + tests
- T25 (S28) weapon classes with set bonuses + balance tests
- T26 (S28) looter, charger and summoner zombies (needs user art; prompts in docs/prompts/sprites.md 3c)
- T27 (S28) destructible crates (needs user art; prompts in docs/prompts/sprites.md 3d)
- T28 (S44) systems: persistent stats (no UI), InputMap one-player + rebinding API, mode 10/20 rounds engine (scaling, 20-node progress, two distinct bosses) + tests — worker
- T29 (S45) screens: main menu v3, intro splash, mode select, stats summary/details, tabbed options with rebinding (assets via tools/ui/prepare_ui.py) — worker
- T30 (S44) balance pass of 20-round mode + docs/README update + final verification

## Log
- L1: quiero crear un juego parecido a brotato pero con el nombre brochacho en el que un personaje sera un taco al pastor. es para un proyecto universitario. no me quiero complicar mucho con el juego, tampoco tiene que tener tantos personajes, ni tantas armas.
- L2: no me van a pedir revisar el codigo es simplemente documentar el juego y enseñar como funciona, en la carpeta agregue un archivo .md de lo que me estan pidiendo
- L3: unos 5 personajes, 10 rondas, al menos unas 6 armas melee y unas 6 a distancia
- L4: creo que deberia haber al menos unas 8 por personaje

4 de cuerpo a cuerpo y 4 de larga distancia
- L5: B: arma inicial fija + tienda con las de su personaje; esperare a que se me restaure mi cuota de gemini (iconos de armas)
- L6: ya agregue los walks y las armas en la carpeta de sprites. cabe aclarar que las armas melee del elote no me las dio como se las pedia y me dio otras diferentes, asi que usemos las armas melee que me dio en la foto de weapons_elote.png
- L7: todavia faltan mas de 10 dias para la entrega, implementemos todo. Ademas he notado ciertas aspectos a mejorar: el mapa ocupa un diseño, tiene que aumentar la cantidad de enemigos o dificultad cuando se sube de ronda, hace falta quitar la arma que trae por defecto los personajes en su sprite del personaje y que solo aparezca la que tiene equipada/equipadas, las armas ocupan animacion tanto melees como a distancia, agregar y definir el diseño de items de compra (como en brotato por ejemplo). No se que mas se te ocurra para implementar
- L8: quiero agregar 2 bosses mas y actualizas los .md con los prompts que necesiten diseño, animaciones, etc
- L9: en la ronda 10, estaria muy desequilibrado que te aparezcan cada 3 rondas, pero el jefe tiene que ser desafiante cuando aparezca en la ronda 10 y agregarle ataques como estilo brotato. / Mariachi Zombi + Luchador Zombi
- L10: por ahora pausa lo de actualizar documentacion, eso lo haremos hasta que el juego este terminado, actualiza la checklist de prompts pendientes
- L11: ya agregue el icono del tamal, 4 variaciones del suelo, y las musicas, la del menu, la de partida y la de boss tienen 4 variaciones
- L12: ya estan los sprites y sus animaciones la musica quedara pendiente hasta que encuentre una que me convenza. empeiza con lo demas
- L13: la ronda del jefe no acaba hasta que lo mates. (+ analisis de musica en docs/prompts/musica.md; "elimina toda la musica actual para no confudirme")
- L14: el personaje y los zombies se ven muy chicos. salen muy pocos zombies, los zombies de enjambre tienen casi la misma velocidad que uno veloz. como en brotato hay que implementar que las monedas que no recojan al final de ronda como que se te guarden y dependiendo la cantidad que se guardaron, la misma cantidad que agarres en la siguiente ronda te den x2 del valor. Ademas agregue una carpeta llamada gdd_brotato, analiza el .md y las fotos y diagramas para ver que podemos implementar y/o adaptar
- L15: hagamos lo que conviene sumar entonces, dime que falta para poder empezar a hacerlo (answers: crates = esperar el arte primero; enemies = los tres; weapon classes = ahora, despues de lo chico)
- L16: ya agregue el diseño y dale (tanda B/C; coop local fuera de alcance; enemy_icons.png ya entregado)

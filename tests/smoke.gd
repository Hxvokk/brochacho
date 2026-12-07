extends SceneTree
# Headless smoke test: godot --headless --path . --script res://tests/smoke.gd
const Data = preload("res://scripts/data.gd")
const FleeSim = preload("res://tests/flee_sim.gd")
var fails := 0
var checks := 0

func check(cond: bool, msg: String) -> void:
	checks += 1
	print(("PASS  " if cond else "FAIL  ") + msg)
	if not cond:
		fails += 1

func setup_boss(m, id: String, danger := 0, activate := true) -> Dictionary:
	m.new_run("pastor", "escopeta_tortillas", danger)
	m.set_run_boss(id)
	m.run["wave"] = 9
	m.start_wave()
	if not activate:
		return m.run["spawn_warnings"][0]["enemy"]
	var first_batch: float = m.run["spawn_t"]
	m.run["spawn_t"] += Data.ARENA_SPAWN_WARNING
	m.step(Data.ARENA_SPAWN_WARNING, Vector2.ZERO)
	m.run["spawn_t"] = first_batch
	return m.run["enemies"][0]

func equip_reference(m, ranged_only := false) -> void:
	m.run["weapons"].clear()
	# Use only weapons sold to Pastor; duplicate slots are legal at tier IV.
	var extra := ["bomba_salsa_roja", "dardos_cilantro", "escopeta_tortillas"] if ranged_only else ["cuchillo", "machete_adobo", "trompo_giratorio"]
	for id in extra + ["pinas", "dardos_cilantro", "escopeta_tortillas"]:
		m.run["weapons"].append(m.weapon_slot(id, 4, 0))
	m.recompute_weapon_classes()
	for item in Data.ITEMS:
		if item["id"] in ["salsa_picosa", "mole_negro", "tajin", "refresco", "cafe_olla", "chile_habanero"]:
			for key in item["mods"]:
				m.run["bonus"][key] += item["mods"][key]


func reference_boss_dps(m, ranged_only := false) -> float:
	m.new_run("pastor")
	equip_reference(m, ranged_only)
	var dps := 0.0
	for slot in m.run["weapons"]:
		var w := Data.tier_stats(Data.WEAPONS[slot["id"]], slot["tier"])
		dps += m.weapon_damage(w) * (1.0 + m.effective_stat("crit")) * maxf(0.1, 1.0 + m.effective_stat("atk_speed")) * w.get("pellets", 1) / w["cd"]
	return dps


func test_playtest_combat(m) -> void:
	m.set_mode("short")
	var hp := Data.boss_health("boss", 10, 10, 0)
	var mixed := hp / reference_boss_dps(m)
	var ranged := hp / reference_boss_dps(m, true)
	check(mixed >= 25.0 and mixed <= 35.0 and ranged >= 20.0 and ranged <= 2.2 * mixed,
		"Round 10 Suave Carnicero modeled TTK: mixed %.2fs; ranged %.2fs (%.2fx)" % [mixed, ranged, ranged / mixed])
	for id in ["ballesta_ligera", "pinas", "cuchillo"]:
		var boss := setup_boss(m, "boss")
		m.run["enemies"] = [boss]
		m.run["props"].clear()
		m.run["weapons"] = [m.weapon_slot(id, 1, 0)]
		var pp: Vector2 = m.run["p"]["pos"]
		boss["pos"] = pp + Vector2(205, 0)
		m.spawn_enemy("armored", "", pp + (Vector2(85, 0) if id == "pinas" else Vector2(48, 0)))
		m.spawn_enemy("armored", "", pp + Vector2(0, -36))
		var escort: Dictionary = m.run["enemies"][1]
		var nearest: Dictionary = m.run["enemies"][2]
		var boss_hp: float = boss["hp"]
		m.fire_weapons(0.01)
		for tick in 70:
			m.update_bullets(0.01)
		if id == "ballesta_ligera":
			check(boss["hp"] < boss_hp and escort["hp"] == escort["max_hp"] and nearest["hp"] == nearest["max_hp"], "ranged targets boss over closer threats and crosses escort unharmed")
		elif id == "pinas":
			check(boss["hp"] == boss_hp and escort["hp"] < escort["max_hp"] and m.run["bullets"].is_empty(), "boss-directed explosive detonates on the first escort")
		else:
			check(nearest["hp"] < nearest["max_hp"] and boss["hp"] == boss_hp, "melee still targets the closest enemy")
	setup_normal_enemies(m, 8)
	m.run["weapons"] = [m.weapon_slot("ballesta_ligera", 1, 0)]
	var origin: Vector2 = m.run["p"]["pos"]
	m.spawn_enemy("armored", "", origin + Vector2(60, 0))
	var normal_target: Dictionary = m.run["enemies"][0]
	m.fire_weapons(0.01)
	m.update_bullets(0.1)
	check(normal_target["hp"] < normal_target["max_hp"], "non-boss rounds preserve normal projectile collision")
	for wave in [8, 10]:
		setup_normal_enemies(m, wave)
		if wave == 10:
			setup_boss(m, "boss")
		m.run["spawn_t"] = 0.01
		m.run["spawn_params"]["mix"] = ["zombie"]
		m.run["weapons"].clear()
		var before: int = m.run["spawn_count"]
		var params: Dictionary = m.run["spawn_params"]
		m.step(0.05, Vector2.ZERO)
		var expected := floori(params["rate"] * params["interval"] * (0.4 if wave == 10 else 1.0))
		check(m.run["spawn_count"] - before == expected, "round %d continuous spawn batch spends %d slots" % [wave, expected])
	var has_manual: bool = m.has_method("manual_aim_angle") and m.has_method("show_manual_crosshair")
	check(has_manual, "manual mode exposes aim direction and crosshair state")
	if has_manual:
		var original_size := root.size
		var previous_view: String = m.settings["view"]
		setup_normal_enemies(m, 4)
		m.run["weapons"] = [m.weapon_slot("ballesta_ligera", 1, 0), m.weapon_slot("cuchillo", 1, 0)]
		m.settings["aim_mode"] = "manual"
		for size in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(1600, 900)]:
			root.size = size
			for view in ["follow", "full"]:
				m.settings["view"] = view
				var pp := Data.ARENA_RECT.get_center() + Vector2(220, -100)
				m.run["p"]["pos"] = pp
				for direction in [Vector2.LEFT, Vector2.DOWN, Vector2(1, -1).normalized()]:
					var cursor: Vector2 = m.world_transform() * (pp + direction * 100.0)
					check(Vector2.from_angle(m.manual_aim_angle(cursor)).is_equal_approx(direction), "manual aim in %s at %s toward %s" % [view, size, direction])
		var pp: Vector2 = m.run["p"]["pos"]
		var cursor: Vector2 = m.world_transform() * (pp + Vector2.UP * 100.0)
		m.fire_weapons(0.01, cursor)
		check(m.run["bullets"].is_empty(), "manual ranged stays silent in an empty arena")
		m.spawn_enemy("armored", "", pp + Vector2(500, 0))
		m.fire_weapons(0.01, cursor)
		check(m.run["bullets"].is_empty(), "manual ranged stays silent with only an out-of-range enemy")
		m.run["enemies"].clear()
		m.spawn_enemy("armored", "", pp + Vector2(55, 0))
		m.spawn_enemy("armored", "", pp + Vector2(0, -65))
		var right: Dictionary = m.run["enemies"][0]
		var up: Dictionary = m.run["enemies"][1]
		m.fire_weapons(0.01, cursor)
		check(m.run["bullets"].size() == 1 and m.run["bullets"][0]["vel"].normalized().is_equal_approx(Vector2.UP)
			and right["hp"] == right["max_hp"] and up["hp"] < up["max_hp"], "manual bullet and melee arc follow cursor rather than nearest enemy")
		check(m.show_manual_crosshair(), "manual wave shows crosshair")
		m.set_run_paused(true)
		check(not m.show_manual_crosshair(), "pause hides crosshair")
		m.set_run_paused(false)
		m.settings["aim_mode"] = "auto"
		m.run["weapons"][0]["t"] = 0.0
		m.fire_weapons(0.01, cursor)
		check(not m.show_manual_crosshair() and m.run["bullets"].back()["vel"].normalized().is_equal_approx(Vector2.RIGHT), "auto hides crosshair and still targets the nearest enemy")
		m.settings["view"] = previous_view
		root.size = original_size

	var periods: Array[float] = []
	for danger in Data.DANGER.size():
		setup_normal_enemies(m, 4, danger)
		var pp: Vector2 = m.run["p"]["pos"]
		m.spawn_enemy("spitter", "", pp + Vector2(420, 0))
		var e: Dictionary = m.run["enemies"][0]
		var warning := false
		var shots: Array[float] = []
		for i in 400:
			m.run["p"]["inv"] = 999.0
			var before: float = e.get("spit_windup", 0.0)
			m.step(0.01, Vector2.ZERO)
			warning = warning or e.get("spit_windup", 0.0) > 0.0
			if before > 0.0 and e.get("spit_windup", 0.0) <= 0.0:
				shots.append((i + 1) * 0.01)
				if shots.size() == 2:
					break
		check(warning and shots.size() == 2 and shots[0] >= 0.8 and shots[0] <= 1.0 + 0.011,
			"spitter in range telegraphs then fires its first glob after 0.8-1.0 s at danger %d (%s)" % [danger, shots])
		periods.append(shots[1] - shots[0] if shots.size() == 2 else 0.0)
	var cadence_matches := true
	for i in periods.size():
		cadence_matches = cadence_matches and absf(periods[i] - (2.4 - 0.1 * i)) <= 0.011
	check(cadence_matches, "spitter cadence is 2.4 s in Suave and 0.1 s faster per Picante: %s" % [periods])
	setup_normal_enemies(m, 4)
	var player: Vector2 = m.run["p"]["pos"]
	m.spawn_enemy("spitter", "", player + Vector2(95, 0))
	m.step(3.0, Vector2.ZERO)
	check(is_equal_approx(m.run["enemies"][0]["pos"].distance_to(player), 380.0), "spitter retreats to the inner limit of its preferred range")
	var data_script: Script = Data
	var constants := data_script.get_script_constant_map()
	check(is_equal_approx(constants.get("SPIT_RADIUS", 0.0), 17.6) and constants.get("SPIT_COLOR", Color.BLACK).g > 0.95,
		"acid has a 1.6x visual radius and a bright green core")


func test_reference_roles(m) -> void:
	for mode in Data.MODES:
		m.set_mode(mode)
		var total: int = Data.MODES[mode]
		var early := true
		var differentiated := true
		for danger in 6:
			m.new_run("pastor", "", danger)
			for wave in [3, 4, total]:
				m.run["wave"] = wave - 1
				m.start_wave()
				var mix: Array = m.run["spawn_params"]["mix"]
				if wave == 3:
					early = early and mix == Data.spawn_params(3, total)["mix"]
				if wave == 4 and mode == "short":
					differentiated = differentiated and mix.has("charger") == (danger >= 4)
				if wave == total:
					var extras := ["runner", "spitter", "armored", "charger", "summoner"]
					for index in extras.size():
						var base_count: int = Data.spawn_params(total, total)["mix"].count(extras[index])
						differentiated = differentiated and mix.count(extras[index]) == base_count + int(danger > index)
		check(early, "%s: Picante preserves the first three compositions" % mode)
		check(differentiated, "%s: higher Picante adds existing threats without removing base picks" % mode)
	m.set_mode("short")
	m.new_run("pastor")
	m.set_run_boss("boss")
	m.run["wave"] = 9
	m.start_wave()
	var role_hp := {"runner": 46.688, "bloater": 386.28, "armored": 363.36, "charger": 288.288}
	for type in role_hp:
		m.spawn_enemy(type)
		var enemy: Dictionary = m.run["enemies"].back()
		check(is_equal_approx(enemy["max_hp"], role_hp[type]), "%s: role-specific late HP (%.3f)" % [type, enemy["max_hp"]])
	var boss: Dictionary = m.run["spawn_warnings"][0]["enemy"]
	check(is_equal_approx(boss["max_hp"], 386.28 * 102.0), "short Suave boss honors the modeled heavy-enemy HP floor")


func test_director_balance(m) -> void:
	var dps := reference_boss_dps(m)
	check(dps > 1250.0 and dps < 1320.0, "reference Pastor IV has expected sustained single-target DPS (%.1f)" % dps)
	for mode in Data.MODES:
		m.set_mode(mode)
		var total: int = Data.MODES[mode]
		var lower: Array[float] = []
		for danger in Data.DANGER.size():
			m.new_run("pastor", "", danger)
			var previous := 0.0
			var grows := true
			var early := true
			for wave in range(1, total + 1):
				m.run["wave"] = wave - 1
				m.start_wave()
				var params: Dictionary = m.run["spawn_params"]
				var rate: float = params["rate"]
				var pressure: float = rate * params["escort_hp"]
				grows = grows and pressure >= previous - 0.00001 and (danger == 0 or pressure > lower[wave - 1])
				previous = pressure
				if danger == 0:
					lower.append(pressure)
				else:
					lower[wave - 1] = pressure
				if wave <= 3:
					var p := float(wave - 1) / (total - 1)
					var c := 9.0 * p
					var want_hp := 1.0 + 0.18 * c + (0.25 * p * p if total == 20 else 0.0)
					var want_rate: float = 2.75 * Data.DANGER[danger]["count"] / ((0.84 - c * 0.038) * 1.4)
					early = early and absf(rate / want_rate - 1.0) < 0.02 and absf(params["hp"] / want_hp - 1.0) < 0.02
					early = early and absf(params["damage"] / ((1.0 + c * 0.04) * Data.DANGER[danger]["damage"]) - 1.0) < 0.02
					early = early and absf(params.get("speed", 1.0) - 1.0) < 0.02
			check(grows, "%s Picante %d: scheduled pressure grows across rounds and danger" % [mode, danger])
			check(early, "%s Picante %d: early rate, HP, damage and speed stay within 2%%" % [mode, danger])
			for id in Data.BOSSES:
				m.new_run("pastor", "", danger)
				if total == 10:
					m.set_run_boss(id)
				else:
					m.run["final_boss"] = id
				m.run["wave"] = total - 1
				m.start_wave()
				var boss: Dictionary = m.run["spawn_warnings"][0]["enemy"]
				var ttk: float = boss["max_hp"] / dps
				var lo := 25.0 if total == 10 else 40.0
				var hi := 35.0 if total == 10 else 60.0
				check(is_inf(m.run["time_left"]) and ttk >= lo and ttk <= hi,
					"%s Picante %d %s: untimed sustained TTK %.2fs in [%s, %s]" % [mode, danger, id, ttk, lo, hi])

		m.new_run("pastor", "", 5)
		m.run["wave"] = total - 2
		m.start_wave()
		m.run["weapons"].clear()
		m.run["p"]["inv"] = 90.0
		m.run["spawn_params"]["mix"] = ["runner"]
		for i in 120:
			m.spawn_enemy("runner", "", Vector2(80, 80))
		var before: int = m.next_id
		for i in 40:
			m.step(0.05, Vector2.ZERO)
		var arrivals: int = m.next_id - before
		var stronger := 0
		for e in m.run["enemies"] + m.run["spawn_warnings"].map(func(w): return w["enemy"]):
			if e["id"] >= before and e["type"] == "runner" and e["elite"] and e["max_hp"] > 7.0 * 2.5 * m.run["spawn_params"]["hp"] and e["dmg"] > 4.0 * m.run["spawn_params"]["damage"]:
				stronger += 1
		check(arrivals >= 20 and arrivals <= 60 and stronger == arrivals,
			"%s: two seconds above old cap add same-type pressure elites (%d/%d)" % [mode, stronger, arrivals])
		var peak := 0
		for i in 800:
			m.step(0.05, Vector2.ZERO)
			peak = maxi(peak, m.run["enemies"].size() + m.run["spawn_warnings"].size())
		check(peak == 300, "%s: sustained pressure reaches but never passes 300 reservations (%d)" % [mode, peak])
	m.set_mode("short")


func test_bosses(m) -> void:
	var seen := {}
	for s in 36:
		seed(s)
		m.new_run("pastor")
		seen[m.run.get("boss", "")] = true
	check(seen.size() == 3 and not seen.has(""), "seeded runs select all three bosses")
	check(m.has_method("set_run_boss"), "boss can be forced before round ten")
	if not m.has_method("set_run_boss"):
		return
	for id in ["boss", "mariachi", "luchador"]:
		var e := setup_boss(m, id)
		var lineup: Array = m.run["enemies"].map(func(enemy): return enemy["type"])
		check(m.run["boss"] == id and e["boss_id"] == id
			and lineup == ["boss", "runner", "runner", "runner", "zombie", "zombie", "bloater"],
			id + ": forced round-ten boss is unique with the original six escorts")
		var base_hp: float = e["max_hp"]
		var base_dmg: float = e["dmg"]
		e = setup_boss(m, id, 2)
		check(is_equal_approx(e["max_hp"], 1.04 * base_hp) and is_equal_approx(e["dmg"], 1.5 * base_dmg),
			id + ": health and damage scale with Peligro")
		e = setup_boss(m, id)
		m.run["enemies"] = [e]
		m.run["weapons"] = []
		m.run["spawn_t"] = 99.0
		m.run["time_left"] = 90.0
		m.run["p"]["inv"] = 99.0
		var attacks_seen := {}
		var warning := 0.0
		var fair := true
		var prior := ""
		var moved := false
		var rush_streak := 0
		var longest_rush := 0
		var summons: Array[float] = []
		for i in 720:
			var before: Vector2 = e["pos"]
			m.step(0.025, Vector2.ZERO)
			var ai: Dictionary = e["ai"]
			if ai["phase"] == "telegraph":
				warning += 0.025
			if ai["phase"] == "attack" and prior == "telegraph":
				fair = fair and warning + 0.026 >= 0.6
				attacks_seen[ai["move"]] = true
				rush_streak = rush_streak + 1 if ai["move"] == "rush" else 0
				longest_rush = maxi(longest_rush, rush_streak)
				if ai["move"] == "summon":
					summons.append(ai["clock"])
				warning = 0.0
			if ai["phase"] == "attack" and ai["move"] in ["charge", "rush"]:
				moved = moved or before.distance_to(e["pos"]) > 6.0
			prior = ai["phase"]
		check(fair and attacks_seen.size() == (2 if id == "luchador" else 3),
			id + ": distinct attacks all cycle with at least 0.6 s warning")
		if id != "mariachi":
			check(moved, id + ": dash moves faster than walking")
		if id == "boss":
			check(summons.size() == 2 and absf(summons[0] - 8.0) <= 0.051 and absf(summons[1] - 16.0) <= 0.051
				and m.run["enemies"].size() == 7, "Carnicero summons three zombies every eight seconds")
		if id == "luchador":
			check(longest_rush == 3, "Luchador's rush links three individually warned dashes")
		check(not m.boss_enraged(e), id + ": starts calm")
		e["hp"] = e["max_hp"] * 0.4
		check(not m.boss_enraged(e), id + ": exactly 40% remains calm")
		e["hp"] -= 0.1
		check(m.boss_enraged(e), id + ": below 40% enrages")
		m.queue_redraw()
		await process_frame
		test_boss_balance(m, id)

	test_boss_impacts(m)
	m.new_run("pastor")
	var no_early := true
	for wave in range(1, 10):
		no_early = no_early and m.run["enemies"].all(func(e): return e["type"] != "boss")
		if wave < 9:
			m.start_wave()
	check(no_early, "no boss in waves 1–9")
	var p: Dictionary = m.run["p"]
	m.run["bonus"]["armor"] = 15.0
	var hp: float = p["hp"]
	m.add_enemy_bullet(p["pos"], Vector2.RIGHT, 100.0, 12.0, "note")
	m.update_enemy_bullets(0.01)
	check(is_equal_approx(p["hp"], hp - 6.0) and p["inv"] > 0.0, "enemy note damage respects armor and applies invulnerability")
	m.add_enemy_bullet(p["pos"], Vector2.RIGHT, 100.0, 12.0, "star")
	m.update_enemy_bullets(0.01)
	check(is_equal_approx(p["hp"], hp - 6.0), "enemy star respects invulnerability")
	for i in 300:
		m.add_enemy_bullet(Vector2(Data.ARENA_RECT.end.x - 10.0, 160), Vector2.RIGHT, 100.0, 12.0, "note")
	check(m.run["enemy_bullets"].size() == 96, "hostile projectile count is capped")
	m.update_enemy_bullets(10.0)
	check(m.run["enemy_bullets"].is_empty(), "hostile projectiles expire at the arena edge")
	p["inv"] = 0.0
	m.boss_aoe(p["pos"] + Vector2(61, 0), 60.0, 12.0)
	check(is_equal_approx(p["hp"], hp - 6.0), "slam misses outside its marked radius")
	m.boss_aoe(p["pos"] + Vector2(59, 0), 60.0, 12.0)
	check(is_equal_approx(p["hp"], hp - 12.0), "slam hits inside its marked radius")

func test_boss_balance(m, id: String) -> void:
	seed(860)
	var e := setup_boss(m, id, 0, false)
	m.combat_rng.seed = 551
	m.run["level"] = 10
	equip_reference(m)
	m.run["bonus"]["hp"] += 20.0
	m.run["bonus"]["armor"] += 30.0
	m.run["bonus"]["regen"] += 5.0
	m.run["bonus"]["lifesteal"] = 0.17
	m.run["p"]["hp"] = m.max_hp()
	var seconds := 0.0
	while seconds < 120.0 and m.state == "wave" and e["hp"] > 0:
		var p: Vector2 = m.run["p"]["pos"]
		var pos: Vector2 = e["pos"]
		var toward := p.direction_to(pos)
		var sign_orbit := 1.0
		if not Data.ARENA_RECT.grow(-Data.ARENA_PLAYER_MARGIN - 66.0).has_point(p + toward.orthogonal() * 66.0):
			sign_orbit = -1.0
		var dir := toward.orthogonal() * sign_orbit if p.distance_to(pos) < 65.0 else toward
		m.step(0.025, dir)
		seconds += 0.025
	check(e["hp"] <= 0 and m.run["p"]["hp"] > 0 and seconds >= 25.0 and seconds <= 120.0,
		"%s: endgame build with defensive investment wins (%.2fs, boss %.1f PS, player %.1f PS)" % [id, seconds, e["hp"], m.run["p"]["hp"]])
	seed(860)
	e = setup_boss(m, id)
	m.run["enemies"] = [e]
	m.run["spawn_t"] = 99.0
	m.run["weapons"] = [m.weapon_slot("cuchillo", 1, 0)]
	for i in 1200:
		if m.state != "wave":
			break
		m.step(0.025, Vector2.ZERO)
	check(m.state == "over" and not m.won and e["hp"] > 0.0 and m.run["p"]["hp"] <= 0.0,
		id + ": boss mechanics defeat the stationary level-one build")

func test_boss_impacts(m) -> void:
	var e := setup_boss(m, "boss")
	var p: Dictionary = m.run["p"]
	var hp: float = p["hp"]
	e["pos"] = p["pos"] - Vector2(110, 0)
	m.boss_warning(e, "cleaver")
	m.update_boss(e, 0.99, 0.0)
	check(p["hp"] == hp and e["ai"]["phase"] == "telegraph", "cleaver cannot damage during its one-second warning")
	m.update_boss(e, 0.01, 0.0)
	check(p["hp"] < hp and e["ai"]["phase"] == "attack", "cleaver damages at its warned location after one second")

	e = setup_boss(m, "mariachi")
	e["hp"] = e["max_hp"] * 0.39
	m.boss_warning(e, "radial")
	m.update_boss(e, 0.75, 0.0)
	var notes: Array = m.run["enemy_bullets"]
	check(notes.size() == 14 and notes.all(func(b): return b["kind"] == "note"), "first radial chord emits 14 notes")
	m.update_boss(e, 0.26, 0.0)
	check(notes.size() == 28 and absf(angle_difference(notes[0]["vel"].angle(), notes[14]["vel"].angle()) - PI / 14.0) < 0.001,
		"enraged radial chord adds 14 angularly offset notes")

	e = setup_boss(m, "luchador")
	p = m.run["p"]
	hp = p["hp"]
	e["hp"] = e["max_hp"] * 0.39
	m.boss_warning(e, "jump")
	p["pos"] += Vector2(104, 0)
	m.update_boss(e, 1.0, 0.0)
	m.update_boss(e, 0.54, 0.0)
	var stars: Array = m.run["enemy_bullets"]
	check(p["hp"] == hp and stars.size() == 8 and stars.all(func(b): return b["kind"] == "star"),
		"enraged landing misses a player outside the shadow and emits eight stars")
	m.update_shockwaves(0.06)
	check(p["hp"] == hp, "shockwave does not hurt before the edge reaches the player")
	m.update_shockwaves(0.10)
	check(p["hp"] < hp, "expanding shockwave hurts on its edge")

func setup_normal_enemies(m, wave: int, danger := 0) -> void:
	m.new_run("pastor", "cuchillo", danger)
	m.run["wave"] = wave - 1
	m.start_wave()
	m.run["weapons"] = []
	m.run["spawn_t"] = 99.0
	m.run["horde_pending"] = false

func test_normal_variants(m) -> void:
	var variants := {
		"armored": ["Zombi Acorazado", 40.0, 45.0, 8, 19.0, 2, 2, 5],
		"spitter": ["Zombi Escupidor", 14.0, 100.0, 4, 15.0, 1, 1, 4],
		"swarm": ["Zombi Enjambre", 4.0, 90.0, 3, 10.0, 1, 1, 3],
	}
	var art_loaded := true
	var mix_ok := true
	for type in variants:
		var expected: Array = variants[type]
		var t: Dictionary = Data.ENEMIES.get(type, {})
		var actual := []
		for stat in ["name", "hp", "speed", "dmg", "size", "coin", "xp"]:
			actual.append(t.get(stat))
		check(actual == expected.slice(0, 7), type + ": exact base stats")
		art_loaded = art_loaded and m.tex.get(type) is Texture2D
		for i in 4:
			art_loaded = art_loaded and m.tex.get("%s_walk%d" % [type, i]) is Texture2D
		for wave in range(1, 11):
			mix_ok = mix_ok and Data.spawn_params(wave)["mix"].count(type) == int(wave >= expected[7])
	check(art_loaded, "all variant sprites and walk frames load")
	check(mix_ok, "round pools introduce swarm at 3, spitter at 4 and armored at 5 exactly once")

	setup_normal_enemies(m, 5)
	var p: Dictionary = m.run["p"]
	var origin: Vector2 = p["pos"] + Vector2(100, 0)
	var knockback := []
	for type in ["zombie", "armored"]:
		if not Data.ENEMIES.has(type):
			continue
		m.spawn_enemy(type, "", origin)
		var e: Dictionary = m.run["enemies"].back()
		m.damage_enemy(e, 1.0, Vector2(0, 100))
		m.step(0.1, Vector2.ZERO)
		knockback.append(e["pos"].y - origin.y)
	check(knockback.size() == 2 and is_equal_approx(knockback[0], 10.0)
		and is_equal_approx(knockback[1], knockback[0] * 0.25), "armored moves one quarter as far from the same hit")

	setup_normal_enemies(m, 4, 1)
	p = m.run["p"]
	var hp: float = p["hp"]
	var cadence_ok := false
	var hit_once := false
	var capped := false
	var expires := false
	if Data.ENEMIES.has("spitter"):
		p["pos"].x = Data.ARENA_RECT.position.x + 100.0
		m.spawn_enemy("spitter", "", p["pos"] + Vector2(540, 0))
		var e: Dictionary = m.run["enemies"].back()
		m.step(0.5, Vector2.ZERO)
		var approached: bool = is_equal_approx(e["pos"].distance_to(p["pos"]), 540.0 - 0.5 * 100.0 * 1.04)
		m.step(0.5, Vector2.ZERO)
		var bullets: Array = m.run["enemy_bullets"]
		cadence_ok = approached and is_equal_approx(e["pos"].distance_to(p["pos"]), 450.0) and bullets.is_empty()
		# In range from 0.865 s: the windup starts at 1.315 s and the glob leaves at 1.765 s.
		for i in 7:
			m.step(0.1, Vector2.ZERO)
		cadence_ok = cadence_ok and bullets.is_empty() and e.get("spit_windup", 0.0) > 0.0
		m.step(0.1, Vector2.ZERO)
		var damage := 4.0 * (1.12 + 0.45 / 7.0) * 1.25 * 1.5
		cadence_ok = (cadence_ok and bullets.size() == 1 and bullets[0]["vel"].is_equal_approx(Vector2(-240, 0))
			and is_equal_approx(bullets[0]["dmg"], damage))
		for i in 21:
			m.step(0.1, Vector2.ZERO)
		hit_once = bullets.is_empty() and is_equal_approx(p["hp"], hp - damage) \
			and m.run["fx"].any(func(effect): return effect["kind"] == "acid_splash")
		m.step(0.2, Vector2.ZERO)
		cadence_ok = cadence_ok and bullets.size() == 1 and is_equal_approx(p["hp"], hp - damage)
		if bullets.size() == 1:
			m.run["enemies"].clear()
			m.step(0.5, Vector2.UP)
			for i in 30:
				m.step(0.1, Vector2.ZERO)
			expires = bullets.is_empty() and is_equal_approx(p["hp"], hp - damage)
			m.run["enemies"].append(e)
			p["pos"] = e["pos"] + Vector2(-450, 0)
			for i in Data.ENEMY_BULLET_CAP:
				m.add_enemy_bullet(Data.ARENA_RECT.position + Vector2(5, 5), Vector2.RIGHT, 1.0, 1.0, "note")
			for i in 25:
				m.step(0.1, Vector2.ZERO)
			capped = bullets.size() == Data.ENEMY_BULLET_CAP and bullets.all(func(b): return b["kind"] == "note")
	check(cadence_ok, "spitter approaches to 450 px and fires one scaled 240 px/s shot 0.9 s later, then every 2.3 s at danger 1")
	check(hit_once and expires and capped, "spitter shot hits once, expires at the edge on a miss and respects the cap")

	setup_normal_enemies(m, 3)
	var group_ok := false
	if Data.ENEMIES.has("swarm"):
		m.spawn_enemy("swarm")
		var enemies: Array = m.run["enemies"]
		group_ok = enemies.size() == 3 and m.run["spawn_count"] == 3 and enemies.all(func(e): return e["type"] == "swarm")
		if group_ok:
			for e in enemies.slice(1):
				var distance: float = e["pos"].distance_to(enemies[0]["pos"])
				var range_to_player: float = e["pos"].distance_to(m.run["p"]["pos"])
				group_ok = group_ok and Data.ARENA_RECT.grow(-59.99).has_point(e["pos"])
				group_ok = group_ok and distance >= 15.0 and distance <= 32.0 and range_to_player >= 450.0 and range_to_player <= 1000.0
	check(group_ok, "swarm spawns three counted enemies together within the inset and distance band")
	var elite_ok := false
	if Data.ENEMIES.has("swarm"):
		setup_normal_enemies(m, 5, 2)
		for i in 8:
			m.spawn_enemy("runner")
		m.spawn_enemy("swarm")
		var enemies: Array = m.run["enemies"]
		elite_ok = (enemies.size() == 11 and m.run["spawn_count"] == 11 and enemies[9]["type"] == "zombie" and enemies[9]["elite"]
			and enemies[8]["type"] == "swarm" and enemies[10]["type"] == "swarm")
		if elite_ok:
			for i in 8:
				m.spawn_enemy("runner")
			m.spawn_enemy("swarm")
			elite_ok = enemies.size() == 20 and enemies[19]["type"] == "zombie" and enemies[19]["elite"]
	check(elite_ok, "every tenth spawn remains an elite zombie even when swarm is picked")

	check(Data.ENEMIES["zombie"]["speed"] < Data.ENEMIES["swarm"]["speed"]
		and Data.ENEMIES["swarm"]["speed"] == 90.0
		and Data.ENEMIES.keys().all(func(type): return type in ["runner", "looter"] or Data.ENEMIES[type]["speed"] < Data.ENEMIES["runner"]["speed"]),
		"swarm moves at 90, between zombie and runner, with runner the fastest pursuer")
	var counts_ok := Data.ENEMIES.has("swarm")
	if counts_ok:
		for wave in [3, 4, 6, 10]:
			var counts := []
			for type in ["zombie", "swarm"]:
				m.new_run("pastor")
				m.set_run_boss("mariachi")  # No extra summoned enemies to skew the budget comparison.
				m.run["wave"] = wave - 1
				m.start_wave()
				m.run["spawn_params"]["mix"] = [type, "zombie"]
				m.run["weapons"] = []
				m.run["p"]["inv"] = 100.0
				for i in 1200 if wave < 10 else 400:
					m.step(0.05, Vector2.ZERO)
				counts.append(m.run["spawn_count"])
			var pending_group_slots := 2 if wave == 10 else 0
			counts_ok = counts_ok and counts[1] <= counts[0] and counts[1] >= counts[0] - pending_group_slots
	check(counts_ok, "swarm groups fit within regular and horde spawn budgets")

	for previous in [["zombie", 70.0, 5.0], ["runner", 115.0, 4.0], ["bloater", 50.0, 9.0]]:
		setup_normal_enemies(m, 1)
		p = m.run["p"]
		origin = p["pos"] + Vector2(100, 0)
		m.spawn_enemy(previous[0], "", origin)
		var e: Dictionary = m.run["enemies"].back()
		hp = p["hp"]
		m.step(0.1, Vector2.ZERO)
		var moved_correctly: bool = is_equal_approx(e["pos"].x, origin.x - previous[1] * 0.1) and p["hp"] == hp
		e["pos"] = p["pos"]
		m.step(0.01, Vector2.ZERO)
		check(moved_correctly and is_equal_approx(p["hp"], hp - previous[2]), previous[0] + ": preserves pursuit speed and contact damage")

func test_t26(m) -> void:
	var types := {
		"looter": ["Zombi Costalero", 18.0, 120.0, 0, 15.0, 8, 3, 1, 3],
		"charger": ["Zombi Embestidor", 32.0, 62.0, 11, 20.0, 2, 2, 3, 5],
		"summoner": ["Zombi Invocador", 26.0, 52.0, 4, 17.0, 3, 3, 2, 7],
	}
	var limits_ok := true
	var mix_ok := true
	var stats_ok := true
	for type in types:
		var expected: Array = types[type]
		var actual := []
		for stat in ["name", "hp", "speed", "dmg", "size", "coin", "xp", "max_alive"]:
			actual.append(Data.ENEMIES.get(type, {}).get(stat))
		stats_ok = stats_ok and actual == expected.slice(0, 8)
		for wave in range(1, 11):
			mix_ok = mix_ok and Data.spawn_params(wave)["mix"].count(type) == int(wave >= expected[8])
		if not Data.ENEMIES.has(type):
			limits_ok = false
			continue
		setup_normal_enemies(m, expected[8])
		m.run["spawn_params"]["mix"] = [type]
		m.spawn_scheduled(expected[7] + 1)
		var pending: Array = m.run["spawn_warnings"]
		limits_ok = limits_ok and pending.size() == expected[7] + 1 and pending.back()["enemy"]["type"] == "zombie"
		limits_ok = limits_ok and pending.filter(func(w): return w["enemy"]["type"] == type).size() == expected[7]
		m.step(0.6, Vector2.ZERO)
		m.spawn_scheduled(1)
		limits_ok = limits_ok and pending.size() == 1 and pending[0]["enemy"]["type"] == "zombie"
	check(stats_ok, "T26 exact enemy stats and data-driven limits")
	check(mix_ok, "T26 mix adds one entry from each debut round, including the boss round")
	check(limits_ok, "T26 capped picks fall back to zombies, with pending and active enemies both counted")
	check(m.tex.get("looter") is Texture2D and m.tex.get("charger_walk0") is Texture2D
		and m.tex.get("summoner_walk3") is Texture2D, "T26 loads all three sprite sets")
	check(test_looter(m), "T26 looter flees, wanders, escapes without rewards and drops 8 coins/3 XP on death")
	check(test_charger(m), "T26 charger locks its lane, sweeps once, respects dodge/iframes, recovers and cools down")
	check(test_summoner(m), "T26 summoner holds its band and warns before spawning scaled, capped, independent summons")


# Chased looters and spitters steer away from walls instead of pinning themselves to the border.
func test_flee_steering(m) -> void:
	var turn_limit := Data.FLEE_TURN_RATE * FleeSim.DT + 0.0001
	for type in ["looter", "spitter"]:
		for start in FleeSim.STARTS:
			var r := FleeSim.chase(m, type, start[1], start[2])
			check(r["time"] >= 29.99 and r["border"] < 0.30 and r["stuck"] <= 1.0 and r["turn"] <= turn_limit,
				"chased %s from the %s spends %.1f%% of 30 s within 60 px of a wall (<30%%), longest stop %.2f s, max turn %.3f rad/frame"
				% [type, start[0], 100.0 * r["border"], r["stuck"], r["turn"]])
	var slow := FleeSim.chase(m, "looter", Vector2(1000, 40), Vector2(1000, 250), 30.0, -0.45)
	check(slow["border"] < 0.30 and slow["stuck"] <= 1.0, "a slower chaser does not pin the looter to the wall either (%.1f%%)" % [100.0 * slow["border"]])
	var exits := []
	for corner in [Vector2(0, 0), Vector2(1999, 0), Vector2(0, 1499), Vector2(1999, 1499)]:
		exits.append(FleeSim.corner_exit(m, "looter", corner))
	check(exits.all(func(seconds): return seconds <= 1.5), "cornered looter with the player 150 px away leaves each corner within 1.5 s: %s" % [exits])
	var spit_exit := FleeSim.corner_exit(m, "spitter", Vector2(0, 0), 3.0)
	check(spit_exit <= 2.0, "cornered spitter escapes the corner within 2 s (%.2f s)" % spit_exit)
	var period: float = Data.ENEMIES["spitter"]["shot_period"]
	for start in FleeSim.STARTS:
		var s := FleeSim.spitter_chase(m, start[1], start[2])
		check(s["fled"] and s["shots"] >= 10 and s["gap"] <= period + 1.0,
			"fleeing spitter from the %s keeps firing: %d globs, longest wait in range %.2f s" % [start[0], s["shots"], s["gap"]])
	var t: Dictionary = Data.ENEMIES["spitter"]
	check(is_equal_approx(t["flee_near"], 260.0) and is_equal_approx(t["flee_release"], 330.0) and t["flee_release"] < t["shot_near"],
		"spitter flees below 260 px and resumes kiting beyond 330 px")
	var center := FleeSim.CENTER
	var e := FleeSim.place(m, "spitter", center + Vector2(200, 0), center)
	m.step(0.02, Vector2.ZERO)
	var hysteresis: bool = e.get("spit_fleeing", false)
	e["pos"] = center + Vector2(300, 0)
	m.step(0.02, Vector2.ZERO)
	hysteresis = hysteresis and e.get("spit_fleeing", false)
	e["pos"] = center + Vector2(300, 0)
	e["spit_fleeing"] = false
	m.step(0.02, Vector2.ZERO)
	hysteresis = hysteresis and not e.get("spit_fleeing", false) and not e.has("flee_heading")
	e["pos"] = center + Vector2(200, 0)
	for i in 150:
		m.step(0.02, Vector2.ZERO)
	hysteresis = hysteresis and not e.get("spit_fleeing", true) and is_equal_approx(e["pos"].distance_to(center), 380.0)
	check(hysteresis, "spitter flee has hysteresis and settles back at the 380 px kiting limit")
	var cost := FleeSim.steering_cost(m)
	check(m.flee_dirs.size() == Data.FLEE_SAMPLES and cost < 60.0,
		"flee steering samples %d cached directions at %.1f us per enemy per frame" % [m.flee_dirs.size(), cost])


func test_looter(m) -> bool:
	if not Data.ENEMIES.has("looter"):
		return false
	setup_normal_enemies(m, 3)
	var p: Dictionary = m.run["p"]
	var center: Vector2 = p["pos"]
	m.spawn_enemy("looter", "", center + Vector2(100, 0), true)
	m.step(0.6, Vector2.ZERO)
	var e: Dictionary = m.run["enemies"][0]
	m.step(0.5, Vector2.ZERO)
	var ok: bool = e["pos"].distance_to(center) > 150.0
	e["pos"] = center + Vector2(800, 0)
	var far: Vector2 = e["pos"]
	m.step(0.5, Vector2.ZERO)
	ok = ok and e["pos"].distance_to(far) > 0.0 and e["pos"].distance_to(far) < 60.0
	e["pos"] = Data.ARENA_RECT.end - Vector2.ONE
	p["pos"] = e["pos"] - Vector2(100, 100)
	var hp: float = p["hp"]
	m.step(0.2, Vector2.ZERO)
	ok = ok and Data.ARENA_RECT.has_point(e["pos"]) and e["pos"].distance_to(Data.ARENA_RECT.end) > 5.0
	p["pos"] = e["pos"]
	m.step(0.01, Vector2.ZERO)
	ok = ok and p["hp"] == hp and p["inv"] == 0.0
	p["pos"] = center
	m.step(12.78, Vector2.ZERO)
	ok = ok and e in m.run["enemies"]
	m.step(0.02, Vector2.ZERO)
	ok = ok and e not in m.run["enemies"] and m.run["drops"].is_empty() and m.run["kills"] == 0
	ok = ok and m.state == "wave" and m.run["fx"].any(func(f): return f["kind"] == "puff")
	m.spawn_enemy("looter", "", center + Vector2(300, 0))
	m.damage_enemy(m.run["enemies"].back(), 999.0, Vector2.ZERO)
	var orbs: Array = m.run["drops"].filter(func(d): return not d.has("tamal"))
	ok = ok and orbs.size() == 1 and orbs[0].get("v") == 8 and orbs[0].get("xp") == 3
	setup_normal_enemies(m, 10)
	m.run["spawn_warnings"].clear()
	m.spawn_enemy("looter")
	m.check_wave_end()
	return ok and m.state != "wave"


func test_charger(m) -> bool:
	if not Data.ENEMIES.has("charger"):
		return false
	setup_normal_enemies(m, 5)
	var p: Dictionary = m.run["p"]
	var center: Vector2 = p["pos"]
	var origin := center - Vector2(200, 0)
	m.spawn_enemy("charger", "", origin)
	var e: Dictionary = m.run["enemies"][0]
	var hp: float = p["hp"]
	m.step(0.1, Vector2.ZERO)
	p["pos"] = origin + Vector2(0, 15)
	m.step(0.69, Vector2.ZERO)
	var ok: bool = e["pos"] == origin and p["hp"] == hp
	p["pos"] = center + Vector2(0, 15)
	m.step(0.56, Vector2.ZERO)
	var finish := origin + Vector2(308.0 * 1.08, 0)
	ok = ok and e["pos"].is_equal_approx(finish) and is_equal_approx(p["hp"], hp - e["dmg"])
	p["pos"] = finish
	p["inv"] = 0.0
	m.step(0.7, Vector2.ZERO)
	ok = ok and e["pos"].is_equal_approx(finish) and is_equal_approx(p["hp"], hp - e["dmg"])
	p["pos"] = finish + Vector2(260, 0)
	m.step(0.5, Vector2.ZERO)
	ok = ok and is_equal_approx(e["pos"].x, finish.x + 31.0 * 1.08)
	m.step(1.45, Vector2.ZERO) # 4 seconds from lock; another telegraph may begin.
	var second_origin: Vector2 = e["pos"]
	m.step(0.79, Vector2.ZERO)
	ok = ok and e["pos"] == second_origin
	for dodge in [false, true]:
		setup_normal_enemies(m, 5)
		p = m.run["p"]
		p["pos"].x = Data.ARENA_RECT.end.x - Data.ARENA_PLAYER_MARGIN
		m.spawn_enemy("charger", "", p["pos"] - Vector2(100, 0))
		hp = p["hp"]
		p["inv"] = 0.0 if dodge else 2.0
		m.run["bonus"]["dodge"] = 0.6 if dodge else 0.0
		m.combat_rng.seed = 1
		var roll_state: int = m.combat_rng.state
		while dodge and m.combat_rng.randf() >= 0.6:
			roll_state = m.combat_rng.state
		m.combat_rng.state = roll_state
		m.step(0.98, Vector2.ZERO)
		ok = ok and p["hp"] == hp
		# The same dash cannot retry contact after immunity or dodge ends.
		p["inv"] = 0.0
		m.run["bonus"]["dodge"] = 0.0
		m.step(0.37, Vector2.ZERO)
		ok = ok and p["hp"] == hp and Data.ARENA_RECT.has_point(m.run["enemies"][0]["pos"])
	return ok


func test_summoner(m) -> bool:
	if not Data.ENEMIES.has("summoner"):
		return false
	setup_normal_enemies(m, 7, 2)
	var p: Dictionary = m.run["p"]
	var center: Vector2 = p["pos"]
	m.spawn_enemy("summoner", "", center + Vector2(450, 0))
	var e: Dictionary = m.run["enemies"][0]
	m.step(2.0, Vector2.ZERO)
	var ok: bool = is_equal_approx(e["pos"].distance_to(center), 380.0)
	p["pos"] = e["pos"] + Vector2(100, 0)
	m.step(4.99, Vector2.ZERO)
	var pending: Array = m.run["spawn_warnings"]
	ok = ok and is_equal_approx(e["pos"].distance_to(p["pos"]), 260.0) and pending.is_empty()
	# Next scheduled spawn is eligible for an elite; summoned swarm must be regular.
	m.run["spawn_count"] = 9
	p["inv"] = 60.0
	m.step(0.01, Vector2.ZERO)
	ok = ok and pending.size() == 2 and m.run["enemies"].size() == 1
	for w in pending:
		var child: Dictionary = w["enemy"]
		ok = ok and child["type"] == "swarm" and child.get("owner_id") == e["id"] and not child["elite"]
		ok = ok and is_equal_approx(child["hp"], 4.0 * Data.DANGER[2]["hp"] * m.run["spawn_params"]["hp"])
		ok = ok and is_equal_approx(child["dmg"], 3.0 * m.run["spawn_params"]["damage"])
		ok = ok and child["pos"].distance_to(e["pos"]) <= 120.01
	m.step(0.59, Vector2.ZERO)
	ok = ok and pending.size() == 2
	m.step(0.01, Vector2.ZERO)
	ok = ok and pending.is_empty() and m.run["enemies"].size() == 3
	for i in 3:
		m.step(7.0, Vector2.ZERO)
	ok = ok and pending.is_empty() and m.run["enemies"].size() == 7
	m.damage_enemy(e, 999.0, Vector2.ZERO)
	m.step(0.01, Vector2.ZERO)
	ok = ok and m.run["enemies"].size() == 6 and m.run["enemies"].all(func(child): return child.get("owner_id") == e["id"])
	m.spawn_enemy("summoner", "", center)
	for i in (Data.ENEMY_HARD_CAP - m.run["enemies"].size()):
		m.spawn_enemy("zombie", "", center)
	m.step(7.0, Vector2.ZERO)
	return ok and pending.is_empty() and m.run["enemies"].size() == Data.ENEMY_HARD_CAP


func test_s41(m) -> void:
	m.show_menu()
	var buttons: Array[Node] = m.ui.find_children("*", "Button", true, false)
	var names := buttons.map(func(button): return String(button.name))
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	m._input(esc)
	m._unhandled_input(esc)
	var menu_ok: bool = m.state == "menu" and not buttons.is_empty() and buttons[0].has_focus()
	for i in range(1, buttons.size()):
		menu_ok = menu_ok and buttons[i - 1].find_valid_focus_neighbor(SIDE_BOTTOM) == buttons[i]
	m.state = "credits"
	check(names == ["Play", "HowTo", "Options", "Statistics", "Quit"] and menu_ok
		and m.find_child("Credits", true, false) == null and m.find_child("CloseCredits", true, false) == null
		and not m.has_method("show_credits") and m.desired_music_stem().is_empty(), "S41: five focused menu actions; no Credits UI or route; Esc stays in menu")
	m.state = "menu"

	var props := [1.0, 0.85, 0.7, 0.5, 0.0, 0.0]
	var heal := [1.0, 1.0, 1.0, 1.0, 0.5, 0.0]
	var prop_text := ["×1", "×0,85", "×0,7", "×0,5", "×0"]
	var table_ok: bool = Data.DANGER.map(func(rule): return rule.get("prop_mult")) == props \
		and Data.DANGER.map(func(rule): return rule.get("heal_mult")) == heal
	for level in Data.DANGER.size():
		var desc: String = Data.DANGER[level]["desc"]
		table_ok = table_ok and (desc.contains("Sin tamales ni objetos del mapa") if level == 5 else
			desc.contains("Objetos del mapa: " + prop_text[level]) and desc.contains("Curación: tamales " + ("×0,5" if level == 4 else "×1")))
	check(table_ok, "S41: six Picante prop and healing multipliers and matching descriptions")
	var chance_ok: bool = m.has_method("effective_tamal_chance")
	if chance_ok:
		for level in heal.size():
			chance_ok = chance_ok and is_equal_approx(m.effective_tamal_chance(0.4, 0.5, level), 0.45 * heal[level])
		chance_ok = chance_ok and is_equal_approx(m.effective_tamal_chance(0.4, -1.0, 0), 0.375) \
			and is_equal_approx(m.effective_tamal_chance(1.0, 2.0, 4), 0.5) \
			and m.effective_tamal_chance(1.0, 2.0, 5) == 0.0
	check(chance_ok, "S41: effective enemy tamal chance preserves base and luck scaling, halves at 4 and stops at 5")

	var counts := [[2,2,3,3,3,4,4,4,5], [2,2,3,3,3,3,3,3,4], [1,1,2,2,2,3,3,3,4],
		[1,1,2,2,2,2,2,2,3], [0,0,0,0,0,0,0,0,0], [0,0,0,0,0,0,0,0,0]]
	var counts_ok: bool = m.has_method("prop_count")
	if counts_ok:
		for level in counts.size():
			var actual := []
			for wave in range(1, 10):
				actual.append(m.prop_count(wave, Data.DANGER[level]["prop_mult"]))
			counts_ok = counts_ok and actual == counts[level] and m.prop_count(10, props[level]) == 0
		counts_ok = counts_ok and m.prop_count(1, 0.01) == 1
	check(counts_ok, "S41: all timed-round prop counts, round-half-up, positive minimum and zero boss props")

	m.prop_rng.seed = 274
	m.new_run("pastor")
	var pending: Array = m.run.get("prop_warnings", [])
	var timing_ok: bool = pending.size() == 2 and m.run["props"].is_empty()
	if timing_ok:
		timing_ok = pending[0]["start"] == 0.0 and pending[1]["start"] > 0.0 and pending[1]["start"] <= 1.5
		m.run["spawn_t"] = 20.0
		m.step(0.75, Vector2.ZERO)
		m.set_run_paused(true)
		m.step(2.0, Vector2.ZERO)
		timing_ok = timing_ok and m.run["spawn_clock"] == 0.75 and pending.size() == 2 and m.run["props"].is_empty()
		m.set_run_paused(false)
		m.step(0.249, Vector2.ZERO)
		timing_ok = timing_ok and m.run["props"].is_empty()
		m.step(0.001, Vector2.ZERO)
		timing_ok = timing_ok and m.run["props"].size() == 1 and pending.size() == 1
		m.set_run_paused(true)
		m.restart_from_pause()
		timing_ok = timing_ok and m.run["props"].is_empty() and m.run["prop_warnings"].size() == 2 \
			and not is_same(pending, m.run["prop_warnings"]) and m.run["spawn_clock"] == 0.0
	check(timing_ok, "S41: staggered prop warnings, 1 s before activation, pause freezes and restart replaces them")

	var loot_ok := true
	for kind in ["pinata", "basket"]:
		for level in [0, 4, 5]:
			m.new_run("pastor", "", level)
			var at := Data.ARENA_RECT.position + Vector2(200, 200)
			m.add_drop(at, {"tamal": true})
			var t: Dictionary = Data.PROPS[kind]
			var prop := {"type": kind, "t": t, "id": -1, "pos": at, "hp": t["hp"], "flash": 0.0}
			m.run["props"].append(prop)
			# A roll between half and full chance must drop a tamal only at Suave.
			for candidate in 100:
				m.tamal_rng.seed = candidate
				var roll: float = m.tamal_rng.randf()
				if roll >= t["tamal"] * 0.5 and roll < t["tamal"]:
					m.tamal_rng.seed = candidate
					break
			m.damage_prop(prop, t["hp"])
			loot_ok = loot_ok and m.tamal_count() == (2 if level == 0 else 1) \
				and m.run["drops"][0].has("tamal") and m.run["drops"][0]["pos"] == at
	check(loot_ok, "S41: prop loot respects halved and disabled tamal odds without removing an existing tamal")


func test_combat_broadphase(m) -> void:
	var path := "res://scripts/combat_grid.gd"
	if not ResourceLoader.exists(path):
		check(false, "combat grid returns the same ordered hits as brute force")
		return
	var grid = load(path).new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5617
	var matches := true
	for scene in 6:
		var targets: Array = []
		for i in 300:
			var at := Vector2(rng.randf_range(-600.0, 600.0), rng.randf_range(-400.0, 400.0))
			targets.append({"pos": at, "t": {"size": rng.randf_range(5.0, 70.0)}})
		# Exact inclusive boundary, negative cells, and a deliberately non-ID order.
		targets.push_front({"pos": Vector2(-96, 0), "t": {"size": 26.0}, "id": 400})
		targets.append({"pos": Vector2(-32, 0), "t": {"size": 26.0}, "id": 1})
		grid.rebuild(targets)
		for query in 60:
			var center := Vector2(-64, 0) if query == 0 else targets[rng.randi_range(0, 301)]["pos"] as Vector2
			var radius := 6.0 if query % 2 == 0 else rng.randf_range(40.0, 150.0)
			var expected: Array[int] = []
			var actual: Array[int] = []
			for i in targets.size():
				if center.distance_to(targets[i]["pos"]) <= radius + targets[i]["t"]["size"]:
					expected.append(i)
			for i in grid.query(center, radius):
				if center.distance_to(targets[i]["pos"]) <= radius + targets[i]["t"]["size"]:
					actual.append(i)
			matches = matches and expected == actual
	check(matches, "combat grid returns the same ordered hits as brute force")
	m.new_run("pastor", "pinas")
	var center: Vector2 = m.run["p"]["pos"]
	# Four overlapping targets plus distant padding cross the production grid threshold.
	# The padding can't be hit and must not change the order of affected targets.
	for i in 64:
		m.spawn_enemy("armored", "", center + Vector2(32.0 + i * 4.0, 0.0) if i < 4 else center + Vector2(380, 200))
	for i in 4:
		m.run["enemies"][i]["hp"] = 1000.0
	var original_run: Dictionary = m.run.duplicate(true)
	var aim: String = m.settings["aim_mode"]
	m.settings["aim_mode"] = "auto"
	var rounds: Array = []
	var loaded: int = m.music_loads
	var grounds: int = m.ground_cache.size()
	for crowd in [64, 4]:
		m.run = original_run.duplicate(true)
		m.run["enemies"].resize(crowd)
		m.combat_rng.seed = 319
		m.fire_weapons(0.02)
		for i in 3:
			m.run["bullets"].append(m.run["bullets"][0].duplicate(true))
		m.update_bullets(0.1)
		var hp: Array = []
		for i in 4:
			hp.append(m.run["enemies"][i]["hp"])
		rounds.append([hp, m.run["kills"], m.run["bullets"].size()])
	m.settings["aim_mode"] = aim
	check(rounds[0] == rounds[1] and rounds[0][2] == 0 and rounds[0][0][0] < original_run["enemies"][0]["hp"],
		"grid and small-crowd projectile paths agree on explosion hits, kills and removal")
	m.step(1.0 / 60.0, Vector2.ZERO)
	check(m.music_loads == loaded and m.ground_cache.size() == grounds, "explosive combat after wave setup doesn't load new music or ground")
	for i in 400:
		m.add_floater(Vector2.ZERO, "15")
		m.add_combat_fx({"kind": "puff", "pos": Vector2.ZERO, "r": 10.0, "life": 0.3, "max": 0.3})
		m.emit_hit_sparks(Vector2.ZERO, i)
	check(m.run["floaters"].size() == m.FLOATER_CAP and m.run["fx"].size() == m.FX_CAP
		and m.run["particles"].size() == m.effective_effects()["particles"], "combat feedback stays within its existing caps under a burst")


func test_boss_wave_warmup(m) -> void:
	m.set_mode("short")
	m.new_run("pastor", "pinas", 3)
	m.set_run_boss("mariachi")
	m.run["wave"] = 9
	var ground_state: int = m.ground_rng.state
	var music_state: int = m.music_rng.state
	m.finish_wave_rewards()
	check(m.state == "shop" and m.ground_rng.state == ground_state and m.music_rng.state == music_state,
		"preparing the boss wave neither advances round selection RNG nor skips the shop")
	var loaded: int = m.music_loads
	var grounds: int = m.ground_cache.size()
	var dims: int = m.ground_dims.size()
	m.start_wave()
	check(m.state == "wave" and m.run["wave"] == 10 and m.current_boss_id() == "mariachi"
		and m.music_loads == loaded and m.ground_cache.size() == grounds and m.ground_dims.size() == dims,
		"normal shop transition prepares Mariachi combat resources before starting the round")
	check(is_equal_approx(m.arena_ground_dim, m.ground_dim_for(m.arena_ground)),
		"precomputed ground luminance matches the uncached calculation")
	m.run["bonus"]["hp"] += 10000.0
	m.run["p"]["hp"] = m.max_hp()
	for i in 480:
		m.step(1.0 / 60.0, Vector2.ZERO)
	check(m.state == "wave" and m.music_loads == loaded and m.ground_cache.size() == grounds,
		"Mariachi combat steps perform no music or ground loads after pre-round preparation")
	var view := Rect2(10.0, 20.0, 300.0, 200.0)
	var margin := maxf(12.0, Data.SPIT_RADIUS * 2.4 + 12.0)
	var parity := true
	for offset in [-1.0, 0.0, 1.0]:
		for point in [Vector2(view.position.x - margin + offset, 30.0),
				Vector2(view.end.x + margin + offset, 30.0),
				Vector2(50.0, view.position.y - margin + offset),
				Vector2(50.0, view.end.y + margin + offset)]:
			parity = parity and m.enemy_bullet_visible(point, view) == view.grow(margin).has_point(point)
	check(parity, "cached hostile bullet art preserves legacy culling at all four viewport edges")


func test_victory_reward_flow(m) -> void:
	var mode := "short" if m.rounds_total == Data.MODES["short"] else "standard"
	for test in [["short", 10, true], ["standard", 10, false], ["standard", 20, true]]:
		var wave: int = test[1]
		var final: bool = test[2]
		m.set_mode(test[0])
		m.new_run("pastor")
		m.run["wave"] = wave - 1
		m.start_wave()
		m.gain_xp(Data.xp_to_next(m.run["level"], m.active_rounds_total()), false)
		var level: int = m.run["level"]
		var xp: float = m.run["xp"]
		var score: int = m.run["score"]
		var boss: Dictionary = m.run["spawn_warnings"].pop_front()["enemy"]
		m.run["enemies"].append(boss)
		var coins: int = boss["t"]["coin"]
		var boss_xp: float = boss["t"]["xp"]
		m.damage_enemy(boss, boss["hp"], Vector2.ZERO)
		m.step(0.06, Vector2.ZERO)
		var choice := m.ui.find_child("ChooseUpgrade0", true, false) as Button
		var rewards_ok: bool = m.run["kills"] == 1 and m.run["score"] == score + 500 + wave * 100 + (coins if final else 0) \
			and m.run["xp"] == xp + boss_xp and m.run["level"] == level
		if final:
			check(m.state == "over" and m.won and choice == null and m.run["pending_upgrades"].is_empty()
				and m.run["upgrade_offers"].is_empty() and m.run["upgrades"].is_empty() and m.run["coins_earned"] == coins and rewards_ok,
				"%s final boss skips pending upgrades and scores its rewards before victory" % test[0])
		else:
			check(m.state == "levelup" and not m.won and choice != null and m.run["coin_reserve"] == coins and rewards_ok,
				"standard midpoint boss keeps pending choices and normal rewards")
			if choice != null:
				choice.pressed.emit()
			check(m.state == "shop" and not m.won, "standard midpoint choice proceeds to the shop")
	m.set_mode(mode)


func _initialize() -> void:
	seed(2389)
	var m = load("res://main.tscn").instantiate()
	m.save_best = false
	m.stats.path = ""
	m.bindings.path = ""
	root.add_child(m)
	await process_frame
	if m.has_method("spawn_props"):
		m.prop_rng.seed = 2389
	check(Data.CHARACTERS.size() == 5, "5 characters")
	check(Data.WEAPONS.size() == 40, "40 weapons")
	test_frontend(m)
	check(m.state == "menu", "intro continues to the menu")
	check(["music_lobby", "music_select", "music_select_mode", "music_select_character", "music_select_weapon",
		"music", "music_boss", "music_boss_carnicero", "music_boss_mariachi", "music_boss_luchador",
		"jingle_defeat", "jingle_victory", "music_intro"].all(func(stem): return m.music_catalog.has(stem)), "music catalog scans all thirteen supported stems")
	check(m.ground_variants.size() == 4 and m.ground_cache.is_empty(), "4 ground variants are listed and none load before a round")
	test_display_geometry(m)
	await test_menu_skin(m)
	await test_menu_rotation()
	test_hero_cards(m)
	m.show_menu()
	test_polish(m)
	test_textured_hud(m)
	await test_textured_shop(m)
	test_follow_density(m)
	test_entity_contact(m)
	await test_media(m)
	await test_a2_options(m)
	await test_binding_table_fit(m)
	test_a2_music(m)
	await test_screen_audio(m)
	test_director_balance(m)
	await test_bosses(m)
	test_normal_variants(m)
	test_t26(m)
	test_combat_broadphase(m)
	test_boss_wave_warmup(m)
	test_victory_reward_flow(m)
	m.show_menu()
	var lobby_tracks: Array = m.music_catalog["music_lobby"]
	check(m.state == "menu" and m.desired_music_stem() == "music_lobby" and m.music_player != null
		and (m.music_player.stream == null and m.music_path.is_empty() if lobby_tracks.is_empty()
			else m.music_player.stream != null and m.music_path in lobby_tracks),
		"lobby music player uses a discovered lobby track or stays silent when none exists")
	seed(2389)
	var selection_dir := make_temp_dir("picante")
	var original_settings_path: String = m.settings_path
	m.settings_path = selection_dir.path_join("settings.cfg")
	test_picante_emblems()
	test_selection_audio(m)
	test_selection(m)
	await test_s34_ribbons(m)
	await test_s34_weapon_icons(m)
	test_s34_escape(m)
	await test_picante_selection(m)
	await test_selection_skin(m)
	check(remove_temp_dir(selection_dir), "temporary Picante settings cleaned up")
	m.settings_path = original_settings_path
	var supports_danger: bool = m.get_method_list().any(func(method): return method["name"] == "new_run" and method["args"].size() == 3)
	check(supports_danger, "new_run accepts a starter and danger")
	if supports_danger:
		test_danger(m)
		test_picante_rules(m)
	seed(2389)
	m.shop_rng.seed = 2389
	m.combat_rng.seed = 2389
	await process_frame
	check(m.SFX_NAMES.all(func(cue): return m.sfx.has(cue)) and m.sfx.get("spit") == m.sfx.get("throw_light"),
		"all %d sound effects loaded; acid shares the throw stream" % m.SFX_NAMES.size())
	check(Data.CHARACTERS[0]["name"] == "Taco al Pastor", "first character is Taco al Pastor")

	# every character: start run, play through all 10 waves with an invulnerable player
	for c in Data.CHARACTERS:
		m.new_run(c["id"])
		check(m.state == "wave" and m.run["wave"] == 1, c["id"] + ": run starts in wave 1")
		var ids: Array = c.get("weapons", [])
		var melee := 0
		var ranged := 0
		var valid := {}
		for id in ids:
			var w: Dictionary = Data.WEAPONS.get(id, {})
			if w.get("owner") != c["id"] or w.get("id") != id:
				continue
			valid[id] = true
			if w.get("type") == "melee": melee += 1
			if w.get("type") == "ranged": ranged += 1
		check(ids.size() == 8 and valid.size() == 8 and melee == 4 and ranged == 4, c["id"] + ": owns 4 melee + 4 ranged")
		for id in ids:
			var icon := load("res://assets/icons/weapons/%s.png" % id) as Texture2D if ResourceLoader.exists("res://assets/icons/weapons/%s.png" % id) else null
			check(icon != null and icon.get_size() == Vector2(96, 96), "%s: imported 96x96 weapon icon" % id)
		var slots: Array = m.run["weapons"]
		if c["id"] == "elote":
			check(ids.slice(0, 4) == ["maza_espinosa", "dagas_mazorca", "hoz_maiz", "garrote_mazorca"], "Elote melee matches the sheet order")
			check(slots.size() == 1 and slots[0]["id"] == "dagas_mazorca", "Elote starts with Dagas de Mazorca")
		check(slots.size() == 1 and slots[0]["id"] == c["weapon"] and valid.has(c["weapon"])
			and Data.WEAPONS[c["weapon"]]["type"] == "melee", c["id"] + ": fixed melee starter")
		var only_owned := true
		var weapon_offers := 0
		var item_offers := 0
		for i in 80:
			m.roll_offers()
			var seen := {}
			for o in m.run["offers"]:
				var id: String = o["ref"]["id"]
				only_owned = only_owned and not seen.has(id)
				seen[id] = true
				if o["kind"] == "weapon":
					weapon_offers += 1
					only_owned = only_owned and valid.has(o["ref"]["id"])
				else:
					item_offers += 1
					only_owned = only_owned and Data.ITEMS.has(o["ref"])
		check(only_owned and weapon_offers > 0 and item_offers > 0, c["id"] + ": 80 rolls contain only distinct offers of its weapons and existing items")
		while m.state != "over":
			while m.state == "levelup":
				m.choose_upgrade(0)
			if m.state == "shop":
				check(m.run["offers"].size() == 4, "shop has 4 offers (wave %d)" % m.run["wave"])
				m.run["coins"] += 500
				m.buy(0)
				m.reroll()
				m.start_wave()
			m.run["p"]["hp"] = 9999.0
			var t := 0.0
			while m.state == "wave" and t < 100.0:
				m.run["p"]["hp"] = 9999.0  # regen clamps hp to max, so refill every step
				m.step(0.05, Vector2(cos(t), sin(t)))
				t += 0.05
				if m.run["wave"] == Data.WAVES and t >= 40.0:
					for boss in m.run["enemies"]:
						if boss.has("ai"):
							boss["hp"] = 0.0  # the untimed boss round ends only when the boss dies
		check(m.won and m.run["wave"] == Data.WAVES, c["id"] + ": wins after wave 10")
		check(m.run["kills"] > 0 and m.run["score"] > 0, c["id"] + ": kills=%d score=%d" % [m.run["kills"], m.run["score"]])

	# every weapon can be equipped and used
	for k in Data.WEAPONS:
		m.new_run(Data.WEAPONS[k].get("owner", "pastor"))
		m.run["weapons"] = [{"id": k, "t": 0.0}]
		m.run["p"]["hp"] = 9999.0
		for i in 400:
			m.run["p"]["hp"] = 9999.0
			m.step(0.05, Vector2.ZERO)
			if m.state != "wave": break
		check(m.run["kills"] > 0, "weapon %s kills enemies (%d)" % [k, m.run["kills"]])

	test_effects(m)
	await test_arena_and_rounds(m)
	test_weapon_visuals(m)
	test_weapon_animation_rules(m)

	# defeat condition
	m.new_run("pastor")
	m.run["p"]["hp"] = 1.0
	m.run["weapons"] = []
	for i in 600:
		m.step(0.05, Vector2.ZERO)
		if m.state != "wave": break
	check(m.state == "over" and not m.won, "player dies -> game over (defeat)")

	test_market(m)
	test_weapon_tiers(m)
	test_leveling(m)
	await test_levelup_cards(m)
	await test_art_rules(m)
	test_level_balance(m)
	# shop rules
	m.new_run("pastor")
	m.end_wave()
	check(m.state == "shop", "wave end opens shop")
	m.run["coins"] = 0
	check(not m.buy(0), "cannot buy without money")
	m.run["coins"] = 1000
	m.run["offers"][0] = {"kind": "item", "ref": Data.ITEMS[0], "price": 10, "sold": false}
	var hp0: float = m.max_hp()
	check(m.buy(0) and m.max_hp() == hp0 + 15.0 and m.run["coins"] == 990, "buying Aguacate: +15 max hp, pays price")
	check(not m.buy(0), "cannot buy a sold offer")
	var weapon: Dictionary = Data.WEAPONS[m.run["ch"]["weapon"]]
	for i in range(1, Data.MAX_WEAPONS):
		m.run["offers"][0] = {"kind": "weapon", "ref": weapon, "price": 10, "sold": false}
		check(m.buy(0), "weapon purchase succeeds below cap (%d)" % i)
	var coins: int = m.run["coins"]
	var other: Dictionary = Data.WEAPONS[m.run["ch"]["weapons"][1]]
	m.run["offers"][0] = {"kind": "weapon", "ref": other, "price": 10, "sold": false}
	check(not m.buy(0) and m.run["weapons"].size() == 6 and m.run["coins"] == coins
		and not m.run["offers"][0]["sold"] and m.run["msg"] == "Ya tienes 6 armas.", "unmatched seventh weapon rejected without paying")
	m.run["offers"][0] = {"kind": "weapon", "ref": weapon, "price": 10, "sold": false}
	check(m.buy(0) and m.run["weapons"].size() == 6 and m.run["weapons"][0].get("tier") == 2
		and m.run["coins"] == coins - 10 and m.run["offers"][0]["sold"], "matching seventh weapon auto-combines and charges once")
	m.show_shop()
	await process_frame
	var next := m.ui.find_child("NextWave", true, false) as Button
	if next != null:
		next.pressed.emit()
	check(next != null and m.state == "wave" and m.run["wave"] == 2, "shop button starts the next wave")
	await test_screen_layouts(m)
	await test_market_screens(m)
	test_coin_reserve(m)
	test_timed_enemy_cap(m)
	await test_t24(m)
	test_props(m)
	test_pineapple_explosion(m)
	await test_weapon_classes(m)
	await test_hud_screen_positions(m)
	await test_text_overflow(m)
	await test_results(m)
	m.music_player.stop()
	m.music_fade_player.stop()
	for player in m.sfx_pool:
		player.stop()
	await process_frame
	await test_card_scroll_titles(m)
	test_s41(m)
	await test_t28(m)
	test_boss_variety()
	test_weapon_audio(m)
	test_playtest_combat(m)
	test_reference_roles(m)
	test_flee_steering(m)
	await test_round_playtest(m)
	# Reseeds the global RNG per trial, so it runs last.
	test_spitter_engagement(m)
	m.queue_free()
	await process_frame
	await process_frame
	print("CHECKS: %d passed, %d failed" % [checks - fails, fails])
	print("RESULT: %d failures" % fails)
	quit.call_deferred(fails)

# Real spawn band, real AI: one spitter at a time with an invulnerable observer.
func spitter_trial(m, spawn_at := Vector2.INF, horizon := 12.0) -> Dictionary:
	m.spawn_enemy("spitter", "", spawn_at)
	var e: Dictionary = m.run["enemies"].back()
	var t: Dictionary = e["t"]
	var out := {"first_shot": INF, "shots": [], "beyond": 0, "offscreen": 0, "damage": 0.0}
	var time := 0.0
	var previous := 0.0
	var screen := Rect2(Vector2.ZERO, Vector2(Data.W, Data.H))
	while time < horizon and m.state == "wave":
		m.run["p"]["inv"] = 999.0
		var bullets: int = m.run["enemy_bullets"].size()
		m.step(0.01, Vector2.ZERO)
		time += 0.01
		var windup: float = e.get("spit_windup", 0.0)
		var distance: float = e["pos"].distance_to(m.run["p"]["pos"])
		if previous <= 0.0 and windup > 0.0 and distance > t["shot_range"] + 0.5:
			out["beyond"] += 1
		if previous > 0.0 and windup <= 0.0:
			out["shots"].append(time)
			if m.run["enemy_bullets"].size() > bullets:
				out["damage"] += m.run["enemy_bullets"].back()["dmg"]
			if not screen.has_point(m.world_transform() * e["pos"]):
				out["offscreen"] += 1
			if out["first_shot"] == INF:
				out["first_shot"] = time
		previous = windup
	out["dmg"] = e["dmg"]
	m.run["enemies"].clear()
	m.run["enemy_bullets"].clear()
	return out


func spitter_arena(m, danger := 0) -> void:
	setup_normal_enemies(m, 4, danger)
	m.run["props"].clear()
	m.run["enemies"].clear()
	m.run["spawn_warnings"].clear()
	m.run["time_left"] = 999.0


func test_spitter_engagement(m) -> void:
	var t: Dictionary = Data.ENEMIES["spitter"]
	var half := Vector2(Data.W, Data.H) * 0.5 / Data.CAMERA_ZOOM
	check(t["shot_range"] >= 380.0 and t["shot_range"] <= 480.0 and t["shot_range"] + Data.SPIT_RADIUS < minf(half.x, half.y)
		and t["shot_near"] < t["shot_range"], "spitter engages at 380-480 px, inside the %s camera half-extent" % half)
	check(is_equal_approx(Data.SPIT_WINDUP, 0.45) and is_equal_approx(Data.SPIT_FIRST_SHOT, 0.9),
		"spitter telegraph lasts 0.45 s and the first glob comes 0.9 s after entering range")
	var previous_view: String = m.settings["view"]
	m.settings["view"] = "follow"
	var waits := 0.0
	var worst := 0.0
	var beyond := 0
	var offscreen := 0
	var trials := 12
	for i in trials:
		seed(7000 + i)
		spitter_arena(m)
		m.run["p"]["pos"] = Data.ARENA_RECT.get_center()
		var r := spitter_trial(m)
		waits += r["first_shot"]
		worst = maxf(worst, r["first_shot"])
		beyond += r["beyond"]
		offscreen += r["offscreen"]
	check(waits / trials <= 3.5 and worst < 7.0,
		"Suave spitter fires %.2f s after a normal spawn on average (worst %.2f s) at a standing player" % [waits / trials, worst])
	for corner in [Vector2(80, 80), Vector2(1920, 1420), Vector2(1000, 60)]:
		seed(7100)
		spitter_arena(m)
		m.run["p"]["pos"] = corner
		var r := spitter_trial(m, Vector2.INF, 8.0)
		beyond += r["beyond"]
		offscreen += r["offscreen"]
	check(beyond == 0 and offscreen == 0,
		"spitter never starts an attack beyond its range or from off screen (%d, %d)" % [beyond, offscreen])
	for danger in Data.DANGER.size():
		spitter_arena(m, danger)
		var pp: Vector2 = m.run["p"]["pos"]
		# Starts 0.5 s of wave-4 walking (104 px/s) outside the range.
		var r := spitter_trial(m, pp + Vector2(450.0 + 104.0 * 0.5, 0), 26.0)
		var shots: Array = r["shots"]
		# Previous tuning: the same hit every 2.4 s minus 0.1 s per Picante.
		var old_dps: float = r["dmg"] * 1.5 / (2.4 - 0.1 * danger)
		var dps: float = r["damage"] * (shots.size() - 1) / shots.size() / (shots.back() - shots.front()) if shots.size() > 2 else 0.0
		var delay: float = shots[0] - 0.5 if not shots.is_empty() else INF
		check(shots.size() > 2 and absf(delay - 0.9) <= 0.02 and absf(dps / old_dps - 1.0) <= 0.10,
			"Picante %d spitter: first glob %.2f s after entering range, steady %.2f DPS vs %.2f before" % [danger, delay, dps, old_dps])
	m.settings["view"] = previous_view


func test_round_playtest(m) -> void:
	m.new_run("pastor")
	m.run["wave"] = 7
	var center: Vector2 = m.run["p"]["pos"]
	var ground: Array = m.run["drops"]
	for i in 240:
		m.add_drop(center + Vector2((i % 20 - 10) * 64, (i / 20.0 - 6) * 64), {"v": 3, "xp": 2})
	var dense_count := ground.size()
	var conserved := true
	for batch in [240, 4240]:
		if batch > 240:
			for i in 4000:
				m.add_drop(center + Vector2(250, 250), {"v": 3, "xp": 2})
		var coins := 0
		var xp := 0
		for drop in ground:
			coins += int(drop["v"])
			xp += int(drop["xp"])
		conserved = conserved and ground.size() <= 80 and coins == batch * 3 and xp == batch * 2
	print("ROUND 7 DROPS: 240 spawn events -> %d; 4240 spawn events -> %d" % [dense_count, ground.size()])
	check(conserved, "dense round 7 and 4240 spawn stress conserve coin/XP and bound draw/update visits")
	for tick in 120:
		m.update_drops(1.0 / 60.0, Data.ARENA_RECT.position)
	m.queue_redraw()
	await process_frame
	await process_frame
	check(ground.size() <= 80, "4240-spawn stress stays bounded after 120 pickup updates and a redraw")

	m.new_run("pastor")
	center = m.run["p"]["pos"]
	m.run["weapons"].clear()
	var radius := Callable(m, "pickup_radius")
	var math_ok := radius.is_valid()
	if math_ok:
		for bonus in [0.0, 0.18, 1.0]:
			m.run["bonus"]["pickup"] = bonus
			math_ok = math_ok and is_equal_approx(radius.call(), 96.0 * (1.0 + bonus))
	check(math_ok, "pickup radius is 96 px scaled by the effective pickup stat")
	m.run["bonus"]["pickup"] = 0.0
	m.add_drop(center + Vector2(103, 0), {"v": 1, "xp": 0})
	var purse: int = m.run["coins"]
	for i in 40:
		m.step(0.01, Vector2.ZERO)
	var outside: bool = m.run["coins"] == purse and m.run["drops"][0]["pos"] == center + Vector2(103, 0)
	m.apply_stat_mods({"pickup": 0.18})
	m.step(0.01, Vector2.ZERO)
	var flying: bool = m.run["coins"] == purse and not m.run["drops"].is_empty() and m.run["drops"][0]["pos"].x < center.x + 103
	for i in 39:
		m.step(0.01, Vector2.ZERO)
	m.stats_tab = 1
	m.set_run_paused(true)
	var radius_label := m.ui.find_child("StatValue_pickup", true, false) as Label
	check(outside and flying and m.run["coins"] == purse + 1 and m.run["drops"].is_empty()
		and radius_label != null and radius_label.text == "113 px", "Nopal's pickup bonus attracts and collects farther away; pause reports pixels")

	m.new_run("pastor")
	m.run["wave"] = 7
	m.run["coins"] = 100
	m.run["pending_upgrades"] = [5, 6]
	m.open_upgrade_choice()
	var key := InputEventKey.new()
	key.keycode = KEY_R
	key.pressed = true
	m._input(key)
	var upgrade_ok: bool = m.run["coins"] == 100
	for price in [3, 4, 5]:
		var repeat := m.ui.find_child("RepeatUpgrade", true, false) as Button
		upgrade_ok = upgrade_ok and repeat.text == "REPETIR - %d" % price and m.reroll_upgrade()
	check(upgrade_ok and m.run["coins"] == 88, "level-up costs 3/4/5 and R does nothing there")
	m.choose_upgrade(0)
	check(m.upgrade_reroll_cost() == 3, "each queued level-up resets the reroll cost")
	m.choose_upgrade(0)
	var locked: Dictionary = m.run["offers"][0].duplicate(true)
	m.ui.find_child("Lock0", true, false).pressed.emit()
	m._input(key)
	var repeat := m.ui.find_child("Reroll", true, false) as Button
	var accepted: bool = m.run["coins"] == 85 and repeat.text == "REPETIR (R) - 4" and m.run["offers"][0]["ref"] == locked["ref"]
	repeat.pressed.emit()
	check(accepted and m.run["coins"] == 81 and m.reroll_cost() == 5, "R and click share shop pricing and preserve locked offers")
	var offers: Array = m.run["offers"].duplicate(true)
	var stats_before: Dictionary = m.stats.snapshot()
	m.run["coins"] = 0
	m._input(key)
	check(m.run["coins"] == 0 and m.run["offers"] == offers and m.reroll_cost() == 5 and m.stats.snapshot() == stats_before
		and m.run["msg"] == "No te alcanza para repetir.", "unaffordable R preserves shop state and reports the error")
	m.start_wave()
	stats_before = m.stats.snapshot()
	m._input(key)
	check(m.run["coins"] == 0 and m.run["offers"] == offers and m.stats.snapshot() == stats_before, "R does not reroll in combat")
	m.end_wave()
	check(m.reroll_cost() == 3, "next shop resets the cost regardless of the wave")
	m.show_options()
	m.select_options_tab("controls")
	var cap := m.ui.find_child("Key_reroll", true, false) as Button
	var bindings_ok := cap != null and cap.accessibility_name == "REPETIR TIENDA" and cap.text == "R"
	if bindings_ok:
		m.bindings.set_key(&"reroll", KEY_W)
		bindings_ok = InputMap.action_has_event(&"move_up", key)
		m.ui.find_child("ResetBindings", true, false).pressed.emit()
		bindings_ok = bindings_ok and cap.text == "R" and InputMap.action_has_event(&"reroll", key)
	check(bindings_ok, "Controls exposes reroll with swap and reset defaults")

	for pair in [[Callable(Data, "upgrade_tier_odds"), Callable(Data, "upgrade_tier")],
			[Callable(Data, "weapon_tier_odds"), Callable(Data, "weapon_tier")]]:
		var odds: Callable = pair[0]
		var roll: Callable = pair[1]
		var valid := true
		var last := [1.0, 0.0, 0.0, 0.0]
		for wave in range(1, 11):
			var table: Array = odds.call(wave, 0.0)
			valid = valid and is_equal_approx(table.reduce(func(a, b): return a + b, 0.0), 1.0)
			for tier in range(1, 4):
				var tail := func(p: Array): return p.slice(tier).reduce(func(a, b): return a + b, 0.0)
				valid = valid and table[tier] >= 0.0 and tail.call(table) + 0.00001 >= tail.call(last)
			last = table
			if wave in [5, 10]:
				var counts := [0, 0, 0, 0]
				var rng := RandomNumberGenerator.new()
				rng.seed = 410 + wave
				for i in 20000:
					counts[roll.call(wave, 0.0, rng.randf()) - 1] += 1
				for tier in 4:
					valid = valid and absf(counts[tier] / 20000.0 - table[tier]) < 0.012
				valid = valid and table[2] <= (0.03 if wave == 5 else 0.08) and table[3] <= (0.001 if wave == 5 else 0.02)
		check(valid, "%s: restrained cumulative rarity odds match 20000 seeded rolls at rounds 5 and 10" % odds.get_method())

	var original := root.size
	var titles := ["El Taco", "El Burrito", "El Churro", "El Elote", "La Quesadilla"]
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = target
		m.show_character_select()
		await audit_text(m, "playtest character selection")
		var grid := m.ui.find_child("CharacterGrid", true, false) as Control
		var fits := true
		for i in titles.size():
			var title := grid.get_child(i).get_node("Face/HeroTitle") as Label
			fits = fits and title.text == titles[i] and title.has_node("CurvedTitle")
		check(fits, "selector cards keep their exact mixed-case captions and curved titles at %s" % target)
	root.size = original


func test_boss_variety() -> void:
	var dir := make_temp_dir("boss-variety")
	var path := dir.path_join("stats.json")
	var zero := {"boss": 0, "mariachi": 0, "luchador": 0}
	var faced := {"boss": 3, "mariachi": 0, "luchador": 2}
	var legacy := {"kills_total": 4, "kills_by_enemy": {"zombie": 4}}
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	var m = load("res://main.tscn").instantiate()
	m.save_best = false
	m.bindings.path = ""
	m.stats.path = path
	root.add_child(m)
	var s: Dictionary = m.stats.snapshot()
	check(s.kills_total == 4 and s.kills_by_enemy.zombie == 4 and s.get("bosses_faced", {}) == zero,
		"boss variety: legacy stats keep existing counters and initialize all faced counts to zero")
	var rng := RandomNumberGenerator.new()
	rng.seed = 55
	var picks: Array = m.pick_bosses(6, rng)
	rng.seed = 55
	check(picks == m.pick_bosses(6, rng), "boss variety: injected RNG repeats tie draws from the same seed")
	var bosses := Data.BOSSES.keys()
	bosses.sort()
	var distinct_batches := true
	for batch in [picks.slice(0, 3), picks.slice(3, 6)]:
		batch.sort()
		distinct_batches = distinct_batches and batch == bosses
	var first_picks := {}
	for i in 30:
		first_picks[m.pick_bosses(1, rng)[0]] = true
	seed(25)
	var previous: String = Data.BOSSES.keys().pick_random()
	seed(25)
	check(first_picks.size() == bosses.size() and m.pick_bosses(1) == [previous]
		and distinct_batches and m.pick_bosses(0, rng).is_empty(),
		"boss variety: ties admit all bosses and preserve the seeded global draw and distinct batches")
	m.set_mode("short")
	m.new_run("pastor")
	m.new_run("pastor")
	check(m.stats.snapshot().get("bosses_faced", {}) == zero,
		"boss variety: starting and abandoning runs before round ten leave faced counts unchanged")
	var seen := zero.duplicate()
	for i in 9:
		m.new_run("pastor")
		m.run["wave"] = 9
		m.start_wave()
		var id: String = m.run["spawn_warnings"][0]["enemy"]["boss_id"]
		seen[id] += 1
	var balanced := {"boss": 3, "mariachi": 3, "luchador": 3}
	check(seen == balanced and m.stats.snapshot().get("bosses_faced", {}) == balanced,
		"boss variety: nine short runs encounter each boss exactly three times")
	m.stats.load_file()
	check(m.stats.snapshot().get("bosses_faced", {}) == balanced,
		"boss variety: faced counts survive reload before a boss is defeated")
	file = FileAccess.open(path, FileAccess.WRITE)
	legacy["bosses_faced"] = faced
	file.store_string(JSON.stringify(legacy))
	file.close()
	m.stats.load_file()
	check(m.pick_bosses(1, rng) == ["mariachi"], "boss variety: a single pick prioritizes the least-faced boss")
	m.set_mode("standard")
	m.new_run("pastor")
	check([m.run["boss"], m.run["final_boss"]] == ["mariachi", "luchador"],
		"boss variety: standard assigns the two least-faced bosses in order without duplicates")
	m.run["wave"] = 9
	m.start_wave()
	check(m.stats.snapshot().get("bosses_faced", {}) == {"boss": 3, "mariachi": 1, "luchador": 2},
		"boss variety: the standard midpoint counts only its own boss")
	m.run["wave"] = 19
	m.start_wave()
	check(m.stats.snapshot().get("bosses_faced", {}) == {"boss": 3, "mariachi": 1, "luchador": 3},
		"boss variety: the standard final counts its own boss when it starts")
	root.remove_child(m)
	m.queue_free()
	check(remove_temp_dir(dir), "boss variety: temporary stats cleaned up")


func test_t28(m) -> void:
	m.new_run("pastor")
	m.run["wave"] = 9
	m.start_wave()
	m.spawn_enemy("zombie")
	check(is_equal_approx(m.run["enemies"].back()["hp"], 100.608) and is_inf(m.run["time_left"]),
		"T28: default round ten uses late zombie HP and stays untimed")
	if not m.has_method("set_mode"):
		check(false, "T28: standard schedules distinct untimed bosses, midpoint escorts and final-only victory")
	else:
		m.set_mode("standard")
		m.new_run("pastor", "", 4)
		m.run["wave"] = 9
		m.start_wave()
		var first: Dictionary = m.run["spawn_warnings"][0]["enemy"]
		check(m.run["spawn_warnings"].size() == 7 + Data.DANGER[4].mid_boss_escorts,
			"T28: Picante 4 midpoint boss gets the configured extra escorts")
		m.check_wave_end()
		check(is_inf(m.run["time_left"]) and m.state == "wave", "T28: midpoint stays active while its boss is pending")
		defeat_t28_boss(m, first)
		check(m.state == "shop" and not m.won, "T28: defeating the midpoint boss does not win the run")
		m.start_wave()
		check(m.run["time_left"] == 60.0, "T28: round eleven is timed")
		m.run["wave"] = 19
		m.start_wave()
		var final: Dictionary = m.run["spawn_warnings"][0]["enemy"]
		var hp: float = m.run["spawn_params"]["hp"]
		var rail: Rect2 = m.hud_bounds(&"rail", Vector2(1920, 1080))
		check(is_inf(m.run["time_left"]) and first["boss_id"] != final["boss_id"]
			and m.run["spawn_warnings"].size() == 7, "T28: round twenty has a distinct untimed boss without extra escorts")
		check(is_equal_approx(hp, 9.184), "T28: round twenty preserves the stretched curve and applies late scaling")
		m.audit_hud_text = true
		await process_frame
		await process_frame
		check(rail.end.y <= Data.H and m.hud_text_count > 0 and m.hud_text_overflows.is_empty(),
			"T28: standard HUD rail fits at the screen edge and passes the text audit")
		m.audit_hud_text = false
		defeat_t28_boss(m, final)
		check(m.state == "over" and m.won, "T28: defeating the final boss wins standard mode")
		m.new_run("pastor", "", 5)
		m.run["wave"] = 9
		m.start_wave()
		check(m.run["spawn_warnings"].size() == 7 + Data.DANGER[5].mid_boss_escorts,
			"T28: Picante 5 midpoint boss gets the configured extra escorts")
		m.set_mode("short")
	var dir := make_temp_dir("t28")
	if not "stats" in m:
		check(false, "T28: stats track combat, economy, round outcomes and reload exact values")
	else:
		m.stats.path = dir.path_join("stats.json")
		m.stats.load_file()
		check(m.stats.snapshot().kills_total == 0 and m.stats.snapshot().rounds_played == 0,
			"T28: missing stats starts at defaults")
		m.new_run("pastor")
		m.step(0.1, Vector2.RIGHT)
		m.spawn_enemy("zombie")
		var zombie: Dictionary = m.run["enemies"].back()
		m.damage_enemy(zombie, 1000.0, Vector2.ZERO)
		m.damage_enemy(zombie, 1000.0, Vector2.ZERO)
		m.credit_coins(10)
		m.end_wave()
		m.stats.load_file()
		check(m.stats.snapshot().rounds_won == 1 and m.stats.snapshot().best_score == 110,
			"T28: a completed round saves before the next round starts")
		var shop_cost: int = m.reroll_cost()
		var shop_ok: bool = m.reroll()
		var wallet: int = m.run["coins"]
		m.run["coins"] = 0
		var before_rejection: Dictionary = m.stats.snapshot()
		check(not m.reroll() and m.run["coins"] == 0 and m.stats.snapshot() == before_rejection,
			"T28: a rejected shop reroll leaves the wallet and stats unchanged")
		m.run["coins"] = wallet
		m.gain_xp(100.0, false)
		m.open_upgrade_choice()
		var upgrade_cost: int = m.upgrade_reroll_cost()
		var upgrade_ok: bool = m.reroll_upgrade()
		m.start_wave()
		m.end_run(false)
		m.stats.load_file()
		var s: Dictionary = m.stats.snapshot()
		check(shop_ok and upgrade_ok and s.kills_total == 1 and s.kills_by_enemy.size() == Data.ENEMIES.size() + Data.BOSSES.size()
			and s.kills_by_enemy.zombie == 1 and is_equal_approx(s.damage_dealt, 12.0)
			and is_equal_approx(s.time_played_s, 0.1) and is_equal_approx(s.longest_survived_s, 0.1)
			and is_equal_approx(s.distance_walked, Data.BASE_SPEED * 0.1) and s.rounds_played == 2
			and s.rounds_won == 1 and s.rounds_lost == 1 and s.coins_earned == 10
			and s.coins_spent == shop_cost + upgrade_cost and s.shop_rerolls == 1 and s.upgrade_rerolls == 1
			and s.best_score == 110, "T28: stats track combat, economy, round outcomes and reload exact values")
		var file := FileAccess.open(m.stats.path, FileAccess.WRITE)
		file.store_string("{")
		file.close()
		m.stats.load_file()
		check(m.stats.snapshot().kills_total == 0, "T28: corrupt stats reset to defaults")
		var departing = load("res://main.tscn").instantiate()
		departing.save_best = false
		departing.bindings.path = ""
		departing.stats.path = m.stats.path
		root.add_child(departing)
		departing.new_run("pastor")
		departing.credit_coins(7)
		root.remove_child(departing)
		departing.queue_free()
		m.stats.load_file()
		check(m.stats.snapshot().coins_earned == 7 and m.stats.snapshot().rounds_played == 1,
			"T28: exiting saves an unfinished round's counters")
		m.stats.path = ""
	if not "bindings" in m:
		check(false, "T28: default input, rebind, swap, reload and reset")
	else:
		m.bindings.path = dir.path_join("bindings.json")
		m.bindings.reset_defaults()
		var key := InputEventKey.new()
		key.keycode = KEY_W
		var defaults := InputMap.event_is_action(key, &"move_up")
		key.keycode = KEY_UP
		defaults = defaults and InputMap.event_is_action(key, &"move_up")
		m.new_run("pastor")
		check(t28_key_motion(m, KEY_W).is_equal_approx(Vector2.UP * Data.BASE_SPEED * 0.1)
			and t28_key_motion(m, KEY_UP).is_equal_approx(Vector2.UP * Data.BASE_SPEED * 0.1),
			"T28 preserve: WASD and arrow bindings move at the old speed")
		var pause_event := InputEventKey.new()
		pause_event.keycode = KEY_P
		pause_event.pressed = true
		m._unhandled_input(pause_event)
		var paused_with_p: bool = m.paused
		pause_event.keycode = KEY_ESCAPE
		m._unhandled_input(pause_event)
		check(paused_with_p and not m.paused, "T28 preserve: P pauses and Esc resumes during combat")
		m.bindings.set_key(&"move_up", KEY_J)
		check(t28_key_motion(m, KEY_J).is_equal_approx(Vector2.UP * Data.BASE_SPEED * 0.1)
			and t28_key_motion(m, KEY_W).is_zero_approx(), "T28: rebinding changes movement and releases the old key")
		m.bindings.reset_defaults()
		m.bindings.set_key(&"move_up", KEY_D)
		key.keycode = KEY_D
		check(InputMap.event_is_action(key, &"move_up") and not InputMap.event_is_action(key, &"move_right"),
			"T28: conflicting assignments move the key between actions")
		m.bindings.reset_defaults()
		m.bindings.set_key(&"move_up", KEY_D)
		m.bindings = m.Bindings.new()
		m.bindings.path = dir.path_join("bindings.json")
		m.bindings.load_file()
		key.keycode = KEY_D
		var swapped := InputMap.event_is_action(key, &"move_up") and not InputMap.event_is_action(key, &"move_right")
		key.keycode = KEY_W
		swapped = swapped and InputMap.event_is_action(key, &"move_right")
		check(swapped, "T28: both swapped slots are restored from disk")
		m.bindings.reset_defaults()
		m.bindings.load_file()
		check(defaults and InputMap.event_is_action(key, &"move_up") and not InputMap.event_is_action(key, &"move_right"),
			"T28: reset restores default actions")
		m.bindings.path = ""
	check(remove_temp_dir(dir), "T28: temporary data cleaned up")


func defeat_t28_boss(m, boss: Dictionary) -> void:
	m.damage_enemy(boss, boss["hp"], Vector2.ZERO)
	# Flush the pending boss warning so the live-boss check can see its defeat.
	m.run["spawn_clock"] = Data.ARENA_SPAWN_WARNING
	m.activate_spawn_warnings()
	m.step(0.06, Vector2.ZERO)
	while m.state == "levelup":
		m.choose_upgrade(0)


func t28_key_motion(m, keycode: int) -> Vector2:
	var before: Vector2 = m.run["p"]["pos"]
	var key := InputEventKey.new()
	key.keycode = keycode
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	m.update(0.1)
	var release := InputEventKey.new()
	release.keycode = keycode
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	return m.run["p"]["pos"] - before


func test_weapon_classes(m) -> void:
	var data_script: Script = Data
	var classes: Dictionary = data_script.get_script_constant_map().get("WEAPON_CLASSES", {})
	var expected := {
		"utensilios": ["Utensilios", "melee_dmg", {2: 0.06, 4: 0.12, 6: 0.20}],
		"picantes": ["Picantes", "crit", {2: 0.04, 4: 0.08, 6: 0.12}],
		"callejeras": ["Callejeras", "ranged_dmg", {2: 0.06, 4: 0.12, 6: 0.20}],
		"pesadas": ["Pesadas", "armor", {2: 2.0, 4: 4.0, 6: 7.0}],
		"curativas": ["Curativas", "regen", {2: 1.0, 4: 2.0, 6: 3.0}],
		"veloces": ["Veloces", "atk_speed", {2: 0.05, 4: 0.10, 6: 0.16}],
	}
	var metadata_ok := classes.size() == expected.size()
	for id in expected:
		var c: Dictionary = classes.get(id, {})
		var rule: Array = expected[id]
		metadata_ok = metadata_ok and c.get("id") == id and c.get("name") == rule[0] \
			and not c.has("emoji") and c.get("color") is Color \
			and not str(c.get("desc", "")).is_empty() and c.get("stat") == rule[1] and c.get("bonuses") == rule[2]
	check(metadata_ok, "T25: six classes have metadata and exact, ascending 2/4/6 bonuses")
	var assigned := {}
	var coverage := {}
	var assignment_ok := Data.WEAPONS.size() == 40
	for w in Data.WEAPONS.values():
		var id = w.get("class")
		assignment_ok = assignment_ok and id is String and expected.has(id)
		assigned[id] = assigned.get(id, 0) + 1
		var by_owner: Dictionary = coverage.get_or_add(w["owner"], {})
		by_owner[id] = true
	for id in expected:
		assignment_ok = assignment_ok and int(assigned.get(id, 0)) in range(5, 10)
	for hero in Data.CHARACTERS:
		assignment_ok = assignment_ok and coverage.get(hero["id"], {}).size() >= 3
	check(assignment_ok, "T25: 40 weapons have one valid class, 5–9 per class and at least three classes per hero")

	var tiers_ok := true
	for id in expected:
		var candidates: Array = Data.WEAPONS.values().filter(func(w): return w.get("class") == id)
		if candidates.is_empty() or not m.has_method("effective_stat"):
			tiers_ok = false
			continue
		var w: Dictionary = candidates[0]
		m.new_run(w["owner"], w["id"])
		m.end_wave()
		m.run["coins"] = 10000
		var stat: String = expected[id][1]
		var bonuses: Dictionary = expected[id][2]
		var base: float = m.run["ch"]["stats"].get(stat, 0.0)
		for count in range(1, 7):
			if count > 1:
				var bought := buy_class_test_weapon(m, w)
				tiers_ok = tiers_ok and bought
			var delta: float = bonuses.get(count - count % 2, 0.0)
			tiers_ok = tiers_ok and is_equal_approx(m.effective_stat(stat), base + delta)
		var combined_at_cap := buy_class_test_weapon(m, w)
		tiers_ok = tiers_ok and combined_at_cap and m.run["weapons"].size() == 6 \
			and is_equal_approx(m.effective_stat(stat), base + bonuses[6])
	check(tiers_ok, "T25: all six effective stats follow the highest tier at 1–6 slots including duplicates and at-cap auto-combine")

	m.new_run("pastor", "cuchillo")
	m.end_wave()
	m.run["coins"] = 10000
	m.apply_stat_mods({"melee_dmg": 0.001})
	var knife: Dictionary = Data.WEAPONS["cuchillo"]
	var prior: float = m.weapon_damage(knife)
	var bought := buy_class_test_weapon(m, knife)
	var active: float = m.weapon_damage(knife)
	var recycled: bool = m.recycle(1)
	var rejected: bool = not m.recycle(0)
	check(bought and active > prior and recycled and rejected and m.weapon_damage(knife) == prior,
		"T25: buying then recycling restores exact damage; rejecting last-slot recycling leaves damage unchanged")
	bought = buy_class_test_weapon(m, knife)
	active = m.weapon_damage(knife)
	var merged: bool = m.combine(0)
	check(bought and active > prior and merged and m.run["weapons"].size() == 1 and m.weapon_damage(knife) == prior,
		"T25: a manual merge reduces two copies to one class slot")

	buy_class_test_weapon(m, knife)
	var ability_active: bool = m.weapon_damage(knife) > prior
	m.run["offers"] = [m.make_offer("weapon", knife, 0)]
	m.show_shop()
	await process_frame
	await process_frame
	var card := m.ui.find_child("WeaponClassTag", true, false) as Label
	var offer_button := m.ui.find_child("Offer0", true, false) as Button
	var chip := m.ui.find_child("WeaponClassTagChip", true, false) as PanelContainer
	var icon := chip.find_child("ClassIcon", true, false) as TextureRect if chip else null
	check(chip != null and icon != null and icon.size.x >= 32 and icon.size.x <= 36
		and absf(chip.get_global_rect().get_center().x - offer_button.get_global_rect().get_center().x) <= 2.0
		and chip.get_global_rect().encloses(icon.get_global_rect()), "Shop class chip centers its enlarged icon and caption")
	for locked in [false, true]:
		var lock_button := m.ui.find_child("Lock0", true, false) as Button
		var padlock := lock_button.find_child("LockIcon", true, false) as TextureRect
		check(padlock != null and lock_button.button_pressed == locked
			and lock_button.get_global_rect().grow(-6).encloses(padlock.get_global_rect())
			and absf(lock_button.get_global_rect().get_center().y - padlock.get_global_rect().get_center().y) <= 2.0,
			"Shop padlock stays padded and vertically centered (locked=%s)" % locked)
		if not locked:
			lock_button.pressed.emit()
			await process_frame
			card = m.ui.find_child("WeaponClassTag", true, false) as Label
	var count_label := m.ui.find_child("ShopClass_utensilios", true, false) as Control
	var class_heading := count_label.find_child("ClassName", true, false) as Label if count_label else null
	var class_bonus := count_label.find_child("ClassBonus", true, false) as Label if count_label else null
	var bonus_caption := "%s Daño C. a C." % Data.stat_value("melee_dmg", 0.06)
	var number := m.ui.find_child("StatValue_melee_dmg", true, false) as Label
	var slot := m.ui.find_child("WeaponSlot0", true, false) as Button
	if slot != null:
		slot.pressed.emit()
	var detail := m.ui.find_child("WeaponDetailClass", true, false) as Label
	var panel := m.ui.find_child("WeaponDetailPanel", true, false) as PanelContainer
	var combine := m.ui.find_child("CombineWeapon", true, false) as Button
	var cancel := m.ui.find_child("CancelWeapon", true, false) as Button
	check(panel != null and panel.get_theme_stylebox("panel") is StyleBoxTexture
		and combine != null and combine.disabled and combine.get_theme_stylebox("normal") is StyleBoxTexture
		and cancel != null and cancel.get_theme_stylebox("normal") is StyleBoxTexture
		and combine.get_theme_stylebox("normal").texture != cancel.get_theme_stylebox("normal").texture
		and combine.get_theme_color("font_disabled_color") != combine.get_theme_color("font_color"),
		"Weapon detail uses an ornate panel, gold primary action and dark secondary action")
	for id in Data.ENEMIES.keys() + Data.BOSSES.keys():
		check(FileAccess.file_exists("res://assets/ui/frontend/enemy_%s.png" % id), "Statistics portrait exists for " + id)
	var color: Color = classes.get("utensilios", {}).get("color", Color.TRANSPARENT)
	check(card != null and card.text.contains("Utensilios") and card.get_theme_color("font_color") == color \
		and class_heading != null and class_heading.text == "UTENSILIOS  2/6" \
		and class_bonus != null and class_bonus.text == bonus_caption \
		and detail != null and detail.text == card.text and detail.get_theme_color("font_color") == color \
		and slot.tooltip_text.contains(card.text) and number != null and number.text == Data.stat_value("melee_dmg", 0.061),
		"T25: shop card, tooltip, detail, Clases strip and effective stats expose the class and bonus")
	var coins_before: int = m.run["coins"]
	var count_before: int = m.run["weapons"].size()
	s34_escape()
	check(not m.screen_ui.has_node("WeaponPopup") and root.gui_get_focus_owner() == slot
		and m.run["coins"] == coins_before and m.run["weapons"].size() == count_before,
		"Esc closes weapon detail, restores slot focus and leaves inventory and coins unchanged")
	m.start_wave()
	m.set_run_paused(true)
	var pause_class := m.ui.find_child("PauseClass_utensilios", true, false) as Control
	var pause_bonus := pause_class.find_child("ClassBonus", true, false) as Label if pause_class else null
	check(pause_bonus != null and pause_bonus.text == bonus_caption,
		"T25: pause lists the active class bonus")
	var restart := m.ui.find_child("Restart", true, false) as Button
	restart.pressed.emit()
	check(ability_active and m.weapon_damage(knife) == knife["dmg"], "T25: restart clears active set bonuses")
	m.end_wave()
	buy_class_test_weapon(m, knife)
	ability_active = m.weapon_damage(knife) > knife["dmg"]
	m.new_run("pastor")
	check(ability_active and m.weapon_damage(knife) == knife["dmg"], "T25: new_run clears active set bonuses")
	await process_frame


func buy_class_test_weapon(m, w: Dictionary) -> bool:
	m.run["offers"][0] = m.make_offer("weapon", w, 0)
	return m.buy(0)


func test_weapon_audio(m) -> void:
	var families := {
		"C": ["cuchillo","cuchillas_gemelas","latigo_churro","katana_caramelo","garras_canela","dagas_mazorca","tenedor_parrilla"],
		"B": ["machete_adobo","trompo_giratorio","hoz_maiz"],
		"G": ["hacha_carnicero","sarten","martillo_molcajete","rodillo","escudo_picos","maza_espinosa","garrote_mazorca","espatula","cucharon","plancha_caliente"],
		"L": ["dardos_cilantro","shuriken_azucar","dardos_canela","boomerang_churro","ballesta_ligera","ballesta_nopales"],
		"D": ["ametralladora_frijoles","ametralladora_granos","pistola_mazorca","pistola_queso"],
		"H": ["pinas","bomba_salsa_roja","escopeta_tortillas","frijolera","canon_arroz","lanzaollas","rifle_elote","lanzagranadas_palomitas","frascos_salsa","lanzaquesos"],
	}
	var cues := {"C": "thrust_light", "B": "swing", "G": "melee_heavy",
		"L": "throw_light", "D": "shoot", "H": "launch_heavy"}
	var mapped := 0
	for family in families:
		for id in families[family]:
			var cue: String = cues[family]
			check(Data.WEAPONS[id].get("sfx") == family and cue in m.SFX_NAMES and m.sfx.has(cue),
				id + ": attack family and imported stream match the audit")
			mapped += 1
	check(mapped == Data.WEAPONS.size() and mapped == 40, "all 40 weapons covered by the audio matrix")
	for pair in [["thrust_light", 90], ["swing", 100], ["melee_heavy", 130], ["throw_light", 105],
			["shoot", 105], ["launch_heavy", 140], ["explosion", 150], ["hit", 85], ["impact_crit", 125]]:
		check(m.SFX_MIN_GAP_MS.get(pair[0]) == pair[1] and m.sfx.has(pair[0]), pair[0] + ": imported with audited throttle")
	if not m.has_method("flush_combat_sfx") or not m.has_method("combat_sfx_adjustment"):
		check(false, "combat mixer accepts one frame of requests and exposes loadout attenuation")
		return
	m.flush_combat_sfx(0)
	for pair in [["thrust_light", 90], ["swing", 100], ["melee_heavy", 130], ["throw_light", 105],
			["shoot", 105], ["launch_heavy", 140], ["explosion", 150], ["hit", 85], ["impact_crit", 125]]:
		stop_sfx(m)
		m.sfx_last_ms.clear()
		var cue: String = pair[0]
		var gap: int = pair[1]
		var starts: int = m.sfx_counts.get(cue, 0)
		m.request_combat_sfx(cue)
		m.flush_combat_sfx(0)
		stop_sfx(m)
		m.request_combat_sfx(cue)
		m.flush_combat_sfx(gap - 1)
		var blocked: bool = m.sfx_counts.get(cue, 0) == starts + 1
		m.request_combat_sfx(cue)
		m.flush_combat_sfx(gap)
		check(blocked and m.sfx_counts.get(cue, 0) == starts + 2, cue + ": throttle rejects just before and accepts at its boundary")
	stop_sfx(m)
	m.sfx_last_ms.clear()
	for sample in [[1, 0.0], [2, -3.0103], [6, -6.0]]:
		check(absf(m.combat_sfx_adjustment(sample[0], "shoot", 0.0) - sample[1]) < 0.001,
			"ordinary gain follows log scaling for %d weapons" % sample[0])
	check(m.combat_sfx_adjustment(6, "explosion", 0.0) == -2.0
		and m.combat_sfx_adjustment(6, "impact_crit", 0.0) == -2.0
		and m.combat_sfx_adjustment(6, "hurt", 0.0) == 0.0
		and m.combat_sfx_adjustment(1, "shoot", 4.0) == 0.0
		and m.combat_sfx_adjustment(1, "shoot", 4.01) == -3.0
		and m.combat_sfx_adjustment(1, "shoot", 7.0) == -3.0
		and m.combat_sfx_adjustment(1, "shoot", 7.01) == -5.0, "priority, UI and rate gain follow their separate thresholds")
	m.new_run("pastor", "cuchillo")
	var pos: Vector2 = m.run["p"]["pos"] + Vector2(35, 0)
	m.spawn_enemy("zombie", "", pos)
	var enemy: Dictionary = m.run["enemies"].back()
	enemy["hp"] = 1000.0
	var hits: int = m.sfx_counts.get("hit", 0)
	var crits: int = m.sfx_counts.get("impact_crit", 0)
	m.damage_enemy(enemy, 1.0, Vector2.ZERO)
	m.flush_combat_sfx(0)
	m.damage_enemy(enemy, 1.0, Vector2.ZERO, true)
	m.flush_combat_sfx(1)
	check(m.sfx_counts.get("hit", 0) == hits + 1 and m.sfx_counts.get("impact_crit", 0) == crits + 1,
		"direct normal and critical hits play their own cue, without layering")
	m.damage_enemy(enemy, 1.0, Vector2.ZERO)
	m.flush_combat_sfx(84)
	check(m.sfx_counts.get("hit", 0) == hits + 1 and enemy["hp"] == 997.0 and m.run["fx"].size() == 3
		and m.run["fx"][0]["color"] == Color.WHITE and m.run["fx"][1]["color"] == Color("ffdc72"),
		"throttled sound leaves hit damage and impact sprites intact")
	stop_sfx(m) # Isolate the throttle boundary from the shared I-family voice cap.
	m.damage_enemy(enemy, 1.0, Vector2.ZERO)
	m.flush_combat_sfx(85)
	check(m.sfx_counts.get("hit", 0) == hits + 2, "normal hit may play exactly at the 85 ms boundary")
	for id in ["cuchillo", "trompo_giratorio", "machete_adobo", "sarten", "rodillo",
			"shuriken_azucar", "pistola_mazorca", "escopeta_tortillas"]:
		stop_sfx(m)
		m.sfx_last_ms.clear()
		m.run["bullets"].clear()
		m.run["weapons"] = [m.weapon_slot(id, 1, 0.0)]
		var cue: String = cues[Data.WEAPONS[id]["sfx"]]
		var before: int = m.sfx_counts.get(cue, 0)
		m.fire_weapons(0.01)
		m.flush_combat_sfx(100)
		var weapon: Dictionary = Data.WEAPONS[id]
		check(m.sfx_counts.get(cue, 0) == before + 1 and (m.run["bullets"].size() == weapon["pellets"]
			if weapon["type"] == "ranged" else m.run["weapons"][0]["swing"] > 0.0),
			id + ": one attack cue for a complete attack or volley")
	m.sfx_last_ms.clear()
	for player in m.sfx_pool:
		player.stop()
	var blasts: int = m.sfx_counts.get("explosion", 0)
	hits = m.sfx_counts.get("hit", 0)
	m.run["bonus"]["crit"] = 0.0
	for id in ["pinas", "bomba_salsa_roja", "canon_arroz", "lanzaollas", "lanzagranadas_palomitas", "frascos_salsa"]:
		m.run["fx"].clear()
		m.run["bullets"].clear()
		m.run["weapons"] = [m.weapon_slot(id, 1, 0.0)]
		m.fire_weapons(0.01)
		m.update_bullets(35.0 / Data.WEAPONS[id]["speed"])
		m.update_bullets(0.0)
		check(m.run["bullets"].is_empty() and m.run["fx"].filter(func(fx): return fx["kind"] == "boom").size() == 1,
			id + ": first contact produces exactly one boom even when the audio groups")
	m.flush_combat_sfx(200)
	check(m.sfx_counts.get("explosion", 0) == blasts + 1 and m.sfx_counts.get("hit", 0) == hits,
		"same-frame detonations group and absorb their normal victim cues")
	for player in m.sfx_pool:
		player.stop()
	m.sfx_last_ms.clear()
	# Two normal impacts fill family I; a crit may replace one, but cannot stack a third.
	m.play_sfx("hit", 0)
	m.play_sfx("hit", 85)
	m.play_sfx("impact_crit", 125)
	var playing_impacts: Array = m.sfx_pool.filter(func(p): return p.playing and p.stream == m.sfx["hit"])
	var playing_crits: Array = m.sfx_pool.filter(func(p): return p.playing and p.stream == m.sfx["impact_crit"])
	check(playing_impacts.size() == 1 and playing_crits.size() == 1,
		"higher-priority crit displaces a normal impact at the shared family limit")
	stop_sfx(m)
	m.sfx_last_ms.clear()
	var protected := ["click", "hurt", "wave_start", "boss"]
	var original_streams := {}
	for cue in protected:
		# The stress loop uses simulated milliseconds. Prevent real-time sample
		# completion in the mixer from looking like a stolen protected slot.
		original_streams[cue] = m.sfx[cue]
		var loop := AudioStreamWAV.new()
		var samples := PackedByteArray()
		samples.resize(512)
		loop.data = samples
		loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
		loop.loop_end = samples.size()
		m.sfx[cue] = loop
		m.play_sfx(cue)
	m.run["weapons"] = []
	for id in ["cuchillo", "trompo_giratorio", "sarten", "shuriken_azucar", "pistola_queso", "escopeta_tortillas"]:
		m.run["weapons"].append(m.weapon_slot(id, 1, 0.0))
	enemy["hp"] = 100000.0
	seed(41) # Isolate projectile spread from earlier balance replays.
	var budget_ok := true
	var peak := 0
	for i in 180:
		m.fire_weapons(1.0 / 60.0)
		m.update_bullets(1.0 / 60.0)
		if i % 9 == 0:
			m.damage_enemy(enemy, 1.0, Vector2.ZERO, true)
			m.explode_at({"pos": pos, "explode": 60.0, "dmg": 1.0, "weapon": Data.WEAPONS["pinas"]})
		m.flush_combat_sfx(1000 + i * 17)
		var active := {}
		var combat := 0
		for player in m.sfx_pool:
			if not player.playing:
				continue
			var cue: String = player.get_meta(&"sfx_cue")
			active[cue] = active.get(cue, 0) + 1
			combat += 0 if cue in protected else 1
		for cue in protected:
			budget_ok = budget_ok and active.get(cue, 0) == 1
		for cue in active:
			budget_ok = budget_ok and active[cue] <= (1 if cue in ["thrust_light", "throw_light", "shoot"] else 2)
		budget_ok = budget_ok and active.get("hit", 0) + active.get("impact_crit", 0) <= 2
		peak = maxi(peak, combat)
	check(budget_ok and peak == 8, "three seconds at six weapons saturates at eight combat voices without stealing UI (peak=%d limits=%s)" % [peak, budget_ok])
	stop_sfx(m)
	for cue in protected:
		m.sfx[cue] = original_streams[cue]
	m.sfx_last_ms.clear()


func test_pineapple_explosion(m) -> void:
	var weapon: Dictionary = Data.WEAPONS["pinas"]
	check(weapon["explode"] == 60.0 and weapon["pierce"] == 0,
		"Lanzapiñas has a 60 px explosion and no pierce")
	m.new_run("pastor", "pinas")
	var start: Vector2 = m.run["p"]["pos"]
	var impact := start + Vector2(100, 0)
	for point in [impact, impact + Vector2(40, 40), impact + Vector2(40, -40), impact + Vector2(100, 0)]:
		m.spawn_enemy("zombie", "", point)
		m.run["enemies"].back()["hp"] = 100.0
	m.fire_weapons(0.01)
	m.update_bullets(100.0 / weapon["speed"])
	m.update_bullets(0.1)
	var health: Array = m.run["enemies"].map(func(enemy): return enemy["hp"])
	var booms: Array = m.run["fx"].filter(func(fx): return fx["kind"] == "boom")
	check(health == [80.0, 80.0, 80.0, 100.0] and m.run["bullets"].is_empty(),
		"Lanzapiñas stops at the first enemy and damages each nearby enemy exactly once")
	check(booms.size() == 1 and booms[0]["pos"].is_equal_approx(impact) and booms[0]["r"] == 60.0,
		"Lanzapiñas creates exactly one boom at first impact")


func reveal_test_props(m) -> void:
	m.activate_prop_warnings(m.run["spawn_clock"] + 2.5)


func test_props(m) -> void:
	var expected := {
		"crate": ["Caja", 30.0, 3, 2, 1, 1, 0.0, 5],
		"pinata": ["Piñata", 45.0, 5, 2, 2, 2, 0.25, 2],
		"basket": ["Canasta", 20.0, 2, 1, 1, 1, 0.60, 3],
	}
	var data_script: Script = Data
	var catalog: Dictionary = data_script.get_script_constant_map().get("PROPS", {})
	var art_ok := catalog.size() == expected.size()
	for kind in expected:
		var fields: Array = []
		for key in ["name", "hp", "coins", "coin", "gems", "xp", "tamal", "weight"]:
			fields.append(catalog.get(kind, {}).get(key))
		art_ok = art_ok and fields == expected[kind] and not Data.ENEMIES.has(kind) and m.tex.get("prop_" + kind) is Texture2D
	check(art_ok, "props: three configured kinds with imported static textures, separate from enemies")

	m.new_run("pastor")
	var counts: Array = []
	var placement_ok := true
	var cleared := true
	var bounds := Data.ARENA_RECT.grow(-120.0)
	for wave in range(1, 11):
		reveal_test_props(m)
		var props: Array = m.run.get("props", [])
		counts.append(props.size())
		for i in props.size():
			var pos: Vector2 = props[i]["pos"]
			placement_ok = placement_ok and bounds.has_point(pos) and pos.distance_to(bounds.get_center()) >= 350.0
			for j in i:
				placement_ok = placement_ok and pos.distance_to(props[j]["pos"]) >= 250.0
		m.end_wave()
		cleared = cleared and m.run.has("props") and m.run["props"].is_empty() and m.run["drops"].is_empty()
		if wave < 10:
			m.start_wave()
	check(counts == [2, 2, 3, 3, 3, 4, 4, 4, 5, 0], "props: count by round, no boss-round props")
	check(counts[0] > 0 and placement_ok, "props: arena inset, center clearance and pairwise spacing")
	check(cleared, "props: ending a round clears intact props without generating loot")

	m.new_run("pastor", "machete_adobo")
	seed(2761)
	var next := randi()
	seed(2761)
	var combat_state: int = m.combat_rng.state
	var tamal_state: int = m.tamal_rng.state
	var ground_state: int = m.ground_rng.state
	var music_state: int = m.music_rng.state
	if m.has_method("spawn_props"):
		m.spawn_props()
	check(m.run.has("props") and randi() == next and m.combat_rng.state == combat_state and m.tamal_rng.state == tamal_state
		and m.ground_rng.state == ground_state and m.music_rng.state == music_state, "props: placement leaves gameplay, tamal, ground and music RNG untouched")
	var flags := {"warning": false, "melee": false, "shot": false, "pineapple_blast": false, "explosion": false,
		"aim": false, "enemy": false, "movement": false, "pause": false, "restart": false, "loot": false, "cap": false}
	reveal_test_props(m)
	if not m.run.get("props", []).is_empty():
		flags = exercise_props(m, expected, flags)
	for rule in flags:
		check(flags[rule], "props: " + rule)


func exercise_props(m, expected: Dictionary, flags: Dictionary) -> Dictionary:
	var center := Data.ARENA_RECT.get_center()
	var prop: Dictionary = m.run["props"][0]
	var farther: Dictionary = m.run["props"][1]
	# Replay the same placement stream with a warning at its first chosen point.
	m.prop_rng.seed = 274
	m.spawn_props()
	var marked: Vector2 = m.run["prop_warnings"][0]["pos"]
	m.spawn_enemy("zombie", "", marked, true)
	m.prop_rng.seed = 274
	m.spawn_props()
	var pending: Array = m.run["prop_warnings"]
	flags["warning"] = not pending.is_empty() and pending.all(func(w): return w["pos"].distance_to(marked) > w["t"]["size"])
	pending.clear()
	m.run["spawn_warnings"].clear()
	m.run["props"] = [farther, prop]
	prop["pos"] = center + Vector2(80, 0)
	farther["pos"] = center + Vector2(-100, 0)
	m.spawn_enemy("zombie", "", center + Vector2(0, -105))
	var enemy: Dictionary = m.run["enemies"][0]
	var hp: float = prop["hp"]
	enemy["hp"] = 100.0
	var enemy_hp: float = enemy["hp"]
	m.fire_weapons(0.01)
	var enemy_first: bool = enemy["hp"] < enemy_hp and prop["hp"] == hp
	enemy["pos"] = center + Vector2(0, -600)
	m.run["weapons"][0]["t"] = 0.0
	var far_hp: float = farther["hp"]
	m.run["bonus"]["crit"] = 1.0
	prop["hp"] = 45.0
	m.fire_weapons(0.01)
	flags["aim"] = enemy_first and farther["hp"] == far_hp and is_zero_approx(m.run["weapons"][0]["aim"])
	flags["melee"] = prop["hp"] == 17.0 and prop["flash"] > 0.0 and m.run["floaters"].back()["txt"] == "28!" and prop["pos"] == center + Vector2(80, 0)
	m.run["bonus"]["crit"] = 0.0
	for id in ["pistola_queso", "pinas", "bomba_salsa_roja"]:
		prop["hp"] = 100.0
		m.run["bullets"].clear()
		m.run["weapons"] = [m.weapon_slot(id, 1, 0)]
		m.fire_weapons(0.01)
		if m.run["bullets"].is_empty():
			continue
		m.update_bullets(80.0 / Data.WEAPONS[id]["speed"])
		var hit: bool = prop["hp"] == 100.0 - Data.WEAPONS[id]["dmg"]
		if id == "pinas":
			flags["pineapple_blast"] = hit and m.run["bullets"].is_empty() and m.run["fx"].back()["kind"] == "boom"
		elif id == "pistola_queso":
			flags["shot"] = hit and m.run["bullets"].is_empty() and not prop.has("slow_left")
		else:
			flags["explosion"] = hit and m.run["bullets"].is_empty() and m.run["fx"].back()["kind"] == "boom"
	m.run["weapons"].clear()
	m.run["bullets"].clear()
	prop["hp"] = hp
	prop["pos"] = center
	var player: Dictionary = m.run["p"]
	var player_hp: float = player["hp"]
	m.boss_aoe(center, 90.0, 10.0)
	var area_hit: bool = player["hp"] < player_hp
	player["inv"] = 0.0
	player_hp = player["hp"]
	m.add_enemy_bullet(center - Vector2(20, 0), Vector2.RIGHT, 100.0, 10.0, "note")
	m.update_enemy_bullets(0.2)
	flags["enemy"] = area_hit and player["hp"] < player_hp and m.run["enemy_bullets"].is_empty() and prop["hp"] == hp
	m.run["spawn_t"] = 999.0
	enemy["pos"] = center - Vector2(0, 30)
	enemy["kb"] = Vector2.ZERO
	player["pos"] = center + Vector2(0, 120)
	m.step(0.6, Vector2.ZERO)
	flags["movement"] = enemy["pos"].y > center.y
	player["pos"] = center - Vector2(30, 0)
	m.step(0.3, Vector2.RIGHT)
	flags["movement"] = flags["movement"] and player["pos"].x > center.x
	prop["flash"] = 0.12
	m.set_run_paused(true)
	m.step(1.0, Vector2.ZERO)
	flags["pause"] = prop["flash"] == 0.12 and prop["hp"] == hp
	m.restart_from_pause()
	flags["restart"] = m.run["wave"] == 1 and not m.paused and m.run["prop_warnings"].size() == 2 and m.run["props"].is_empty() and m.run["drops"].is_empty()

	var tested := {}
	var cap_ok := true
	m.prop_rng.seed = 567
	for attempt in 20:
		m.spawn_props()
		reveal_test_props(m)
		for p in m.run["props"].duplicate():
			var kind: String = p["type"]
			if tested.has(kind):
				continue
			var rules: Array = expected[kind]
			m.run["drops"].clear()
			var roller := RandomNumberGenerator.new()
			for candidate in 32:
				roller.seed = candidate
				if roller.randf() < 0.25:
					break
			m.tamal_rng.seed = roller.seed
			var kills: int = m.run["kills"]
			m.damage_prop(p, p["hp"])
			var drops: Array = m.run["drops"]
			var orbs := drops.filter(func(d): return not d.has("tamal"))
			var heals: int = int(rules[6] > 0.0)
			var xp_orbs := orbs.filter(func(d): return d.get("xp") == rules[5])
			tested[kind] = orbs.size() == rules[2] and xp_orbs.size() == rules[4] and m.tamal_count() == heals \
				and orbs.all(func(d): return d.get("v") == rules[3] and d.get("xp") in [0, rules[5]]) \
				and drops.size() == orbs.size() + heals and not m.run["props"].has(p) and m.run["kills"] == kills \
				and drops.all(func(d): return is_equal_approx(d["pos"].distance_to(p["pos"]), 38.0))
			if not orbs.is_empty() and orbs[0].has("v"):
				var coin: Dictionary = orbs[0]
				var purse: int = m.run["coins"]
				m.run["bonus"]["coin_gain"] = 0.5
				m.run["coin_reserve"] = coin["v"]
				m.run["p"]["pos"] = coin["pos"]
				m.run["spawn_t"] = 999.0
				m.run["weapons"].clear()
				m.step(0.0, Vector2.ZERO)
				tested[kind] = tested[kind] and m.run["coins"] == purse + 3 * coin["v"] and m.run["coin_reserve"] == 0 and not drops.has(coin)
			if heals:
				while m.tamal_count() < Data.TAMAL_CAP:
					m.add_drop(center, {"tamal": true})
				m.tamal_rng.seed = roller.seed
				var rng_state: int = m.tamal_rng.state
				p["hp"] = rules[1]
				m.run["props"].append(p)
				m.damage_prop(p, p["hp"])
				cap_ok = cap_ok and m.tamal_count() == Data.TAMAL_CAP and m.tamal_rng.state == rng_state
		if tested.size() == expected.size():
			break
	flags["loot"] = tested.size() == expected.size() and not tested.values().has(false)
	flags["cap"] = tested.has("pinata") and tested.has("basket") and cap_ok
	return flags


func screen_has_label(m, caption: String) -> bool:
	return m.screen_ui.find_children("*", "Label", true, false).any(func(label): return label.text == caption)


func test_t24(m) -> void:
	m.new_run("pastor")
	check(m.run["bonus"].get("harvest", -1) == 0 and m.run["bonus"].get("dodge", -1) == 0, "Recolección and Esquiva default to zero")
	m.run["bonus"]["harvest"] = 20
	m.run["bonus"]["coin_gain"] = 1.0
	m.run["coin_reserve"] = 9
	m.gain_xp(2)
	m.run["bonus"]["xp_gain"] = 0.5
	m.end_wave()
	m.end_wave()
	check(m.run["coins"] == Data.START_COINS + 20 and m.xp_hud_data()["xp"] == 0.0 and m.state == "levelup"
		and m.run["level"] == 2 and m.run["coin_reserve"] == 9 and m.banner_label.text.ends_with("\n+20 recolección"),
		"harvest pays equal coins and XP exactly once, independent of pickup multipliers and reserve, and opens the earned level choice")
	while m.state == "levelup":
		m.choose_upgrade(0)
	check(screen_has_label(m, "+20 recolección"), "shop shows the harvest payout on its own line")
	var tabs := m.ui.find_child("StatsTabs", true, false) as TabContainer
	check(tabs != null and screen_has_label(m, "Recolección") and screen_has_label(m, "Esquiva"), "shop stats list Recolección and Esquiva")
	var growth_ok := true
	for expected in [21, 23, 25, 27]:
		m.start_wave()
		var coins: int = m.run["coins"]
		m.end_wave()
		growth_ok = growth_ok and m.run["coins"] - coins == expected
		while m.state == "levelup":
			m.choose_upgrade(0)
	check(growth_ok, "harvest grows by ceil(1.05 × payout): 20, 21, 23, 25, 27")
	m.start_wave()
	m.set_run_paused(true)
	check(screen_has_label(m, "Recolección") and screen_has_label(m, "Esquiva"), "pause stats list Recolección and Esquiva")
	m.restart_from_pause()
	m.end_wave()
	var reset: bool = m.run["coins"] == Data.START_COINS and m.xp_hud_data()["xp"] == 0.0
	m.start_wave()
	m.run["bonus"]["harvest"] = 1
	m.end_wave()
	check(reset and m.run["coins"] == Data.START_COINS + 1 and screen_has_label(m, "+1 recolección"), "restart clears both base harvest and its growth")

	var items := [
		["Costal de Maíz", 2, {"harvest": 8, "speed": -0.04}, 0],
		["Alacena", 3, {"harvest": 14, "atk_speed": -0.08}, 2],
		["Capa de Luchador", 2, {"dodge": 0.08, "armor": -2}, 0],
		["Zapatos de Baile", 3, {"dodge": 0.14, "dmg": -0.10}, 2],
	]
	for spec in items:
		var item: Dictionary = {}
		for ref in Data.ITEMS:
			if ref["name"] == spec[0]:
				item = ref
		var ok: bool = not item.is_empty() and item["rarity"] == spec[1] and item["mods"] == spec[2] and item.get("max", 0) == spec[3]
		if ok:
			m.run["coins"] = 1000
			var before: Dictionary = m.run["bonus"].duplicate()
			var copies := maxi(1, spec[3])
			for i in copies:
				m.run["offers"][0] = offer_item(item)
				ok = m.buy(0) and ok
			if spec[3] > 0:
				m.run["offers"][0] = offer_item(item)
				ok = not m.buy(0) and ok and not m.run["offers"][0]["sold"]
			ok = ok and m.run["coins"] == 1000 - 10 * copies
			for key in spec[2]:
				ok = ok and is_equal_approx(m.run["bonus"][key] - before[key], spec[2][key] * copies)
		check(ok, "%s has the requested rarity, purchase mods and stack limit" % spec[0])
	var upgraded := false
	for trial in 16:
		m.new_run("pastor")
		m.upgrade_rng.seed = trial
		m.gain_xp(22)
		m.end_wave()
		for i in m.run["upgrade_offers"].size():
			var offer: Dictionary = m.run["upgrade_offers"][i]
			if offer["tier"] == 1 and is_equal_approx(offer["mods"].get("dodge", 0.0), 0.03):
				upgraded = m.choose_upgrade(i) and is_equal_approx(m.run["bonus"]["dodge"], 0.03)
				break
		if upgraded:
			break
	check(upgraded, "a +3% dodge upgrade can be rolled and chosen")

	m.new_run("pastor")
	m.run["bonus"]["dodge"] = 0.0
	var p: Dictionary = m.run["p"]
	var all_damage := true
	for i in 32:
		p["hp"] = 30.0
		p["inv"] = 0.0
		m.hurt_player(1.0)
		all_damage = all_damage and p["hp"] < 30.0 and p["inv"] > 0.0
	check(all_damage, "0% dodge never evades a hit")
	m.run["bonus"]["dodge"] = 1.0
	m.combat_rng.seed = 1324
	seed(773)
	var next_random := randf()
	seed(773)
	var evaded := 0
	var feedback := true
	for i in 1000:
		p["hp"] = 30.0
		p["inv"] = 0.0
		var plays: int = m.sfx_counts.get("hurt", 0)
		m.hurt_player(1.0)
		if p["hp"] == 30.0:
			evaded += 1
			var floater: Dictionary = m.run["floaters"].back()
			feedback = feedback and p["inv"] == 0.0 and floater["txt"] == "ESQUIVA" and floater["kind"] == "dodge" and m.sfx_counts.get("hurt", 0) == plays
	check(evaded >= 560 and evaded <= 640 and randf() == next_random, "seeded 100%% dodge is capped to 60%% and uses no global RNG: %d/1000" % evaded)
	check(evaded > 0 and feedback, "dodges do not start i-frames or play hurt audio and show ESQUIVA")

	stop_sfx(m)
	var player: AudioStreamPlayer = m.sfx_pool[m.NON_COMBAT_VOICES]
	var combat_before: int = m.combat_rng.state
	seed(774)
	next_random = randf()
	seed(774)
	var pitched := true
	for effect in ["hit", "zombie_die", "shoot", "swing"]:
		var pitches := {}
		for i in 8:
			player.stop()
			m.sfx_last_ms.erase(effect)
			m.play_sfx(effect)
			var pitch := player.pitch_scale
			pitches[pitch] = true
			pitched = pitched and pitch >= 0.93999 and pitch <= 1.06001
		pitched = pitched and pitches.size() > 1
	check(pitched and randf() == next_random and m.combat_rng.state == combat_before, "impact pitches vary within ±6% without advancing gameplay or combat RNG")
	player.stop()
	var count: int = m.sfx_counts.get("swing", 0)
	m.play_sfx("swing")
	check(m.sfx_counts.get("swing", 0) == count, "pitched SFX are still rate-limited with an idle voice")
	m.sfx_last_ms.erase("hurt")
	var notice_player: AudioStreamPlayer = m.sfx_pool[0]
	notice_player.pitch_scale = 1.04
	m.play_sfx("hurt")
	check(notice_player.stream == m.sfx["hurt"] and notice_player.pitch_scale == 1.0, "unpitched SFX reset the reused voice to 1.0")

	for sample in [["zombie", false, false, false, 0.0], ["zombie", false, true, false, 0.0],
			["zombie", true, false, false, 0.0], ["zombie", true, true, false, 0.0],
			["zombie", true, true, true, 0.0],
			["boss", false, false, false, 0.0], ["boss", false, true, false, 0.0],
			["boss", false, false, true, Data.HITSTOP_BOSS_DEATH], ["boss", false, true, true, Data.HITSTOP_BOSS_DEATH]]:
		m.new_run("pastor")
		m.run["weapons"].clear()
		m.spawn_enemy(sample[0], "", m.run["p"]["pos"] + Vector2(0, -350))
		var target: Dictionary = m.run["enemies"][0]
		target["elite"] = sample[1]
		m.damage_enemy(target, target["hp"] if sample[3] else 1.0, Vector2.ZERO, sample[2])
		var timer: float = m.run["time_left"]
		m.step(0.02, Vector2.ZERO)
		var first_elapsed: float = timer - m.run["time_left"]
		m.step(0.03, Vector2.ZERO)
		check(is_equal_approx(first_elapsed, maxf(0.0, 0.02 - sample[4]))
			and is_equal_approx(timer - m.run["time_left"], 0.05 - sample[4]), "hitstop duration for %s" % [sample])

	var kill_boss := func():
		m.spawn_enemy("boss")
		var boss: Dictionary = m.run["enemies"].back()
		m.damage_enemy(boss, boss["hp"], Vector2.ZERO)
	m.new_run("pastor")
	m.run["weapons"].clear()
	m.run["spawn_t"] = 99.0
	kill_boss.call()
	kill_boss.call()
	m.step(Data.HITSTOP_BOSS_DEATH, Vector2.ZERO)
	check(m.run["survived_s"] == 0.0, "simultaneous boss deaths freeze the clock")
	m.step(0.5, Vector2.ZERO)
	check(m.run["survived_s"] == 0.5, "simultaneous boss deaths do not stack beyond one freeze")
	m.set_run_paused(true)
	m.step(2.0, Vector2.ZERO)
	m.set_run_paused(false)
	m.start_wave()
	m.run["spawn_t"] = 99.0
	kill_boss.call()
	m.step(0.5, Vector2.ZERO)
	check(m.run["survived_s"] == 1.0, "pause and wave changes do not bypass the global hitstop cooldown")
	kill_boss.call()
	m.step(0.5, Vector2.ZERO)
	check(m.run["survived_s"] == 1.5, "boss deaths before 1.5 simulated seconds do not freeze")
	kill_boss.call()
	m.step(Data.HITSTOP_BOSS_DEATH, Vector2.ZERO)
	check(m.run["survived_s"] == 1.5, "boss death freezes again at exactly 1.5 simulated seconds")
	m.step(0.05, Vector2.ZERO)
	check(is_equal_approx(m.run["survived_s"], 1.55), "one full step advances after the boss death freeze")

	m.new_run("pastor")
	m.run["weapons"].clear()
	m.set_run_paused(true)
	kill_boss.call()
	m.step(0.05, Vector2.ZERO)
	m.set_run_paused(false)
	m.step(0.05, Vector2.ZERO)
	check(is_equal_approx(m.run["survived_s"], 0.05), "boss deaths during pause do not queue hitstop")
	kill_boss.call()
	m.set_run_paused(true)
	m.set_run_paused(false)
	m.step(0.05, Vector2.ZERO)
	check(is_equal_approx(m.run["survived_s"], 0.1), "entering pause cancels a pending boss death freeze")

	m.new_run("pastor")
	m.run["weapons"].clear()
	kill_boss.call()
	m.end_wave()
	m.start_wave()
	m.step(0.05, Vector2.ZERO)
	check(is_equal_approx(m.run["survived_s"], 0.05), "a wave transition does not carry over a boss death freeze")

	test_elite_crit_simulation(m)

	m.new_run("pastor")
	m.run["bonus"]["harvest"] = 3
	m.collect_drop({"v": 4}, true)
	m.end_wave()
	m.buy(0)
	for victory in [false, true]:
		m.state = "wave"
		m.end_run(victory)
		var rows: Control = m.ui.find_child("ResultRows", true, false)
		check(rows != null and rows.get_child(2).get_node("Value").text == "7"
			and rows.get_child(3).get_node("Value").text == "1",
			"run summary shows coins earned regardless of spending and final level (victory=%s)" % victory)


func test_elite_crit_simulation(m) -> void:
	m.new_run("pastor")
	m.run["weapons"].clear()
	for i in 6:
		m.run["weapons"].append(m.weapon_slot("cuchillo", 3, 0))
	m.recompute_weapon_classes()
	m.run["bonus"]["crit"] = 1.0
	m.run["bonus"]["atk_speed"] = 2.0
	m.run["spawn_t"] = 99.0
	var pos: Vector2 = m.run["p"]["pos"]
	for i in 300:
		m.spawn_enemy("zombie", "", pos + Vector2.from_angle(TAU * i / 300.0) * 60.0)
		var elite: Dictionary = m.run["enemies"].back()
		elite["elite"] = true
		elite["hp"] = 1e9
		elite["dmg"] = 0.0
		elite["stun_left"] = 21.0
	check(m.run["enemies"].size() == 300 and m.run["weapons"].size() == 6, "crit saturation fixture starts with 300 elites and six weapons")
	const DT := 1.0 / 60.0
	var full_steps := true
	var landed_crit := false
	for i in 1200:
		var before: float = m.run["survived_s"]
		m.step(DT, Vector2.ZERO)
		full_steps = full_steps and is_equal_approx(m.run["survived_s"] - before, DT)
		if not landed_crit:
			landed_crit = m.run["floaters"].any(func(f): return f["kind"] == "crit")
	var frozen: float = 1200 * DT - m.run["survived_s"]
	check(landed_crit and m.run["enemies"].size() == 300, "weapon crits land while all 300 elites stay alive")
	check(full_steps and is_zero_approx(frozen), "300 elites and six weapons at 100%% crit: all 1200 steps advance; frozen time %.6fs (expected 0)" % frozen)


func test_coin_reserve(m) -> void:
	m.new_run("pastor")
	m.run["bonus"]["coin_gain"] = 0.0
	m.run["bonus"]["xp_gain"] = 0.0
	check(m.run.get("coin_reserve", -1) == 0, "a fresh run starts with zero reserve")
	var coins: int = m.run["coins"]
	var pos: Vector2 = m.run["p"]["pos"]
	m.add_drop(pos, {"v": 17, "xp": 3})
	m.add_drop(pos, {"v": 3, "xp": 1})
	m.run["bonus"]["xp_gain"] = 0.5
	m.end_wave()
	check(m.state == "shop" and m.run["coins"] == coins and m.run.get("coin_reserve", -1) == 20
		and m.run["score"] == 100 and m.run["drops"].is_empty(), "wave end banks only the ground coins without paying or scoring them")
	check(m.run["xp"] == 6, "wave end collects mixed-orb XP with its bonus, without paying its coins")
	var reserve := m.ui.find_child("CoinReserve", true, false) as Label
	check(reserve != null and reserve.text == "Reserva: 20", "shop header shows the reserve separately from spendable coins")
	m.collect_drop({"pos": pos, "v": 3}, false)
	check(m.run["coins"] == coins + 3 and m.run.get("coin_reserve", -1) == 20 and m.run["score"] == 100,
		"out-of-wave pickups pay base value and do not consume reserve or score")
	m.start_wave()
	m.add_drop(pos, {"v": 1})
	m.step(0.0, Vector2.ZERO)
	check(m.run["coins"] == coins + 5 and m.run.get("coin_reserve", -1) == 19 and m.run["score"] == 101,
		"with reserve 20 a one-value pickup pays 2, scores 1 and leaves 19")
	for i in 6:
		m.add_drop(pos, {"v": 1})
		m.step(0.0, Vector2.ZERO)
	check(m.run["coins"] == coins + 17 and m.run.get("coin_reserve", -1) == 13 and m.run["score"] == 107,
		"six more one-value pickups pay 12, score 6 and leave 13")
	m.add_drop(pos, {"v": 2})
	m.end_wave()
	m.start_wave()
	check(m.run["coins"] == coins + 17 and m.run.get("coin_reserve", -1) == 15,
		"remaining reserve carries through another shop and adds newly abandoned coins")
	m.run["coin_reserve"] = 1
	coins = m.run["coins"]
	var score: int = m.run["score"]
	m.add_drop(pos, {"v": 3})
	m.step(0.0, Vector2.ZERO)
	check(m.run["coins"] == coins + 4 and m.run["coin_reserve"] == 0 and m.run["score"] == score + 3,
		"a three-value pickup with reserve 1 pays 4, scores 3 and never overdraws")
	m.run["coin_reserve"] = 1
	m.run["bonus"]["coin_gain"] = 0.25
	coins = m.run["coins"]
	score = m.run["score"]
	var xp: float = m.run["xp"]
	m.add_drop(pos, {"v": 2, "xp": 3})
	m.step(0.0, Vector2.ZERO)
	var boosted: bool = m.run["coins"] == coins + 3 and m.run["coin_reserve"] == 0 and m.run["score"] == score + 2
	var first_xp: bool = is_equal_approx(m.run["xp"], xp + 4.5)
	m.add_drop(pos, {"v": 1, "xp": 1})
	m.step(0.0, Vector2.ZERO)
	check(boosted and m.run["coins"] == coins + 5 and m.run["coin_reserve"] == 0 and m.run["score"] == score + 3,
		"coin gain multiplies base plus bonus, carrying the fraction into the next orb pickup")
	check(first_xp and is_equal_approx(m.run["xp"], xp + 6.0), "orb XP uses its own bonus, not coin gain or reserve")
	m.end_wave()
	check(m.ui.find_child("CoinReserve", true, false) == null, "shop omits the reserve when empty")
	m.start_wave()
	m.run["coin_reserve"] = 9
	m.set_run_paused(true)
	m.restart_from_pause()
	check(m.state == "wave" and m.run["wave"] == 1 and m.run.get("coin_reserve", -1) == 0,
		"restart from pause clears the reserve")
	m.run["coin_reserve"] = 9
	m.new_run("elote")
	check(m.run["ch"]["id"] == "elote" and m.run.get("coin_reserve", -1) == 0, "new run clears the old reserve")


func test_timed_enemy_cap(m) -> void:
	m.new_run("pastor")
	m.run["wave"] = 8
	m.start_wave()
	m.run["weapons"] = []
	m.run["p"]["inv"] = 100.0
	var pos := Data.ARENA_RECT.get_center() + Vector2(300, 0)
	for i in 298:
		m.spawn_enemy("zombie", "", pos)
	m.spawn_enemy("zombie", "", pos, true)
	m.run["spawn_slots"] = 2
	m.run["swarm_pending"] = true
	m.run["spawn_t"] = 0.01
	m.step(1.51, Vector2.ZERO)  # scheduled spawns and the early horde both run
	var capped: bool = m.enemy_reservations() == 300
	var spawned: int = m.run["spawn_count"]
	for i in 120:
		m.step(0.05, Vector2.ZERO)
	var reinforced: Array = m.run["enemies"].filter(func(e): return e.get("reinforced", false))
	check(capped and m.run["enemies"].size() == 300 and m.run["spawn_warnings"].is_empty()
		and not reinforced.is_empty() and m.run["spawn_count"] == spawned and m.run["spawn_slots"] == 0 and not m.run["swarm_pending"]
		and not m.run["horde_pending"], "hard cap includes warnings; scheduled and horde overflow reinforce live enemies")


func test_textured_shop(m) -> void:
	var sizes := {"header": Vector2i(1024, 128), "scroll_title": Vector2i(630, 96),
		"gold_button": Vector2i(480, 96), "bronze_button": Vector2i(320, 76),
		"icon_button": Vector2i(80, 80), "lock_button": Vector2i(144, 36),
		"padlock": Vector2i(48, 48), "price": Vector2i(196, 60), "stats_panel": Vector2i(480, 480),
		"active_tab": Vector2i(216, 52), "inactive_tab": Vector2i(216, 52),
		"inventory_panel": Vector2i(560, 140), "slot": Vector2i(72, 72),
		"class_strip": Vector2i(480, 58), "class_chip": Vector2i(120, 32)}
	var frames := ["common_card", "rare_card", "epic_card", "legendary_card"]
	for stem in frames:
		sizes[stem] = Vector2i(330, 500)
	var bad := PackedStringArray()
	for stem in sizes:
		var path := "res://assets/ui/shop/%s.png" % stem
		var art := Image.load_from_file(path) if FileAccess.file_exists(path) else null
		if art == null or art.get_size() != sizes[stem]:
			bad.append(stem)
	check(bad.is_empty(), "shop textures have the expected sizes: " + ", ".join(bad))
	var margins := Data.SHOP_MARGINS
	var geometry := Data.SHOP_CARD_AREAS
	var valid := margins.size() == 11
	for stem in margins:
		var edge: Vector4i = margins[stem]
		valid = valid and sizes.has(stem) and mini(mini(edge.x, edge.y), mini(edge.z, edge.w)) > 0 \
			and edge.x + edge.z < sizes[stem].x and edge.y + edge.w < sizes[stem].y
	var previous := 0.0
	for key in ["tab", "icon", "parchment"]:
		var area: Rect2 = geometry.get(key, Rect2())
		valid = valid and area.has_area() and Rect2(0, 0, 1, 1).encloses(area) and area.position.y >= previous
		previous = area.end.y
	for key in ["lock", "price"]:
		var anchor: Vector2 = geometry.get(key, Vector2.ZERO)
		valid = valid and anchor.x > 0 and anchor.x < 1 and anchor.y >= previous and anchor.y <= 1
		previous = anchor.y
	check(valid, "shop slice margins and ordered card regions stay within their textures")
	m.new_run("pastor", "cuchillo")
	m.end_wave()
	m.run["weapons"][0]["tier"] = 2
	m.run["coins"] = 30
	for i in 4:
		m.run["offers"][i] = m.make_offer("weapon", Data.WEAPONS["cuchillo"], 10, i + 1)
	m.run["offers"][0]["locked"] = true
	m.show_shop()
	var correct := true
	for i in 4:
		var card := m.ui.find_child("Offer%d" % i, true, false) as Button
		var frame := card.get_theme_stylebox("normal") as StyleBoxTexture
		correct = correct and frame != null and frame.texture.resource_path.get_file() == frames[i] + ".png"
	check(correct, "four shop rarities use four distinct frames")
	var cheap := m.ui.find_child("Price0", true, false) as PanelContainer
	var steep := m.ui.find_child("Price3", true, false) as PanelContainer
	var amount := m.ui.find_child("PriceAmount3", true, false) as Label
	var cheap_amount := m.ui.find_child("PriceAmount0", true, false) as Label
	check(cheap != null and steep != null and amount != null and cheap_amount != null
		and cheap.self_modulate == Color.WHITE and steep.self_modulate.v < 1.0
		and cheap_amount.text == str(m.run["offers"][0]["price"]) and int(cheap_amount.text) <= m.run["coins"]
		and amount.text == str(m.run["offers"][3]["price"]) and int(amount.text) > m.run["coins"]
		and amount.get_theme_color("font_color").r > amount.get_theme_color("font_color").g * 2,
		"affordable shop price stays bright and unaffordable price dims with a red amount")
	var lock := m.ui.find_child("Lock0", true, false) as Button
	check(lock.button_pressed and "Bloqueado" in lock.text and lock.has_node("LockIcon"), "locked shop offer has a pressed padlock and caption")
	var slots := m.ui.find_child("ShopWeaponSlots", true, false) as GridContainer
	var tile := m.ui.find_child("WeaponSlot0", true, false) as Button
	var border := tile.get_theme_stylebox("normal") as StyleBoxFlat
	check(slots != null and slots.get_child_count() == 6 and border != null and border.border_color == Data.RARITY_COLORS[1]
		and slots.find_children("SlotArt", "TextureRect", true, false).size() == 6
		and slots.find_children("WeaponSlot*", "Button", false, false).size() == 1,
		"shop displays six textured weapon slots and preserves the filled-slot rarity border")
	var tabs := m.ui.find_child("StatsTabs", true, false) as TabContainer
	tabs.current_tab = 1
	check(tabs.get_theme_stylebox("tab_selected") is StyleBoxTexture and tabs.get_theme_stylebox("tab_unselected") is StyleBoxTexture
		and tabs.get_child(1).visible and not tabs.get_child(0).visible, "textured shop tabs switch to secondary stats")
	var original_size := root.size
	var fits := true
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		await check_screen_layout(m, "shop at %s" % target)
		var offers := m.ui.find_child("Offers", true, false) as Control
		var inventory := m.ui.find_child("ShopInventory", true, false) as Control
		fits = fits and inventory != null and not offers.get_global_rect().intersects(inventory.get_global_rect())
	check(fits, "shop offers and bottom inventory do not overlap at either size")
	root.size = original_size
	if m.has_method("load_shop_art"):
		m.load_shop_art("res://missing-shop-art/")
	m.show_shop()
	var fallback := m.ui.find_child("Offer0", true, false) as Button
	check(correct and fallback.get_theme_stylebox("normal") is StyleBoxFlat and fallback.focus_mode != Control.FOCUS_NONE,
		"missing shop textures fall back to usable flat controls")
	if m.has_method("load_shop_art"):
		m.load_shop_art()
	m.show_menu()



# Measure in local coordinates; only visibility/framing uses the canvas transform.
static func text_overflows(page: Control, tolerance := 2.0) -> PackedStringArray:
	var failures := PackedStringArray()
	var viewport := page.get_viewport_rect()
	for c: Control in page.find_children("*", "Control", true, false):
		var rect := c.get_global_transform() * Rect2(Vector2.ZERO, c.size)
		if not c.is_visible_in_tree() or c.self_modulate.a == 0 or not viewport.intersects(rect):
			continue
		var frame: Control
		var ancestor := c.get_parent()
		var visible := rect
		while ancestor != page and ancestor is Control:
			var bounds: Rect2 = ancestor.get_global_transform() * Rect2(Vector2.ZERO, ancestor.size)
			if ancestor.clip_contents:
				visible = visible.intersection(bounds)
			if frame == null and (ancestor is Panel or ancestor is PanelContainer or ancestor is Button):
				frame = ancestor
			ancestor = ancestor.get_parent()
		if not visible.has_area():
			continue
		if c.has_meta("text_frame"):
			frame = c.get_meta("text_frame") as Control
		var captions := PackedStringArray()
		var space := c.size.min(c.get_meta("text_area", c.size))
		var font_key := "font"
		var wrap := TextServer.AUTOWRAP_OFF
		var trim := false
		var lines := 1
		if c is Label:
			if c.has_meta("text_ink"):
				var ink: Rect2 = c.get_meta("text_ink")
				if not Rect2(Vector2.ZERO, c.size).grow(tolerance).encloses(ink):
					failures.append("%s: %s ink %s outside %s" % [c.name, c.text, ink, c.size])
			if c.get_theme_color("font_color").a == 0:
				continue
			captions.append(c.text)
			wrap = c.autowrap_mode
			trim = c.clip_text or c.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING
			lines = c.get_line_count() if c.max_lines_visible < 0 else mini(c.get_line_count(), c.max_lines_visible)
			space -= c.get_theme_stylebox("normal").get_minimum_size()
		elif c is RichTextLabel:
			captions.append(c.get_parsed_text())
			font_key = "normal_font"
			wrap = c.autowrap_mode
			trim = c.scroll_active
			space -= c.get_theme_stylebox("normal").get_minimum_size()
		elif c is TabBar or c is TabContainer:
			var bar := c.get_tab_bar() as TabBar if c is TabContainer else c as TabBar
			var styles := ["tab_unselected", "tab_selected", "tab_disabled"]
			if bar.is_visible_in_tree():
				for i in bar.tab_count:
					if not bar.is_tab_hidden(i):
						var style: String = styles[2 if bar.is_tab_disabled(i) else int(i == bar.current_tab)]
						var area := bar.get_tab_rect(i).size - bar.get_theme_stylebox(style).get_minimum_size()
						check_text_extent(failures, bar, bar.get_tab_title(i), area, "font", wrap, 1, false, tolerance)
			continue
		elif c is Button:
			captions.append(c.text)
			space -= c.get_theme_stylebox("disabled" if c.disabled else "normal").get_minimum_size()
			trim = c.clip_text or c.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING
			if c.icon != null and not c.expand_icon:
				var cap := c.get_theme_constant("icon_max_width")
				space.x -= minf(cap, c.icon.get_width()) if cap > 0 else c.icon.get_width()
				space.x -= c.get_theme_constant("h_separation")
			if c is OptionButton:
				space.x -= c.get_theme_icon("arrow").get_width() + c.get_theme_constant("arrow_margin")
				for i in c.item_count:
					captions.append(c.get_item_text(i))
				var popup: PopupMenu = c.get_popup()
				if popup.visible:
					var area := Vector2(popup.size) - popup.get_theme_stylebox("panel").get_minimum_size()
					for i in c.item_count:
						var size := popup.get_theme_font("font").get_string_size(c.get_item_text(i), HORIZONTAL_ALIGNMENT_LEFT, -1, popup.get_theme_font_size("font_size"))
						if size.x > area.x + tolerance:
							failures.append("%s popup: %s %.1f > %.1f" % [c.name, c.get_item_text(i), size.x, area.x])
			elif c is CheckBox:
				space.x -= c.get_theme_icon("checked").get_width() + c.get_theme_constant("h_separation")
		elif c is LinkButton:
			captions.append(c.text)
		elif c.has_method("text_overflow_bounds"):
			var bounds: Array = c.text_overflow_bounds()
			var ink_tolerance := 0.0 if bounds.size() > 3 and bounds[3] else tolerance
			if not bounds[1].grow(ink_tolerance).encloses(bounds[0]):
				failures.append("%s: %s %s outside %s" % [c.name, bounds[2], bounds[0], bounds[1]])
		for caption in captions:
			if caption.is_empty():
				continue
			check_text_extent(failures, c, caption, space, font_key, wrap, lines, trim, tolerance)
			if frame != null:
				var limits := frame.get_global_transform() * Rect2(Vector2.ZERO, frame.size)
				if not limits.grow(tolerance).encloses(rect):
					failures.append("%s: %s rect %s outside %s %s" % [c.name, caption.c_escape(), rect, frame.name, limits])
	return failures


static func check_text_extent(out: PackedStringArray, c: Control, caption: String, area: Vector2,
		font_key: String, wrap: int, lines: int, trim: bool, tolerance: float) -> void:
	if trim or caption.is_empty():
		return
	var face := c.get_theme_font(font_key)
	var points := c.get_theme_font_size(font_key + "_size")
	var flags := TextServer.BREAK_MANDATORY
	match wrap:
		TextServer.AUTOWRAP_ARBITRARY: flags |= TextServer.BREAK_GRAPHEME_BOUND
		TextServer.AUTOWRAP_WORD: flags |= TextServer.BREAK_WORD_BOUND
		TextServer.AUTOWRAP_WORD_SMART: flags |= TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var measured := face.get_multiline_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT,
		-1.0 if not wrap else area.x, points, lines if c is Label and c.max_lines_visible >= 0 else -1, flags)
	if c is RichTextLabel:
		measured.y = c.get_content_height() # Includes styled spans and line separation.
	else:
		measured.y += maxi(0, lines - 1) * c.get_theme_constant("line_spacing")
	if measured.x > area.x + tolerance or measured.y > area.y + tolerance:
		out.append("%s: %s %s > %s" % [c.name, caption.c_escape(), measured, area])


func audit_text(m, caption: String) -> void:
	await process_frame
	await process_frame
	var page := m.ui.find_child("ScreenUI", true, false) as Control
	var offenders := text_overflows(page) if page != null else PackedStringArray(["missing ScreenUI"])
	check(offenders.is_empty(), "text overflow %s at %s: %s" % [caption, root.size, "; ".join(offenders)])


func test_results(m) -> void:
	const DEFEAT := "screens/defeat_result"
	const VICTORY := "screens/victory_result"
	var skull: Texture2D = m.market_texture(DEFEAT)
	var trophy: Texture2D = m.market_texture(VICTORY)
	check(skull != null and trophy != null and skull.get_size() == Vector2(256, 256)
		and trophy.get_size() == skull.get_size(), "S38: both emblems are equal 256 px squares")
	var original_size := root.size
	for won in [false, true]:
		for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
			root.size = target
			m.new_run("burrito", "rodillo", 3)
			m.run.merge({"wave": 10 if won else 7, "kills": 99999, "coins_earned": 999999, "level": 99}, true)
			m.best = 12345678
			m.end_run(won)
			var page := m.ui.find_child("ResultScreen", true, false) as Control
			var title := page.find_child("ResultTitle", true, false) as Label if page else null
			var hero := page.find_child("HeroTitle", true, false) as Label if page else null
			var emblem := page.find_child("ResultEmblem", true, false) as TextureRect if page else null
			check(title != null and title.text == ("¡VICTORIA!" if won else "¡HAS CAÍDO!")
				and title.get_child_count() == 1 and hero != null and hero.text == "El Burrito"
				and emblem != null and emblem.texture == (trophy if won else skull), "S38: curved title, hero and emblem")
			var expected := [["RONDAS SUPERADAS" if won else "RONDA ALCANZADA", "10 / 10" if won else "7 / 10"],
				["ZOMBIS ELIMINADOS", "99999"], ["MONEDAS GANADAS", "999999"], ["NIVEL FINAL", "99"],
				["PICANTE", "3 · DE ÁRBOL"], ["MEJOR PUNTUACIÓN", "12345678"]]
			var rows := page.find_child("ResultRows", true, false) if page else null
			var matches := rows != null and rows.get_child_count() == expected.size()
			if matches:
				for i in expected.size():
					var row := rows.get_child(i)
					matches = matches and row.get_node("Icon").texture != null \
						and row.get_node("Caption").text == expected[i][0] and row.get_node("Value").text == expected[i][1]
			check(matches, "S38: six illustrated rows with exact captions and values")
			await audit_text(m, "S38 stressed victory" if won else "S38 stressed defeat")
			var primary := m.ui.find_child("ResultPrimary", true, false) as Button
			check(primary != null and primary.text == ("JUGAR DE NUEVO" if won else "REINTENTAR")
				and root.gui_get_focus_owner() == primary, "S38: correct primary action has focus")
			var escape := InputEventKey.new()
			escape.keycode = KEY_ESCAPE
			escape.pressed = true
			root.push_input(escape)
			check(m.state == "over", "S38: Esc preserves the result screen")
			if primary:
				primary.pressed.emit()
			check(m.state == "select_character" if won else (m.state == "wave" and m.run["wave"] == 1
				and m.run["ch"]["id"] == "burrito" and m.run["starter"] == "rodillo" and m.run["danger"] == 3),
				"S38: play again opens selection; retry preserves the loadout")
			m.state = "wave"
			m.end_run(won)
			var menu := m.ui.find_child("ResultMenu", true, false) as Button
			if menu and menu.text == "MENÚ PRINCIPAL":
				menu.pressed.emit()
			check(m.state == "menu", "S38: secondary action returns to main menu")
	m.new_run("pastor")
	m.end_run(true)
	var confetti: Control = m.ui.find_child("ResultConfetti", true, false)
	var pattern: PackedVector4Array = confetti.papers if confetti else PackedVector4Array()
	m.new_run("burrito")
	m.end_run(true)
	confetti = m.ui.find_child("ResultConfetti", true, false)
	check(confetti != null and not pattern.is_empty() and pattern.size() <= 36 and confetti.papers == pattern,
		"S38: victory confetti is bounded and repeats its seeded pattern")
	m.market_textures[VICTORY] = null
	m.new_run("pastor")
	m.end_run(true)
	var flat := m.ui.find_child("FlatResultMenu", true, false) as Button
	var flat_summary: bool = screen_has_label(m, "Monedas ganadas: 0   ·   Nivel: 1") \
		and m.ui.find_child("ResultScreen", true, false) == null
	if flat and flat.text == "Volver al menú":
		flat.pressed.emit()
	check(flat_summary and m.state == "menu",
		"S38: missing art preserves the flat summary and menu action")
	m.market_textures[VICTORY] = trophy
	root.size = original_size


static func overflow_run(m) -> Array:
	m.new_run("pastor", "", 5)
	m.run["wave"] = 9
	m.run["coins"] = 99999
	m.run["score"] = 1234567
	m.run["coin_reserve"] = 9999
	m.run["harvest_paid"] = 9999
	m.run["level"] = 99
	m.run["bonus"]["hp"] = 999 - m.max_hp() + m.run["bonus"].get("hp", 0)
	m.run["p"]["hp"] = 999.0
	var weapons: Array = Data.WEAPONS.values()
	weapons.sort_custom(func(a, b): return a.name.length() > b.name.length())
	m.run["weapons"].clear()
	for w in weapons.slice(0, 6):
		m.run["weapons"].append(m.weapon_slot(w.id, 4, w.price))
	m.recompute_weapon_classes()
	for item in Data.ITEMS.slice(0, 14):
		m.run["items"][item.id] = 9
	return weapons


static func overflow_offers(m, weapons: Array, i: int) -> void:
	m.run["offers"] = []
	for j in 4:
		var weapon := (i + j) % 2 == 0
		var ref: Dictionary = weapons[(i + j) % weapons.size()] if weapon else Data.ITEMS[(i + j) % Data.ITEMS.size()]
		var offer: Dictionary = m.make_offer("weapon" if weapon else "item", ref,
			ref.price if weapon else Data.ITEM_PRICES[ref.rarity - 1], 4)
		offer.price = 999
		offer.locked = j < 2
		offer.sold = i == 23 and j == 3
		m.run["offers"].append(offer)
	m.show_shop()


static func overflow_upgrades(m, index: int) -> void:
	m.state = "levelup"
	m.run["pending_upgrades"] = [99]
	m.run["upgrade_total"] = 1
	m.run["upgrade_offers"] = []
	for tier in range(1, 5):
		var card: Dictionary = Data.UPGRADES[index].duplicate(true)
		card["tier"] = tier
		for key in card.mods:
			card.mods[key] *= tier
		m.run["upgrade_offers"].append(card)
	var bonus: Dictionary = m.run["bonus"]
	var key: String = Data.UPGRADES[index].mods.keys()[0]
	var previous: float = bonus.get(key, 0.0)
	if key != "hp":
		bonus[key] = 25.0 if key in ["armor", "regen"] else 1.23
	m.show_levelup()
	bonus[key] = previous


func check_stat_margins(m, tab: int, caption: String) -> void:
	var tabs := m.ui.find_child("StatsTabs", true, false) as TabContainer
	var bar := tabs.get_tab_bar()
	var font := bar.get_theme_font("font")
	var points := bar.get_theme_font_size("font_size")
	var roomy := true
	for i in tabs.get_tab_count():
		var width := font.get_string_size(tabs.get_tab_title(i), HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
		roomy = roomy and bar.get_tab_rect(i).size.x >= width + 64
	check(roomy, caption + ": both stat tab captions have room inside the art")
	var values := tabs.find_children("StatValue_*", "Label", true, false)
	var right := (tabs.get_global_transform() * tabs.size).x
	var gutter := tabs.get_global_transform().x.length() * 20
	var padded := true
	var visible_count := 0
	for value: Label in values:
		if value.is_visible_in_tree():
			visible_count += 1
			padded = padded and right - (value.get_global_transform() * value.size).x >= gutter - 0.5
	check(padded and tabs.current_tab == tab and visible_count == [8, 9][tab],
		caption + ": every visible stat value has a right gutter")


func same_button_silhouette(dark: Image, gold: Image) -> bool:
	for y in dark.get_height():
		for x in dark.get_width():
			if dark.get_pixel(x, y).a8 != gold.get_pixel(x, y).a8:
				return false
	return true


func check_ornate_action(m, button: Button, peer: Button, target: Vector2i) -> void:
	var normal := button.get_theme_stylebox("normal") as StyleBoxTexture
	var textured: bool = normal != null and normal.texture != m.market_texture("button_normal")
	for mode in ["normal", "hover", "pressed", "hover_pressed"]:
		var face := button.get_theme_stylebox(mode) as StyleBoxTexture
		textured = textured and face != null and face.texture == normal.texture
		for side in 4:
			textured = textured and face.get_texture_margin(side) == Data.UI_BUTTON_MARGINS[side]
	var focus := button.get_theme_stylebox("focus")
	var centered: bool = button.alignment == HORIZONTAL_ALIGNMENT_CENTER
	var same_size := peer == null or button.size.is_equal_approx(peer.size)
	check(textured and focus is StyleBoxEmpty and centered and same_size,
		"%s uses the ornate gold face in all active states without covering its frame at %s" % [button.name, target])


static func class_fixture(m, weapon_ids: Array) -> void:
	m.run["weapons"].clear()
	for id in weapon_ids:
		m.run["weapons"].append(m.weapon_slot(id, 1, Data.WEAPONS[id].price))
	m.recompute_weapon_classes()


func check_class_chips(m, panel_name: String, prefix: String, count: int) -> void:
	var panel := m.ui.find_child(panel_name, true, false) as Control
	var chips: Array = panel.find_children(prefix + "*", "PanelContainer", true, false) if panel else []
	var allowed := RegEx.create_from_string(r"^[\p{L}\p{N}\p{P} +%]+$")
	var failures := PackedStringArray()
	if chips.size() != count:
		failures.append("found %d" % chips.size())
	var seen: Array[Rect2] = []
	for chip: PanelContainer in chips:
		var panel_rect := panel.get_global_transform() * Rect2(Vector2.ZERO, panel.size)
		var chip_rect := chip.get_global_transform() * Rect2(Vector2.ZERO, chip.size)
		# The headless viewport may keep canvas units independent of window size.
		var ui_scale := panel.get_global_transform().y.length()
		if chip_rect.size.y < 64.0 * ui_scale - 0.5 or chip_rect.size.y > 72.0 * ui_scale + 0.5:
			failures.append("%s height %s" % [chip.name, chip_rect.size.y])
		var index := seen.size()
		if index > 0 and absf(chip_rect.size.x - seen[0].size.x) > 0.5:
			failures.append("%s unequal width (%s vs %s)" % [chip.name, chip_rect.size.x, seen[0].size.x])
		if index % 2 == 1 and (absf(chip_rect.position.y - seen[index - 1].position.y) > 0.5 or chip_rect.position.x <= seen[index - 1].end.x):
			failures.append("%s not beside its peer" % chip.name)
		if index >= 2 and (absf(chip_rect.position.x - seen[index - 2].position.x) > 0.5 or chip_rect.position.y <= seen[index - 2].end.y):
			failures.append("%s not below its peer" % chip.name)
		seen.append(chip_rect)
		if not panel_rect.encloses(chip_rect):
			failures.append("%s %s outside %s" % [chip.name, chip_rect, panel_rect])
		var icon := chip.find_child("ClassIcon", true, false) as TextureRect
		var id := String(chip.name).trim_prefix(prefix)
		var icon_path := "res://assets/icons/classes/%s.png" % id
		if icon == null or icon.texture == null or icon.texture.resource_path != icon_path:
			failures.append("%s missing class icon" % chip.name)
		else:
			var icon_rect := icon.get_global_transform() * Rect2(Vector2.ZERO, icon.size)
			if not chip_rect.grow(-6.0 * ui_scale + 0.5).encloses(icon_rect) or icon_rect.size.x < 40.0 * ui_scale - 0.5:
				failures.append("%s class icon is too small or lacks padding" % chip.name)
		var heading := chip.find_child("ClassName", true, false) as Label
		if heading == null or heading.get_theme_font_size("font_size") < 22:
			failures.append("%s missing readable heading" % chip.name)
		var padded := chip_rect.grow(-6.0 * ui_scale + 0.5)
		for label: Label in chip.find_children("*", "Label", true, false):
			if label.name == "ClassBonus" and label.get_theme_font_size("font_size") * label.get_global_transform().y.length() < 18.0 * ui_scale - 0.1:
				failures.append("%s undersized bonus" % chip.name)
			if not padded.encloses(label.get_global_transform() * Rect2(Vector2.ZERO, label.size)):
				failures.append("%s lacks padding for %s" % [chip.name, label.name])
			if allowed.search(label.text) == null:
				failures.append("unexpected text: %s" % label.text)
	check(failures.is_empty(), "%s: %d readable, emoji-free class chips inside panel at %s: %s"
		% [panel_name, count, root.size, "; ".join(failures)])


# Four bonuses would normally require eight slots. Stress the UI independently of class rules.
static func force_four_class_bonuses(m) -> void:
	m.run["class_counts"] = {"utensilios": 2, "callejeras": 2, "pesadas": 2, "veloces": 2}


func test_class_chip_layout(m) -> void:
	for id: String in Data.WEAPON_CLASSES:
		var path := "res://assets/icons/classes/%s.png" % id
		var texture := load(path) as Texture2D if ResourceLoader.exists(path) else null
		check(texture != null and texture.get_size() == Vector2(128, 128), "%s has a loadable 128×128 class icon" % id)
	var original_size := root.size
	m.set_process(false)
	m.selected_character = "pastor"
	m.selected_weapon = "pinas"
	m.show_weapon_select()
	var preview_class := m.ui.find_child("WeaponStat3", true, false) as Label
	var preview_labels: Array = preview_class.get_parent().find_children("*", "Label", true, false) if preview_class else []
	check(preview_labels.size() == 1 and preview_class.text.contains("CALLEJERAS")
		and preview_class.get_parent().has_node("ClassIcon"),
		"weapon preview class chip has a readable text label and a class icon")
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = target
		var weapons := overflow_run(m)
		class_fixture(m, ["cuchillo", "sarten", "pinas", "frijolera", "hacha_carnicero", "canon_arroz"])
		m.show_pause()
		await audit_text(m, "three active classes in pause")
		check_class_chips(m, "PauseClasses", "PauseClass_", 3)
		m.close_pause()
		force_four_class_bonuses(m)
		m.show_pause()
		await audit_text(m, "four active classes and six weapons in pause")
		check_class_chips(m, "PauseClasses", "PauseClass_", 4)
		var weapons_panel := m.ui.find_child("PauseWeapons", true, false) as Control
		var panel := m.ui.find_child("PauseClasses", true, false) as Control
		var rows: Array = weapons_panel.find_children("WeaponRow*", "Control", false, false) if weapons_panel else []
		var fits := rows.size() == 6 and panel != null and weapons_panel.get_global_rect().end.y <= panel.get_global_rect().position.y
		var bottom := 0.0
		for row: Control in rows:
			var bounds := row.get_global_rect()
			var icon := row.get_node("WeaponTile") as Control
			var badge := row.get_node("TierBadge") as Control
			var plate := row.get_node("WeaponPlate") as Control
			fits = fits and bounds.position.y >= bottom and weapons_panel.get_global_rect().encloses(bounds) \
				and bounds.encloses(icon.get_global_rect()) and plate.get_global_rect().encloses(badge.get_global_rect()) \
				and icon.get_global_rect().end.x < plate.get_global_rect().position.x
			bottom = bounds.end.y
		check(fits, "six pause weapon rows contain their icons and tier badges without overlap at %s" % target)
		m.close_pause()
		m.state = "shop"
		overflow_offers(m, weapons, 0)
		await audit_text(m, "four weapon classes in shop")
		check_class_chips(m, "ShopClasses", "ShopClass_", 4)
		class_fixture(m, ["cuchillo", "sarten", "pinas", "machete_adobo", "hacha_carnicero", "latigo_churro"])
		m.show_shop()
		await audit_text(m, "five weapon classes in shop")
		check_class_chips(m, "ShopClasses", "ShopClass_", 5)
		class_fixture(m, ["cuchillo", "cuchillo", "sarten", "sarten", "pinas", "frijolera"])
		m.show_shop()
		await audit_text(m, "two-digit class bonus in shop")
		check_class_chips(m, "ShopClasses", "ShopClass_", 2)
	root.size = original_size
	m.set_process(true)


func test_text_overflow(m) -> void:
	await test_class_chip_layout(m)
	var original_size := root.size
	var original_best: int = m.best
	var original_tab: int = m.stats_tab
	var original_danger: int = m.selected_danger
	var original_hero_index: int = m.menu_card_index
	m.set_process(false)
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		m.best = 1234567
		for i in Data.CHARACTERS.size():
			m.menu_card_index = i
			m.show_menu()
			await audit_text(m, "menu " + Data.CHARACTERS[i].id)
		var play := m.ui.find_child("Play", true, false) as Button
		var options := m.ui.find_child("Options", true, false) as Button
		check_ornate_action(m, play, options, target)
		play.pressed.emit()
		await audit_text(m, "mode select")
		check_ornate_action(m, m.ui.find_child("ModeNext", true, false), null, target)
		m.show_menu()
		m.show_options()
		await audit_text(m, "options")
		m.select_options_tab("gameplay")
		await audit_text(m, "options Jugabilidad")
		for option: OptionButton in m.ui.find_children("*", "OptionButton", true, false):
			option.show_popup()
			await audit_text(m, "options popup " + String(option.name))
			option.get_popup().hide()
		m.show_how_to()
		await audit_text(m, "help")
		for hero in Data.CHARACTERS:
			m.selected_character = hero.id
			m.show_character_select()
			await audit_text(m, "hero " + hero.id)
			m.show_weapon_select()
			for id in hero.weapons:
				m.ui.find_child("WeaponGrid", true, false).get_node(id).pressed.emit()
				await audit_text(m, "weapon " + hero.id + "/" + id)
		for danger in Data.DANGER.size():
			m.selected_danger = danger
			m.show_danger_select()
			await audit_text(m, "Picante %d selected" % danger)
		var weapons := overflow_run(m)
		for tab in 2:
			m.stats_tab = tab
			m.show_pause()
			await audit_text(m, "pause tab %d" % tab)
			if tab == 0:
				check_ornate_action(m, m.ui.find_child("Continue", true, false),
					m.ui.find_child("Restart", true, false), target)
			check_stat_margins(m, tab, "pause tab %d at %s" % [tab, target])
			m.close_pause()
		for i in Data.UPGRADES.size():
			overflow_upgrades(m, i)
			await audit_text(m, "level-up %s I–IV" % Data.UPGRADES[i].id)
		m.state = "shop"
		for i in [0, 1, 4, 9, 14, 23, 34]:
			m.stats_tab = i % 2
			overflow_offers(m, weapons, i)
			await audit_text(m, "shop offers %d tab %d" % [i, m.stats_tab])
			if i < 2:
				check_stat_margins(m, i % 2, "shop tab %d at %s" % [i % 2, target])
		var items: Control = m.ui.find_child("ShopItemSlots", true, false)
		var scroll := items.get_parent().get_parent() as ScrollContainer
		scroll.scroll_vertical = 200
		await audit_text(m, "shop inventory scrolled")
		m.open_weapon_popup(0)
		await audit_text(m, "shop equipped weapon")
		for won in [false, true]:
			m.state = "wave"
			m.end_run(won)
			await audit_text(m, "victory" if won else "defeat")
		var boss_id: String = Data.BOSSES.keys()[0]
		for id in Data.BOSSES:
			if Data.BOSSES[id].name.length() > Data.BOSSES[boss_id].name.length():
				boss_id = id
		var boss := setup_boss(m, boss_id, 5)
		overflow_run(m)
		m.run["enemies"] = [boss]
		m.run["wave"] = 10
		m.run["xp"] = Data.xp_to_next(99) - 1
		boss.hp = boss.max_hp * 0.1
		m.add_floater(m.run["p"]["pos"], "¡SUBISTE DE NIVEL!", "levelup")
		var hud_art: Dictionary = m.hud_art
		m.audit_hud_text = true
		for mode in ["HUD timer", "HUD boss", "HUD without icon textures"]:
			m.run["time_left"] = 99.0 if mode == "HUD timer" else INF
			if mode == "HUD without icon textures":
				m.hud_art = {}
			m.queue_redraw()
			await process_frame
			await process_frame
			var pause_only := false
			for caption: String in m.hud_captions:
				pause_only = pause_only or caption.begins_with("PTS") or caption.begins_with("Picante")
			check(m.hud_captions.size() >= 8 and not pause_only and m.hud_text_overflows.is_empty(),
				"%s text overflow at %s (%d spans): %s" % [mode, target, m.hud_text_count, "; ".join(m.hud_text_overflows)])
		m.audit_hud_text = false
		m.hud_art = hud_art
	root.size = original_size
	m.best = original_best
	m.stats_tab = original_tab
	m.selected_danger = original_danger
	m.menu_card_index = original_hero_index


func check_screen_layout(m, caption: String) -> void:
	await process_frame
	await process_frame
	var screen := m.ui.find_child("ScreenUI", true, false) as Control
	var viewport := Rect2(0, 0, Data.W, Data.H).grow(1.0)
	var outside := PackedStringArray()
	if screen != null:
		for child in screen.find_children("*", "Control", true, false):
			var control := child as Control
			if not control.is_visible_in_tree():
				continue
			var parent := control.get_parent()
			while parent != screen and not (parent is ScrollContainer):
				parent = parent.get_parent()
			var rect := control.get_global_transform() * Rect2(Vector2.ZERO, control.size)
			if parent == screen and not viewport.encloses(rect):
				outside.append("%s %s" % [control.name, rect])
	check(screen != null and screen.get_child_count() > 0 and outside.is_empty(), caption + " fits the base viewport: " + ", ".join(outside))


func test_market_screens(m) -> void:
	var folder := "res://assets/ui/screens/"
	var sizes_ok := true
	for i in range(1, 7):
		var path := folder + "help_%d.png" % i
		var image := Image.load_from_file(path) if FileAccess.file_exists(path) else null
		sizes_ok = sizes_ok and image != null and image.get_size() == Vector2i(128, 128)
	check(sizes_ok, "screen art exports six 128px help icons")
	var original_size := root.size
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(2240, 1260)]:
		root.size = target
		m.show_menu()
		m.ui.find_child("HowTo", true, false).pressed.emit()
		await check_screen_layout(m, "help at %s" % target)
		var help: Control = m.ui.find_child("HelpPanel", true, false)
		var rows := help.find_children("HelpRow*", "Panel", false, false)
		var lessons := ["MUÉVETE CON WASD O LAS FLECHAS", "TUS ARMAS APUNTAN Y ATACAN SOLAS",
			"RECOGE FICHAS DORADAS: DAN MONEDAS Y EXPERIENCIA", "SUBE DE NIVEL Y ELIGE UNA MEJORA",
			"COMPRA ARMAS Y OBJETOS EN LA TIENDA", "SOBREVIVE 10 RONDAS Y VENCE AL JEFE FINAL"]
		var ordered := rows.size() == 6
		for i in rows.size():
			ordered = ordered and rows[i].get_node("Icon").texture.get_image().get_size() == Vector2i(128, 128) \
				and rows[i].get_node("Icon").texture.get_image().get_pixel(64, 64).is_equal_approx(Image.load_from_file(folder + "help_%d.png" % (i + 1)).get_pixel(64, 64)) \
				and rows[i].get_node("Number").text == str(i + 1) and rows[i].get_node("Lesson").text == lessons[i]
		check(ordered and m.ui.find_child("CloseHelp", true, false).has_focus(), "help displays six numbered lessons with ordered icons and focused back")
		m.new_run("burrito", "", 2)
		m.set_run_paused(true)
		await check_screen_layout(m, "pause at %s" % target)
		await audit_text(m, "Burrito Tanque pause at %s" % target)
		var pause: PanelContainer = m.ui.find_child("PausePanel", true, false)
		var resume: Button = pause.find_child("Continue", true, false)
		check(pause.get_theme_stylebox("panel") is StyleBoxTexture and resume.has_focus()
			and pause.find_child("StatsTabs", true, false).get_tab_title(1) == "Secundaria"
			and pause.find_child("WeaponHeading", true, false).text == "ARMAS (1/6)", "pause has a framed loadout, stat tabs and focused continue")
		var summary := pause.find_child("RunSummary", true, false) as Label
		var ribbon := pause.get_parent().get_node("Ribbon") as TextureRect
		check(summary.text.contains("Burrito Tanque") and summary.text.contains("Serrano")
			and summary.get_global_rect().position.y >= ribbon.get_global_rect().end.y + 8,
			"pause subtitle clears the ribbon tails at %s" % target)
		var gold: Texture2D = m.shop_art["gold_button"]
		var initial := (pause.find_child("Speed1", true, false) as Button).size
		for item in [["Speed1_5", 1.5], ["Speed2", 2.0], ["Speed1", 1.0]]:
			var speed := pause.find_child(item[0], true, false) as Button
			speed.pressed.emit()
			await process_frame
			check(Engine.time_scale == item[1] and speed.button_pressed, "pause selects %sx" % item[1])
			var pressed := speed.get_theme_stylebox("pressed") as StyleBoxTexture
			var hover_pressed := speed.get_theme_stylebox("hover_pressed") as StyleBoxTexture
			check(pressed != null and hover_pressed != null and pressed.texture == gold
				and hover_pressed.texture == gold and speed.size == initial,
				"pause %sx uses the gold skin without resizing at %s" % [item[1], target])
		pause.find_child("PauseOptions", true, false).pressed.emit()
		m.ui.find_child("CloseOptions", true, false).pressed.emit()
		m.ui.find_child("Continue", true, false).pressed.emit()
		check(not m.paused and m.state == "wave", "pause options returns to a working continue button")
	root.size = original_size
	var restored: Dictionary = m.market_textures.duplicate()
	m.market_textures["screens/help_6"] = null
	m.load_shop_art("res://unavailable")
	m.show_menu()
	m.show_how_to()
	var flat_help: bool = m.ui.find_child("HelpPanel", true, false) is PanelContainer
	m.show_menu()
	m.new_run("pastor")
	m.set_run_paused(true)
	check(flat_help and m.ui.find_child("PausePanel", true, false).get_theme_stylebox("panel") is StyleBoxFlat,
		"missing art keeps flat help and pause usable")
	m.set_run_paused(false)
	m.market_textures = restored
	m.load_shop_art()


func test_screen_layouts(m) -> void:
	m.set_process(false)
	m.set_run_paused(true)
	await check_screen_layout(m, "pause")
	m.show_options()
	await check_screen_layout(m, "options")
	m.close_options()
	m.set_run_paused(false)
	m.gain_xp(Data.xp_to_next(m.run["level"]))
	m.end_wave()
	await check_screen_layout(m, "level-up")
	m.choose_upgrade(0)
	await check_screen_layout(m, "shop")
	m.ui.find_child("WeaponSlot0", true, false).pressed.emit()
	await check_screen_layout(m, "shop weapon popup")
	m.end_run(false)
	await check_screen_layout(m, "game over")
	m.state = "wave"
	m.end_run(true)
	await check_screen_layout(m, "victory")
	m.show_menu()
	await check_screen_layout(m, "main menu")
	m.show_how_to()
	await check_screen_layout(m, "how-to-play")
	m.begin_selection()
	m.ui.find_child("pastor", true, false).pressed.emit()
	await check_screen_layout(m, "character select")
	m.show_weapon_select()
	await check_screen_layout(m, "starting-weapon select")
	m.show_danger_select()
	var original_size := root.size
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		await check_screen_layout(m, "Picante select at %s" % target)
	root.size = original_size


func test_display_geometry(m) -> void:
	var viewport := Vector2(Data.W, Data.H)
	check(viewport == Vector2(1920, 1080)
		and ProjectSettings.get_setting("display/window/size/viewport_width") == 1920
		and ProjectSettings.get_setting("display/window/size/viewport_height") == 1080, "16:9 base viewport agrees with game data")
	check(ProjectSettings.get_setting("display/window/size/window_width_override") == 1280
		and ProjectSettings.get_setting("display/window/size/window_height_override") == 720
		and ProjectSettings.get_setting("display/window/stretch/mode") == "canvas_items"
		and ProjectSettings.get_setting("display/window/stretch/aspect") == "keep", "default window is 720p with aspect-preserving canvas stretch")
	var screen := m.ui.find_child("ScreenUI", true, false) as Control
	check(screen != null and (screen.size * screen.scale).is_equal_approx(viewport), "screen-space controls fill the base viewport at readable scale")
	if not m.has_method("world_transform") or not m.has_method("hud_transform"):
		check(false, "full arena fits centered between the screen-space HUD panels")
		return
	var previous_view: Variant = m.settings.get("view")
	m.settings["view"] = "full"
	var world: Transform2D = m.world_transform()
	var hud: Transform2D = m.hud_transform()
	var arena := world * Data.ARENA_RECT
	var frame := world * Data.ARENA_RECT.grow(10)
	check(Rect2(Vector2.ZERO, viewport).encloses(frame)
		and arena.get_center().is_equal_approx(viewport / 2.0)
		and world.x.x > 0.65 and world.x.x < 0.70 and is_equal_approx(world.x.x, world.y.y)
		and hud == Transform2D.IDENTITY
		and m.hud_bounds(&"vitals", viewport).end.x < frame.position.x
		and frame.end.x < m.hud_bounds(&"round", viewport).position.x,
		"full arena fits centered between the screen-space HUD panels")
	m.settings["view"] = "follow"
	m.new_run("pastor")
	var camera_ok := true
	var center := Data.ARENA_RECT.get_center()
	var half := viewport / 2.0
	for offset in [Vector2(33, 45), Vector2(48, 48) - center, center - Vector2(48, 48)]:
		var player: Vector2 = center + offset
		m.run["p"]["pos"] = player
		var camera: Transform2D = m.world_transform()
		var visible := camera.affine_inverse() * Rect2(Vector2.ZERO, viewport)
		var bounds := Data.ARENA_RECT.grow(10)
		camera_ok = camera_ok and visible.size.is_equal_approx(viewport) and bounds.encloses(visible) \
			and visible.get_center().is_equal_approx(player.clamp(bounds.position + half, bounds.end - half)) \
			and m.hud_transform() == hud
	check(camera_ok, "follow camera tracks the player at unit zoom and clamps at the outer frame without moving the HUD")
	m.settings["view"] = previous_view
	m.show_menu()


func test_menu_rotation() -> void:
	var m = load("res://main.tscn").instantiate()
	m.save_best = false
	m.stats.path = ""
	m.bindings.path = ""
	root.add_child(m)
	var titles := ["El Taco", "El Burrito", "El Churro", "El Elote", "La Quesadilla"]
	var period: float = Data.new().get_script().get_script_constant_map().get("MENU_CARD_PERIOD", 0.0)
	check(period == 30.0 and m.has_method("advance_menu_card"), "menu cycles on a 30-second clock")
	if not m.has_method("advance_menu_card"):
		m.free()
		return
	m.set_process(false)
	m.show_menu()
	var focus := root.gui_get_focus_owner()
	var pastor := Image.load_from_file("res://assets/ui/cards/pastor_card.png").get_size()
	for i in 6:
		var hero: Dictionary = Data.CHARACTERS[i % 5]
		var card: Node = m.ui.find_child("MenuHero", true, false)
		var art := card.get_node("HeroArt") as TextureRect
		check(card.get_node("HeroTitle").text == titles[i % 5] and card.get_node("HeroNumber").text == str(i % 5 + 1),
			"menu hero %d shows the expected number and title" % i)
		var path := "res://assets/ui/cards/%s_card.png" % hero.id
		check(FileAccess.file_exists(path) and art.texture != null and art.texture == m.market_texture("cards/" + hero.id + "_card")
			and art.texture.get_size() == Vector2(pastor), "menu uses the matching, same-size card illustration")
		if i == 5:
			break
		m.advance_menu_card(29.6 if i != 0 else 29.0)
		if i == 0:
			check(m.ui.find_child("MenuHero", true, false) == card and root.gui_get_focus_owner() == focus,
				"card and focus stay put until the period elapses")
			for screen in ["Options", "HowTo"]:
				m.ui.find_child(screen, true, false).pressed.emit()
				m.advance_menu_card(90.0)
				m.show_menu()
				check(m.ui.find_child("MenuHero", true, false).get_node("HeroNumber").text == "1",
					"rotation pauses on " + screen)
			focus = root.gui_get_focus_owner()
			m.advance_menu_card(1.0)
		m.advance_menu_card(0.2)
		var outgoing: Node = m.ui.find_child("MenuHeroOutgoing", true, false)
		var incoming: Node = m.ui.find_child("MenuHero", true, false)
		check(outgoing != null and incoming != null and is_equal_approx(outgoing.modulate.a, 0.5)
			and is_equal_approx(incoming.modulate.a, 0.5), "both heroes are visible halfway through the fade")
		if i == 0:
			m.show_options()
			m.advance_menu_card(60.0)
			await process_frame
			await process_frame
			m.close_options()
			focus = root.gui_get_focus_owner()
			incoming = m.ui.find_child("MenuHero", true, false)
			check(is_equal_approx(incoming.modulate.a, 0.5), "an interrupted fade resumes where it left off")
		m.advance_menu_card(0.2)
		check(m.ui.find_child("MenuHeroOutgoing", true, false) == null and incoming.modulate.a == 1.0
			and root.gui_get_focus_owner() == focus, "fade finishes without disturbing keyboard focus")
	m.market_textures["cards/pastor_card"] = null
	m.market_textures["cards/pastor_portrait"] = null
	m.show_menu()
	check(m.ui.find_child("HeroArt", true, false).texture == m.tex["pastor"], "missing card and portrait use existing hero art")
	m.free()


func test_hero_cards(m) -> void:
	var files_ok := true
	var mapping_ok := true
	var geometry_ok := true
	m.show_menu()
	for i in Data.CHARACTERS.size():
		var id: String = Data.CHARACTERS[i].id
		var path := "res://assets/ui/cards/%s_card.png" % id
		var image := Image.load_from_file(path) if FileAccess.file_exists(path) else null
		files_ok = files_ok and image != null and image.get_size() == Vector2i(520, 780) \
			and image.detect_alpha() == Image.ALPHA_BLEND and image.get_used_rect().end.y == 768
		var art: TextureRect = m.ui.find_child("MenuHero", true, false).get_node("HeroArt")
		mapping_ok = mapping_ok and art.texture != null and art.texture == m.market_texture("cards/" + id + "_card")
		geometry_ok = hero_art_fits(art, m.ui.find_child("LoteriaFrame", true, false),
			art.get_parent().get_node("HeroNumber"), art.get_parent().get_node("HeroTitle")) and geometry_ok
		m.advance_menu_card(Data.MENU_CARD_PERIOD + 0.4)
	m.show_character_select()
	for hero in Data.CHARACTERS:
		var face: Control = m.ui.find_child("CharacterGrid", true, false).get_node("%s/Face" % hero.id)
		var art := face.get_node("Portrait") as TextureRect
		mapping_ok = mapping_ok and art.texture != null \
			and art.texture == m.market_texture("cards/" + hero.id + "_card")
		geometry_ok = hero_art_fits(art, face.get_node("Loteria"), face.get_node("Number"),
			face.get_children().back()) and geometry_ok
	check(files_ok, "five 520×780 hero cards have alpha and the same baseline")
	check(mapping_ok, "menu and selector use each hero's matching card illustration")
	check(geometry_ok, "hero art fits inside the frame and clears badges and ribbons at 1080p and 720p")
	var saved: Dictionary = m.market_textures.duplicate()
	var fallback_ok := true
	var portrait: Texture2D = m.market_texture("cards/pastor_portrait")
	m.market_textures["cards/pastor_card"] = null
	for expected in [portrait, m.tex["pastor"]]:
		m.show_menu()
		var menu: TextureRect = m.ui.find_child("MenuHero", true, false).get_node("HeroArt")
		m.show_character_select()
		var select: TextureRect = m.ui.find_child("CharacterGrid", true, false).get_node_or_null("pastor/Face/Portrait")
		fallback_ok = fallback_ok and expected != null and menu.texture == expected and select != null and select.texture == expected
		m.market_textures["cards/pastor_portrait"] = null
	m.market_textures = saved
	check(fallback_ok, "both screens fall back from a missing card to the portrait, then to hero art")


func hero_art_fits(art: Control, frame: Control, badge: Control, ribbon: Control) -> bool:
	var frame_rect := frame.get_global_rect()
	var opening := Rect2(frame_rect.position + frame_rect.size * Data.UI_CARD_OPENING.position,
		frame_rect.size * Data.UI_CARD_OPENING.size)
	var badge_area := Rect2(frame_rect.position + frame_rect.size * Data.UI_CARD_BADGE.position,
		frame_rect.size * Data.UI_CARD_BADGE.size).merge(badge.get_global_rect())
	var ribbon_area := Rect2(frame_rect.position + frame_rect.size * Data.UI_CARD_RIBBON.position,
		frame_rect.size * Data.UI_CARD_RIBBON.size).merge(ribbon.get_global_rect())
	for target in [Vector2(1920, 1080), Vector2(1280, 720)]:
		var scale: Vector2 = target / Vector2(Data.W, Data.H)
		var screen := Transform2D(0.0, scale, 0.0, Vector2.ZERO)
		var placed := screen * art.get_global_rect()
		if not (screen * opening).encloses(placed) or placed.intersects(screen * badge_area) \
			or placed.intersects(screen * ribbon_area):
			return false
	return true


func test_frontend(m) -> void:
	var intro: bool = m.state == "intro"
	var intro_missing: bool = m.music_catalog.get("music_intro", []).is_empty()
	check(m.desired_music_stem() == "music_intro" and (m.music_player.stream == null) == intro_missing,
		"T29: intro uses its optional stem and does not fall back to lobby")
	check(intro, "T29: scene starts at the intro")
	if intro:
		s34_escape()
	check(m.state == "menu", "T29: Escape continues from intro without activating a menu item")
	# Check startup before selection can cause additional loads or evict the lobby track.
	var lobby_missing := lobby_track_missing(m)
	var expected_loads := int(not intro_missing) + int(not lobby_missing)
	check((m.music_player.stream == null) == lobby_missing and m.music_loads == expected_loads,
		"startup loads exactly one track per available intro and lobby stem")
	m.ui.find_child("Play", true, false).pressed.emit()
	var modes: bool = m.state == "select_mode"
	check(modes, "T29: Play opens mode selection")
	if modes:
		m.ui.find_child("standard", true, false).pressed.emit()
		m.ui.find_child("ModeNext", true, false).pressed.emit()
		check(m.state == "select_character" and m.rounds_total == 20, "T29: standard mode confirms to character selection")
		s34_escape()
		check(m.state == "select_mode", "T29: character Escape returns to mode")
		m.ui.find_child("short", true, false).pressed.emit()
		m.ui.find_child("ModeNext", true, false).pressed.emit()
		check(m.state == "select_character" and m.rounds_total == 10, "T29: short mode confirms to character selection")
		s34_escape()
		s34_escape()
		check(m.state == "menu", "T29: mode Escape returns to menu, not intro")
	m.show_menu()
	var stats_button := m.ui.find_child("Statistics", true, false) as Button
	check(stats_button != null, "T29: menu exposes statistics")
	if stats_button != null:
		var before: Dictionary = m.stats.snapshot()
		stats_button.pressed.emit()
		check(m.state == "stats_summary", "T29: Statistics opens summary")
		var summary := m.ui.find_child("kills_total", true, false) as Label
		check(summary.text == m.stats_count(before["kills_total"]), "T29: kill summary reads lifetime snapshot")
		m.ui.find_child("KillsDetails", true, false).pressed.emit()
		var bars: Array[Node] = m.ui.find_children("Kills_*", "ProgressBar", true, false)
		var total := m.ui.find_child("KillsTotal", true, false) as Label
		check(m.state == "stats_details" and bars.size() == Data.ENEMIES.size() + Data.BOSSES.size()
			and total.text == "TOTAL: " + m.stats_count(before["kills_total"]),
			"T29: first row opens the complete kill detail and total")
		var bars_match := true
		for bar in bars:
			var id := String(bar.name).trim_prefix("Kills_")
			bars_match = bars_match and bar.value == before["kills_by_enemy"][id] and bar.max_value >= 1
		check(bars_match, "T29: kill bars read enemy counts and handle an empty snapshot")
		var portraits: Array[Node] = m.ui.find_children("EnemyIcon_*", "TextureRect", true, false)
		var standalone := portraits.size() == bars.size()
		for bar: ProgressBar in bars:
			var id := String(bar.name).trim_prefix("Kills_")
			var portrait := bar.get_parent().get_node_or_null("EnemyIcon_" + id) as TextureRect
			standalone = standalone and portrait != null and portrait.texture != null \
				and portrait.size == Vector2(68, 68) and portrait.position.x + portrait.size.x < bar.position.x
		check(standalone, "T29: each kill row displays a standalone portrait without a backing tile")
		s34_escape()
		check(m.state == "stats_summary", "T29: detail Escape returns to summary")
		s34_escape()
		check(m.state == "menu" and m.stats.snapshot() == before, "T29: summary Escape returns without changing counters")
	m.show_options()
	var controls := m.ui.find_child("TabControls", true, false) as Button
	check(controls != null, "T29: options exposes a Controls tab")
	if controls != null:
		for pair in [["TabVideo", "FpsLimit"], ["TabGameplay", "ViewMode"], ["TabSound", "MasterVolume"], ["TabControls", "Key_move_up"]]:
			m.ui.find_child(pair[0], true, false).pressed.emit()
			check(m.ui.find_child(pair[1], true, false).is_visible_in_tree(), "T29: visible tab control " + pair[1])
		check(m.ui.find_children("Key_*", "Button", true, false).size() == 6, "T29: only single-player actions are editable")
		var key := m.ui.find_child("Key_move_up", true, false) as Button
		var previous := key.text
		key.pressed.emit()
		check(key.text == "PULSA UNA TECLA...", "T29: keycap shows listening prompt")
		var before_keys := InputMap.action_get_events(&"move_up").map(func(event): return event.keycode)
		s34_escape()
		check(m.state == "options" and key.text == previous
			and before_keys == InputMap.action_get_events(&"move_up").map(func(event): return event.keycode),
			"T29: Escape cancels listening without editing the binding")
		key.pressed.emit()
		var event := InputEventKey.new()
		event.keycode = KEY_K
		event.pressed = true
		root.push_input(event)
		check(InputMap.action_has_event(&"move_up", event) and key.text == "K", "T29: keycap writes through the binding API")
		m.ui.find_child("ResetBindings", true, false).pressed.emit()
		check(key.text == "W" and not InputMap.action_has_event(&"move_up", event), "T29: Reset restores defaults")
		s34_escape()
		check(m.state == "menu", "T29: Options Escape returns to menu")
	m.show_menu()


func test_menu_skin(m) -> void:
	var original_size := root.size
	var original_best: int = m.best
	m.best = 123
	m.show_menu()
	await process_frame
	for pair in [["Play", "JUGAR"], ["HowTo", "CÓMO JUGAR"], ["Options", "OPCIONES"], ["Quit", "SALIR"]]:
		var button := m.ui.find_child(pair[0], true, false) as Button
		check(button != null and button.text == pair[1], "menu action %s reads %s" % pair)
	var title := m.ui.find_child("TitlePlaque", true, false) as TextureRect
	check(title != null and title.texture != null, "menu shows the title plaque texture")
	var best_score := m.ui.find_child("BestScore", true, false) as Label
	check(best_score != null and best_score.text == "MEJOR PUNTUACIÓN: 123", "best score plate shows the current score")
	var play := m.ui.find_child("Play", true, false) as Button
	check(play != null and play.has_focus(), "JUGAR has focus when the menu opens")
	check(play != null and play.find_valid_focus_neighbor(SIDE_BOTTOM) == m.ui.find_child("HowTo", true, false),
		"down from JUGAR moves to CÓMO JUGAR")
	var normal_face: Image = m.market_texture("button_normal").get_image()
	var face := play.get_theme_stylebox("normal") as StyleBoxTexture
	var gold_face := face.texture.get_image() if face != null else null
	check(gold_face != null and gold_face.get_size() == normal_face.get_size()
		and gold_face.get_pixel(192, 33) != normal_face.get_pixel(192, 33)
		and same_button_silhouette(normal_face, gold_face), "Gold button shares the dark button silhouette but has a different face")
	for asset in ["panel", "button_normal", "button_focused", "button_pressed", "button_disabled",
			"papel_picado_banner", "lottery_frame", "title_plaque", "cards/pastor_portrait"]:
		var relative: String = asset if "/" in asset else "skin/" + asset
		var path := "res://assets/ui/%s.png" % relative
		check(FileAccess.file_exists(path) and not Image.load_from_file(path).is_empty(), "skin texture loads: " + asset)
	var how_to := m.ui.find_child("HowTo", true, false) as Button
	for mode in ["normal", "focus", "pressed", "disabled"]:
		var style := how_to.get_theme_stylebox(mode) as StyleBoxTexture if how_to != null else null
		check(slices_fit(style), "button factory provides valid 9-slice: " + mode)
	if m.has_method("make_panel") and m.has_method("make_button"):
		var panel: Panel = m.make_panel("panel")
		check(slices_fit(panel.get_theme_stylebox("panel") as StyleBoxTexture), "panel margins fit its texture")
		panel.free()
		var fallback: Button = m.make_button("Fallback", "test", func(): pass, "not_an_asset")
		var flat := true
		for mode in ["normal", "focus", "pressed", "disabled"]:
			flat = flat and fallback.get_theme_stylebox(mode) is StyleBoxFlat
		check(flat, "missing button textures use the flat skin")
		fallback.free()
		panel = m.make_panel("not_an_asset")
		check(panel.get_theme_stylebox("panel") is StyleBoxFlat, "missing panel texture uses the flat skin")
		panel.free()
	else:
		check(false, "skin exposes reusable panel and button factories")
	for size in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = size
		for options in [false, true]:
			m.show_options() if options else m.show_menu()
			await process_frame
			await process_frame
			var screen := m.ui.find_child("ScreenUI", true, false) as Control
			check(controls_fit(screen, Rect2(Vector2.ZERO, root.get_visible_rect().size).grow(1)),
				"%s controls fit at %s" % ["options" if options else "menu", size])
	root.size = original_size
	m.best = original_best
	m.show_menu()


func slices_fit(style: StyleBoxTexture) -> bool:
	return style != null and style.texture != null \
		and style.texture_margin_left + style.texture_margin_right < style.texture.get_width() \
		and style.texture_margin_top + style.texture_margin_bottom < style.texture.get_height()


func controls_fit(parent: Control, viewport: Rect2) -> bool:
	for child in parent.get_children():
		if child is Control and child.visible:
			if not viewport.encloses(child.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, child.size)):
				return false
			if not controls_fit(child, viewport):
				return false
	return true


func test_polish(m) -> void:
	var options := m.ui.find_child("Options", true, false) as Button
	check(m.has_method("load_settings"), "settings can load independently of the best score")
	check(m.has_method("choose_music_path"), "music loader supports extension priority")
	check(m.has_method("advance_banner"), "round feedback has a controllable lifecycle")
	check(m.has_method("tamal_count"), "healing pickups have a separate ground cap")
	check(m.has_method("add_floater"), "floaters have a common bounded insertion path")
	check(m.has_method("optional_font"), "font loading supports a missing asset")
	if not m.has_method("load_settings"):
		return
	var temp_base := OS.get_environment("TEMP")
	if temp_base.is_empty():
		temp_base = "/tmp"
	var temp_dir := temp_base.path_join("brochacho-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	check(DirAccess.make_dir_absolute(temp_dir) == OK, "settings test creates a fresh temp directory")
	var original_path: String = m.settings_path
	m.settings_path = temp_dir.path_join("settings.cfg")
	m.load_settings()
	check(m.settings == {"Master": 100, "Music": 100, "SFX": 100, "fullscreen": false, "resolution": 0,
		"view": "follow", "aim_mode": "auto", "danger": 0, "vsync": false, "fps_limit": 0, "screen_shake": true, "effects_quality": 2, "show_fps": false}, "absent settings default to full bus volume and windowed 720p")
	options.pressed.emit()
	var music := m.ui.find_child("MusicVolume", true, false) as HSlider
	var effects := m.ui.find_child("SFXVolume", true, false) as HSlider
	var fullscreen := m.ui.find_child("Fullscreen", true, false) as CheckButton
	check(music != null and effects != null and fullscreen != null and music.min_value == 0 and music.max_value == 100 and effects.min_value == 0 and effects.max_value == 100, "options build two percent sliders and fullscreen toggle")
	var resolution := m.ui.find_child("Resolution", true, false) as OptionButton
	var entries := PackedStringArray()
	if resolution != null:
		for i in resolution.item_count:
			entries.append(resolution.get_item_text(i))
	check(resolution != null and resolution.selected == 0 and entries == PackedStringArray(["1280x720", "1600x900", "1920x1080", "2560x1440"]), "resolution selector lists the four window sizes and selects 720p by default")
	if resolution != null:
		resolution.select(2)
		resolution.item_selected.emit(2)
		m.settings = {}
		m.load_settings()
	check(resolution != null and m.settings.get("resolution") == 2, "selected resolution persists and reloads")
	if music != null and effects != null and fullscreen != null:
		music.value = 0
		effects.value = 37
		var music_percent := m.ui.find_child("MusicVolumePercent", true, false) as Label
		var effects_percent := m.ui.find_child("SFXVolumePercent", true, false) as Label
		check(music_percent != null and music_percent.text == "0%" and effects_percent != null
			and effects_percent.text == "37%", "volume controls immediately update both percent readouts")
		fullscreen.button_pressed = true
		m.settings = {}
		m.load_settings()
		check(m.settings.get("Music") == 0 and m.settings.get("SFX") == 37 and m.settings.get("fullscreen") == true, "settings round-trip from controls through temporary config")
		check(resolution != null and resolution.disabled and m.settings.get("resolution") == 2, "fullscreen disables the resolution selector without discarding its saved choice")
		var music_bus := AudioServer.get_bus_index("Music")
		var sfx_bus := AudioServer.get_bus_index("SFX")
		check(music_bus >= 0 and sfx_bus >= 0 and AudioServer.is_bus_mute(music_bus) and not AudioServer.is_bus_mute(sfx_bus) and is_equal_approx(AudioServer.get_bus_volume_db(sfx_bus), linear_to_db(0.37)), "zero mutes music and SFX retains an independent volume")
		check(m.music_player.bus == &"Music" and m.sfx_pool[0].bus == &"SFX", "audio players route to independent buses")
		var f11 := InputEventKey.new()
		f11.keycode = KEY_F11
		f11.pressed = true
		m._input(f11)
		check(not m.settings["fullscreen"] and not fullscreen.button_pressed, "F11 toggles fullscreen setting and updates the visible control")
		check(resolution != null and not resolution.disabled and resolution.selected == 2, "returning to windowed re-enables the selected resolution")
	var aim := m.ui.find_child("AimMode", true, false) as OptionButton
	check(aim != null and aim.selected == 0 and aim.get_item_text(0) == "Automático"
		and aim.get_item_text(1) == "Manual (mouse)", "Jugabilidad offers automatic aim by default and manual mouse aim")
	if aim != null:
		aim.select(1)
		aim.item_selected.emit(1)
	var view := m.ui.find_child("ViewMode", true, false) as OptionButton
	check(view != null and view.item_count == 2 and view.selected == 0 \
		and view.get_item_text(0) == "Seguir al jugador" and view.get_item_text(1) == "Mapa completo",
		"options offer both exact camera labels and select follow by default")
	if view != null:
		view.select(1)
		view.item_selected.emit(1)
	m.settings = {}
	m.load_settings()
	check(m.settings.get("aim_mode") == "manual", "manual aim persists alongside other settings")
	check(m.settings.get("view") == "full" and m.settings.get("resolution") == 2, "full view persists alongside the resolution")
	m.ui.find_child("CloseOptions", true, false).pressed.emit()
	var invalid_cfg := ConfigFile.new()
	invalid_cfg.load(m.settings_path)
	for invalid in [-1, 4, "2", 1.5]:
		invalid_cfg.set_value("display", "resolution", invalid)
		invalid_cfg.save(m.settings_path)
		m.load_settings()
		check(m.settings.get("resolution") == 0, "invalid saved resolution %s falls back to 720p" % [var_to_str(invalid)])
	var fallback := true
	for invalid in ["wide", 1, null]:
		if invalid == null:
			if invalid_cfg.has_section_key("display", "view"):
				invalid_cfg.erase_section_key("display", "view")
		else:
			invalid_cfg.set_value("display", "view", invalid)
		invalid_cfg.save(m.settings_path)
		m.load_settings()
		fallback = fallback and m.settings.get("view") == "follow"
	check(fallback, "invalid or missing saved view falls back to follow")
	check(m.optional_font("res://not-a-font.ttf") == ThemeDB.fallback_font, "missing font falls back to the system theme font")
	check(ProjectSettings.get_setting("application/config/name") == "Brochacho" and ProjectSettings.get_setting("application/config/icon") == "res://assets/icon.png", "project declares the Brochacho name and icon")
	var icon := Image.load_from_file("res://assets/icon.png")
	check(not icon.is_empty() and icon.get_size() == Vector2i(128, 128), "project icon is a valid 128×128 PNG")
	var available := ["music.mp3", "music.wav", "music.ogg"]
	var exists := func(path: String) -> bool: return path.get_file() in available
	for ext in ["ogg", "mp3", "wav"]:
		check(m.choose_music_path("music", exists) == "res://assets/audio/music/music." + ext, "music preference selects " + ext)
		available.erase("music." + ext)
	check(m.choose_music_path("music_select_weapon", exists).is_empty(), "missing optional track resolves to no path")
	for stream in [AudioStreamOggVorbis.new(), AudioStreamMP3.new(), AudioStreamWAV.new()]:
		m.configure_music_loop(stream)
		check(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD if stream is AudioStreamWAV else stream.loop, "music loop configured for " + stream.get_class())
		m.configure_music_loop(stream, false)
		check(stream.loop_mode == AudioStreamWAV.LOOP_DISABLED if stream is AudioStreamWAV else not stream.loop,
			"S33: jingle explicitly disables loop for " + stream.get_class())
	var music_dir := make_temp_dir("music")
	var original_music_dir: String = m.music_dir
	var base_track := music_dir.path_join("music.wav")
	write_silent_wav(base_track)
	m.music_dir = music_dir
	m.scan_music()
	m.show_menu()
	check(m.music_path.is_empty() and m.music_player.stream == null, "lobby is silent when only combat music exists")
	write_silent_wav(music_dir.path_join("music_lobby.wav"))
	m.scan_music()
	m.show_menu()
	check(m.music_path == music_dir.path_join("music_lobby.wav") and m.music_player.stream != null, "lobby uses its dedicated track")
	m.new_run("pastor")
	var near_edge := Vector2(Data.ARENA_RECT.end.x + 47, Data.ARENA_RECT.get_center().y)
	var inside := {"pos": near_edge, "vel": Vector2.ZERO, "left": 100.0, "age": 0.0, "returning": false, "weapon": {}}
	var outside := inside.duplicate()
	outside["pos"] += Vector2(2, 0)
	m.run["bullets"] = [inside, outside]
	m.update_bullets(0.0)
	check(m.run["bullets"] == [inside], "outbound projectiles expire beyond the arena margin, not at a screen edge")
	m.run["bullets"].clear()
	check(m.music_path == base_track, "normal waves use the base track")
	check(m.banner_panel.modulate.a == 0.0, "round banner starts transparent")
	check(m.banner_label.text == "RONDA 1" and m.banner_label.mouse_filter == Control.MOUSE_FILTER_IGNORE, "round banner starts without taking input")
	m.advance_banner(0.6)
	check(m.banner_label.visible and m.banner_panel.modulate.a == 1.0, "round banner reaches full opacity")
	m.advance_banner(0.5)
	check(m.banner_panel.modulate.a > 0.0 and m.banner_panel.modulate.a < 1.0, "round banner fades near the end")
	m.advance_banner(0.2)
	check(not m.banner_label.visible, "round banner expires")
	m.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(m.paused and m.ui.find_child("PausePanel", true, false) != null, "focus loss during a wave opens pause")
	m.ui.find_child("PauseOptions", true, false).pressed.emit()
	check(m.paused and m.ui.find_child("MusicVolume", true, false) != null, "pause opens options without resuming")
	var pause_view := m.ui.find_child("ViewMode", true, false) as OptionButton
	if pause_view != null:
		pause_view.select(1)
		pause_view.item_selected.emit(1)
	check(m.paused and m.settings.get("view") == "full" and m.world_transform().x.x < 0.70,
		"changing view from pause applies immediately without resuming")
	m.ui.find_child("CloseOptions", true, false).pressed.emit()
	check(m.paused and m.ui.find_child("PausePanel", true, false) != null, "closing options returns to pause")
	m.set_run_paused(false)
	check(not m.paused and m.ui.find_child("PauseOverlay", true, false) == null, "resuming removes the pause overlay immediately")
	var original_chance: float = m.tamal_drop_chance
	m.tamal_drop_chance = 1.0
	for i in 5:
		m.spawn_enemy("zombie")
		var enemy: Dictionary = m.run["enemies"][-1]
		enemy["pos"] = m.run["p"]["pos"]
		m.damage_enemy(enemy, enemy["hp"], Vector2.ZERO)
	check(m.tamal_count() == 3, "five guaranteed drops stop at three Tamales")
	var tamales: Array = m.run["drops"].filter(func(d): return d.has("tamal"))
	for drop in m.run["drops"]:
		drop["pos"] = m.run["p"]["pos"] + Vector2(150, 0)
	tamales[0]["pos"] = m.run["p"]["pos"]
	m.run["p"]["hp"] = m.max_hp() / 2.0
	m.step(0.0, Vector2.ZERO)
	check(m.tamal_count() == 2 and is_equal_approx(m.run["p"]["hp"], m.max_hp() * 0.65) and m.run["floaters"][-1]["txt"].begins_with("+") and m.run["floaters"][-1]["kind"] == "heal", "picking up a Tamal consumes it and heals 15 percent with green feedback")
	m.run["p"]["hp"] = m.max_hp() - 1.0
	tamales[1]["pos"] = m.run["p"]["pos"]
	m.step(0.0, Vector2.ZERO)
	check(m.run["p"]["hp"] == m.max_hp() and m.run["floaters"][-1]["txt"] == "+1", "Tamal recovery clamps to missing health")
	m.run["p"]["hp"] = 20.0
	m.end_wave()
	check(m.run["p"]["hp"] == 20.0 and m.tamal_count() == 0 and m.banner_label.text == "¡RONDA COMPLETADA!", "uncollected Tamales expire and completion banner survives the transition")
	m.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not m.paused, "focus loss does not pause the shop")
	var boss_track := music_dir.path_join("music_boss.wav")
	write_silent_wav(boss_track)
	m.music_catalog["music_boss"] = m.discover_music("music_boss", m.music_file_exists)
	m.run["wave"] = 9
	m.start_wave()
	check(m.music_stem == "music_boss" and m.music_path == boss_track and m.music_player.stream == m.music_cache[boss_track], "round ten falls back to the generic boss track")
	m.music_catalog["music_boss"] = []
	check(m.banner_label.text == "RONDA 10" and m.run["shake"] == 0.0, "boss wave starts with round number and no headless shake")
	m.advance_banner(1.2)
	m.step(Data.ARENA_SPAWN_WARNING, Vector2.ZERO)
	check(m.banner_label.visible and m.banner_label.text == "¡JEFE!: %s" % m.run["enemies"][0]["t"]["name"], "round ten follows its round banner with the named boss warning")
	for i in 80:
		m.add_floater(Vector2.ZERO, str(i))
	check(m.run["floaters"].size() == 64 and m.run["floaters"][-1]["txt"] == "79", "floaters are capped and retain the newest entries")
	m.run["bonus"]["crit"] = 1.0
	m.hit_with_weapon(m.run["enemies"][0], 5.0, Vector2.ZERO, {})
	check(m.run["floaters"][-1]["txt"] == "10!" and m.run["floaters"][-1]["kind"] == "crit", "critical hits show doubled damage and an exclamation")
	m.tamal_drop_chance = original_chance
	check(DirAccess.remove_absolute(m.settings_path) == OK and DirAccess.remove_absolute(temp_dir) == OK, "temporary settings cleaned up")
	m.settings_path = original_path
	m.music_dir = original_music_dir
	m.scan_music()
	check(remove_temp_dir(music_dir), "temporary music folder cleaned up")
	m.show_menu()


func make_temp_dir(tag: String) -> String:
	var temp_base := OS.get_environment("TEMP")
	if temp_base.is_empty():
		temp_base = "/tmp"
	var dir := temp_base.path_join("brochacho-%s-%d-%d" % [tag, OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_absolute(dir)
	return dir


func remove_temp_dir(dir: String) -> bool:
	var ok := true
	for file in DirAccess.get_files_at(dir):
		ok = DirAccess.remove_absolute(dir.path_join(file)) == OK and ok
	return DirAccess.remove_absolute(dir) == OK and ok


# A tiny valid 16-bit mono WAV with `seconds` of silence (no big assets in tests).
func write_silent_wav(path: String, seconds := 0.2) -> bool:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.stereo = false
	var data := PackedByteArray()
	data.resize(int(22050 * seconds) * 2)
	wav.data = data
	return wav.save_to_wav(path) == OK


func write_png(path: String, size: int, color: Color) -> bool:
	var image := Image.create_empty(size, size, false, Image.FORMAT_RGB8)
	image.fill(color)
	return image.save_png(path) == OK


# Controls rows stay inside the parchment at every size; extra actions scroll instead of clipping.
func test_binding_table_fit(m) -> void:
	var original_size := root.size
	var failures := []
	var hidden_bar := true
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = target
		m.show_options()
		m.select_options_tab("controls")
		await process_frame
		await process_frame
		var content := m.ui.find_child("TabControlsContent", true, false) as Control
		var scroll := content.find_child("BindingScroll", true, false) as ScrollContainer
		var inner: Rect2 = content.get_parent().get_node("Parchment").get_global_rect()
		var view := scroll.get_global_rect()
		var keys: Array[Node] = content.find_children("Key_*", "Button", true, false)
		var labels: Array[Node] = scroll.find_children("*", "Label", true, false)
		if keys.size() != 6 or labels.size() != 6 or not inner.grow(0.5).encloses(view):
			failures.append("%s: %d keys %d labels" % [target, keys.size(), labels.size()])
		for node: Control in keys + labels:
			var rect := node.get_global_rect()
			if not view.grow(0.5).encloses(rect) or not inner.grow(0.5).encloses(rect):
				failures.append("%s %s %s" % [target, node.name, rect])
		var rows := scroll.get_node("BindingRows") as Control
		if rows.size.y > 6 * m.BINDING_ROW_HEIGHT + 0.5 or absf(m.BINDING_ROW_HEIGHT - 58) > 0.1:
			failures.append("%s rows %s" % [target, rows.size])
		hidden_bar = hidden_bar and scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO 			and not scroll.get_v_scroll_bar().visible
	check(failures.is_empty(), "all six 58 px control rows sit inside the parchment at 720/1080/1260 %s" % [failures])
	check(hidden_bar, "binding scroll bar stays hidden while every action fits")
	root.size = Vector2i(1920, 1080)
	m.show_options()
	m.select_options_tab("controls")
	var content := m.ui.find_child("TabControlsContent", true, false) as Control
	var host := Control.new()
	host.name = "OverflowBindings"
	content.add_child(host)
	host.size = content.size
	var captions := {}
	for i in 14:
		captions[StringName("extra_%d" % i)] = "Acción extra %d" % i
	var forced: ScrollContainer = m.build_binding_table(host, captions)
	await process_frame
	await process_frame
	var bar := forced.get_v_scroll_bar()
	var overflow := bar.visible and bar.max_value > bar.page + 1.0 and forced.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.position = forced.get_global_rect().get_center()
	wheel.global_position = wheel.position
	root.push_input(wheel)
	await process_frame
	var wheeled := forced.scroll_vertical > 0
	var last := host.find_child("Key_extra_13", true, false) as Button
	last.grab_focus()
	await process_frame
	await process_frame
	var shown := forced.get_global_rect().grow(0.5).encloses(last.get_global_rect()) and last.has_focus()
	var styled := bar.get_theme_stylebox("grabber") is StyleBoxFlat and bar.get_theme_stylebox("scroll") is StyleBoxFlat
	check(overflow and wheeled and shown and styled,
		"forced extra actions overflow into a themed scroll (bar %s, wheel %s, focus follows %s, themed %s)" % [overflow, wheeled, shown, styled])
	host.queue_free()
	m.show_menu()
	root.size = original_size
	await process_frame


func test_a2_options(m) -> void:
	var dir := make_temp_dir("a2-options")
	var original_path: String = m.settings_path
	m.settings_path = dir.path_join("settings.cfg")
	m.load_settings()
	m.show_options()
	var master := m.ui.find_child("MasterVolume", true, false) as HSlider
	var bus := AudioServer.get_bus_index("Master")
	var master_ok: bool = master != null and master.min_value == 0 and master.max_value == 100 \
		and master.step == 1 and master.value == 100 and m.settings.get("Master") == 100
	if master_ok:
		master.value = 0
		master_ok = AudioServer.is_bus_mute(bus) and AudioServer.get_bus_send(AudioServer.get_bus_index("Music")) == &"Master" \
			and AudioServer.get_bus_send(AudioServer.get_bus_index("SFX")) == &"Master"
		m.load_settings()
		master_ok = master_ok and m.settings.get("Master") == 0
		master.value = 41
		m.load_settings()
		master_ok = master_ok and m.settings.get("Master") == 41 and not AudioServer.is_bus_mute(bus) \
			and is_equal_approx(AudioServer.get_bus_volume_db(bus), linear_to_db(0.41))
	check(master_ok, "A2: Master slider has percent defaults, mutes the entire mix and round-trips")
	var fps := m.ui.find_child("FpsLimit", true, false) as OptionButton
	var max_fps_ok := fps != null and Engine.max_fps == 0 and fps.selected == 3 and fps.item_count == 4
	if max_fps_ok:
		for i in 4:
			fps.select(i)
			fps.item_selected.emit(i)
			var cap: int = [30, 60, 120, 0][i]
			max_fps_ok = max_fps_ok and fps.get_item_text(i) == ["30", "60", "120", "Sin límite"][i] and Engine.max_fps == cap
		fps.item_selected.emit(2)
	check(max_fps_ok, "A2: FPS dropdown applies every engine cap and defaults to uncapped")
	m.select_options_tab("video")
	var show_fps := m.ui.find_child("ShowFps", true, false) as CheckButton
	var counter := m.find_child("FpsCounter", true, false) as Label
	check(m.ui.find_child("VSync", true, false) == null and m.ui.find_child("ScreenShake", true, false) == null
		and m.ui.find_child("EffectsQuality", true, false) == null and m.vsync_mode() == DisplayServer.VSYNC_DISABLED,
		"Video omits legacy controls and defaults to VSync off")
	var counter_ok := show_fps != null and counter != null and not counter.visible and not show_fps.button_pressed
	if counter_ok:
		show_fps.button_pressed = true
		counter_ok = counter.visible and counter.text.ends_with(" FPS")
		m.settings["show_fps"] = false
		m.load_settings()
		counter_ok = counter_ok and m.settings["show_fps"] and counter.visible
		m.new_run("pastor")
		counter_ok = counter_ok and counter.is_visible_in_tree()
		m.set_run_paused(true)
		m.ui.find_child("PauseOptions", true, false).pressed.emit()
		m.select_options_tab("video")
		show_fps = m.ui.find_child("ShowFps", true, false) as CheckButton
		counter_ok = counter_ok and show_fps != null and show_fps.button_pressed
		if show_fps != null:
			show_fps.button_pressed = false
		m.load_settings()
		counter_ok = counter_ok and not counter.visible and not m.settings["show_fps"]
		s34_escape()
		counter_ok = counter_ok and m.paused and m.ui.find_child("PausePanel", true, false) != null
	check(counter_ok, "Mostrar FPS updates immediately, persists both states, survives screen changes and preserves Esc")
	m.new_run("pastor")
	var effects_ok: bool = m.settings.get("effects_quality") == 2 and m.has_method("effective_effects")
	if effects_ok:
		for i in 3:
			m.set_quality(i, "effects_quality")
			var caps: Dictionary = m.effective_effects()
			var trail_cap: int = [16, 32, 48][i]
			m.run["particles"].clear()
			m.emit_hit_sparks(Vector2.ZERO, 0, 240)
			m.add_floater(Vector2.ZERO, "1")
			effects_ok = effects_ok and m.run["particles"].size() == [60, 120, 200][i] and caps["confetti"] == [12, 24, 32][i] \
				and m.projectile_trail_rect(Vector2.RIGHT * 800, 0.1, 5.0, trail_cap).size == Vector2.ZERO \
				and m.projectile_trail_rect(Vector2.RIGHT * 800, 0.1, 5.0, trail_cap - 1).has_area() \
				and caps["explosion_details"] == (i != 0) \
				and is_equal_approx(m.run["floaters"][-1]["life"], 0.3 if i == 0 else 0.6)
		for i in 3:
			m.set_quality(i, "effects_quality")
			m.new_run("pastor")
			m.end_run(true)
			var confetti: Control = m.ui.find_child("ResultConfetti", true, false)
			effects_ok = effects_ok and confetti != null and confetti.papers.size() == [12, 24, 32][i]
	check(effects_ok, "A2: internal quality presets still apply particle, trail, confetti and explosion budgets")
	m.load_settings()
	check(Engine.max_fps == 120 and m.settings.get("effects_quality") == 2,
		"Video retains FPS cap persistence and uses the default effects quality")
	var cfg := ConfigFile.new()
	cfg.load(m.settings_path)
	cfg.set_value("audio", "master", "invalid")
	cfg.set_value("performance", "vsync", "false")
	cfg.set_value("performance", "fps_limit", 57)
	cfg.set_value("performance", "screen_shake", 1)
	cfg.set_value("performance", "effects_quality", -1)
	cfg.save(m.settings_path)
	m.load_settings()
	check(m.settings.get("Master") == 100 and not AudioServer.is_bus_mute(bus) and m.settings.get("vsync") == false
		and m.settings.get("screen_shake") == true and m.settings.get("effects_quality") == 2
		and Engine.max_fps == 0, "A2: malformed settings fall back to safe defaults")
	var clamped := true
	for value in [-4, 140]:
		cfg.set_value("audio", "master", value)
		cfg.save(m.settings_path)
		m.load_settings()
		clamped = clamped and m.settings.get("Master") == clampi(value, 0, 100) \
			and AudioServer.is_bus_mute(bus) == (value < 0)
	check(clamped, "A2: numeric Master levels clamp to the percent range")
	var original_size := root.size
	m.show_menu()
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		m.show_options()
		await check_screen_layout(m, "A2 options at %s" % target)
		await audit_text(m, "A2 options")
		for id in ["Resolution", "ViewMode", "FpsLimit"]:
			m.select_options_tab("gameplay" if id == "ViewMode" else "video")
			var selector := m.ui.find_child(id, true, false) as OptionButton
			selector.show_popup()
			await audit_text(m, "A2 options with " + id + " open")
			var popup := selector.get_popup()
			var bounds := Rect2i(popup.position, popup.size)
			check(popup.visible and Rect2i(root.get_visible_rect()).encloses(bounds),
				"A2: %s popup within %s (%s)" % [id, target, bounds])
			popup.hide()
		m.close_options()
	root.size = original_size
	check(remove_temp_dir(dir), "A2: temporary options config cleaned up")
	m.settings_path = original_path
	m.load_settings()
	m.show_menu()


func test_a2_music(m) -> void:
	var dir := make_temp_dir("a2-music")
	var original_dir: String = m.music_dir
	m.music_dir = dir
	for stem in ["music_select", "music_select_mode", "music_select_character"]:
		write_silent_wav(dir.path_join(stem + ".wav"))
	m.scan_music()
	var silent := true
	for state in ["select_mode", "select_character", "select_weapon", "select_danger"]:
		m.state = state
		m.sync_music()
		silent = silent and m.music_stem.is_empty() and m.music_player.stream == null
	check(silent, "A2: legacy selection stems do not play when the shared weapon stem is absent")
	var intro_path := dir.path_join("music_intro.wav")
	write_silent_wav(intro_path)
	m.scan_music()
	m.show_intro()
	check(m.music_path == intro_path and m.music_player.stream != null, "T29: intro plays its own track when present")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	check(m.state == "menu" and m.music_path.is_empty(), "T29: click continues and clears intro music")
	var bosses := {"boss": "music_boss_carnicero", "mariachi": "music_boss_mariachi", "luchador": "music_boss_luchador"}
	for stem in bosses.values() + ["music_boss"]:
		write_silent_wav(dir.path_join(stem + ".wav"))
	for i in range(1, 8):
		write_silent_wav(dir.path_join("music_var%d.wav" % i))
	m.scan_music()
	var bosses_ok := true
	for id in Data.BOSSES:
		m.new_run("pastor")
		m.run["boss"] = id
		m.run["wave"] = Data.WAVES - 1
		m.start_wave()
		bosses_ok = bosses_ok and m.desired_music_stem() == bosses[id] and m.music_stem == bosses[id] \
			and m.run["spawn_warnings"][0]["enemy"]["boss_id"] == id
	check(bosses_ok, "A2: each spawned boss selects its own discovered stem")
	for i in [1, 8]:
		write_silent_wav(dir.path_join("music_boss_luchador_var%d.wav" % i))
	m.scan_music()
	var saved_rng: int = m.music_rng.state
	m.music_rng.seed = 465
	var picked := {}
	var boss_previous := ""
	var boss_rotation := true
	var boss_cycle := {}
	for i in 12:
		if i % 3 == 0:
			boss_cycle.clear()
		m.run["wave"] = Data.WAVES - 1
		m.start_wave()
		boss_rotation = boss_rotation and m.music_path != boss_previous and not boss_cycle.has(m.music_path)
		boss_cycle[m.music_path] = true
		picked[m.music_path.get_file()] = true
		boss_previous = m.music_path
	check(boss_rotation and picked.size() == 3 and picked.has("music_boss_luchador_var8.wav"),
		"A2: complete boss bags rotate without immediate repeats, including variant eight")
	var boss_stem: String = bosses["luchador"]
	m.music_catalog[boss_stem] = []
	m.sync_music()
	var generic: bool = m.music_stem == "music_boss"
	m.music_catalog["music_boss"] = []
	m.sync_music()
	var combat: bool = m.music_stem == "music"
	m.music_catalog["music"] = []
	m.sync_music()
	check(generic and combat and m.music_stem.is_empty() and m.music_path.is_empty()
		and m.music_player.stream == null, "A2: boss fallback is generic boss, combat, then silence")
	m.scan_music()
	var original_total: int = m.rounds_total
	for count in [7, 10]:
		if count == 10:
			for i in range(8, 11):
				write_silent_wav(dir.path_join("music_var%d.wav" % i))
			m.scan_music()
		for mode in ["short", "standard"]:
			m.rounds_total = Data.MODES[mode]
			m.new_run("pastor")
			var expected: Array = [1, 2, 3, 4, 5, 6, 7, 1, 2, 0] if count == 7 else [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]
			for round_number in range(1, m.rounds_total + 1):
				if round_number != 1:
					m.start_wave()
				var variant: int = expected[(round_number - 1) % 10]
				var track: String = m.music_path.get_file()
				var correct: bool = track == "music_var%d.wav" % variant if variant != 0 else (
					track.begins_with(bosses[m.current_boss_id()] + ".") or track.begins_with(bosses[m.current_boss_id()] + "_var"))
				check(correct, "A2: %s N=%d round %d uses the expected track (%s)" % [mode, count, round_number, track])
			m.new_run("pastor")
			check(m.music_path.get_file() == "music_var1.wav", "A2: %s N=%d restart returns to variant one" % [mode, count])
	m.rounds_total = original_total
	for i in range(1, 6):
		write_silent_wav(dir.path_join("music_lobby_var%d.wav" % i))
	m.scan_music()
	var full: Array = m.music_catalog["music_lobby"].duplicate()
	for size in [5, 1, 2]:
		var draws: Array = []
		for sample in 2:
			m.scan_music()
			m.music_catalog["music_lobby"] = full.slice(0, size)
			m.music_rng.seed = 741
			m.state = "menu"
			var sequence: Array[String] = []
			for i in 2 * size:
				m.sync_music(true)
				sequence.append(m.music_path.get_file())
			draws.append(sequence)
		var sequence: Array = draws[0]
		var valid: bool = sequence == draws[1]
		for file in full.slice(0, size):
			valid = valid and sequence.slice(0, size).count(file.get_file()) == 1 and sequence.slice(size).count(file.get_file()) == 1
		for i in range(1, sequence.size()):
			valid = valid and ((sequence[i] == sequence[i - 1]) == (size == 1))
		check(valid, "music: two complete deterministic lobby bags with %d variants (%s)" % [size, sequence])
	m.music_rng.state = saved_rng
	m.music_dir = original_dir
	m.scan_music()
	m.show_menu()
	check(remove_temp_dir(dir), "A2: temporary music fixture cleaned up")


func keeps_music(m, stem: String, path: String, stream: AudioStream, playback: AudioStreamPlayback,
		position: float, plays: int, loads: int) -> bool:
	return m.desired_music_stem() == stem and m.music_stem == stem and m.music_path == path \
		and playback != null and position > 0.0 and m.music_player.playing and m.music_player.stream == stream \
		and m.music_player.get_stream_playback() == playback and m.music_player.get_playback_position() >= position \
		and m.music_plays == plays and m.music_loads == loads


func resumed_music_at(m, path: String, position: float) -> bool:
	var resumed: float = m.music_player.get_playback_position()
	return m.music_path == path and m.music_player.playing and position > 0.12 \
		and resumed >= position - 0.03 and resumed <= position + 0.16


func check_pause_music_cycles(m, cycles: int, caption: String) -> void:
	var path: String = m.music_path
	var position: float = m.music_player.get_playback_position()
	var stable := true
	for i in cycles:
		var key := InputEventKey.new()
		key.keycode = KEY_ESCAPE if i % 2 == 0 else KEY_P
		key.pressed = true
		m._unhandled_input(key)
		stable = stable and m.paused and m.music_stem == "music_select_weapon"
		m._unhandled_input(key)
		stable = stable and not m.paused and m.music_path == path
	check(stable, "%s round keeps one variant through %d Esc/P pause cycles" % [caption, cycles])
	await create_timer(0.05).timeout
	check(resumed_music_at(m, path, position), "%s round keeps its position through rapid pause cycles (%.3f → %.3f)"
		% [caption, position, m.music_player.get_playback_position()])


func test_screen_audio(m) -> void:
	var dir := make_temp_dir("screens-audio")
	var original_dir: String = m.music_dir
	m.music_dir = dir
	for name in ["music_lobby_var1", "music_lobby_var2", "music_select_weapon_var1", "music_select_weapon_var2",
			"music_select", "music_select_mode", "music_select_character", "music_menu", "music_var1", "music_var2",
			"music_boss_var1", "music_boss_var2"]:
		write_silent_wav(dir.path_join(name + ".wav"), 8.0)
	for name in ["jingle_defeat_var2", "jingle_victory"]:
		write_silent_wav(dir.path_join(name + ".wav"), 0.12)
	m.scan_music()
	check(not m.music_catalog.has("music_menu"), "Legacy menu music is not registered even when the file exists")
	m.show_menu()
	var lobby: AudioStream = m.music_player.stream
	var plays: int = m.music_plays
	var loads: int = m.music_loads
	await create_timer(0.45).timeout
	var lobby_playback: AudioStreamPlayback = m.music_player.get_stream_playback()
	var lobby_path: String = m.music_path
	for step in [["HowTo", "help"], ["CloseHelp", "menu"], ["Statistics", "stats_summary"],
			["KillsDetails", "stats_details"], ["StatsBack", "stats_summary"], ["StatsBack", "menu"],
			["Options", "options"], ["CloseOptions", "menu"]]:
		var position: float = m.music_player.get_playback_position()
		m.ui.find_child(step[0], true, false).pressed.emit()
		check(m.state == step[1] and keeps_music(m, "music_lobby", lobby_path, lobby, lobby_playback,
			position, plays, loads), "Lobby music continues through %s → %s" % step)
	var lobby_position: float = m.music_player.get_playback_position()
	m.ui.find_child("Play", true, false).pressed.emit()
	var select: AudioStream = m.music_player.stream
	var select_path: String = m.music_path
	check(m.state == "select_mode" and m.desired_music_stem() == "music_select_weapon"
		and m.music_stem == "music_select_weapon"
		and select_path.get_file() in ["music_select_weapon_var1.wav", "music_select_weapon_var2.wav"]
		and select != null and select != lobby and m.music_fade_player.stream == lobby and m.music_fade_player.playing
		and m.music_plays == plays + 1 and m.music_loads == loads + 1, "Selection starts one weapon variant and fades out lobby")
	await create_timer(0.45).timeout
	var playback: AudioStreamPlayback = m.music_player.get_stream_playback()
	plays = m.music_plays
	loads = m.music_loads
	for step in [["ModeNext", "select_character"], ["pastor", "select_character"], ["Next", "select_weapon"],
			["Next", "select_danger"], ["Back", "select_weapon"], ["Back", "select_character"], ["Back", "select_mode"]]:
		var position: float = m.music_player.get_playback_position()
		m.ui.find_child(step[0], true, false).pressed.emit()
		check(m.state == step[1] and keeps_music(m, "music_select_weapon", select_path, select, playback,
			position, plays, loads), "Selection music continues through %s → %s" % step)
	var select_position: float = m.music_player.get_playback_position()
	m.ui.find_child("Back", true, false).pressed.emit()
	check(m.state == "menu" and m.music_stem == "music_lobby" and m.music_player.stream == lobby
		and m.music_fade_player.stream == select and m.music_fade_player.playing
		and m.music_plays == plays + 1 and m.music_loads == loads, "Leaving selection fades back to cached lobby music")
	await create_timer(0.05).timeout
	check(resumed_music_at(m, lobby_path, lobby_position), "Lobby resumes its variant and position after Jugar → Atrás (%.3f → %.3f, %s → %s)"
		% [lobby_position, m.music_player.get_playback_position(), lobby_path.get_file(), m.music_path.get_file()])
	for id in ["Play", "ModeNext", "pastor", "Next", "Next"]:
		m.ui.find_child(id, true, false).pressed.emit()
	var second_select: AudioStream = m.music_player.stream
	await create_timer(0.05).timeout
	check(m.music_stem == "music_select_weapon" and resumed_music_at(m, select_path, select_position),
		"Reentering selection resumes its weapon variant and position")
	m.ui.find_child("Begin", true, false).pressed.emit()
	check(m.state == "wave" and m.music_stem == "music" and m.music_player.playing
		and m.music_fade_player.stream == second_select and m.music_fade_player.playing,
		"Starting the run fades from selection into combat music")
	await create_timer(0.45).timeout
	var combat: AudioStream = m.music_player.stream
	var combat_playback: AudioStreamPlayback = m.music_player.get_stream_playback()
	var combat_path: String = m.music_path
	var combat_position: float = m.music_player.get_playback_position()
	plays = m.music_plays
	m.set_run_paused(true)
	var pause_track: AudioStream = m.music_player.stream
	var pause_path: String = m.music_path
	check(m.paused and m.desired_music_stem() == "music_select_weapon" and m.music_stem == "music_select_weapon"
		and pause_path in m.music_catalog["music_select_weapon"] and pause_track != null and m.music_player.playing
		and m.music_fade_player.stream == combat and m.music_fade_player.playing
		and m.music_plays == plays + 1, "Pause picks a selection variant and fades out combat music")
	await create_timer(0.2).timeout
	var pause_playback: AudioStreamPlayback = m.music_player.get_stream_playback()
	var pause_position: float = m.music_player.get_playback_position()
	loads = m.music_loads
	m.ui.find_child("PauseOptions", true, false).pressed.emit()
	check(m.options_from_pause and keeps_music(m, "music_select_weapon", pause_path, pause_track,
		pause_playback, pause_position, plays + 1, loads), "Opening Options from Pause keeps the selection playback and position")
	await create_timer(0.2).timeout
	var options_position: float = m.music_player.get_playback_position()
	m.ui.find_child("CloseOptions", true, false).pressed.emit()
	check(m.paused and not m.options_from_pause and options_position > pause_position
		and keeps_music(m, "music_select_weapon", pause_path, pause_track, pause_playback,
		options_position, plays + 1, loads), "Closing Options returns to Pause without restarting the selection playback")
	m.ui.find_child("Continue", true, false).pressed.emit()
	check(not m.paused and m.desired_music_stem() == "music" and m.music_stem == "music"
		and m.music_path == combat_path and m.music_player.playing
		and combat_playback != null and m.music_player.get_stream_playback() != combat_playback
		and m.music_fade_player.stream == pause_track and m.music_fade_player.playing
		and m.music_plays == plays + 2, "Continuar restores the same combat variant and fades out the pause track")
	await create_timer(0.05).timeout
	check(resumed_music_at(m, combat_path, combat_position), "Continuar after Opciones resumes the saved combat position")
	await check_pause_music_cycles(m, 10, "normal")
	m.end_wave()
	var shop: bool = m.state == "shop" and m.desired_music_stem().is_empty() and m.music_player.stream == null
	m.run["pending_upgrades"] = [2]
	m.run["upgrade_total"] = 1
	m.open_upgrade_choice()
	check(shop and m.desired_music_stem().is_empty() and m.music_player.stream == null, "S33: shop and level-up are silent")
	m.start_wave()
	check(m.music_path in m.music_catalog["music"] and m.music_path != combat_path,
		"Next round chooses a fresh combat variant without repeating the previous round")
	m.run["wave"] = m.active_rounds_total() - 1
	m.start_wave()
	check(m.music_stem == "music_boss", "Boss round starts with the boss variant group")
	await create_timer(0.45).timeout
	await check_pause_music_cycles(m, 10, "boss")
	for victory in [false, true]:
		m.new_run("pastor")
		var cue := "jingle_victory" if victory else "jingle_defeat"
		var beep := "victory" if victory else "defeat"
		var beep_count: int = m.sfx_counts.get(beep, 0)
		plays = m.music_plays
		m.end_run(victory)
		var stream := m.music_player.stream as AudioStreamWAV
		var started: bool = m.desired_music_stem() == cue and m.music_stem == cue and stream != null \
			and stream.loop_mode == AudioStreamWAV.LOOP_DISABLED and m.music_player.bus == &"Music" \
			and m.music_fade_player.playing and m.music_plays == plays + 1 and m.sfx_counts.get(beep, 0) == beep_count
		await create_timer(0.45).timeout
		m.sync_music()
		check(started and not m.music_player.playing and not m.music_fade_player.playing
			and m.music_plays == plays + 1, "S33: %s fades combat, plays once without beep, then stays silent" % cue)
		m.show_menu()
		check(m.music_stem == "music_lobby" and m.music_player.playing, "S33: returning after %s starts lobby" % cue)
	m.music_dir = original_dir
	m.scan_music()
	m.show_menu()
	check(remove_temp_dir(dir), "temporary screen audio folder cleaned up")
	var empty := make_temp_dir("empty-audio")
	m.music_dir = empty
	m.scan_music()
	for victory in [false, true]:
		stop_sfx(m)
		m.new_run("pastor")
		m.run["wave"] = Data.WAVES - 1
		m.start_wave()
		var boss_silent: bool = m.desired_music_stem() == Data.BOSSES[m.run["boss"]]["music"] and m.music_player.stream == null
		var beep := "victory" if victory else "defeat"
		var count: int = m.sfx_counts.get(beep, 0)
		m.end_run(victory)
		check(boss_silent and m.music_player.stream == null and m.sfx_counts.get(beep, 0) == count + 1,
			"S33: missing boss and combat means silence; missing jingle keeps %s beep" % beep)
	m.music_dir = original_dir
	m.scan_music()
	m.show_menu()
	check(remove_temp_dir(empty), "temporary empty audio folder cleaned up")


func stop_sfx(m) -> void:
	for player: AudioStreamPlayer in m.sfx_pool:
		player.stop()


func test_selection_audio(m) -> void:
	stop_sfx(m)
	var cursor: int = m.sfx_counts.get("cursor", 0)
	m.begin_selection()
	var quiet_entry: bool = m.sfx_counts.get("cursor", 0) == cursor
	var burrito := m.ui.find_child("burrito", true, false) as Button
	m.sfx_last_ms.erase("cursor")
	burrito.mouse_entered.emit()
	m.sfx_last_ms.erase("cursor")
	burrito.mouse_entered.emit()
	check(quiet_entry and m.sfx_counts.get("cursor", 0) == cursor + 1
		and m.selected_character.is_empty(), "S33: character hover ticks only on cursor change without committing")
	burrito.pressed.emit()
	var confirm: int = m.sfx_counts.get("confirm", 0)
	var back: int = m.sfx_counts.get("back", 0)
	for step in 3:
		stop_sfx(m)
		m.sfx_last_ms.erase("confirm")
		m.ui.find_child("Begin" if step == 2 else "Next", true, false).pressed.emit()
		if step < 2:
			var grid := m.ui.find_child("WeaponGrid" if step == 0 else "DangerGrid", true, false) as GridContainer
			cursor = m.sfx_counts.get("cursor", 0)
			m.sfx_last_ms.erase("cursor")
			if step == 0:
				grid.get_child(1).grab_focus()
			else:
				var number := InputEventKey.new()
				number.keycode = KEY_0 + (m.selected_danger + 1) % Data.DANGER.size()
				number.pressed = true
				m._unhandled_input(number)
			check(m.sfx_counts.get("cursor", 0) == cursor + 1, "S33: cursor cue via weapon focus / Picante number (%d)" % step)
			m.sfx_last_ms.erase("back")
			m.ui.find_child("Back", true, false).pressed.emit()
			m.sfx_last_ms.erase("confirm")
			m.ui.find_child("Next", true, false).pressed.emit()
	m.begin_selection()
	m.sfx_last_ms.erase("back")
	m.ui.find_child("Back", true, false).pressed.emit()
	check(m.sfx_counts.get("confirm", 0) == confirm + 5 and m.sfx_counts.get("back", 0) == back + 3,
		"S33: all three selection screens wire confirm and back")
	for cue in ["cursor", "confirm", "back"]:
		stop_sfx(m)
		var count: int = m.sfx_counts.get(cue, 0)
		m.sfx_last_ms.erase(cue)
		m.play_sfx(cue)
		m.play_sfx(cue)
		check(m.sfx.get(cue) is AudioStreamWAV and FileAccess.file_exists("res://assets/audio/sfx/%s.wav" % cue)
			and m.sfx_counts.get(cue, 0) == count + 1 and m.SFX_MIN_GAP_MS.get(cue) == (40 if cue == "cursor" else 120)
			and m.sfx_pool[0].volume_db == m.SFX_BASE_DB + (-2.0 if cue == "confirm" else -4.0),
			"S33: %s placeholder loads at the expected volume and is rate limited" % cue)


func test_media(m) -> void:
	# Variant chooser (pure): no immediate repeat, covers all, handles 0/1 variants.
	check(Data.pick_variant(0, -1, 0.5) == -1 and Data.pick_variant(0, 2, 0.1) == -1, "variant chooser returns -1 without variants")
	check([0.0, 0.5, 0.99].all(func(r): return Data.pick_variant(1, 0, r) == 0 and Data.pick_variant(1, -1, r) == 0), "a single variant is always chosen, even if it was the previous one")
	var chooser_ok := true
	for previous in range(-1, 4):
		var seen := {}
		for i in 100:
			var index := Data.pick_variant(4, previous, i / 100.0)
			chooser_ok = chooser_ok and index >= 0 and index < 4 and index != previous
			seen[index] = true
		chooser_ok = chooser_ok and seen.size() == (4 if previous < 0 else 3)
	chooser_ok = chooser_ok and Data.pick_variant(4, 3, 1.0) == 2 and Data.pick_variant(4, 0, 0.0) == 1
	check(chooser_ok, "variant chooser never repeats the previous variant and reaches every other one")

	# Discovery and per-variant extension priority, without touching the disk.
	var available := ["music_var2.mp3", "music_var2.wav", "music_var1.wav", "music_var7.ogg", "music_var7.wav", "music_var8.wav", "music_var9.ogg", "music_var10.ogg", "music_var11.ogg", "music.wav", "music_lobby.ogg"]
	var exists := func(path: String) -> bool: return path.get_file() in available
	var root: String = m.music_dir + "/"
	check(m.discover_music("music", exists) == [root + "music.wav", root + "music_var1.wav", root + "music_var2.mp3", root + "music_var7.ogg", root + "music_var8.wav", root + "music_var9.ogg", root + "music_var10.ogg"], "music discovery lists the plain file and variants 1-10 with ogg > mp3 > wav per variant")
	check(m.discover_music("music_lobby", exists) == [root + "music_lobby.ogg"] and m.discover_music("music_boss", exists).is_empty(), "stems are discovered independently")

	# Real temp folder with tiny WAVs: 3 combat tracks, 1 lobby track, no boss track.
	var dir := make_temp_dir("variants")
	var original_dir: String = m.music_dir
	for name in ["music", "music_var1", "music_var3", "music_lobby_var2"]:
		write_silent_wav(dir.path_join(name + ".wav"))
	m.music_dir = dir
	m.scan_music()
	var combat: Array = m.music_catalog["music"]
	check(combat == [dir.path_join("music.wav"), dir.path_join("music_var1.wav"), dir.path_join("music_var3.wav")] and m.music_catalog.get("music_lobby", []) == [dir.path_join("music_lobby_var2.wav")] and m.music_catalog["music_boss"].is_empty(), "temp folder: variants discovered, gaps allowed")
	m.show_menu()
	var menu_track: String = m.music_path
	var loads: int = m.music_loads
	var plays: int = m.music_plays
	var stream: AudioStream = m.music_player.stream
	check(menu_track == dir.path_join("music_lobby_var2.wav") and stream is AudioStreamWAV and stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and stream.loop_end == roundi(stream.get_length() * stream.mix_rate) and stream.loop_end > 0, "lobby plays its variant, loaded from the folder and looping over its whole length")
	var menu_states := true
	for screen in ["show_how_to", "show_menu"]:
		m.call(screen)
		menu_states = menu_states and m.desired_music_stem() == "music_lobby" and m.music_path == menu_track
	m.sync_music()
	check(menu_states and m.music_loads == loads and m.music_plays == plays and m.music_player.stream == stream, "lobby screens never reload or restart the right track")
	m.new_run("pastor")
	check(m.desired_music_stem() == "music" and m.music_path in combat, "a round plays a combat variant")
	var ordered: bool = m.music_path == combat[1]
	var cache_bounded := true
	for i in range(1, 9):
		m.start_wave()
		ordered = ordered and m.music_path == combat[1 + i % 2]
		cache_bounded = cache_bounded and m.music_cache.size() <= 2 and m.music_cache.has(m.music_path)
	check(ordered, "numbered combat variants are used in order, skipping gaps and ignoring the plain fallback")
	check(cache_bounded, "at most the current and previous tracks stay loaded")
	m.run["wave"] = Data.WAVES - 1
	m.start_wave()
	check(m.desired_music_stem() == Data.BOSSES[m.run["boss"]]["music"] and m.music_stem == "music" and m.music_path in combat, "round ten without boss tracks falls back to combat music")
	m.end_wave()
	var silent_result: bool = m.desired_music_stem() == "jingle_victory" and m.music_player.stream == null
	m.show_menu()
	check(silent_result and m.desired_music_stem() == "music_lobby" and m.music_path == menu_track,
		"missing victory jingle is silent; returning to menu starts lobby music")
	m.music_dir = original_dir
	m.scan_music()
	check(remove_temp_dir(dir), "temporary variant folder cleaned up")

	# Only music.wav: noncombat screens are silent; boss fallback reuses combat.
	var single := make_temp_dir("single")
	write_silent_wav(single.path_join("music.wav"))
	m.music_dir = single
	m.scan_music()
	m.show_menu()
	var single_ok := true
	for screen in ["show_options", "show_menu", "begin_selection"]:
		m.call(screen)
		single_ok = single_ok and m.music_path.is_empty() and m.music_player.stream == null
	m.new_run("pastor")
	single_ok = single_ok and m.music_path == single.path_join("music.wav")
	loads = m.music_loads
	plays = m.music_plays
	m.run["wave"] = Data.WAVES - 1
	m.start_wave()
	single_ok = single_ok and m.music_path == single.path_join("music.wav")
	check(single_ok and m.music_loads == loads and m.music_plays == plays, "only music.wav: noncombat is silent; boss reuses combat without reloading or restarting")
	m.music_dir = original_dir
	m.scan_music()
	check(remove_temp_dir(single), "temporary single-track folder cleaned up")
	m.show_menu()
	check(m.music_path.is_empty() == lobby_track_missing(m) and m.music_cache.size() <= 2 and m.music_player.bus == &"Music" and m.music_fade_player.bus == &"Music", "lobby music needs a lobby track, cache stays bounded and both players use the Music bus")

	# Ground: variants -> ground.png -> procedural, loaded lazily with its own RNG.
	var arena := make_temp_dir("arena")
	var original_arena: String = m.arena_dir
	m.arena_dir = arena
	m.scan_ground()
	m.choose_ground()
	var procedural_ok: bool = m.ground_variants.is_empty() and m.ground_index == -1 and m.arena_ground == m.arena_procedural
	write_png(arena.path_join("ground.png"), 4, Color.DIM_GRAY)
	m.scan_ground()
	m.choose_ground()
	var slot_ok: bool = m.ground_index == -1 and m.arena_ground != m.arena_procedural and m.arena_ground.get_size() == Vector2(4, 4)
	write_png(arena.path_join("ground_1.png"), 8, Color.SADDLE_BROWN)
	write_png(arena.path_join("ground_2.png"), 6, Color.DARK_OLIVE_GREEN)
	m.scan_ground()
	m.choose_ground()
	var first: int = m.ground_index
	var variant_ok: bool = m.ground_variants.size() == 2 and first in [0, 1] and m.arena_ground.get_size() == Vector2([8, 6][first], [8, 6][first])
	m.choose_ground()
	variant_ok = variant_ok and m.ground_index == 1 - first
	check(procedural_ok and slot_ok and variant_ok, "ground fallback chain: variants, then ground.png, then procedural dirt")
	for path in m.ground_cache.keys():
		if not path.begins_with("res://"):
			m.ground_cache.erase(path)
	m.arena_dir = original_arena
	m.scan_ground()
	check(remove_temp_dir(arena), "temporary arena folder cleaned up")
	m.choose_ground()
	var ground_previous: int = m.ground_index
	var ground_seen := {ground_previous: true}
	var ground_ok := ground_previous >= 0
	for i in 40:
		m.choose_ground()
		ground_ok = ground_ok and m.ground_index != ground_previous and m.arena_ground == m.ground_cache[m.ground_variants[m.ground_index]]
		ground_previous = m.ground_index
		ground_seen[ground_previous] = true
	check(ground_ok and ground_seen.size() == 4 and m.ground_cache.size() == 4 and m.arena_ground.get_size() == Vector2(1024, 1024), "rounds cycle the 4 imported 1024 px grounds without an immediate repeat")
	var dims: Array = m.ground_variants.map(func(path): return m.ground_dims.get(path, -1.0))
	check(dims.all(func(d): return d >= 0.0 and d <= m.GROUND_MAX_DIM) and dims.max() - dims.min() > 0.2 and dims[3] == dims.max(), "brighter ground variants get a stronger dark overlay %s" % [dims])
	seed(77)
	var roll := randf()
	seed(77)
	var combat_before: int = m.combat_rng.state
	m.choose_ground()
	m.sync_music(true)
	check(randf() == roll and m.combat_rng.state == combat_before, "ground and music picks do not consume gameplay random numbers")

	# Healing Tamal pickup icon and its code-drawn fallback.
	check(m.tamal_icon != null and m.tamal_icon.get_size() == Vector2(128, 128) and m.TAMAL_ICON_SIZE >= 34.0 and m.TAMAL_ICON_SIZE <= 40.0, "Tamal pickup uses the 128 px art drawn at 34-40 px")
	var icon: Texture2D = m.tamal_icon
	m.new_run("pastor")
	m.run["drops"].append({"pos": m.run["p"]["pos"] + Vector2(60, 0), "tamal": true})
	m.tamal_icon = null
	m.queue_redraw()
	await process_frame
	await process_frame
	m.tamal_icon = icon
	m.queue_redraw()
	await process_frame
	check(m.state == "wave" and m.tamal_count() == 1, "Tamal draws with and without the icon file")
	m.show_menu()


func test_leveling(m) -> void:
	var xp_to_next := Callable(Data, "xp_to_next")
	var odds := Callable(Data, "upgrade_tier_odds")
	var tier := Callable(Data, "upgrade_tier")
	var hud := Callable(m, "xp_hud_data")
	var choose := Callable(m, "choose_upgrade")
	var reroll_upgrade := Callable(m, "reroll_upgrade")
	var cost := Callable(m, "upgrade_reroll_cost")
	var monotonic := xp_to_next.is_valid()
	if monotonic:
		for level in range(1, 30):
			monotonic = monotonic and xp_to_next.call(level) < xp_to_next.call(level + 1)
	check(monotonic, "XP curve grows at every level")
	var normalized := odds.is_valid() and tier.is_valid()
	if normalized:
		for level in [1, 2, 10, 99]:
			for luck in [-5.0, 0.0, 0.5, 5.0]:
				var weights: Array = odds.call(level, luck)
				normalized = normalized and weights.size() == 4 and is_equal_approx(weights.reduce(func(a, b): return a + b, 0.0), 1.0) and weights.all(func(w): return w >= 0.0)
		var rng := RandomNumberGenerator.new()
		var sums := []
		for params in [[2, 0.0], [10, 0.0], [2, 0.8]]:
			rng.seed = 410
			var total := 0
			for i in 1000:
				total += int(tier.call(params[0], params[1], rng.randf()))
			sums.append(total)
		normalized = normalized and sums[0] < sums[1] and sums[0] < sums[2]
	check(normalized, "tier odds normalize and seeded draws improve with level and luck")

	m.new_run("pastor")
	m.run["bonus"]["pickup"] = 0.3
	m.run["bonus"]["xp_gain"] = 0.5
	m.spawn_enemy("bloater")
	var enemy: Dictionary = m.run["enemies"].back()
	enemy["pos"] = m.run["p"]["pos"] + Vector2(112, 0)
	m.damage_enemy(enemy, 999, Vector2.ZERO)
	var drops: Array = m.run["drops"]
	var orbs := drops.filter(func(drop): return not drop.has("tamal"))
	var orb: Dictionary = orbs[0] if not orbs.is_empty() else {}
	var origin: Vector2 = orb.get("pos", Vector2.ZERO)
	var coins: int = m.run["coins"]
	check(orbs.size() == 1 and orb.get("v") == 3 and orb.get("xp") == 3
		and origin == enemy["pos"], "bloater death drops one orb worth 3 coins and 3 XP")
	m.step(0.05, Vector2.ZERO)
	check(not orb.is_empty() and orb["pos"].x < origin.x and m.run["xp"] == 0 and m.run["coins"] == coins,
		"pickup range attracts the orb without awarding distant loot")
	for i in 10:
		m.step(0.05, Vector2.ZERO)
	check(is_equal_approx(m.run["xp"], 4.5) and m.run["coins"] == coins + 3 and not drops.has(orb),
		"collecting the orb grants both coins and fractional XP")
	if not (xp_to_next.is_valid() and hud.is_valid() and choose.is_valid() and reroll_upgrade.is_valid() and cost.is_valid()):
		check(false, "level-up progression, HUD and selection interfaces exist")
		return
	var hp: float = m.max_hp()
	m.run["bonus"]["xp_gain"] = 0.0
	m.run["drops"].append({"pos": m.run["p"]["pos"], "v": 0, "xp": xp_to_next.call(1) + xp_to_next.call(2) + xp_to_next.call(3)})
	m.step(0.01, Vector2.ZERO)
	check(m.run["level"] == 4 and m.max_hp() == hp + 3 and m.run["pending_upgrades"] == [2, 3, 4], "large grant adds one PS and queues one ordered choice per level")
	var bar: Dictionary = hud.call()
	check(bar["level"] == 4 and bar["xp"] == m.run["xp"] and bar["target"] == xp_to_next.call(4) and is_equal_approx(bar["fill"], bar["xp"] / bar["target"]), "HUD has actual XP, threshold, fill and level")
	m.end_wave()
	check(m.state == "levelup" and m.run["offers"].is_empty(), "wave end opens choices before generating shop")
	var cards := m.ui.find_child("UpgradeCards", true, false) as Control
	var offers: Array = m.run["upgrade_offers"]
	var distinct := {}
	for offer in offers:
		distinct[offer["id"]] = true
	check(cards != null and cards.get_child_count() == 4 and distinct.size() == 4, "four distinct upgrade cards build")
	m.run["coins"] = 0
	var before: Array = offers.duplicate(true)
	check(not reroll_upgrade.call() and m.run["coins"] == 0 and m.run["upgrade_offers"] == before and m.run["pending_upgrades"] == [2, 3, 4] and m.run["msg"] == "No te alcanza para repetir.", "poor reroll preserves coins, queue and offers and shows the error")
	var price: int = cost.call()
	m.run["coins"] = price
	check(reroll_upgrade.call() and m.run["coins"] == 0 and m.run["upgrade_offers"] != before and m.run["pending_upgrades"] == [2, 3, 4], "paid reroll charges exact cost and does not consume a choice")
	var expected: Dictionary = m.run["bonus"].duplicate()
	for key in m.run["upgrade_offers"][0]["mods"]:
		expected[key] += m.run["upgrade_offers"][0]["mods"][key]
	var button := m.ui.find_child("ChooseUpgrade0", true, false) as Button
	if button != null:
		button.pressed.emit()
	check(button != null and m.run["bonus"] == expected and m.run["pending_upgrades"] == [3, 4] and m.run["upgrades"].size() == 1 and cost.call() == 3, "choosing applies exact stats and resets the next screen's cost")
	var pending := m.ui.find_child("UpgradePending", true, false) as Label
	check(pending != null and pending.text == "2 DE 3", "next screen shows ordered choice counter")
	check(choose.call(0) and m.state == "levelup" and m.run["pending_upgrades"] == [4], "second choice advances to the third screen")
	check(choose.call(0) and m.state == "shop" and m.run["pending_upgrades"].is_empty() and m.run["upgrades"].size() == 3 and not choose.call(0), "last choice opens shop and cannot be consumed twice")
	m.start_wave()
	check(m.run["level"] == 4 and m.run["xp"] == bar["xp"], "level and overflow XP persist across rounds")
	m.restart_from_pause()
	check(m.run["level"] == 1 and m.run["xp"] == 0 and m.run["upgrades"].is_empty() and m.run["pending_upgrades"].is_empty(), "restart clears level, XP and upgrades")

func test_art_rules(m) -> void:
	m.new_run("pastor")
	m.gain_xp(Data.xp_to_next(1))
	m.end_wave()
	var offers: Array = []
	for upgrade in Data.UPGRADES:
		if upgrade["id"] in ["salsa", "monedero", "paso_ligero"]:
			var offer: Dictionary = upgrade.duplicate(true)
			offer["tier"] = 1
			offers.append(offer)
	m.run["upgrade_offers"] = offers
	m.show_levelup()
	var upgrades_ok := offers.size() == 3
	var effects_ok := upgrades_ok
	for i in offers.size():
		var art := m.ui.find_child("UpgradeIcon%d" % i, true, false) as TextureRect
		upgrades_ok = upgrades_ok and art != null and art.texture != null \
			and art.texture.resource_path == "res://assets/icons/upgrades/%s.png" % offers[i]["id"] \
			and art.texture.get_size() == Vector2(256, 256)
		var button: Node = m.ui.find_child("ChooseUpgrade%d" % i, true, false)
		var key: String = offers[i]["mods"].keys()[0]
		effects_ok = effects_ok and button != null and button.find_child("StatIcon_" + key, true, false) is TextureRect
	check(upgrades_ok, "three new upgrades show their 256px textures on cards")
	check(effects_ok, "level-up effects have stat icon nodes")
	await process_frame
	await process_frame
	var fit := true
	for i in offers.size():
		var effects := m.ui.find_child("UpgradeEffects%d" % i, true, false) as RichTextLabel
		fit = fit and effects != null and effects.get_line_count() == 2 \
			and effects.get_global_rect().end.y <= effects.get_parent().get_parent().get_global_rect().end.y + 1.0
	check(fit, "new upgrades fit one signed stat line and one preview line")
	var stat_art_ok := Data.STATS.size() == 16
	for key in Data.STATS:
		var path := "res://assets/icons/stats/%s.png" % key
		var icon := load(path) as Texture2D if ResourceLoader.exists(path, "Texture2D") else null
		stat_art_ok = stat_art_ok and icon != null and icon.get_size() == Vector2(64, 64)
	check(stat_art_ok, "all 16 stat ids have 64px textures")
	m.show_shop()
	var rows_ok: bool = not m.ui.find_child("StatIcon_level", true, false)
	for key in Data.STATS:
		rows_ok = rows_ok and m.ui.find_child("StatIcon_" + key, true, false) is TextureRect
	check(rows_ok, "shop stat rows show art except the level row")
	m.start_wave()
	m.set_run_paused(true)
	check(m.ui.find_child("StatIcon_hp", true, false) is TextureRect, "pause stat rows show art")
	m.set_run_paused(false)
	var missing_ok: bool = m.has_method("stat_icon")
	if missing_ok:
		m.stat_icon_dir = "user://smoke_missing_stat_art"
		m.show_levelup()
		missing_ok = m.ui.find_children("StatIcon_*", "TextureRect", true, false).is_empty()
		m.show_shop()
		missing_ok = missing_ok and m.ui.find_children("StatIcon_*", "TextureRect", true, false).is_empty()
		m.stat_icon_dir = "res://assets/icons/stats"
	check(missing_ok, "missing stat art creates no icon nodes on cards or rows")

	var sheets_ok: bool = m.has_method("fx_sheet_cell")
	if sheets_ok:
		sheets_ok = m.fx_sheet_cell("slash_6f.png", Vector2i(1536, 256)) == 256 \
			and m.fx_sheet_cell("slash_12f.png", Vector2i(3072, 256)) == 256 \
			and m.fx_sheet_cell("slash_6f.png", Vector2i(1535, 256)) == 0 \
			and m.fx_sheet_cell("trail.png", Vector2i(512, 128)) == 0
	check(sheets_ok, "effect sheet name determines square cell size and rejects malformed sheets")
	var loader_ok: bool = m.has_method("load_fx_art")
	if loader_ok:
		m.load_fx_art("user://smoke_missing_fx_art")
		loader_ok = m.fx_art.is_empty()
		m.load_fx_art()
		loader_ok = loader_ok and m.fx_art.size() == 5
	check(loader_ok, "effect textures load and a missing folder selects drawn fallbacks")
	var trail_ok: bool = m.has_method("projectile_trail_rect")
	if trail_ok:
		var eligible := 0
		for i in 120:
			if m.projectile_trail_rect(Vector2(800, 0), 0.05, 3.0, i).has_area():
				eligible += 1
		trail_ok = eligible == 48
	check(trail_ok, "120 projectiles schedule at most 48 trail sprites")


func test_levelup_cards(m) -> void:
	m.new_run("pastor")
	m.gain_xp(Data.xp_to_next(1) + Data.xp_to_next(2))
	m.end_wave()
	var fixture: Array = []
	for i in 4:
		var offer: Dictionary = Data.UPGRADES[[6, 5, 3, 7][i]].duplicate(true)
		offer["tier"] = i + 1
		fixture.append(offer)
	fixture[2]["mods"]["armor"] = -2
	fixture[3]["id"] = "smoke_missing_upgrade"
	m.run["upgrade_offers"] = fixture
	m.run["coins"] = 20
	m.show_levelup()

	var row := m.ui.find_child("UpgradeCards", true, false) as Control
	var styled := row != null and row.get_child_count() == 4
	var frames_ok := true
	var tiers_ok := true
	var palette := [Color("dee4e1"), Color("8bc4ff"), Color("d2a9ff"), Color("ff7770")]
	for i in 4:
		var button := m.ui.find_child("ChooseUpgrade%d" % i, true, false) as Button
		var path := "res://assets/ui/cards/card_frame_%d.png" % (i + 1)
		var texture := load(path) as Texture2D if ResourceLoader.exists(path, "Texture2D") else null
		frames_ok = frames_ok and texture != null and texture.get_size() == Vector2(360, 540)
		var frame := button.get_theme_stylebox("normal") as StyleBoxTexture if button else null
		tiers_ok = tiers_ok and frame != null and frame.texture != null and frame.texture.resource_path == path
		var badge := m.ui.find_child("UpgradeBadge%d" % i, true, false) as Label
		var title := m.ui.find_child("UpgradeName%d" % i, true, false) as Label
		var tier := m.ui.find_child("UpgradeTier%d" % i, true, false) as Label
		styled = styled and button != null and badge != null and badge.text == str(i + 1) \
			and title != null and title.text == fixture[i]["name"].to_upper() and tier != null and tier.text == "MEJORAR " + Data.UPGRADE_TIERS[i]
		if title != null:
			styled = styled and title.size.x <= Data.CARD_NAME_RECT.size.x * button.size.x + 0.5
	check(styled, "level-up offers show four numbered, named cards with tier tags")
	check(frames_ok, "four tier frame textures share the 360×540 canvas")
	check(tiers_ok, "level-up offers use distinct tier I–IV frame textures")
	var mid := Data.CARD_ICON_CENTER
	var radius := Data.CARD_ICON_RADIUS
	var banner := Data.CARD_NAME_RECT
	var panel := Data.CARD_TEXT_RECT
	var radii := Vector2(radius, radius * 360.0 / 540.0)
	var unit := Rect2(0, 0, 1, 1)
	check(radius > 0 and unit.encloses(Rect2(mid - radii, radii * 2))
		and banner.has_area() and panel.has_area() and unit.encloses(banner) and unit.encloses(panel)
		and mid.y + radii.y <= banner.position.y and banner.end.y <= panel.position.y,
		"tier frame geometry stays in bounds with the circle above the banner and panel")
	var positive := m.ui.find_child("UpgradeEffects0", true, false) as RichTextLabel
	var negative := m.ui.find_child("UpgradeEffects2", true, false) as RichTextLabel
	var hp: int = roundi(m.max_hp())
	check(positive != null and negative != null and positive.get_parsed_text() == "PS máximos +6\n%d -> %d" % [hp, hp + 6]
		and negative.get_parsed_text().begins_with("Armadura -2") and "[color=#a7e6ae]+6" in positive.text
		and "[color=#ff9d98]-2" in negative.text, "effects preview totals and only tint the signed deltas")
	var icon := m.ui.find_child("UpgradeIcon0", true, false) as TextureRect
	var fallback := m.ui.find_child("UpgradeIcon3", true, false) as Label
	check(icon != null and icon.texture != null and icon.texture.resource_path == "res://assets/icons/upgrades/caldo.png"
		and fallback != null and fallback.text == fixture[3]["emoji"] and fallback.size == icon.size, "PNG and emoji share the level-up icon slot")

	var title := m.ui.find_child("UpgradeTitle", true, false) as Label
	var pending := m.ui.find_child("UpgradePending", true, false) as Label
	var repeat := m.ui.find_child("RepeatUpgrade", true, false) as Button
	var price: int = m.upgrade_reroll_cost()
	check(title != null and title.text == "¡SUBISTE DE NIVEL!" and pending != null and pending.text == "1 DE 2"
		and repeat != null and repeat.text == "REPETIR - %d" % price
		and m.ui.find_child("PapelPicado", true, false) != null, "the level-up frame shows its title, pending counter, paper strip and reroll price")

	var original := root.size
	var extents := [Vector2i(1920, 1080), Vector2i(1280, 720)]
	var layout_fits := func(cards: Control, extent: Vector2i) -> bool:
		var context := cards.get_parent().get_node("UpgradeContext") as Control
		var reroll := cards.get_parent().get_node("RepeatUpgrade") as Control
		var hint := cards.get_parent().get_node("UpgradeHint") as Control
		var lift := cards.size.y * 0.015
		var contained := context.position.y + context.size.y < cards.position.y - lift \
			and cards.position.y + cards.size.y + lift < reroll.position.y \
			and reroll.position.y + reroll.size.y < hint.position.y
		var pixel_scale := Vector2(extent) / root.get_visible_rect().size
		var bounds := Rect2(Vector2.ZERO, Vector2(extent)).grow(1.0)
		for node in cards.get_parent().find_children("*", "Control", true, false):
			var rect: Rect2 = node.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, node.size)
			contained = contained and bounds.encloses(Rect2(rect.position * pixel_scale, rect.size * pixel_scale))
			if node is RichTextLabel:
				contained = contained and node.get_content_height() <= node.size.y and node.get_content_width() <= node.size.x
		return contained
	for extent in extents:
		root.size = extent
		await process_frame
		await process_frame
		check(row != null and row.size.x > 1200 and layout_fits.call(row, extent),
			"level-up card content fits at %s" % extent)
	root.size = original

	var first := m.ui.find_child("ChooseUpgrade0", true, false) as Button
	first.grab_focus()
	await create_timer(0.16, true, false, true).timeout
	var focus := first.get_theme_stylebox("focus") as StyleBoxFlat
	var normal := first.get_theme_stylebox("normal") as StyleBoxTexture
	var pressed := first.get_theme_stylebox("pressed") as StyleBoxTexture
	check(first.has_focus() and first.scale.is_equal_approx(Vector2(1.03, 1.03)) and focus != null
		and focus.border_color == Color("edbd64") and pressed != null and normal != null
		and pressed.texture == normal.texture and pressed.modulate_color != normal.modulate_color,
		"focused card grows in place with a gold outline and has a distinct pressed state")

	var old_frame_dir = m.get("card_frame_dir")
	var fallback_ok := old_frame_dir is String
	if fallback_ok:
		m.set("card_frame_dir", "res://smoke_missing_card_frames")
		m.show_levelup()
		for i in 4:
			var drawn := m.ui.find_child("ChooseUpgrade%d" % i, true, false) as Button
			var style := drawn.get_theme_stylebox("normal") as StyleBoxFlat if drawn else null
			fallback_ok = fallback_ok and style != null and style.border_color == palette[i] \
				and drawn.get_node_or_null("LoteriaFrame") != null
		m.set("card_frame_dir", old_frame_dir)
		m.show_levelup()
		repeat = m.ui.find_child("RepeatUpgrade", true, false) as Button
	check(fallback_ok, "missing tier textures fall back to the original drawn cards and tier borders")
	if repeat:
		repeat.pressed.emit()
	check(m.run["coins"] == 20 - price and m.run["upgrade_offers"] != fixture and m.run["pending_upgrades"] == [2, 3],
		"the level-up reroll button charges and refreshes without consuming a choice")
	var keys_work := true
	for i in 4:
		m.new_run("pastor")
		m.gain_xp(Data.xp_to_next(1) + Data.xp_to_next(2))
		m.end_wave()
		var expected: String = m.run["upgrade_offers"][i]["id"]
		var key := InputEventKey.new()
		key.keycode = KEY_1 + i
		key.pressed = true
		root.push_input(key)
		key.echo = true
		root.push_input(key)
		keys_work = keys_work and m.run["upgrades"].size() == 1 and m.run["upgrades"][0]["id"] == expected \
			and m.run["pending_upgrades"] == [3]
	check(keys_work, "keys 1–4 choose their offers once even when held")
	m.run["upgrade_offers"] = [m.run["upgrade_offers"][0]]
	m.show_levelup()
	var single := m.ui.find_child("ChooseUpgrade0", true, false) as Button
	var center := (single.get_global_transform() * Rect2(Vector2.ZERO, single.size)).get_center().x
	var centered := is_equal_approx(center, Data.W / 2.0) and m.ui.find_child("ChooseUpgrade1", true, false) == null
	for extent in extents:
		root.size = extent
		await process_frame
		await process_frame
		centered = centered and layout_fits.call(single.get_parent(), extent)
	root.size = original
	check(centered, "a single offer is centered and fits at both resolutions without empty cards")


func test_level_balance(m) -> void:
	seed(7328)
	m.shop_rng.seed = 7328
	m.upgrade_rng.seed = 7328
	m.combat_rng.seed = 7328
	m.new_run("pastor")
	var levels := []
	var final_eligible := 0
	var priorities := {"regen": 4.0, "armor": 2.0, "hp": 0.3, "dmg": 10.0, "atk_speed": 10.0}
	for wave in range(1, Data.WAVES + 1):
		if wave == Data.WAVES:
			equip_reference(m) # This replay isolates the progression economy; final combat uses an endgame arsenal.
		if wave == Data.WAVES:
			final_eligible = m.run["level"]
		var replay_seconds := 120.0 if wave == Data.WAVES else Data.wave_time(wave)
		for tick in ceili(replay_seconds / 0.05) + 2:
			if m.state != "wave":
				break
			m.step(0.05, balance_direction(m))
		levels.append(m.run["level"])
		while m.state == "levelup":
			var best := 0
			var rating := -1.0
			for i in m.run["upgrade_offers"].size():
				var mods: Dictionary = m.run["upgrade_offers"][i]["mods"]
				var score := 0.0
				for key in mods:
					score += priorities.get(key, 0.1) * mods[key]
				if score > rating:
					rating = score
					best = i
			if not m.choose_upgrade(best):
				break
		if m.state != "shop":
			break
		for i in m.run["offers"].size():
			if m.run["offers"][i]["kind"] == "weapon":
				m.buy(i)
		for i in m.run["offers"].size():
			if m.run["offers"][i]["kind"] == "item":
				m.buy(i)
		m.start_wave()
	check(m.won and m.state == "over" and levels.size() == 10 and levels.back() >= 6,
		"default run reaches at least LV.6 by round 10: levels=%s, kills=%d" % [levels, m.run["kills"]])
	var consumed: Array = m.run["upgrades"].map(func(choice): return choice["level"])
	check(m.run["pending_upgrades"].is_empty() and consumed == range(2, final_eligible + 1), "earlier choices are consumed in order; final-round choices are discarded")

# Hold position to hit with the starter; dodge clusters before they make contact.
func balance_direction(m) -> Vector2:
	var position: Vector2 = m.run["p"]["pos"]
	var arena := Data.ARENA_RECT.grow(-Data.ARENA_PLAYER_MARGIN)
	var threats := []
	for enemy in m.run["enemies"]:
		var at: Vector2 = enemy["pos"]
		if enemy["hp"] > 0.0 and at.distance_to(position) < 115.0:
			threats.append([at.move_toward(position, float(enemy["t"]["speed"]) * 0.14), enemy["t"]["size"]])
	var incoming := []
	for bullet in m.run["enemy_bullets"]:
		var start: Vector2 = bullet["pos"]
		if start.distance_to(position) < 120.0:
			incoming.append([start, start + bullet["vel"] * 0.35])
	var best := Vector2.ZERO
	var best_cost := INF
	for i in 9:
		var dir := Vector2.ZERO if i == 0 else Vector2.from_angle((i - 1) * TAU / 8.0)
		var candidate := (position + dir * 35.0).clamp(arena.position, arena.end)
		var cost: float = candidate.distance_to(arena.get_center()) * 0.014 + (0.0 if i == 0 else 1.5)
		for threat in threats:
			var clearance: float = candidate.distance_to(threat[0]) - threat[1]
			cost += pow(maxf(0.0, 32.0 - clearance), 2) * 0.12
		for shot in incoming:
			var closest := Geometry2D.get_closest_point_to_segment(candidate, shot[0], shot[1])
			cost += pow(maxf(0.0, 32.0 - candidate.distance_to(closest)), 2) * 0.12
		if cost < best_cost:
			best_cost = cost
			best = dir
	return best

func offer_item(item: Dictionary) -> Dictionary:
	return {"kind": "item", "ref": item, "price": 10, "sold": false}


func test_market(m) -> void:
	var ids := {}
	var trades := 0
	var valid := true
	for item in Data.ITEMS:
		var id: String = item.get("id", "")
		var rarity: int = item.get("rarity", 0)
		var mods: Dictionary = item.get("mods", {})
		valid = valid and not id.is_empty() and not ids.has(id) and rarity >= 1 and rarity <= 4
		ids[id] = true
		if mods.values().any(func(value): return value < 0):
			trades += 1
	check(Data.ITEMS.size() == 32 and valid, "32 unique items with valid rarities")
	check(trades >= 17, "at least 60% of items have trade-offs")
	var has_market: bool = m.has_method("rarity_odds") and m.has_method("roll_item") and m.has_method("toggle_lock")
	check(has_market, "market exposes rarity odds, seeded item rolls and card locks")
	if not has_market:
		return
	for item in Data.ITEMS:
		m.new_run("pastor")
		m.end_wave()
		m.run["coins"] = 1000
		var expected: Dictionary = m.run["bonus"].duplicate()
		var mods: Dictionary = item["mods"]
		var ok := true
		var consumable: bool = item.get("special") == "heal"
		check((mods.size() >= 1 and mods.size() <= 3) or consumable, item["id"] + ": valid modifier count")
		var rebate: int = 8 if item.get("special") == "rebate" else 0
		var sample_count := mini(2, item.get("max", 2))
		for n in sample_count:
			m.run["offers"][0] = offer_item(item)
			if consumable:
				m.run["p"]["hp"] = 1.0
			ok = m.buy(0) and ok
			for key in mods:
				expected[key] += mods[key]
			ok = ok and m.run["bonus"] == expected and m.run["coins"] == 1000 - (10 - rebate) * (n + 1)
			ok = ok and m.run["items"].get(item["id"], 0) == (0 if consumable else n + 1)
			if consumable:
				ok = ok and m.run["p"]["hp"] == m.max_hp()
		check(ok, item["id"] + ": buys and stacks exact mods or consumes immediately")
		if item.has("max"):
			for n in range(sample_count, item["max"]):
				m.run["offers"][0] = offer_item(item)
				ok = m.buy(0) and ok
			var before: Dictionary = m.run["bonus"].duplicate()
			var coins: int = m.run["coins"]
			m.run["offers"][0] = offer_item(item)
			check(ok and not m.buy(0) and m.run["bonus"] == before and m.run["coins"] == coins
				and m.run["items"][item["id"]] == item["max"] and not m.run["offers"][0]["sold"],
				item["id"] + ": rejects purchase at stack cap without changes")
	var good_odds := true
	for wave in range(1, 10):
		for luck in [-0.5, 0.0, 0.25, 1.0]:
			var odds: Array = m.rarity_odds(wave, luck)
			var next_wave: Array = m.rarity_odds(wave + 1, luck)
			var more_luck: Array = m.rarity_odds(wave, luck + 0.05)
			good_odds = good_odds and odds.size() == 4 and is_equal_approx(odds.reduce(func(a, b): return a + b, 0.0), 1.0)
			for i in 4:
				good_odds = good_odds and odds[i] >= 0.0
				if i > 0:
					good_odds = good_odds and next_wave[i] > odds[i] and more_luck[i] >= odds[i]
	check(good_odds and m.rarity_odds(4, 0.3)[0] < m.rarity_odds(4, 0.0)[0], "rarity odds normalize and improve with wave and luck")
	var rolls := []
	for n in 2:
		var batch := []
		m.shop_rng.seed = 100
		for i in 30:
			batch.append(m.roll_item(5, 0.2)["id"])
		rolls.append(batch)
	check(rolls[0] == rolls[1] and rolls[0].any(func(id): return id != rolls[0][0]), "seeded item rolls repeat a varied sequence")

	for c in Data.CHARACTERS:
		m.new_run(c["id"])
		m.end_wave()
		var tabs := m.ui.find_child("StatsTabs", true, false) as TabContainer
		check(tabs != null and tabs.get_tab_title(0) == "Principal" and tabs.get_tab_title(1) == "Secundaria"
			and m.ui.find_child("Offers", true, false).get_child_count() == 4, c["id"] + ": shop and both stats tabs build")
	m.run["coins"] = 100
	var old: Array = m.run["offers"].map(func(o): return o["ref"]["id"])
	var locked: Dictionary = m.run["offers"][0].duplicate()
	m.ui.find_child("Lock0", true, false).pressed.emit()
	check(m.ui.find_child("Lock0", true, false).button_pressed, "lock button reflects the locked offer")
	check(m.reroll() and m.run["coins"] == 97 and m.run["offers"][0]["ref"] == locked["ref"]
		and m.run["offers"][0]["price"] == locked["price"], "locked card survives paid reroll")
	var changed := true
	for i in range(1, 4):
		changed = changed and m.run["offers"][i]["ref"]["id"] not in old
	check(changed, "unlocked offers change on reroll")
	check(m.reroll() and m.run["coins"] == 93, "reroll cost increases")
	var offers: Array = m.run["offers"].duplicate(true)
	m.run["coins"] = 0
	check(not m.reroll() and m.run["coins"] == 0 and m.reroll_cost() == 5 and m.run["offers"] == offers,
		"unaffordable reroll preserves offers and cost")
	m.run["coins"] = 93
	m.start_wave()
	m.end_wave()
	check(m.run["offers"][0]["ref"] == locked["ref"] and m.run["offers"][0]["price"] == locked["price"]
		and m.run["offers"][0]["locked"] and m.run["coins"] == 93, "locked offer carries to next round without refund")
	m.start_wave()
	m.set_run_paused(true)
	check(m.ui.find_child("StatsTabs", true, false) is TabContainer, "pause shares the shop stats tabs")

	m.new_run("pastor")
	m.run["bonus"]["crit"] = 1.0
	m.run["bonus"]["lifesteal"] = 1.0
	m.combat_rng.seed = 95
	m.run["p"]["hp"] = 10.0
	m.spawn_enemy("boss")
	var enemy: Dictionary = m.run["enemies"][0]
	var hp: float = enemy["hp"]
	m.hit_with_weapon(enemy, 5.0, Vector2.ZERO, Data.WEAPONS["cuchillo"])
	check(enemy["hp"] == hp - 10.0 and m.run["p"]["hp"] == 11.0, "100% crit doubles damage and lifesteal heals one PS")
	m.run["enemies"].clear()
	m.run["weapons"].clear()
	m.run["bonus"]["armor"] = 15.0
	m.spawn_enemy("zombie")
	m.run["enemies"][0]["pos"] = m.run["p"]["pos"]
	m.step(0.01, Vector2.ZERO)
	check(m.run["p"]["hp"] == 8.5, "15 armor halves actual contact damage")
	m.run["enemies"].clear()
	var pos: Vector2 = m.run["p"]["pos"]
	m.run["drops"] = [{"pos": pos + Vector2(100, 0), "v": 1}]
	m.step(0.05, Vector2.ZERO)
	var original: Vector2 = m.run["drops"][0]["pos"]
	m.run["bonus"]["pickup"] = 0.5
	m.step(0.05, Vector2.ZERO)
	check(original == pos + Vector2(100, 0) and m.run["drops"][0]["pos"].x < original.x, "pickup range attracts coins farther out")
	m.run["bonus"]["coin_gain"] = 0.5
	var coins: int = m.run["coins"]
	m.run["drops"] = [{"pos": pos, "v": 2}, {"pos": pos + Vector2(30, 0), "v": 1}]
	m.step(0.0, Vector2.ZERO)
	check(m.run["coins"] == coins + 3, "coin gain multiplies coin pickup")
	m.end_wave()
	check(m.run["coins"] == coins + 3 and m.run.get("coin_reserve", -1) == 1,
		"end-of-wave banks raw ground value without applying coin gain or paying it")
	var pinata: Dictionary = Data.ITEMS.filter(func(item): return item.get("special") == "extra_coin")[0]
	m.run["offers"][0] = offer_item(pinata)
	check(m.buy(0), "Piñata can be purchased")
	m.start_wave()
	m.combat_rng.seed = 42
	var roller := RandomNumberGenerator.new()
	roller.seed = 42
	var extras := 0
	for i in 30:
		extras += int(roller.randf() < 0.20)
		m.spawn_enemy("zombie")
		m.damage_enemy(m.run["enemies"].back(), 999.0, Vector2.ZERO)
	var orbs: Array = m.run["drops"].filter(func(drop): return not drop.has("tamal"))
	check(extras > 0 and extras < 30 and orbs.size() == 30 + extras
		and orbs.all(func(drop): return drop.get("v") == 1 and drop.get("xp") in [0, 1])
		and orbs.filter(func(drop): return drop.get("xp") == 1).size() == 30,
		"Piñata rolls the same extra coins as coin-only orbs without increasing XP")


func selection_bounds(grid: GridContainer, next: Button, target: Vector2i) -> bool:
	var window := Rect2(Vector2.ZERO, Vector2(target))
	var scale_to_window := root.get_stretch_transform()
	var footer := scale_to_window * next.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, next.size)
	if not window.grow(1).encloses(footer):
		print("Selection footer outside %s: %s (%s)" % [target, footer, grid.name])
		return false
	for card: Button in grid.get_children():
		var bounds := scale_to_window * card.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, card.size)
		if not window.grow(1).encloses(bounds) or bounds.end.y >= footer.position.y:
			print("Selection card outside %s: %s (%s), footer %s" % [target, bounds, card.name, footer])
			return false
	return true


func click_selection(button: Button) -> bool:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = root.get_stretch_transform() * button.get_global_transform_with_canvas() * (button.size / 2)
	click.pressed = true
	root.push_input(click)
	click.pressed = false
	root.push_input(click)
	return button.button_pressed


func select_with_input(button: Button, direction: InputEvent, accept: InputEvent) -> bool:
	root.push_input(direction)
	var focused := root.gui_get_focus_owner() == button
	accept.set("pressed", true)
	root.push_input(accept)
	accept.set("pressed", false)
	root.push_input(accept)
	return focused and button.button_pressed


func test_selection_skin(m) -> void:
	var right := InputEventKey.new()
	right.keycode = KEY_RIGHT
	right.pressed = true
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	var dpad := InputEventJoypadButton.new()
	dpad.button_index = JOY_BUTTON_DPAD_RIGHT
	dpad.pressed = true
	var accept := InputEventJoypadButton.new()
	accept.button_index = JOY_BUTTON_A
	var original := root.size
	var hero_ok := true
	var weapon_ok := true
	var picante_ok := true
	var bounds_ok := true
	var rules_fit := true
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		m.show_menu()
		press_play_to_characters(m)
		var heroes := m.ui.find_child("CharacterGrid", true, false) as GridContainer
		var next := m.ui.find_child("Next", true, false) as Button
		var details := m.ui.find_child("CharacterPreview", true, false) as VBoxContainer
		await process_frame
		var hero_click := click_selection(heroes.get_node("pastor"))
		var badges := heroes.find_children("Number", "Label", true, false)
		var keyboard := select_with_input(heroes.get_node("burrito"), right, enter)
		var controller := select_with_input(heroes.get_node("churro"), dpad, accept)
		hero_ok = hero_ok and heroes.columns == 5 and heroes.get_child_count() == 5 \
			and badges.size() == 5 and hero_click and keyboard and controller \
			and details.find_child("PreviewDescription", true, false).text == Data.CHARACTERS[2]["desc"] \
			and details.find_children("*", "Label", true, false).any(func(label): return label.text.contains("Velocidad: +25%")) \
			and details.find_children("StatIcon_*", "TextureRect", true, false).size() == 4
		bounds_ok = bounds_ok and selection_bounds(heroes, next, target)
		heroes.get_node("churro").pressed.emit()
		next.pressed.emit()
		var weapons := m.ui.find_child("WeaponGrid", true, false) as GridContainer
		next = m.ui.find_child("Next", true, false) as Button
		weapons.get_child(0).grab_focus()
		await process_frame
		keyboard = select_with_input(weapons.get_node("latigo_churro"), right, enter)
		controller = select_with_input(weapons.get_node("katana_caramelo"), dpad, accept)
		details = m.ui.find_child("WeaponPreview", true, false) as VBoxContainer
		weapon_ok = weapon_ok and weapons.columns == 4 and weapons.get_child_count() == 8 \
			and keyboard and controller and details != null \
			and details.find_child("PreviewName", true, false).text == Data.WEAPONS["katana_caramelo"]["name"] \
			and details.find_children("WeaponStat*", "Label", true, false).size() == 4
		bounds_ok = bounds_ok and selection_bounds(weapons, next, target)
		var weapon_click := click_selection(weapons.get_node("latigo_churro"))
		weapon_ok = weapon_ok and weapon_click
		next.pressed.emit()
		var levels := m.ui.find_child("DangerGrid", true, false) as GridContainer
		var begin := m.ui.find_child("Begin", true, false) as Button
		await process_frame
		var level_click := click_selection(levels.get_node("Danger4"))
		await process_frame
		var description := m.ui.find_child("DangerDescription", true, false) as Label
		picante_ok = picante_ok and levels.columns == 6 and levels.get_child_count() == 6 \
			and level_click and description != null and description.text == Data.DANGER[4]["desc"] \
			and description.get_parent().get_parent().get_global_rect().grow(-25).encloses(description.get_global_rect())
		for card: Button in levels.get_children():
			var rules := card.find_child("Rules", true, false) as Label
			rules_fit = rules_fit and rules != null and rules.get_minimum_size().y <= rules.size.y \
				and card.get_global_rect().grow(-4).encloses(rules.get_global_rect())
		bounds_ok = bounds_ok and selection_bounds(levels, begin, target)
		begin.pressed.emit()
		picante_ok = picante_ok and m.state == "wave" and m.run["ch"]["id"] == "churro" \
			and m.run["starter"] == "latigo_churro" and m.run["danger"] == 4
	root.size = original
	check(hero_ok, "hero skin shows five numbered heroes and four stats, with keyboard and controller selection")
	check(weapon_ok, "weapon skin shows eight starter choices and four detail lines, with keyboard and controller selection")
	check(picante_ok, "Picante skin shows a single row, selected description and starts the chosen run")
	check(rules_fit, "measured Picante rule text fits within all six cards")
	check(bounds_ok, "all three card groups and footer buttons fit both viewport sizes without overlap")
	var art: Dictionary = m.market_textures.duplicate()
	var churro: Texture2D = m.tex["churro"]
	m.market_textures["cards/churro_card"] = null
	m.market_textures["cards/churro_portrait"] = null
	m.tex["churro"] = null
	m.market_textures["shop/common_card"] = null
	m.market_textures["screens/picante_6"] = null
	m.show_menu()
	press_play_to_characters(m)
	var flat_hero: bool = m.ui.find_child("CharacterGrid", true, false).get_child_count() == 6
	check(m.ui.find_children("*", "Label", true, false).any(func(label): return label.text == "ELIGE A TU BRO"),
		"Missing character art still shows ELIGE A TU BRO")
	m.ui.find_child("churro", true, false).pressed.emit()
	m.ui.find_child("Next", true, false).pressed.emit()
	var flat_weapon: bool = m.ui.find_child("WeaponPreview", true, false) == null
	m.ui.find_child("Next", true, false).pressed.emit()
	check(flat_hero and flat_weapon and m.ui.find_child("DangerGrid", true, false).columns == 3,
		"missing art restores all three flat selectors")
	m.market_textures = art
	m.tex["churro"] = churro


func test_picante_emblems() -> void:
	var valid := true
	for i in range(1, 7):
		var image := Image.load_from_file("res://assets/ui/screens/picante_%d.png" % i) if \
			FileAccess.file_exists("res://assets/ui/screens/picante_%d.png" % i) else null
		valid = valid and image != null and image.get_size() == Vector2i(192, 192) \
			and image.detect_alpha() == Image.ALPHA_BLEND
	check(valid, "all six Picante emblems are 192×192 transparent textures")


func press_play_to_characters(m) -> void:
	m.ui.find_child("Play", true, false).pressed.emit()
	m.ui.find_child("ModeNext", true, false).pressed.emit()


func test_selection(m) -> void:
	var play := m.ui.find_child("Play", true, false) as Button
	check(play != null, "main menu builds Jugar")
	if play == null:
		return
	m.ui.find_child("HowTo", true, false).pressed.emit()
	check(m.ui.find_child("HelpPanel", true, false) != null, "Cómo jugar opens an overlay")
	m.ui.find_child("CloseHelp", true, false).pressed.emit()
	press_play_to_characters(m)
	var cards := m.ui.find_child("CharacterGrid", true, false) as GridContainer
	check(m.state == "select_character" and cards != null and cards.get_child_count() == 5,
		"character screen builds five portrait cards")
	var next := m.ui.find_child("Next", true, false) as Button
	check(next.disabled, "character screen requires a selection")
	cards.get_node("burrito").mouse_entered.emit()
	var preview := m.ui.find_child("CharacterPreview", true, false) as VBoxContainer
	check(next.disabled and preview.get_node("PreviewName").text == Data.CHARACTERS[1]["card_title"],
		"hover previews a character without selecting it")
	cards.get_node("burrito").mouse_exited.emit()
	check(preview.get_node_or_null("PreviewName") == null, "leaving a portrait restores the unselected preview")
	m.ui.find_child("Random", true, false).pressed.emit()
	check(Data.CHARACTERS.any(func(c): return c["id"] == m.selected_character), "Al azar picks a valid character")
	cards.get_node("pastor").pressed.emit()
	next.pressed.emit()
	var weapons := m.ui.find_child("WeaponGrid", true, false) as GridContainer
	check(m.state == "select_weapon" and weapons.get_child_count() == 8
		and weapons.get_node("cuchillo").button_pressed, "weapon screen builds eight tiles and preselects the default")
	weapons.get_node("escopeta_tortillas").pressed.emit()
	m.ui.find_child("Next", true, false).pressed.emit()
	check(m.state == "select_danger" and m.ui.find_child("DangerGrid", true, false).get_child_count() == 6,
		"danger screen builds six choices")
	m.ui.find_child("Danger2", true, false).pressed.emit()
	m.ui.find_child("Back", true, false).pressed.emit()
	check(m.state == "select_weapon" and m.ui.find_child("escopeta_tortillas", true, false).button_pressed,
		"Atrás restores the selected weapon")
	m.ui.find_child("Back", true, false).pressed.emit()
	check(m.state == "select_character" and m.ui.find_child("pastor", true, false).button_pressed,
		"Atrás restores the selected character")
	m.ui.find_child("Back", true, false).pressed.emit()
	check(m.state == "select_mode", "character Atrás returns to mode selection")
	m.ui.find_child("Back", true, false).pressed.emit()
	check(m.state == "menu", "mode Atrás returns to the main menu")
	press_play_to_characters(m)
	m.ui.find_child("pastor", true, false).pressed.emit()
	m.ui.find_child("Next", true, false).pressed.emit()
	m.ui.find_child("escopeta_tortillas", true, false).pressed.emit()
	m.ui.find_child("Next", true, false).pressed.emit()
	m.ui.find_child("Danger2", true, false).pressed.emit()
	m.ui.find_child("Begin", true, false).pressed.emit()
	check(m.state == "wave" and m.run["ch"]["id"] == "pastor" and m.run["wave"] == 1
		and m.run["danger"] == 2 and m.run["weapons"].size() == 1
		and m.run["weapons"][0]["id"] == "escopeta_tortillas", "selection starts the chosen run")
	m.set_run_paused(true)
	var panel := m.ui.find_child("PausePanel", true, false) as PanelContainer
	check(panel != null and panel.find_child("RunSummary", true, false).text.contains("Picante 2 · Serrano"),
		"pause shows the selected danger")
	panel.find_child("Restart", true, false).pressed.emit()
	check(m.state == "wave" and m.run["danger"] == 2 and m.run["weapons"][0]["id"] == "escopeta_tortillas",
		"restart preserves danger and starting weapon")


func s34_weapon_screen(m) -> void:
	m.show_menu()
	press_play_to_characters(m)
	m.ui.find_child("pastor", true, false).pressed.emit()
	m.ui.find_child("Next", true, false).pressed.emit()


func test_s34_ribbons(m) -> void:
	var original_size := root.size
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(2240, 1260)]:
		root.size = target
		for screen in [["show_how_to", ["CÓMO JUGAR"]],
				["show_character_select", ["ELIGE A TU BRO"]], ["show_weapon_select", ["ELIGE TU ARMA INICIAL"]],
				["show_danger_select", ["ELIGE TU PICANTE"]], ["show_pause", ["PAUSA"]]]:
			if target.y == 1260 and screen[0] != "show_character_select":
				continue
			s34_weapon_screen(m)
			if screen[0] == "show_pause":
				m.new_run("pastor", "cuchillo")
				m.set_run_paused(true)
			else:
				m.call(screen[0])
			await process_frame
			for caption in screen[1]:
				var label: Label = null
				for node in m.screen_ui.find_children("*", "Label", true, false):
					if node.text == caption:
						label = node
						break
				var curve := label.get_node_or_null("CurvedTitle") if label != null else null
				var fits := false
				if curve != null:
					var glyphs: Array = curve.glyphs
					var art: TextureRect = curve.ribbon
					var scale_by: Vector2 = art.size / art.texture.get_size()
					var zoom: float = label.get_screen_transform().get_scale().x
					var limit := Data.SCREEN_RIBBON_SAFE_RADIUS * scale_by.x
					var radius := Data.SCREEN_RIBBON_SAG_RADIUS * scale_by.x
					var middle: Dictionary = glyphs[glyphs.size() / 2]
					fits = label.self_modulate.a == 0.0 and glyphs.size() == caption.length()
					for glyph in [glyphs.front(), glyphs.back()]:
						var at: Vector2 = glyph.at
						var advance: float = curve.font.get_char_size(glyph.code, curve.points).x
						var expected := Data.SCREEN_RIBBON_SAG * scale_by.y * (pow(at.x / radius, 2) - pow(middle.at.x / radius, 2))
						fits = fits and (absf(at.x) + advance * 0.5 + curve.outline) * zoom <= limit * zoom + 0.01 \
							and expected > 0.0 and is_equal_approx(at.y - middle.at.y, expected) and at.x * glyph.angle > 0.0
				check(fits, "S34: %s fits and follows the ribbon at %s" % [caption, target])
			if screen[0] == "show_character_select":
				await audit_text(m, "character select ribbon")
			if m.paused:
				m.set_run_paused(false)
	root.size = original_size
	m.show_menu()
	var sample := Control.new()
	root.add_child(sample)
	var stem := "hud/round_ribbon"
	var original: Texture2D = m.market_texture(stem)
	m.market_textures[stem] = null
	var no_texture: Label = m.screen_ribbon(sample, "PAUSA", Rect2(0, 0, 610, 222), 104, true)
	m.market_textures[stem] = original
	var font: Font = m.display_font
	m.display_font = ThemeDB.fallback_font
	var no_font: Label = m.screen_ribbon(sample, "PAUSA", Rect2(0, 0, 610, 222), 104, true)
	m.display_font = font
	check(no_texture.visible and no_font.visible and no_texture.text == "PAUSA" and no_font.text == "PAUSA"
		and not no_texture.has_node("CurvedTitle") and not no_font.has_node("CurvedTitle"), "S34: straight title fallback without ribbon or comic font")
	sample.free()


func test_card_scroll_titles(m) -> void:
	var original := root.size
	var failures: PackedStringArray = []
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		for view in ["menu", "selector", "defeat", "victory"]:
			var card: Node
			var frame: TextureRect
			match view:
				"menu":
					m.show_menu()
					for i in Data.CHARACTERS.size():
						if m.screen_ui.find_child("MenuHero", true, false).get_node("HeroTitle").text == "El Elote":
							break
						m.advance_menu_card(Data.MENU_CARD_PERIOD + 0.4)
					card = m.screen_ui.find_child("MenuHero", true, false)
					frame = m.screen_ui.find_child("LoteriaFrame", true, false)
				"selector":
					m.show_character_select()
					card = m.screen_ui.find_child("CharacterGrid", true, false).get_node("elote/Face")
					frame = card.get_node("Loteria")
				_:
					m.new_run("elote", "cuchillo", 3)
					m.end_run(view == "victory")
					card = m.screen_ui.find_child("ResultScreen", true, false)
					frame = card.get_node("LoteriaFrame")
			await process_frame
			var title: Label = card.find_child("HeroTitle", true, false)
			var curve := title.get_node_or_null("CurvedTitle") if title != null else null
			var fits := false
			if curve != null and title.text == "El Elote":
				var scale_by := frame.size / frame.texture.get_size()
				var glyphs: Array = curve.glyphs
				var bounds: Rect2 = curve.text_overflow_bounds()[0]
				var screen := root.get_stretch_transform()
				var safe := screen * Rect2(frame.get_global_rect().position + Vector2(144, 766) * scale_by,
					Vector2(280, 73) * scale_by)
				if view in ["menu", "selector"]:
					safe = screen * (curve.get_global_transform() * curve.text_overflow_bounds()[1])
				var drawn: Rect2 = screen * (curve.get_global_transform() * bounds)
				fits = glyphs.size() == title.text.length() and title.self_modulate.a == 0.0 and safe.encloses(drawn)
				if not fits:
					failures.append("%s: %s outside %s" % [view, drawn, safe])
				for glyph in glyphs:
					var first: Vector2 = glyphs.front().at
					var radius := Data.UI_CARD_SCROLL_RADIUS * scale_by.x
					var expected := -15.0 * scale_by.y * (pow(glyph.at.x / radius, 2) - pow(first.x / radius, 2))
					fits = fits and glyph.at.x * glyph.angle <= 0.0
					if view in ["defeat", "victory"]:
						fits = fits and absf(glyph.at.y - first.y - expected) < 0.001
			if not fits:
				failures.append("%s %s" % [view, target])
	check(failures.is_empty(), "S40: hero title follows the cream arc and fits on every card at 1080p and 720p %s" % [failures])
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = target
		m.show_character_select()
		await process_frame
		var grid: Node = m.screen_ui.find_child("CharacterGrid", true, false)
		for hero in Data.CHARACTERS:
			var face := grid.get_node(NodePath(hero.id + "/Face"))
			check_readable_card_title(m, face.get_node("HeroTitle"), face.get_node("Loteria"),
				face.get_node("Portrait"), hero.card_title, "selector")
		for i in Data.CHARACTERS.size():
			m.menu_card_index = i
			m.show_menu()
			await process_frame
			var card: Node = m.screen_ui.find_child("MenuHero", true, false)
			check_readable_card_title(m, card.get_node("HeroTitle"),
				m.screen_ui.find_child("LoteriaFrame", true, false), card.get_node("HeroArt"),
				Data.CHARACTERS[i].card_title, "menu")
			if i == 0:
				check(text_overflows(m.screen_ui).is_empty(), "menu hero ribbon passes overflow audit at %s" % target)
		m.show_character_select()
		await process_frame
		check(text_overflows(m.screen_ui).is_empty(), "selector hero ribbons pass overflow audit at %s" % target)
		if target.y == 1080:
			var pastor: Node = m.screen_ui.find_child("CharacterGrid", true, false)
			var curve := pastor.get_node("pastor/Face/HeroTitle/CurvedTitle")
			var glyph: Dictionary = curve.glyphs.back()
			var original_at: Vector2 = glyph.at
			for dy in [-16, 32]:
				glyph.at = original_at + Vector2(0, dy)
				var offenders := text_overflows(m.screen_ui)
				glyph.at = original_at
				check(offenders.size() == 1 and "El Taco" in offenders[0],
					"overflow audit flags a hero glyph outside the cream face but inside the card (dy=%d)" % dy)
	root.size = original
	m.show_menu()


func check_readable_card_title(m, title: Label, frame: TextureRect, portrait: TextureRect,
		caption: String, view: String) -> void:
	var curve := title.get_node_or_null("CurvedTitle")
	var desc := "%s %s at %sp" % [view, caption, root.size.y]
	var font := title.get_theme_font("font")
	var readable: bool = curve != null and title.text == caption and curve.caption == caption and font == m.hud_bold \
		and title.get_theme_color("font_color") == Color("2a1a10") \
		and title.get_theme_color("font_outline_color") == Color("fff1d6") \
		and title.get_theme_constant("outline_size") == 1
	check(readable, "%s uses mixed-case bold Nunito with dark fill and a thin light outline" % desc)
	var tracking_ok := curve != null
	var rotation_ok := curve != null
	var expected := PackedStringArray([caption])
	var lines := PackedStringArray()
	var fits := false
	var points := 0
	if curve != null:
		points = curve.points
		var right := -INF
		var current_line := -1
		for glyph in curve.glyphs:
			var line: int = glyph.get("line", 0)
			if line != current_line:
				lines.append("")
				current_line = line
				right = -INF
			lines[lines.size() - 1] += String.chr(glyph.code)
			tracking_ok = tracking_ok and glyph.at.x - glyph.advance >= right - 0.001
			right = glyph.at.x + glyph.advance
			rotation_ok = rotation_ok and absf(glyph.angle) <= deg_to_rad(6.01)
		var scale_by := frame.size / frame.texture.get_size()
		# Independent cream-face bounds measured on the larger ribbon in frame pixels.
		var safe := Rect2(Vector2(80, 753) * scale_by, Vector2(408, 69) * scale_by)
		var ink: Rect2 = curve.text_overflow_bounds()[0]
		var to_screen: Transform2D = curve.get_global_transform()
		var placed := to_screen * ink
		placed.position -= frame.get_global_rect().position
		fits = safe.encloses(placed)
	var ribbon_local: Rect2 = frame.get_meta("hero_name_ribbon", Rect2())
	var ribbon := frame.get_global_transform() * ribbon_local
	check(ribbon_local.size.x >= frame.size.x * 0.80 and frame.get_global_rect().grow(-2).encloses(ribbon)
		and not ribbon.intersects(portrait.get_global_rect()), "%s ribbon clears the portrait and frame" % desc)
	check(tracking_ok, "%s has nonnegative tracking" % desc)
	check(rotation_ok, "%s rotates glyphs by at most six degrees" % desc)
	check(lines == expected, "%s breaks into %s (got %s at %d pt)" % [desc, expected, lines, points])
	check(fits, "%s ink stays completely inside the cream ribbon" % desc)
	var minimum := 24 if caption == "La Quesadilla" else 28
	var menu_scale := frame.size.x / 308.0 if view == "menu" else 1.0
	check(points >= floori(minimum * menu_scale) and points <= ceili(30 * menu_scale),
		"%s reaches its readable font range (%d pt)" % [desc, points])


func s34_texture_width(parent: Node, id: String, width: int) -> bool:
	for node in parent.find_children("*", "TextureRect", true, false):
		if node.texture != null and node.texture.resource_path.get_file() == id + ".png" and node.texture.get_width() == width:
			return true
	return false


func test_s34_weapon_icons(m) -> void:
	var original_size := root.size
	var all_icons := true
	for id in Data.WEAPONS:
		var path := "res://assets/icons/weapons_hires/%s.png" % id
		var im := Image.new()
		# Use raw PNGs for the source dimensions and alpha, not the imported cache.
		all_icons = (FileAccess.file_exists(path) and im.load(path) == OK and im.get_size() == Vector2i(256, 256)
			and im.detect_alpha() != Image.ALPHA_NONE) and all_icons
	check(all_icons, "S34: all 40 weapon IDs have 256px PNGs with alpha")
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		s34_weapon_screen(m)
		await process_frame
		var card: Node = m.ui.find_child("cuchillo", true, false)
		var icon := card.get_node("Face/Icon") as TextureRect
		var drawn := minf(icon.size.x, icon.size.y) * icon.get_screen_transform().get_scale().x
		check(s34_texture_width(m.screen_ui, "cuchillo", 256) and icon.texture.get_width() == 256
			and icon.texture.get_image().has_mipmaps() and icon.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			and drawn <= 1.25 * icon.texture.get_width(), "S34: selection card renders the mipmapped hires icon at %s" % target)
		var preview: Node = m.ui.find_child("WeaponPreview", true, false)
		check(preview != null and s34_texture_width(preview, "cuchillo", 256), "S34: selection detail uses hires at %s" % target)
	root.size = original_size
	m.new_run("pastor", "cuchillo")
	m.end_wave()
	m.run["offers"][0] = m.make_offer("weapon", Data.WEAPONS["cuchillo"], 20)
	m.show_shop()
	check(s34_texture_width(m.screen_ui, "cuchillo", 256)
		and s34_texture_width(m.ui.find_child("WeaponSlot0", true, false), "cuchillo", 96), "S34: large shop offers use hires; slots stay 96px")
	m.start_wave()
	m.set_run_paused(true)
	check(s34_texture_width(m.screen_ui, "cuchillo", 96) and not s34_texture_width(m.screen_ui, "cuchillo", 256),
		"S34: pause weapon rows stay 96px")
	m.set_run_paused(false)
	var hires = m.get("weapon_icons_hires")
	var saved: Texture2D = hires.get("cuchillo") if hires is Dictionary else null
	if hires is Dictionary:
		hires.erase("cuchillo")
	s34_weapon_screen(m)
	check(saved != null and s34_texture_width(m.ui.find_child("cuchillo", true, false), "cuchillo", 96),
		"S34: selection falls back to the small icon when hires is unavailable")
	if saved != null:
		hires["cuchillo"] = saved
	m.show_menu()


func s34_escape(echo := false) -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.pressed = true
	key.echo = echo
	root.push_input(key)
	if not echo:
		key.pressed = false
		root.push_input(key)


func s34_open_back_screen(m, screen: String) -> void:
	m.show_menu()
	match screen:
		"select_character": m.begin_selection()
		"select_weapon": s34_weapon_screen(m)
		"select_danger":
			s34_weapon_screen(m)
			m.ui.find_child("Next", true, false).pressed.emit()
		"options": m.show_options()
		"help": m.show_how_to()
		"pause options":
			m.new_run("pastor", "cuchillo")
			m.set_run_paused(true)
			m.ui.find_child("PauseOptions", true, false).pressed.emit()


func test_s34_escape(m) -> void:
	for entry in [["select_character", "Back", "menu"], ["select_weapon", "Back", "select_character"],
			["select_danger", "Back", "select_weapon"], ["options", "CloseOptions", "menu"],
			["help", "CloseHelp", "menu"], ["pause options", "CloseOptions", "wave"]]:
		s34_open_back_screen(m, entry[0])
		stop_sfx(m)
		m.sfx_last_ms.erase("back")
		var before: int = m.sfx_counts.get("back", 0)
		m.ui.find_child(entry[1], true, false).pressed.emit()
		var expected_focus := str(root.gui_get_focus_owner().name) if root.gui_get_focus_owner() != null else ""
		var expected_sound: int = m.sfx_counts.get("back", 0) - before
		s34_open_back_screen(m, entry[0])
		stop_sfx(m)
		m.sfx_last_ms.erase("back")
		before = m.sfx_counts.get("back", 0)
		s34_escape()
		var owner := root.gui_get_focus_owner()
		var correct: bool = m.state == entry[2] and m.paused == (entry[0] == "pause options") and not m.options_from_pause
		s34_escape(true)
		check(correct and m.state == entry[2] and m.paused == (entry[0] == "pause options")
			and not m.options_from_pause and root.gui_get_focus_owner() == owner
			and (str(owner.name) if is_instance_valid(owner) else "") == expected_focus
			and m.sfx_counts.get("back", 0) - before == expected_sound, "S34: Escape matches Atrás once from %s" % entry[0])
	m.show_menu()
	for screen in ["menu", "shop", "levelup", "over"]:
		match screen:
			"shop":
				m.new_run("pastor", "cuchillo")
				m.end_wave()
			"levelup":
				m.new_run("pastor", "cuchillo")
				m.gain_xp(Data.xp_to_next(1))
				m.end_wave()
			"over": m.end_run(false)
		var page: Node = m.screen_ui
		var focus := root.gui_get_focus_owner()
		var before: int = m.sfx_counts.get("back", 0)
		s34_escape()
		check(m.state == screen and m.screen_ui == page and root.gui_get_focus_owner() == focus
			and m.sfx_counts.get("back", 0) == before, "S34: Escape leaves %s unchanged" % screen)
	m.new_run("pastor", "cuchillo")
	s34_escape()
	var paused_once: bool = m.paused and m.state == "wave"
	s34_escape(true)
	paused_once = paused_once and m.paused
	s34_escape()
	check(paused_once and not m.paused and m.state == "wave", "S34: Escape pauses and resumes with no echo toggle")


func open_picante(m) -> GridContainer:
	m.begin_selection()
	m.ui.find_child("pastor", true, false).pressed.emit()
	m.ui.find_child("Next", true, false).pressed.emit()
	m.ui.find_child("Next", true, false).pressed.emit()
	return m.ui.find_child("DangerGrid", true, false)


func test_picante_selection(m) -> void:
	var grid := open_picante(m)
	var captions := PackedStringArray()
	for label in m.ui.find_children("*", "Label", true, false):
		captions.append(label.text)
	var screen_text := "\n".join(captions)
	var names := ["Suave", "Jalapeño", "Serrano", "De árbol", "Habanero", "Reaper"]
	var text_ok := screen_text.contains("ELIGE TU PICANTE") and not screen_text.contains("Peligro")
	for rules in Data.DANGER:
		text_ok = text_ok and screen_text.contains(rules["desc"])
	var keys_ok := true
	for i in names.size():
		text_ok = text_ok and screen_text.contains(names[i].to_upper())
		var key := InputEventKey.new()
		key.keycode = KEY_0 + i
		key.pressed = true
		root.push_input(key)
		var card := grid.get_node_or_null("Danger%d" % i) as Button
		keys_ok = keys_ok and card != null and card.button_pressed and m.selected_danger == i
	check(text_ok, "selection title and all card captions use Picante")
	check(keys_ok, "number keys 0–5 select their corresponding cards")
	await process_frame
	var first := grid.get_node("Danger0") as Button
	first.grab_focus()
	var navigation := [[KEY_RIGHT, 1], [KEY_RIGHT, 2], [KEY_LEFT, 1], [KEY_LEFT, 0]]
	var moves := true
	for move in navigation:
		var arrow := InputEventKey.new()
		arrow.keycode = move[0]
		arrow.pressed = true
		root.push_input(arrow)
		moves = moves and root.gui_get_focus_owner() == grid.get_node_or_null("Danger%d" % move[1])
	check(moves, "arrow keys navigate across the Picante row")

	m.load_settings()
	grid = open_picante(m)
	var last := grid.get_node_or_null("Danger5") as Button
	check(last != null and last.button_pressed, "last Picante selection reloads and is preselected")
	var cfg := ConfigFile.new()
	cfg.load(m.settings_path)
	var fallback := true
	for invalid in [-1, 6, "5", 2.5]:
		cfg.set_value("gameplay", "danger", invalid)
		cfg.save(m.settings_path)
		m.load_settings()
		grid = open_picante(m)
		fallback = fallback and grid.get_node("Danger0").button_pressed
	check(fallback, "out-of-range and noninteger saved Picante selections fall back to zero")
	await process_frame
	var dpad := InputEventJoypadButton.new()
	dpad.button_index = JOY_BUTTON_DPAD_RIGHT
	dpad.pressed = true
	root.push_input(dpad)
	var second := grid.get_node("Danger1") as Button
	var focus_changed := root.gui_get_focus_owner() == second
	var accept := InputEventJoypadButton.new()
	accept.button_index = JOY_BUTTON_A
	accept.pressed = true
	root.push_input(accept)
	var release := accept.duplicate() as InputEventJoypadButton
	release.pressed = false
	root.push_input(release)
	check(focus_changed and second.button_pressed and not grid.get_node("Danger0").button_pressed,
		"controller D-pad navigates and A selects the focused Picante card (focus=%s, selected=%s, focus mode=%s, accept mapped=%s)" %
		[focus_changed, second.button_pressed, second.focus_mode, accept.is_action("ui_accept")])
	m.new_run("pastor", "pinas", 3)
	m.run["score"] = 1234
	m.set_run_paused(true)
	var summary := m.ui.find_child("RunSummary", true, false) as Label
	check(summary != null and summary.text.contains("Picante 3 · De árbol  /  PTS 1234"),
		"pause subtitle shows the selected Picante number, name and score")
	m.set_run_paused(false)


func test_picante_rules(m) -> void:
	var expected := [
		["Suave", 1.0, 1.0, 1.0, 0, 0, 1.0],
		["Jalapeño", 1.25, 1.25, 1.2, 0, 0, 1.0],
		["Serrano", 1.5, 1.5, 1.4, 3, 10, 1.0],
		["De árbol", 1.75, 1.75, 1.6, 3, 8, 1.0],
		["Habanero", 2.0, 2.0, 1.8, 3, 6, 1.2],
		["Reaper", 2.5, 2.25, 2.0, 2, 4, 1.5],
	]
	var tiers: Array = Data.DANGER
	var stats_ok := tiers.size() == expected.size()
	var cadence_ok := stats_ok
	var boss_ok := stats_ok
	for i in mini(tiers.size(), expected.size()):
		var row: Array = expected[i]
		var rules: Dictionary = tiers[i]
		stats_ok = stats_ok and [rules.get("name"), rules["hp"], rules["damage"], rules["count"]] == row.slice(0, 4)
		for wave in [1, 2, 3]:
			m.new_run("pastor", "pinas", i)
			m.run["wave"] = wave - 1
			m.start_wave()
			for spawn in range(1, 25):
				m.spawn_enemy("zombie")
				var elite: bool = row[5] != 0 and wave >= row[4] and spawn % maxi(1, row[5]) == 0
				cadence_ok = cadence_ok and m.run["enemies"].back()["elite"] == elite
		for id in Data.BOSSES:
			var boss := setup_boss(m, id, i, false)
			var boss_weight: float = {"boss": 1.0, "mariachi": 0.96, "luchador": 1.04}[id]
			var hp: float = 39400.56 * boss_weight * (1.0 + 0.02 * i)
			boss_ok = boss_ok and is_equal_approx(boss["max_hp"], hp) and is_equal_approx(boss["hp"], hp)
	check(stats_ok, "six named Picante tiers have the exact increasing stats and preserve tiers 0–2")
	check(cadence_ok, "elite starts and exact cadence match every Picante tier")
	check(boss_ok, "short boss HP uses a separate increasing Picante multiplier across all six levels")
	m.new_run("pastor", "pinas", -1)
	var lower: bool = m.run["danger"] == 0
	m.new_run("pastor", "pinas", 99)
	check(lower and m.run["danger"] == 5, "new_run clamps Picante to 0–5")


func test_danger(m) -> void:
	var counts := []
	for danger in 3:
		m.new_run("pastor", "pinas", danger)
		m.spawn_enemy("zombie")
		var enemy: Dictionary = m.run["enemies"][0]
		var scale := 1.0 + 0.25 * danger
		check(is_equal_approx(enemy["hp"], 12.0 * scale) and is_equal_approx(enemy["dmg"], 5.0 * scale),
			"Peligro %d scales enemy HP and contact damage" % danger)
		var early := true
		for i in 19:
			m.spawn_enemy("zombie")
		for e in m.run["enemies"]:
			early = early and not e.get("elite", false)
		check(early, "Peligro %d has no elites in round 1" % danger)

		m.run["wave"] = 2
		m.start_wave()
		var first: int = m.next_id
		m.run["weapons"].clear()
		for i in 200:  # compare spawn rates before the live cap can flatten them
			m.run["p"]["inv"] = 1.0
			m.step(0.05, Vector2.ZERO)
		counts.append(m.next_id - first)

		m.run["wave"] = 2
		m.start_wave()
		for i in 20:
			m.spawn_enemy("runner")
		var elites: Array = m.run["enemies"].filter(func(e): return e.get("elite", false))
		check(elites.size() == (2 if danger == 2 else 0), "Peligro %d elite cadence in round 3" % danger)
		if danger == 2 and not elites.is_empty():
			var elite: Dictionary = elites[0]
			check(elite["type"] == "zombie" and is_equal_approx(elite["hp"], 12.0 * 1.36 * 1.5 * 2.5)
				and is_equal_approx(elite["dmg"], 5.0 * 1.08 * 1.5 * 1.5)
				and elite["t"]["size"] > Data.ENEMIES["zombie"]["size"], "elite has the zombie type and boosted stats")
			m.damage_enemy(elite, elite["hp"], Vector2.ZERO)
			var orbs: Array = m.run["drops"].filter(func(drop): return not drop.has("tamal"))
			check(orbs.size() == 1 and orbs[0].get("v") == 2, "elite drops one orb with double coins")
			check(orbs.size() == 1 and orbs[0].get("xp") == 2, "elite orb also grants double XP")
	check(counts[0] < counts[1] and counts[1] < counts[2], "round 3 spawns in the first 10 seconds increase by danger: %s" % [counts])
	for c in Data.CHARACTERS:
		for id in c["weapons"]:
			m.new_run(c["id"], id)
			var slots: Array = m.run["weapons"]
			check(m.state == "wave" and m.run["wave"] == 1 and slots.size() == 1 and slots[0]["id"] == id
				and m.run["ch"]["id"] == c["id"] and m.run["danger"] == 0, "%s starts with %s" % [c["id"], id])


func test_weapon_visuals(m) -> void:
	for id in Data.WEAPONS:
		var w: Dictionary = Data.WEAPONS[id]
		m.new_run(w["owner"])
		var slot := {"id": id, "t": 0.0}
		m.run["weapons"] = [slot]
		m.run["spawn_t"] = 99.0
		m.spawn_enemy("boss")
		m.run["enemies"][0]["pos"] = m.run["p"]["pos"] + Vector2(95.0, 0)
		m.fire_weapons(0.0)
		check(m.has_method("projectile_color") and m.projectile_color(w) is Color, id + ": projectile palette")
		var melee: bool = w["type"] == "melee"
		var key := "swing" if melee else "recoil"
		var duration := 0.12
		if melee:
			duration = 0.08 + 1.0 / 60.0 + 0.12 if w["anim"] == "thrust" else 0.18
		check(is_equal_approx(slot.get(key, 0.0), duration), id + ": attack animation starts")
		if not melee:
			check(is_equal_approx(slot.get("muzzle", 0.0), 0.045) and not m.run["bullets"].is_empty(), id + ": muzzle flash and projectile start")
		m.step(0.05, Vector2.ZERO)
		check(is_equal_approx(slot.get(key, -1.0), duration - 0.05), id + ": attack animation advances")
		if not melee:
			check(slot.get("muzzle", -1.0) == 0.0, id + ": muzzle flash expires before 50ms")
		# Keep the faster weapons from firing again during the expiry check.
		slot["t"] = 1.0
		m.step(0.04, Vector2.ZERO)
		if not melee:
			check(slot.get("muzzle", -1.0) == 0.0 and slot.get("recoil", 0.0) > 0.0, id + ": flash ends before recoil")
		m.step(0.14, Vector2.ZERO)
		check(slot.get(key, -1.0) == 0.0, id + ": attack animation ends")
		if id == "trompo_giratorio":
			check(m.has_method("swing_angle") and is_equal_approx(m.swing_angle(w, 1.0) - m.swing_angle(w, 0.0), TAU), "trompo visual makes one full turn")

	m.new_run("burrito")
	m.run["spawn_t"] = 99.0
	m.run["weapons"] = []
	m.spawn_enemy("boss")
	var e: Dictionary = m.run["enemies"][0]
	e["pos"] = m.run["p"]["pos"] + Vector2(180, 0)
	m.damage_enemy(e, 1.0, Vector2.ZERO)
	var particles: Array = m.run.get("particles", [])
	check(particles.size() >= 3 and particles.size() <= 5 and e["flash"] > 0.0, "enemy hit emits 3–5 sparks and flashes")
	for i in 250:
		m.damage_enemy(e, 1.0, Vector2.ZERO)
	check(m.run.get("particles", []).size() == 200, "hit particles are capped at 200")
	m.explode_at({"pos": e["pos"], "explode": 50.0, "dmg": 1.0, "weapon": Data.WEAPONS["canon_arroz"]})
	var fx: Array = m.run["fx"]
	check(not fx.is_empty() and fx.back()["kind"] == "boom" and fx.back().get("color") is Color, "explosion emits a tinted shockwave")
	check(m.run.get("shake", -1.0) == 0.0, "screen shake is disabled headless")
	m.step(0.35, Vector2.ZERO)
	check(m.run.get("particles", []).is_empty() and m.run["fx"].is_empty(), "sparks and shockwave expire")


func test_weapon_animation_rules(m) -> void:
	var valid := true
	for w in Data.WEAPONS.values():
		var anim: String = w.get("anim", "")
		valid = valid and (anim == "" if w["type"] == "ranged" else (
			anim == "spin" if w["arc"] == 360.0 else anim in ["thrust", "swing"]))
	check(valid, "melee animation families are valid; only 360-degree weapons spin")
	var knife: Dictionary = Data.WEAPONS["cuchillo"]
	check(m.has_method("thrust_extension") and m.thrust_extension(knife, 0.0) == 0.0
		and m.thrust_extension(knife, 0.04) < m.thrust_extension(knife, 0.08)
		and is_equal_approx(m.thrust_extension(knife, 0.08), knife["range"] * 0.45)
		and is_equal_approx(m.thrust_extension(knife, 0.09), m.thrust_extension(knife, 0.08))
		and m.thrust_extension(knife, 0.22) == 0.0, "thrust peaks at visual contact, holds briefly, and retracts")
	var axe: Dictionary = Data.WEAPONS["hacha_carnicero"]
	check(is_zero_approx(m.swing_angle(axe, 0.0)) and m.swing_angle(axe, 0.18) < 0.0
		and is_zero_approx(m.swing_angle(axe, 0.40))
		and is_equal_approx(m.swing_angle(axe, 0.68) - m.swing_angle(axe, 0.18), deg_to_rad(axe["arc"]))
		and is_zero_approx(m.swing_angle(axe, 1.0)), "heavy arc winds up, crosses aim and recovers")
	var spin: Dictionary = Data.WEAPONS["trompo_giratorio"]
	check(is_zero_approx(m.swing_angle(spin, 0.0)) and is_equal_approx(m.swing_angle(spin, 0.5), PI)
		and is_equal_approx(m.swing_angle(spin, 1.0), TAU), "spin travels one full turn from rest")

	m.new_run("pastor", "dardos_cilantro")
	m.run["spawn_t"] = 99.0
	m.spawn_enemy("boss", "", m.run["p"]["pos"] + Vector2(110, 0))
	var e: Dictionary = m.run["enemies"][0]
	var slot: Dictionary = m.run["weapons"][0]
	slot["t"] = 0.0
	m.fire_weapons(0.0)
	slot["t"] = 99.0
	check(m.has_method("recoil_distance") and m.recoil_distance(slot["recoil"]) > m.recoil_distance(0.06)
		and m.recoil_distance(0.0) == 0.0, "recoil moves backward at fire and settles at zero")
	check(slot["muzzle"] <= 0.05, "muzzle flash lasts at most 50ms")
	m.run["bullets"].clear()
	m.damage_enemy(e, 1.0, Vector2.ZERO)
	check(m.has_method("enemy_flash_color") and m.enemy_flash_color(e, Color.RED) == Color.WHITE
		and is_equal_approx(e["flash"], 0.08), "hit is solid white for 80ms")
	check(m.run["particles"].size() == 4 and not m.run["particles"][0].get("bright", false), "ordinary hit emits four muted flecks")
	m.step(0.025, Vector2.ZERO)
	check(m.has_method("enemy_hit_scale") and is_equal_approx(m.enemy_hit_scale(e), 1.15), "hit scale peaks at 1.15")
	m.step(0.056, Vector2.ZERO)
	check(m.has_method("enemy_flash_color") and m.enemy_flash_color(e, Color.RED) == Color.RED, "white flash expires to original color")
	m.step(0.020, Vector2.ZERO)
	check(m.has_method("enemy_hit_scale") and is_equal_approx(m.enemy_hit_scale(e), 1.0), "squash expires after 100ms")
	m.run["particles"].clear()
	m.damage_enemy(e, 1.0, Vector2.ZERO, true)
	check(m.run["particles"].size() == 10 and m.run["particles"].back().get("bright", false)
		and m.run["floaters"].back()["kind"] == "crit", "crit adds six bright sparks and a crit number")
	slot["t"] = 0.0
	m.fire_weapons(0.0)
	var life: float = m.run["particles"][0]["life"]
	var impact: Dictionary = {}
	for f in m.run["fx"]:
		if f["kind"] == "impact":
			impact = f
	var impact_life: float = impact.get("life", 0.0)
	var frozen_recoil: float = slot["recoil"]
	m.set_run_paused(true)
	m.step(0.01, Vector2.ZERO)
	check(slot["recoil"] == frozen_recoil and is_equal_approx(e.get("squash", 0.0), 0.1)
		and is_equal_approx(e["flash"], 0.08) and m.run["particles"][0]["life"] == life, "pause freezes weapon and impact state")
	var impact_paused: bool = impact.get("life") == impact_life
	m.set_run_paused(false)
	m.damage_enemy(e, e["hp"], Vector2.ZERO)
	m.step(0.01, Vector2.ZERO)
	check(slot["recoil"] == frozen_recoil and is_equal_approx(e.get("squash", 0.0), 0.1)
		and is_equal_approx(e["flash"], 0.08) and m.run["particles"][0]["life"] == life, "boss death hitstop freezes weapon and impact state")
	var frozen: bool = impact_paused and impact_life > 0.0 and impact.get("life") == impact_life
	m.step(Data.HITSTOP_BOSS_DEATH + 0.03, Vector2.ZERO)
	check(frozen and impact.get("life", 0.0) < impact_life, "impact sprite state freezes during pause and hitstop and advances after")
	m.start_wave()
	check(slot["recoil"] == 0.0 and slot["muzzle"] == 0.0 and m.run["enemies"].is_empty()
		and m.run["particles"].is_empty(), "new round clears weapon and hit effects")
	m.new_run("pastor", "cuchillo")
	check(m.run["weapons"][0].get("swing", -1.0) == 0.0 and m.run["particles"].is_empty(), "restart has clean animation state")

	for id in ["dardos_cilantro", "bomba_salsa_roja"]:
		e = effect_target(m, "pastor", id, 110.0)
		m.fire_weapons(0.0)
		for tick in 30:
			m.update_bullets(0.01)
		var found := false
		for f in m.run["fx"]:
			found = found or (f["kind"] == "boom" and f.get("dark", false))
		if id == "dardos_cilantro":
			found = m.run["particles"].size() == 9 and is_equal_approx(m.run["particles"].back()["life"], 0.12)
		check(found, id + ": projectile hit adds a brief star or a smoky ring")
		for i in 250:
			m.damage_enemy(e, 0.01, Vector2.ZERO)
		check(m.run["particles"].size() == 200, id + ": projectile effects share the 200-particle cap")


# Use a durable enemy at a controlled distance, without interference from spawns.
func effect_target(m, owner: String, id: String, distance: float) -> Dictionary:
	m.new_run(owner)
	m.run["weapons"] = [{"id": id, "t": 0.0}]
	m.run["spawn_t"] = 99.0
	m.spawn_enemy("boss")
	var e: Dictionary = m.run["enemies"][0]
	e["pos"] = m.run["p"]["pos"] + Vector2(distance, 0)
	m.fire_weapons(0.0)
	m.run["weapons"] = []
	return e


func test_effects(m) -> void:
	if Data.WEAPONS.has("trompo_giratorio"):
		var front := effect_target(m, "pastor", "trompo_giratorio", 65.0)
		m.spawn_enemy("boss")
		var behind: Dictionary = m.run["enemies"][1]
		behind["pos"] = m.run["p"]["pos"] - Vector2(70.0, 0)
		var hp: float = front["hp"]
		m.run["weapons"] = [{"id": "trompo_giratorio", "t": 0.0}]
		m.fire_weapons(0.0)
		check(front["hp"] < hp and behind["hp"] < behind["max_hp"], "trompo hits in front and behind")
	else:
		check(false, "spinning trompo weapon exists")

	if Data.WEAPONS.has("canon_arroz"):
		var front := effect_target(m, "burrito", "canon_arroz", 170.0)
		m.spawn_enemy("boss")
		var distant: Dictionary = m.run["enemies"][1]
		distant["pos"] = front["pos"] + Vector2(0, 125)
		m.update_bullets(0.2)
		check(front["hp"] == front["max_hp"], "rice cannon projectile takes time to arrive")
		for i in 60:
			m.update_bullets(0.01)
		check(front["hp"] < front["max_hp"] and distant["hp"] < distant["max_hp"], "rice cannon hits distant enemies with its large blast")
	else:
		check(false, "rice cannon weapon exists")

	if Data.WEAPONS.has("escudo_picos"):
		var e := effect_target(m, "burrito", "escudo_picos", 52.0)
		var pos: Vector2 = e["pos"]
		m.step(0.75, Vector2.ZERO)
		check(e["hp"] < e["max_hp"] and e["pos"] == pos, "shield stops enemy movement for at least 0.75s")
		m.step(0.15, Vector2.ZERO)
		check(e["pos"].x < pos.x, "enemy moves again after stun")
	else:
		check(false, "shield stun weapon exists")

	if Data.WEAPONS.has("plancha_caliente"):
		var e := effect_target(m, "quesadilla", "plancha_caliente", 65.0)
		var hp: float = e["hp"]
		m.step(2.9, Vector2.ZERO)
		check(e["hp"] < hp, "griddle damages over time after the initial hit")
		hp = e["hp"]
		m.step(0.2, Vector2.ZERO)
		check(e["hp"] < hp, "burn deals damage through the end of its 3s duration")
		hp = e["hp"]
		m.step(0.2, Vector2.ZERO)
		check(e["hp"] == hp, "burn expires after 3s")
		e = effect_target(m, "quesadilla", "plancha_caliente", 65.0)
		m.step(0.75, Vector2.ZERO)
		m.run["weapons"] = [{"id": "plancha_caliente", "t": 0.0}]
		m.fire_weapons(0.0)
		m.run["weapons"] = []
		hp = e["hp"]
		m.step(0.3, Vector2.ZERO)
		check(e["hp"] < hp, "refreshing burn preserves the next damage tick")
	else:
		check(false, "griddle burn weapon exists")

	if Data.WEAPONS.has("pistola_queso"):
		var e := effect_target(m, "quesadilla", "pistola_queso", 180.0)
		for i in 60:
			m.update_bullets(0.01)
		e["kb"] = Vector2.ZERO
		var x: float = e["pos"].x
		m.step(1.9, Vector2.ZERO)
		check(e["hp"] < e["max_hp"] and is_equal_approx(x - e["pos"].x, 57.0), "cheese halves pursuit speed for about 2s")
		m.step(0.2, Vector2.ZERO)
		x = e["pos"].x
		m.step(0.2, Vector2.ZERO)
		check(is_equal_approx(x - e["pos"].x, 12.0), "normal pursuit speed resumes")
	else:
		check(false, "cheese slow weapon exists")

	if Data.WEAPONS.has("boomerang_churro"):
		var e := effect_target(m, "churro", "boomerang_churro", 105.0)
		var hp: float = e["hp"]
		var hits := 0
		for i in 300:
			m.update_bullets(0.01)
			if e["hp"] < hp:
				hits += 1
				hp = e["hp"]
		check(hits == 2 and m.run["bullets"].is_empty(), "boomerang hits the same enemy once per leg and is caught")
	else:
		check(false, "boomerang weapon exists")

	if Data.WEAPONS.has("frascos_salsa"):
		var e := effect_target(m, "quesadilla", "frascos_salsa", 140.0)
		m.spawn_enemy("boss")
		var nearby: Dictionary = m.run["enemies"][1]
		nearby["pos"] = e["pos"] + Vector2(0, 60)
		m.run["p"]["hp"] = 30.0
		for i in 80:
			m.update_bullets(0.01)
		check(e["hp"] < e["max_hp"] and nearby["hp"] < nearby["max_hp"]
			and is_equal_approx(m.run["p"]["hp"], 32.0), "salsa explosion damages multiple enemies and heals once")
	else:
		check(false, "healing salsa weapon exists")

func test_textured_hud(m) -> void:
	const SIZES := {"health_panel": Vector2i(480, 200), "bar_frame": Vector2i(640, 64),
		"heart": Vector2i(96, 96), "coin": Vector2i(96, 96), "level_badge": Vector2i(144, 48),
		"round_panel": Vector2i(300, 180), "round_ribbon": Vector2i(248, 80),
		"chain_panel": Vector2i(56, 336), "empty_node": Vector2i(96, 96),
		"filled_node": Vector2i(96, 96), "end_skull": Vector2i(96, 96)}
	var assets_fit := true
	for stem in SIZES:
		var path := "res://assets/ui/hud/%s.png" % stem
		var texture := load(path) as Texture2D if ResourceLoader.exists(path, "Texture2D") else null
		assets_fit = assets_fit and texture != null and Vector2i(texture.get_size()) == SIZES[stem]
	check(assets_fit, "HUD imports all eleven textures at their game sizes")
	var data: Dictionary = (Data as Script).get_script_constant_map()
	var slices: Dictionary = data.get("HUD_MARGINS", {})
	var areas: Dictionary = data.get("HUD_AREAS", {})
	var slices_fit := slices.size() == 4
	for stem in ["health_panel", "bar_frame", "round_panel", "chain_panel"]:
		var size: Vector2i = SIZES[stem]
		var margin: Vector4i = slices.get(stem, Vector4i.ZERO)
		slices_fit = slices_fit and margin.x > 0 and margin.y > 0 and margin.z > 0 and margin.w > 0 \
			and margin.x + margin.z < size.x and margin.y + margin.w < size.y
	var areas_fit := true
	for stem in ["bar_frame", "level_badge", "round_ribbon", "round_panel"]:
		var area: Rect2 = areas.get(stem, Rect2())
		areas_fit = areas_fit and area.has_area() and Rect2(Vector2.ZERO, Vector2(SIZES[stem])).encloses(area)
	var trough: Rect2 = areas.get("bar_frame", Rect2())
	var rim: Vector4i = slices.get("bar_frame", Vector4i.ZERO)
	check(slices_fit and areas_fit and trough.position.x <= rim.x and trough.position.y <= rim.y
		and trough.end.x >= 640 - rim.z and trough.end.y >= 64 - rim.w,
		"HUD measured slice margins, trough, star slot and text areas fit the art")
	var fill := Callable(m, "hud_fill_width")
	var fills_fit := fill.is_valid()
	if fills_fit:
		for width in [300.0, 180.0]:
			for example in [[-2, 0.0], [0, 0.0], [10, 0.25], [40, 1.0], [60, 1.0]]:
				fills_fit = fills_fit and is_equal_approx(fill.call(width, example[0], 40), width * example[1])
	check(fills_fit, "HUD health and XP widths handle zero, partial, full and clamped fill")
	var ribbon := Callable(m, "hud_ribbon_text")
	var timer := Callable(m, "hud_countdown_text")
	check(ribbon.is_valid() and timer.is_valid() and ribbon.call(5) == "RONDA 5"
		and ribbon.call(10) == "RONDA 10" and timer.call(50.1) == "51"
		and timer.call(-0.1) == "0" and timer.call(INF) == "JEFE", "HUD ribbon, ceiling countdown and boss text")
	var node_state := Callable(m, "hud_progress_state")
	var nodes_fit := node_state.is_valid()
	if nodes_fit:
		for wave in [1, 5, 10]:
			for node in range(1, 11):
				var expected := 1 if node == wave else (2 if node < wave else 0)
				nodes_fit = nodes_fit and node_state.call(node, wave) == expected
	check(nodes_fit, "HUD progress distinguishes all ten nodes at rounds 1, 5 and 10")
	var reserve := Callable(m, "hud_reserve_text")
	check(reserve.is_valid() and reserve.call(-1) == "" and reserve.call(0) == ""
		and reserve.call(19) == "x2: 19", "HUD only shows a positive coin reserve")
	var uses_art := Callable(m, "hud_uses_textures")
	var loader := Callable(m, "load_hud_art")
	var fallback_works: bool = loader.is_valid() and uses_art.is_valid() and uses_art.call()
	if fallback_works:
		loader.call("res://assets/ui/hud/not-present")
		fallback_works = not uses_art.call()
		loader.call()
		fallback_works = fallback_works and uses_art.call()
	check(fallback_works, "HUD uses procedural glyphs when a required texture is missing")
	var bounds := Callable(m, "hud_bounds")
	var fit := bounds.is_valid()
	if fit:
		for size in [Vector2(1920, 1080), Vector2(1280, 720)]:
			for part in [&"vitals", &"round", &"rail", &"boss"]:
				var rect: Rect2 = bounds.call(part, size)
				fit = fit and rect.has_area() and Rect2(Vector2.ZERO, size).encloses(rect) \
					and rect.size.x <= size.x * 0.25 and rect.size.y <= size.y * 0.2
	check(fit, "HUD rects fit the viewport and size caps at 1080p and 720p")


static func hud_stays_fixed(m, expected_parts: int) -> bool:
	var arena := Data.ARENA_RECT
	var baseline := {}
	var fixed := true
	m.audit_hud_positions = true
	for pos in [arena.get_center(), Vector2(48, 48), Vector2(arena.end.x - 48, 48),
			Vector2(48, arena.end.y - 48), arena.end - Vector2(48, 48)]:
		m.run["p"]["pos"] = pos
		m.hud_screen_bounds.clear()
		m.queue_redraw()
		await m.get_tree().process_frame
		await m.get_tree().process_frame
		if baseline.is_empty():
			baseline = m.hud_screen_bounds.duplicate()
		fixed = fixed and baseline.size() == expected_parts and m.hud_screen_bounds == baseline
	m.audit_hud_positions = false
	m.hud_screen_bounds.clear()
	return fixed


func test_hud_screen_positions(m) -> void:
	var previous_size := root.size
	var previous_view: String = m.settings["view"]
	m.settings["view"] = "follow"
	var boss := setup_boss(m, Data.BOSSES.keys()[0], 5)
	m.run["enemies"] = [boss]
	for size in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = size
		var fixed := await hud_stays_fixed(m, 4)
		check(fixed, "drawn vitals, round, boss and rail stay fixed at all four arena corners at %s" % size)
	m.settings["view"] = previous_view
	root.size = previous_size


func test_follow_density(m) -> void:
	var replay := preload("res://tests/shot.gd")
	m.settings["view"] = "follow"
	var samples: Dictionary = replay.sample_density(m)
	check(samples[1]["active"][0] >= 10 and samples[5]["active"][2] >= 25 and samples[9]["active"][2] >= 40,
		"follow density reaches 10/25/40 active enemies (got %d/%d/%d)" % [samples[1]["active"][0], samples[5]["active"][2], samples[9]["active"][2]])
	m.set_process(true)


func test_entity_contact(m) -> void:
	var contact_ok := true
	for distance in [32.0, 38.0]:
		m.new_run("pastor")
		m.run["weapons"].clear()
		var p: Dictionary = m.run["p"]
		m.spawn_enemy("zombie", "", p["pos"] + Vector2(distance, 0.0))
		var hp: float = p["hp"]
		m.step(0.001, Vector2.ZERO)
		contact_ok = contact_ok and (p["hp"] < hp if distance < 35.0 else p["hp"] == hp)
	check(contact_ok, "larger player and normal zombie make contact at 32 units but not 38")


func test_large_arena(m) -> void:
	var arena := Data.ARENA_RECT
	m.new_run("pastor")
	check(arena == Rect2(0, 0, 2000, 1500) and arena.size.length() == 2500.0
		and m.run["p"]["pos"] == arena.get_center(), "2000 × 1500 arena starts player at its center")
	var p: Dictionary = m.run["p"]
	m.run["weapons"] = []
	m.run["spawn_t"] = 99.0
	m.spawn_scheduled(1)
	var pending: Array = m.run.get("spawn_warnings", [])
	var warned: bool = pending.size() == 1 and m.run["enemies"].is_empty()
	if warned:
		p["pos"] = pending[0]["enemy"]["pos"]
	var hp: float = p["hp"]
	m.step(0.59, Vector2.ZERO)
	warned = warned and m.run["enemies"].is_empty() and p["hp"] == hp
	m.step(0.01, Vector2.ZERO)
	var enemies: Array = m.run["enemies"]
	check(warned and pending.is_empty() and enemies.size() == 1
		and enemies[0]["pos"] == p["pos"] and enemies[0]["hp"] == enemies[0]["max_hp"] and p["hp"] == hp,
		"spawn warning lasts 0.60 s, cannot hurt, then activates a full-health zombie at the marker")

	var fallback_ok := false
	if m.has_method("pick_spawn_position"):
		var small := Rect2(60, 60, 20, 30)
		fallback_ok = m.pick_spawn_position(small, Vector2.ZERO, 450.0, 1000.0) == small.end
	check(fallback_ok, "spawn picker falls back to the farthest inset corner when no point qualifies")

	var boosted := true
	for danger in 3:
		m.new_run("pastor", "cuchillo", danger)
		m.run["weapons"] = []
		for i in 4:
			m.step(m.run["spawn_t"], Vector2.ZERO)
		var expected := 11
		boosted = boosted and m.run["spawn_count"] == expected and is_equal_approx(
			m.run["spawn_params"]["interval"], Data.spawn_params(1)["interval"] / Data.DANGER[danger]["count"])
	check(boosted, "four timed batches reserve the boosted count at unchanged Peligro intervals")

	m.run["wave"] = 9
	m.start_wave()
	pending = m.run.get("spawn_warnings", [])
	var inside: bool = pending.size() == 7 and m.run["enemies"].is_empty()
	for entry in pending:
		inside = inside and arena.grow(-59.99).has_point(entry["enemy"]["pos"])
	if inside:
		var boss: Vector2 = pending[0]["enemy"]["pos"]
		inside = boss.y < arena.size.y / 4.0 and boss.distance_to(m.run["p"]["pos"]) >= 450.0
	check(inside, "boss near the upper center and all six escorts warn at inset arena positions")
	m.run["spawn_params"]["mix"] = ["zombie"]
	m.run["weapons"] = []
	for i in 4:
		m.step(m.run["spawn_t"], Vector2.ZERO)
	var boss_params: Dictionary = m.run["spawn_params"]
	var boss_trickle := floori(4.0 * boss_params["rate"] * boss_params["interval"] * Data.BOSS_TRICKLE_MULT)
	check(m.run["spawn_count"] == 6 + boss_trickle, "boss round dispatches a reduced trickle on top of six initial escorts")

	m.new_run("pastor")
	var chance: float = m.tamal_drop_chance
	m.tamal_drop_chance = 1.0
	for edge in [arena.position, arena.end - Vector2.ONE]:
		m.spawn_enemy("zombie")
		var e: Dictionary = m.run["enemies"][-1]
		e["pos"] = edge
		m.damage_enemy(e, e["hp"], Vector2.ZERO)
	var drops: Array = m.run["drops"]
	check(drops.size() == 4 and drops[0]["pos"] == arena.position and drops[3]["pos"] == arena.end
		and drops[1].has("tamal") and drops[3].has("tamal")
		and drops.all(func(drop): return arena.grow(0.01).has_point(drop["pos"])),
		"orbs and tamales stay on the floor when enemies die at the arena corners")
	m.tamal_drop_chance = chance


# Count creations, not survivors: kills and wave cleanup do not affect next_id.
func lobby_track_missing(m) -> bool:
	return m.music_catalog.get("music_lobby", []).is_empty()

func test_arena_and_rounds(m) -> void:
	test_large_arena(m)
	var arena := Data.ARENA_RECT
	m.new_run("pastor")
	check(m.run.get("level") == 1 and m.run.get("xp") == 0, "run starts at level 1 with zero XP")
	m.run["spawn_t"] = 99.0
	var clamped := true
	var player_bounds := arena.grow(-Data.ARENA_PLAYER_MARGIN)
	for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		m.run["p"]["pos"] = arena.get_center()
		m.step(10.0, direction)
		var expected: Vector2 = (arena.get_center() + direction * 2500.0).clamp(player_bounds.position, player_bounds.end)
		clamped = clamped and m.run["p"]["pos"] == expected
	check(clamped, "movement clamps to the player margin at all four arena edges")
	m.new_run("pastor")
	m.run["weapons"] = []
	m.run["spawn_t"] = 99.0
	var spawn_ok := true
	var initial_distances: Array[float] = []
	var player: Vector2 = m.run["p"]["pos"]
	for i in 20:
		m.spawn_enemy("zombie")
		var pos: Vector2 = m.run["enemies"][-1]["pos"]
		var distance := pos.distance_to(player)
		initial_distances.append(distance)
		spawn_ok = spawn_ok and arena.grow(-59.99).has_point(pos) and distance >= 450.0 and distance <= 1000.0
	check(spawn_ok, "random enemies spawn at least 60 from the walls and 450–1000 from the player")
	for i in 40:
		m.step(0.05, Vector2.ZERO)
	var approached: bool = m.run["enemies"].size() == 20
	for i in m.run["enemies"].size():
		var enemy: Dictionary = m.run["enemies"][i]
		approached = approached and arena.has_point(enemy["pos"]) and enemy["pos"].distance_to(player) < initial_distances[i]
	check(approached, "spawned enemies approach the player while staying inside")

	var prior := Data.spawn_params(1)
	var increasing := true
	for wave in range(2, 11):
		var current := Data.spawn_params(wave)
		increasing = increasing and current.rate * current.escort_hp > prior.rate * prior.escort_hp and current.damage > prior.damage
		prior = current
	check(increasing, "round spawn rate and damage increase monotonically")
	var counts := []
	var boss_live := 0
	for wave in range(1, 11):
		m.new_run("pastor")
		m.run["wave"] = wave - 1
		var first: int = m.next_id
		m.start_wave()
		m.run["weapons"] = []
		m.run["p"]["inv"] = 100.0
		var before: int = m.next_id
		for i in 40:
			m.step(0.05, Vector2.ZERO)
		var early: int = m.next_id - before
		if wave in [3, 6, 9]:
			var params := Data.spawn_params(wave)
			var batches := 1 + floori(1.0 / params["interval"])
			var expected: int = params["horde"] + floori(batches * params["rate"] * params["interval"])
			check(not m.run["horde_pending"] and early + m.run["spawn_slots"] == expected,
				"round %d spends its early horde budget (%d spawned, %d waiting on swarm)" % [wave, early, m.run["spawn_slots"]])
		else:
			var params := Data.spawn_params(wave)
			var batches := 1 + floori(1.5 / params["interval"])
			var trickle := Data.BOSS_TRICKLE_MULT if wave == 10 else 1.0
			var expected := floori(batches * params["rate"] * params["interval"] * trickle + 0.000001)
			var pending_group_slots := 2 if wave >= 3 else 0
			check(early >= expected - pending_group_slots and early <= expected,
				"round %d has no early horde (%d spawned)" % [wave, early])
		if wave == 10:
			check(m.run["enemies"].size() >= 7 and m.run["enemies"][0]["type"] == "boss", "boss arrives with escorts after the warning")
			check(is_inf(m.run["time_left"]), "boss round has no timer")
			for i in int(Data.WAVE_TIME / 0.05) + 40:
				m.step(0.05, Vector2.ZERO)
			check(m.state == "wave" and not m.run["enemies"].is_empty(), "boss round keeps going past one minute until the boss dies")
			boss_live = m.run["enemies"].size() + m.run["spawn_warnings"].size()
			for e in m.run["enemies"]:
				if e.has("ai"):
					e["hp"] = 0.0
			m.step(0.05, Vector2.ZERO)
			check(m.state != "wave", "boss round ends when the boss dies")
		else:
			check(Data.wave_time(wave) == 60.0 and m.run["time_left"] > 57.0 and m.run["time_left"] <= 60.0, "round %d lasts one minute" % wave)
			while m.state == "wave":
				m.step(0.05, Vector2.ZERO)
		counts.append(m.next_id - first)
	var first_wave := Data.spawn_params(1)
	var batches := 1 + floori((Data.WAVE_TIME - 0.5) / first_wave["interval"])
	var first_budget := floori(batches * 2.75)
	check(counts[0] == first_budget and boss_live > 70 and boss_live <= 300,
		"round 1 spends its full original budget; round 10 exceeds its old ceiling (%d): %s" % [boss_live, counts])

	# The untimed boss round converts tickets above its old cap into elite escorts.
	m.new_run("pastor")
	m.run["wave"] = Data.WAVES - 1
	m.start_wave()
	m.run["weapons"] = []
	m.run["p"]["inv"] = 100000.0
	for i in 30:
		m.step(0.05, Vector2.ZERO)  # let the opening spawn warnings resolve
	for e in m.run["enemies"]:
		if e.has("ai"):
			e["hp"] = 1.0e9
			e["t"] = e["t"].duplicate()
			e["t"]["speed"] = 0.0
			e["ai"]["summon_at"] = INF
	while m.run["enemies"].size() + m.run["spawn_warnings"].size() < 70:
		m.spawn_enemy("zombie", "", Data.ARENA_RECT.get_center() + Vector2(300, 0))
	for e in m.run["enemies"]:
		e["t"] = e["t"].duplicate()
		e["t"]["speed"] = 0.0
	for i in 20:
		m.step(0.05, Vector2.ZERO)  # warnings queued before the cap was reached resolve
	var capped: int = m.run["enemies"].size()
	for i in 400:
		m.step(0.05, Vector2.ZERO)
	var bosses: Array = m.run["enemies"].filter(func(e): return e.has("ai"))
	var pressure_elites: Array = m.run["enemies"].filter(func(e): return e["elite"])
	check(capped >= 70 and bosses.size() == 1 and pressure_elites.size() >= floori(60.0 * Data.BOSS_TRICKLE_MULT) and m.run["enemies"].size() > capped,
		"boss round adds pressure elites without kills (%d -> %d)" % [capped, m.run["enemies"].size()])

	# Coin pickups are silent; frequent effects are rate-limited and quieter than the music.
	m.new_run("pastor")
	m.run["weapons"] = []
	var coin_plays: int = m.sfx_counts.get("coin", 0)
	m.collect_drop({"pos": m.run["p"]["pos"], "v": 1}, true)
	check(m.sfx_counts.get("coin", 0) == coin_plays, "picking up a coin plays no sound")
	var hits: int = m.sfx_counts.get("hit", 0)
	for i in 10:
		m.play_sfx("hit")
	check(m.sfx_counts.get("hit", 0) - hits <= 1, "same-frame hit sounds are rate-limited to one voice")
	check(m.SFX_BASE_DB + m.SFX_OFFSET_DB["hit"] < m.MUSIC_VOLUME_DB and m.SFX_BASE_DB < m.MUSIC_VOLUME_DB, "frequent effects sit below the music level")
	check(AudioServer.get_bus_effect_count(AudioServer.get_bus_index("SFX")) == 1, "SFX bus has a limiter")

	m.new_run("elote")
	var key := InputEventKey.new()
	key.keycode = KEY_P
	key.pressed = true
	root.push_input(key)
	await process_frame
	var panel := m.ui.find_child("PausePanel", true, false) as PanelContainer
	check(m.state == "wave" and m.paused and panel != null, "P opens the pause panel")
	if panel != null:
		var time: float = m.run["time_left"]
		m.step(0.5, Vector2.RIGHT)
		check(m.run["time_left"] == time, "pause freezes simulation")
		key.keycode = KEY_ESCAPE
		root.push_input(key)
		check(not m.paused, "Esc resumes from pause")
		m._unhandled_input(key)
		panel = m.ui.find_child("PausePanel", true, false)
		panel.find_child("Speed2", true, false).pressed.emit()
		check(Engine.time_scale == 2.0, "pause speed button sets 2x")
		panel.find_child("Restart", true, false).pressed.emit()
		check(m.state == "wave" and not m.paused and m.run["ch"]["id"] == "elote" and m.run["wave"] == 1
			and Engine.time_scale == 1.0, "restart keeps the character and resets speed")
		m._unhandled_input(key)
		panel = m.ui.find_child("PausePanel", true, false)
		panel.find_child("Speed2", true, false).pressed.emit()
		panel.find_child("MainMenu", true, false).pressed.emit()
		check(m.state == "menu" and Engine.time_scale == 1.0, "returning to menu resets speed")
	Engine.time_scale = 1.0


func test_weapon_tiers(m) -> void:
	var stats := Callable(Data, "tier_stats")
	var odds := Callable(Data, "weapon_tier_odds")
	var price := Callable(Data, "weapon_tier_price")
	var can_merge := Callable(m, "can_combine")
	var merge := Callable(m, "combine")
	var recycle := Callable(m, "recycle")
	var value := Callable(m, "recycle_value")
	var available := [stats, odds, price, can_merge, merge, recycle, value].all(func(api): return api.is_valid())
	check(available, "weapon tier and inventory APIs exist")
	if not available:
		return

	var normalized := true
	var monotonic := true
	for wave in range(1, 11):
		for luck in [-0.25, 0.0, 0.25, 1.0]:
			var weights: Array = odds.call(wave, luck)
			var later: Array = odds.call(wave + 1, luck)
			var luckier: Array = odds.call(wave, luck + 0.25)
			normalized = normalized and weights.size() == 4 and weights.all(func(w): return w >= 0.0)
			normalized = normalized and is_equal_approx(weights.reduce(func(a, b): return a + b, 0.0), 1.0)
			for tier in range(1, 4):
				var tail := func(arr: Array): return arr.slice(tier).reduce(func(a, b): return a + b, 0.0)
				monotonic = monotonic and tail.call(weights) <= tail.call(later) + 0.000001 and tail.call(weights) <= tail.call(luckier) + 0.000001
	check(normalized and monotonic and odds.call(3, 1.0)[0] >= 0.9 and odds.call(10, 0.0)[3] > 0.0, "weapon odds normalize and cumulative tiers improve with wave and luck")
	check(range(1, 5).map(func(t): return price.call(10, t)) == [10, 19, 30, 46], "exact tier price multipliers")

	m.new_run("pastor")
	m.run["wave"] = 9
	var rolled: Array = []
	for pass_index in 2:
		m.shop_rng.seed = 712
		var samples := []
		for i in 24:
			m.roll_offers()
			for offer in m.run["offers"]:
				if offer["kind"] == "weapon":
					samples.append([offer["tier"], offer["price"], offer["ref"]["price"]])
		rolled.append(samples)
	check(rolled[0] == rolled[1] and rolled[0].any(func(sample): return sample[0] >= 3)
		and rolled[0].all(func(sample): return sample[1] == m.price_of(price.call(sample[2], sample[0]))),
		"seeded shop repeats weapon tiers and applies tier prices to actual offers")

	var w: Dictionary = Data.WEAPONS["plancha_caliente"]
	var dmg := [1.0, 1.6, 2.4, 3.6]
	var cd := [1.0, 0.92, 0.85, 0.78]
	for tier in range(1, 5):
		var scaled: Dictionary = stats.call(w, tier)
		check(is_equal_approx(scaled["dmg"], w["dmg"] * dmg[tier - 1])
			and is_equal_approx(scaled["cd"], w["cd"] * cd[tier - 1])
			and is_equal_approx(scaled["range"], w["range"] * (1.1 if tier >= 3 else 1.0))
			and is_equal_approx(scaled["burn"], 3.0 * (1.0 + 0.25 * (tier - 1))),
			"tier %d scales damage, cooldown, range and burn" % tier)
		m.new_run("quesadilla", w["id"])
		m.run["weapons"][0]["tier"] = tier
		m.spawn_enemy("boss")
		var enemy: Dictionary = m.run["enemies"][0]
		enemy["pos"] = m.run["p"]["pos"] + Vector2(65, 0)
		m.fire_weapons(0.0)
		check(is_equal_approx(enemy["max_hp"] - enemy["hp"], scaled["dmg"] * 0.9)
			and is_equal_approx(m.run["weapons"][0]["t"], scaled["cd"])
			and is_equal_approx(enemy["burn_left"], scaled["burn"]), "actual tier %d hit, cooldown and burn" % tier)

	m.new_run("quesadilla", "frascos_salsa")
	m.run["weapons"][0]["tier"] = 3
	m.run["p"]["hp"] = 20.0
	m.spawn_enemy("boss")
	var target: Dictionary = m.run["enemies"][0]
	target["pos"] = m.run["p"]["pos"] + Vector2(430, 0)
	m.fire_weapons(0.0)
	check(not m.run["bullets"].is_empty(), "tier III ranged weapon fires beyond base reach")
	for i in 150:
		m.update_bullets(0.01)
	check(is_equal_approx(target["max_hp"] - target["hp"], 12.0 * 2.4 * 0.9)
		and is_equal_approx(m.run["p"]["hp"], 23.0), "tier III projectile delivers scaled direct damage and heal")

	for ch in Data.CHARACTERS:
		m.new_run(ch["id"])
		m.end_wave()
		var ref: Dictionary = Data.WEAPONS[ch["weapons"][4]]
		m.run["offers"][0] = m.make_offer("weapon", ref, ref["price"], 2)
		m.show_shop()
		var card := m.ui.find_child("Offer0", true, false) as Button
		var tag := card.find_child("WeaponTierTag", true, false) as Label
		var frame := card.get_theme_stylebox("normal") as StyleBoxTexture
		check(tag != null and tag.text == "A distancia · Nivel II" and frame != null
			and frame.texture.resource_path.ends_with("/rare_card.png")
			and card.find_child("TierBadge", true, false).text == "II", ch["id"] + ": shop tier tag, frame and icon badge")

	m.new_run("pastor", "cuchillo")
	m.end_wave()
	var coins: int = m.run["coins"]
	var slots: Array = m.run["weapons"]
	check(slots[0]["tier"] == 1 and not recycle.call(0) and slots.size() == 1 and m.run["coins"] == coins
		and m.run["msg"] == "No puedes reciclar tu última arma.", "starter begins at I and last weapon cannot be recycled")
	m.run["coins"] = 1000
	m.show_shop()
	var slot := m.ui.find_child("WeaponSlot0", true, false) as Button
	slot.pressed.emit()
	var button := m.ui.find_child("CombineWeapon", true, false) as Button
	var hint := m.ui.find_child("CombineHint", true, false) as Control
	check(button != null and button.disabled and hint != null and not hint.tooltip_text.is_empty(), "disabled combine has an explanation tooltip")
	m.ui.find_child("CancelWeapon", true, false).pressed.emit()

	var knife: Dictionary = Data.WEAPONS["cuchillo"]
	var other: Dictionary = Data.WEAPONS["pinas"]
	m.run["offers"][0] = m.make_offer("weapon", other, other["price"])
	check(m.buy(0) and not can_merge.call(0), "same tier but different id cannot combine")
	m.run["offers"][0] = m.make_offer("weapon", knife, knife["price"], 2)
	check(m.buy(0) and not can_merge.call(0), "same id but different tier cannot combine")
	m.run["offers"][0] = m.make_offer("weapon", knife, knife["price"])
	check(m.buy(0) and can_merge.call(0), "buying matching duplicate enables combine")
	m.show_shop()
	m.ui.find_child("WeaponSlot0", true, false).pressed.emit()
	button = m.ui.find_child("CombineWeapon", true, false) as Button
	check(button != null and not button.disabled, "duplicate popup builds with Combinar enabled")
	button.pressed.emit()
	check(slots.size() == 3 and slots[0]["tier"] == 2 and slots[1]["id"] == other["id"]
		and slots[2]["tier"] == 2, "combine frees a slot and preserves order")
	check(merge.call(2) and slots.size() == 2 and slots[0]["tier"] == 3 and slots[1]["id"] == other["id"],
		"combining from later slot upgrades earlier slot to III without reordering")
	var upgraded_paid: int = m.price_of(price.call(knife["price"], 3))
	check(value.call(slots[0]) == floori(upgraded_paid * 0.5), "combined weapon uses nominal price at its new tier")
	var refund: int = value.call(slots[1])
	coins = m.run["coins"]
	check(value.call({"id": other["id"], "tier": 1, "paid": 1}) == 1
		and refund == floori(slots[1]["paid"] * 0.5) and recycle.call(1)
		and slots.size() == 1 and m.run["coins"] == coins + refund, "recycle pays floor of half actual tier purchase price, minimum one")
	m.start_wave()
	m.set_run_paused(true)
	var pause_badge := m.ui.find_child("TierBadge", true, false) as Label
	check(pause_badge != null and pause_badge.text == "III", "pause shows owned tier badge")
	m.set_run_paused(false)
	for i in 400:
		if m.state != "wave":
			break
		m.run["p"]["inv"] = 1.0
		m.step(0.05, Vector2.ZERO)
	check(m.run["kills"] > 0, "run with purchased and combined tier III weapon kills enemies")
	m.new_run("pastor")
	m.end_wave()
	m.run["coins"] = 10000
	for i in Data.MAX_WEAPONS:
		m.run["offers"][0] = m.make_offer("weapon", knife, knife["price"], 4)
		if i == 0:
			check(m.buy(0) and recycle.call(0), "tier IV purchase and starter recycling work")
		else:
			check(m.buy(0), "tier IV duplicate can occupy a free slot")
	var full: Array = m.run["weapons"]
	var before := full.duplicate(true)
	coins = m.run["coins"]
	m.run["offers"][0] = m.make_offer("weapon", knife, knife["price"], 4)
	check(not can_merge.call(0) and not merge.call(0) and not m.buy(0) and full == before
		and m.run["coins"] == coins and not m.run["offers"][0]["sold"], "tier IV never merges, including at full capacity")

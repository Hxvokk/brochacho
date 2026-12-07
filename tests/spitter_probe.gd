extends SceneTree
# Deterministic spitter engagement probe (no rendering).
# godot --headless --path . --script res://tests/spitter_probe.gd
# Spawns one spitter at a time at the normal spawn band around the player and
# reports approach, first-shot timing, on-screen engagement and late-build kill time.
const Data = preload("res://scripts/data.gd")
const DT := 0.02
const HORIZON := 30.0
const TRIALS := 40
const HALF_VIEW := Vector2(960, 540)


func setup(m, wave: int, danger: int) -> void:
	m.new_run("pastor", "cuchillo", danger)
	m.run["wave"] = wave - 1
	m.start_wave()
	m.run["weapons"] = []
	m.run["spawn_t"] = 999.0
	m.run["horde_pending"] = false
	m.run["time_left"] = 999.0
	m.run["props"].clear()
	m.run["enemies"].clear()
	m.run["spawn_warnings"].clear()
	m.run["enemy_bullets"].clear()
	m.run["p"]["pos"] = Data.ARENA_RECT.get_center()
	m.run["p"]["hp"] = 1e9


func equip_late(m) -> void:
	m.run["weapons"].clear()
	for id in ["cuchillo", "machete_adobo", "trompo_giratorio", "pinas", "dardos_cilantro", "escopeta_tortillas"]:
		m.run["weapons"].append(m.weapon_slot(id, 4, 0))
	m.recompute_weapon_classes()
	for item in Data.ITEMS:
		if item["id"] in ["salsa_picosa", "mole_negro", "tajin", "refresco", "cafe_olla", "chile_habanero"]:
			for key in item["mods"]:
				m.run["bonus"][key] += item["mods"][key]


func move_dir(pattern: String, time: float) -> Vector2:
	if pattern == "circle":
		return Vector2.from_angle(time * 0.6)
	return Vector2.ZERO


# Returns per-trial measurements for one spitter, optionally under a weapon build.
func trial(m, pattern: String, armed: bool) -> Dictionary:
	m.spawn_enemy("spitter")
	var e: Dictionary = m.run["enemies"].back()
	var t: Dictionary = e["t"]
	var out := {"spawn_dist": e["pos"].distance_to(m.run["p"]["pos"]), "speed": t["speed"], "first_shot": INF,
		"enter_range": INF, "shot_dist": INF, "shot_offscreen": false, "in_range": 0.0, "life": 0.0,
		"shots": 0, "dead_at": INF, "screen_entry": INF}
	var time := 0.0
	var previous := 0.0
	while time < HORIZON:
		# Invulnerable observer: the probe measures the attacker, not survival.
		m.run["p"]["inv"] = 999.0
		m.step(DT, move_dir(pattern, time))
		time += DT
		if e["hp"] <= 0.0:
			out["dead_at"] = time
			break
		if m.state != "wave":
			push_error("probe left the wave state")
			break
		var distance: float = e["pos"].distance_to(m.run["p"]["pos"])
		var screen: Vector2 = m.world_transform() * e["pos"]
		var visible := Rect2(Vector2.ZERO, HALF_VIEW * 2.0).has_point(screen)
		if visible and out["screen_entry"] == INF:
			out["screen_entry"] = time
		if distance <= t["shot_range"] + 0.5:
			out["in_range"] += DT
			if out["enter_range"] == INF:
				out["enter_range"] = time
		var windup: float = e.get("spit_windup", 0.0)
		if previous > 0.0 and windup <= 0.0:
			out["shots"] += 1
			if out["first_shot"] == INF:
				out["first_shot"] = time
				out["shot_dist"] = distance
				out["shot_offscreen"] = not visible
		previous = windup
	out["life"] = time
	m.run["enemies"].clear()
	m.run["enemy_bullets"].clear()
	return out


func summarize(label: String, rows: Array) -> void:
	var keys := ["spawn_dist", "enter_range", "first_shot", "shot_dist", "screen_entry", "dead_at"]
	var text := label + ":"
	for key in keys:
		var finite := rows.filter(func(r): return r[key] != INF)
		var mean := 0.0
		var high := 0.0
		for r in finite:
			mean += r[key]
			high = maxf(high, r[key])
		mean = mean / finite.size() if not finite.is_empty() else INF
		text += " %s mean %.2f max %.2f (n=%d);" % [key, mean, high, finite.size()]
	var in_range := 0.0
	var life := 0.0
	var shots := 0
	var offscreen := 0
	var died_first := 0
	for r in rows:
		in_range += r["in_range"]
		life += r["life"]
		shots += r["shots"]
		offscreen += int(r["shot_offscreen"])
		died_first += int(r["dead_at"] < r["first_shot"])
	text += " in-range %.0f%% of life; shots/30s %.2f; off-screen first shots %d; died before first shot %d/%d; speed %.1f" % [
		100.0 * in_range / life, shots * HORIZON / life, offscreen, died_first, rows.size(), rows[0]["speed"]]
	print(text)


func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.save_best = false
	m.stats.path = ""
	m.bindings.path = ""
	root.add_child(m)
	await process_frame
	m.set_mode("short")
	m.settings["view"] = "follow"
	var t: Dictionary = Data.ENEMIES["spitter"]
	print("spitter config: near %.0f range %.0f period %.2f speed %.0f windup %.2f" % [
		t["shot_near"], t["shot_range"], t["shot_period"], t["speed"], Data.SPIT_WINDUP])
	for danger in [0, 5]:
		for pattern in ["stand", "circle"]:
			var rows: Array = []
			for i in TRIALS:
				seed(7000 + i)
				setup(m, 4, danger)
				rows.append(trial(m, pattern, false))
			summarize("unarmed wave4 danger%d %s" % [danger, pattern], rows)
	for pattern in ["stand", "circle"]:
		var rows: Array = []
		for i in TRIALS:
			seed(9000 + i)
			setup(m, 9, 0)
			equip_late(m)
			rows.append(trial(m, pattern, true))
		summarize("late build wave9 danger0 %s" % pattern, rows)
	quit()

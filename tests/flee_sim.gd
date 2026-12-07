extends SceneTree
# Deterministic chase fixtures for fleeing enemies (no rendering).
# Probe: godot --headless --path . --script res://tests/flee_sim.gd
# smoke.gd preloads this script and calls the static fixtures.
const Data = preload("res://scripts/data.gd")
const DT := 1.0 / 60.0
const BORDER := 60.0
const CHASE_STOP := 40.0
const STUCK_SPEED := 5.0
const CORNER_CLEAR := 140.0
const CENTER := Vector2(1000, 750)
# Starts: [name, enemy, player].
const STARTS := [["center", Vector2(1000, 750), Vector2(850, 750)],
	["wall", Vector2(1000, 40), Vector2(1000, 250)],
	["corner", Vector2(30, 30), Vector2(136, 136)]]


static func arena(m, wave := 4) -> void:
	m.new_run("pastor", "cuchillo", 0)
	m.run["wave"] = wave - 1
	m.start_wave()
	m.run["weapons"] = []
	m.run["spawn_t"] = 1e9
	m.run["horde_pending"] = false
	m.run["time_left"] = 1e9
	m.run["props"].clear()
	m.run["enemies"].clear()
	m.run["spawn_warnings"].clear()
	m.run["enemy_bullets"].clear()


static func place(m, type: String, enemy_at: Vector2, player_at: Vector2) -> Dictionary:
	arena(m)
	m.run["p"]["pos"] = player_at
	m.spawn_enemy(type, "", enemy_at)
	var e: Dictionary = m.run["enemies"].back()
	e["pos"] = enemy_at
	return e


static func border_distance(at: Vector2) -> float:
	var r := Data.ARENA_RECT
	return minf(minf(at.x - r.position.x, r.end.x - at.x), minf(at.y - r.position.y, r.end.y - at.y))


static func cornered(at: Vector2) -> bool:
	var r := Data.ARENA_RECT
	return minf(at.x - r.position.x, r.end.x - at.x) < CORNER_CLEAR and minf(at.y - r.position.y, r.end.y - at.y) < CORNER_CLEAR


# A player chasing at full speed, stopping only when touching the enemy.
static func chase(m, type: String, enemy_at: Vector2, player_at: Vector2, seconds := 30.0, speed_bonus := 0.0) -> Dictionary:
	var e := place(m, type, enemy_at, player_at)
	m.run["bonus"]["speed"] = speed_bonus
	var out := {"border": 0.0, "stuck": 0.0, "turn": 0.0, "move_turn": 0.0, "turning": 0.0, "corner_exit": INF}
	var frames := 0
	var near := 0
	var stuck := 0.0
	var previous_heading := Vector2.ZERO
	var previous_move := Vector2.ZERO
	var time := 0.0
	while time < seconds - 0.000001:
		var p: Dictionary = m.run["p"]
		p["inv"] = 999.0
		p["hp"] = 1e9
		e["age"] = 0.0
		var to: Vector2 = e["pos"] - p["pos"]
		var dir := to if to.length() > CHASE_STOP else Vector2.ZERO
		var before: Vector2 = e["pos"]
		m.step(DT, dir)
		time += DT
		frames += 1
		if e not in m.run["enemies"]:
			break
		var moved: Vector2 = e["pos"] - before
		if border_distance(e["pos"]) < BORDER:
			near += 1
		stuck = stuck + DT if moved.length() < STUCK_SPEED * DT else 0.0
		out["stuck"] = maxf(out["stuck"], stuck)
		if out["corner_exit"] == INF and not cornered(e["pos"]):
			out["corner_exit"] = time
		var heading: Vector2 = e.get("flee_heading", Vector2.ZERO)
		if not heading.is_zero_approx() and not previous_heading.is_zero_approx():
			var turn := absf(previous_heading.angle_to(heading))
			out["turn"] = maxf(out["turn"], turn)
			out["turning"] += turn
		previous_heading = heading
		if moved.length() > 0.01:
			if not previous_move.is_zero_approx():
				out["move_turn"] = maxf(out["move_turn"], absf(previous_move.angle_to(moved)))
			previous_move = moved
		m.run["enemy_bullets"].clear()
	out["border"] = float(near) / maxf(1, frames)
	out["time"] = time
	return out


# Same chase, but counts globs: the longest wait between shots while the player stays in range.
static func spitter_chase(m, enemy_at: Vector2, player_at: Vector2, seconds := 30.0) -> Dictionary:
	var e := place(m, "spitter", enemy_at, player_at)
	var out := {"gap": 0.0, "shots": 0, "fled": false}
	var last := 0.0
	var time := 0.0
	while time < seconds - 0.000001:
		var p: Dictionary = m.run["p"]
		p["inv"] = 999.0
		p["hp"] = 1e9
		var to: Vector2 = e["pos"] - p["pos"]
		var bullets: int = m.run["enemy_bullets"].size()
		m.step(DT, to if to.length() > CHASE_STOP else Vector2.ZERO)
		time += DT
		out["fled"] = out["fled"] or e.get("spit_fleeing", false)
		if e["pos"].distance_to(p["pos"]) > e["t"]["shot_range"]:
			last = time
		if m.run["enemy_bullets"].size() > bullets:
			out["shots"] += 1
			out["gap"] = maxf(out["gap"], time - last)
			last = time
		m.run["enemy_bullets"].clear()
	out["gap"] = maxf(out["gap"], time - last)
	return out


# Seconds until a cornered enemy is no longer within CORNER_CLEAR of two walls.
static func corner_exit(m, type: String, corner: Vector2, seconds := 1.5) -> float:
	var inward := (CENTER - corner).normalized()
	var r := chase(m, type, corner + inward * 25.0, corner + inward * 175.0, seconds)
	return r["corner_exit"]


# Mean microseconds per flee steering call over many calls.
static func steering_cost(m) -> float:
	var e := place(m, "looter", Vector2(120, 600), Vector2(300, 640))
	var bounds := Rect2(Data.ARENA_RECT.position, Data.ARENA_RECT.size - Vector2.ONE)
	var calls := 4000
	var start := Time.get_ticks_usec()
	for i in calls:
		m.flee_heading(e, m.run["p"]["pos"] - e["pos"] + Vector2(0, i % 7), bounds, DT)
	return float(Time.get_ticks_usec() - start) / calls


func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.save_best = false
	m.stats.path = ""
	m.bindings.path = ""
	root.add_child(m)
	await process_frame
	for type in ["looter", "spitter"]:
		for start in STARTS + [["slow", Vector2(1000, 40), Vector2(1000, 250)]]:
			var r := chase(m, type, start[1], start[2], 30.0, -0.45 if start[0] == "slow" else 0.0)
			print("%s %-6s border=%.3f stuck=%.2fs max_turn=%.3f move_turn=%.3f turning=%.1f" % [type, start[0],
				r["border"], r["stuck"], r["turn"], r["move_turn"], r["turning"]])
		for corner in [Vector2(0, 0), Vector2(1999, 0), Vector2(0, 1499), Vector2(1999, 1499)]:
			print("%s corner %s exit=%.2fs" % [type, corner, corner_exit(m, type, corner, 4.0)])
	for start in STARTS:
		var s := spitter_chase(m, start[1], start[2])
		print("spitter %-6s shots=%d max_gap=%.2fs fled=%s" % [start[0], s["shots"], s["gap"], s["fled"]])
	if m.has_method("flee_heading"):
		print("steering cost %.2f us/call" % steering_cost(m))
	m.queue_free()
	await process_frame
	quit()

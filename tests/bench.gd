extends SceneTree
## Windowed stress benchmark; use a fixed 60 Hz simulation tick per rendered frame.

const TICKS := 1200
const DT := 1.0 / 60.0
const BOSSES := {"boss_carnicero": "boss", "boss_mariachi": "mariachi", "boss_luchador": "luchador"}
const SCENARIOS := ["dense_round", "explosives_chain", "boss_carnicero", "boss_mariachi", "boss_luchador", "elite_soft_cap", "elite_hard_cap"]
const MONITORS := {
	"process_ms": Performance.TIME_PROCESS, "physics_ms": Performance.TIME_PHYSICS_PROCESS,
	"draw_calls": Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME,
	"objects": Performance.RENDER_TOTAL_OBJECTS_IN_FRAME, "nodes": Performance.OBJECT_NODE_COUNT,
	"static_mib": Performance.MEMORY_STATIC, "peak_static_mib": Performance.MEMORY_STATIC_MAX,
}

class Fixture extends "res://scripts/main.gd":
	var tick := 0
	var target_count := 280
	var seed_saturation := false
	var initial_elites := 0
	var phase_us := {}
	var attacks := {}
	var peak_enemy_bullets := 0
	var peak_elites := 0

	func choose_ground() -> void:
		var start := Time.get_ticks_usec()
		super.choose_ground()
		record_phase("ground", start)

	func load_music(path: String, loop := true) -> AudioStream:
		var start := Time.get_ticks_usec()
		var stream := super.load_music(path, loop)
		record_phase("music", start)
		return stream

	func record_phase(key: String, start: int) -> void:
		phase_us[key] = phase_us.get(key, 0) + Time.get_ticks_usec() - start

	func fire_weapons(dt: float, cursor := Vector2.INF) -> void:
		var start := Time.get_ticks_usec()
		super.fire_weapons(dt, cursor)
		record_phase("weapons", start)

	func update_bullets(dt: float) -> void:
		var start := Time.get_ticks_usec()
		super.update_bullets(dt)
		record_phase("player_bullet_update", start)

	func update_enemy_bullets(dt: float) -> void:
		var start := Time.get_ticks_usec()
		super.update_enemy_bullets(dt)
		record_phase("enemy_bullet_update", start)

	func draw_enemy_bullet(b: Dictionary, offset: Vector2) -> void:
		var start := Time.get_ticks_usec()
		super.draw_enemy_bullet(b, offset)
		record_phase("enemy_bullet_draw", start)

	func draw_sprite(t: Texture2D, pos: Vector2, h: float, flip: bool, phase: float, tint: Color, moving: bool, shadow_opacity := 1.0) -> void:
		var start := Time.get_ticks_usec()
		super.draw_sprite(t, pos, h, flip, phase, tint, moving, shadow_opacity)
		record_phase("sprite_draw", start)

	func draw_arena() -> void:
		var start := Time.get_ticks_usec()
		super.draw_arena()
		record_phase("arena_draw", start)

	func draw_hud() -> void:
		var start := Time.get_ticks_usec()
		super.draw_hud()
		record_phase("hud_draw", start)

	func boss_attack_start(e: Dictionary) -> void:
		super.boss_attack_start(e)
		var boss_move: String = e["ai"]["move"]
		if not attacks.has(boss_move):
			attacks[boss_move] = []
		attacks[boss_move].append(tick + 1)
	var measured_update_ms := 0.0
	var measured_draw_ms := 0.0
	func reinforce_enemy(type: String) -> void:
		var start := Time.get_ticks_usec()
		super.reinforce_enemy(type)
		record_phase("saturation", start)
		record_phase_calls("saturation_calls")

	func record_phase_calls(key: String) -> void:
		phase_us[key] = phase_us.get(key, 0) + 1

	var peak_enemies := 0
	var peak_particles := 0
	var peak_fx := 0
	var peak_floaters := 0

	func set_run_paused(_value: bool) -> void:
		# The window can lose focus while the harness remains in control of input.
		pass

	func _process(_delta: float) -> void:
		super._process(DT)

	func _draw() -> void:
		var start := Time.get_ticks_usec()
		super._draw()
		measured_draw_ms = (Time.get_ticks_usec() - start) / 1000.0

	func update(dt: float) -> void:
		if tick >= TICKS or state != "wave":
			return
		var start := Time.get_ticks_usec()
		var fill_start := Time.get_ticks_usec()
		fill_crowd()
		if tick == 0 and seed_saturation:
			# A missing species makes the production cursor choose the first eligible
			# reservation each time, covering the entire population exactly once.
			for enemy in run["enemies"].size():
				reinforce_enemy("")
			initial_elites = run["enemies"].size()
		record_phase("fixture_fill", fill_start)
		var direction := Vector2.from_angle(TAU * tick / 240.0) if tick >= 120 else Vector2.ZERO
		super.step(dt, direction)
		measured_update_ms = (Time.get_ticks_usec() - start) / 1000.0
		peak_enemy_bullets = maxi(peak_enemy_bullets, run["enemy_bullets"].size())
		var elites := 0
		for e in run["enemies"]:
			elites += int(e["elite"])
		peak_elites = maxi(peak_elites, elites)
		peak_enemies = maxi(peak_enemies, run["enemies"].size())
		peak_particles = maxi(peak_particles, run["particles"].size())
		peak_fx = maxi(peak_fx, run["fx"].size())
		peak_floaters = maxi(peak_floaters, run["floaters"].size())
		tick += 1

	func fill_crowd() -> void:
		var center: Vector2 = run["p"]["pos"]
		var types := ["zombie", "runner", "armored", "bloater", "spitter", "charger"]
		for i in mini(target_count - run["enemies"].size(), enemy_spawn_room()):
			var ordinal := next_id
			var radius := 20.0 + fposmod(ordinal * 37.0, 400.0)
			var pos := center + Vector2.from_angle(ordinal * 2.39996323) * radius
			spawn_one_enemy(types[ordinal % types.size()], "", pos, false, -1, target_count == 280)


var samples := {"frame_ms": [], "update_ms": [], "script_draw_ms": [], "viewport_cpu_ms": [], "viewport_gpu_ms": []}
var game: Fixture
var scenario := ""
var previous_end := 0
var bullets_per_frame: Array = []
var phase_totals := {}


func _initialize() -> void:
	call_deferred("run_benchmark")


func run_benchmark() -> void:
	var args := OS.get_cmdline_user_args()
	var flags := Array(args.slice(2))
	var stress := "--software-stress" in flags
	var cold := "--cold" in flags
	var cap := 120 if "--cap-120" in flags else 0
	if args.size() < 2 or args[0] != "--scenario" or args[1] not in SCENARIOS \
			or not flags.all(func(flag): return flag in ["--software-stress", "--cold", "--cap-120"]) or DisplayServer.get_name() == "headless":
		printerr("Usage (windowed): --script res://tests/bench.gd -- --scenario %s [--software-stress] [--cold] [--cap-120]" % "|".join(SCENARIOS))
		quit(2)
		return
	scenario = args[1]
	for key in MONITORS:
		samples[key] = []
	var scene: Node2D = load("res://main.tscn").instantiate()
	scene.set_script(Fixture)
	game = scene as Fixture
	game.save_best = false
	game.stats.path = ""
	game.bindings.path = ""
	game.settings_path = ""
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	game.set_process_unhandled_input(false)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(2560, 1440) if stress else Vector2i(1920, 1080)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = cap
	OS.low_processor_usage_mode = false
	# Prime the intro draw, but do not warm up combat effects before sampling.
	await RenderingServer.frame_post_draw
	await process_frame
	seed(761218)
	for rng in [game.combat_rng, game.prop_rng, game.tamal_rng, game.fx_rng, game.sfx_rng, game.ground_rng, game.music_rng]:
		rng.seed = 761218
	game.settings["aim_mode"] = "auto"
	game.settings["effects_quality"] = 2
	game.settings["view"] = "follow"
	game.settings["screen_shake"] = true
	game.set_mode("short")
	game.new_run("pastor", "", 3)
	var is_boss := BOSSES.has(scenario)
	if is_boss:
		game.set_run_boss(BOSSES[scenario])
	game.run["wave"] = 9 if is_boss else 8
	game.target_count = 0 if is_boss else (240 if scenario == "explosives_chain" else 280)
	game.seed_saturation = scenario in ["elite_soft_cap", "elite_hard_cap"]
	if game.seed_saturation:
		game.target_count = game.Data.TIMED_ROUND_SOFT_CAP if scenario == "elite_soft_cap" else game.Data.ENEMY_HARD_CAP
	game.run["bonus"]["hp"] += 10000.0
	game.run["p"]["hp"] = game.max_hp()
	var ids := ["pinas", "bomba_salsa_roja", "canon_arroz", "lanzaollas", "dardos_cilantro", "escopeta_tortillas"]
	if scenario == "dense_round":
		ids = ["pinas", "bomba_salsa_roja", "ametralladora_frijoles", "frijolera", "ballesta_ligera", "escopeta_tortillas"]
	game.run["weapons"].clear()
	for id in ids:
		game.run["weapons"].append(game.weapon_slot(id, 3, 0))
	game.recompute_weapon_classes()
	var preparation_start := Time.get_ticks_usec()
	if not cold:
		game.prepare_next_wave()
	var preparation_ms := (Time.get_ticks_usec() - preparation_start) / 1000.0
	await process_frame
	if game.tick != 0:
		printerr("Fixture advanced before sampling")
		quit(1)
		return
	var pipeline_start := canvas_pipeline_count()
	var setup_start := Time.get_ticks_usec()
	var loads_before := game.music_loads
	game.phase_us.clear()
	game.start_wave()
	var setup_phases := game.phase_us.duplicate()
	var setup_ms := (Time.get_ticks_usec() - setup_start) / 1000.0
	if is_boss:
		# Keep the real boss AI and attacks active through the entire fixture.
		var boss: Dictionary = game.run["spawn_warnings"][0]["enemy"]
		boss["hp"] *= 10.0
		boss["max_hp"] = boss["hp"]
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	print("BENCH %s | %s | %s | %s | %s" % [scenario, Engine.get_version_info()["string"],
		RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(), root.size])
	previous_end = setup_start
	game.phase_us.clear()
	game.set_process(true)
	print("window=%s vsync=%d fps_cap=%d prepare_ms=%.3f start_wave_ms=%.3f start_music_loads=%d phases_us=%s" % [
		root.size, DisplayServer.window_get_vsync_mode(), Engine.max_fps, preparation_ms, setup_ms, game.music_loads - loads_before, setup_phases])
	for i in TICKS:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		samples["frame_ms"].append((now - previous_end) / 1000.0)
		previous_end = now
		bullets_per_frame.append(game.run["enemy_bullets"].size())
		for key in game.phase_us:
			phase_totals[key] = phase_totals.get(key, 0) + game.phase_us[key]
		if i % 60 == 59:
			print("second=%02d max_ms=%.3f enemy_bullets_max=%d canvas_pipelines_since_start=%d phase_sum_us_and_counts=%s" % [
				(i + 1) / 60, samples["frame_ms"].slice(i - 59, i + 1).max(),
				bullets_per_frame.slice(i - 59, i + 1).max(), canvas_pipeline_count() - pipeline_start if pipeline_start >= 0 else -1, phase_totals])
			phase_totals.clear()
		game.phase_us.clear()
		samples["update_ms"].append(game.measured_update_ms)
		samples["script_draw_ms"].append(game.measured_draw_ms)
		samples["viewport_cpu_ms"].append(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()))
		samples["viewport_gpu_ms"].append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
		for key in MONITORS:
			var value := Performance.get_monitor(MONITORS[key])
			if key.ends_with("_ms"):
				value *= 1000.0
			elif key.ends_with("_mib"):
				value /= 1048576.0
			samples[key].append(value)
	game.set_process(false)
	# Crits against elites intentionally consume simulation time via hitstop.
	var minimum_simulated := 15.0 if game.seed_saturation else 18.0
	if game.tick != TICKS or game.state != "wave" or game.paused or game.run["survived_s"] < minimum_simulated:
		printerr("Combat ended early: %d ticks, state=%s, simulated=%.3fs" % [game.tick, game.state, game.run["survived_s"]])
		quit(1)
		return
	for key in samples:
		report_samples(key, samples[key], key == "frame_ms")
	if is_boss:
		print("first_frame_ms=%.3f attacks_at_frames=%s" % [samples["frame_ms"][0], game.attacks])
		report_samples("first_8s_frame_ms", samples["frame_ms"].slice(0, 480), true)
		report_samples("remaining_frame_ms", samples["frame_ms"].slice(480), true)
		print("enemy_bullets_peak=%d first_8s_peak=%d" % [game.peak_enemy_bullets, bullets_per_frame.slice(0, 480).max()])
	print("elites_initial=%d elites_peak=%d total_music_loads_since_start=%d" % [game.initial_elites, game.peak_elites, game.music_loads - loads_before])
	print("simulated_s=%.3f hitstop_s=%.3f" % [game.run["survived_s"], TICKS * DT - game.run["survived_s"]])
	print("frames=%d >20ms=%d >33ms=%d | kills=%d enemies_peak=%d particles_peak=%d fx_peak=%d floaters_peak=%d" % [
		TICKS, samples["frame_ms"].filter(func(v): return v > 20.0).size(), samples["frame_ms"].filter(func(v): return v > 33.0).size(),
		game.run["kills"], game.peak_enemies, game.peak_particles, game.peak_fx, game.peak_floaters])
	game.queue_free()
	await process_frame
	quit()


func canvas_pipeline_count() -> int:
	for monitor: StringName in [&"PIPELINE_COMPILATIONS_CANVAS", &"RENDER_PIPELINE_COMPILATIONS_CANVAS"]:
		if ClassDB.class_has_integer_constant(&"Performance", monitor):
			return int(Performance.get_monitor(ClassDB.class_get_integer_constant(&"Performance", monitor)))
	return -1


func report_samples(key: String, values: Array, frame_metric: bool) -> void:
	var sorted := values.duplicate()
	sorted.sort()
	var count := sorted.size()
	var avg := float(sorted.reduce(func(a, b): return a + b, 0.0)) / count
	var fps := " achievable_fps=%.1f" % (1000.0 / avg) if frame_metric and avg > 0.0 else ""
	print("%s avg=%.3f p95=%.3f p99=%.3f max=%.3f%s" % [key, avg,
		sorted[ceili(count * 0.95) - 1], sorted[ceili(count * 0.99) - 1], sorted.back(), fps])

extends SceneTree
## Windowed stress benchmark; use a fixed 60 Hz simulation tick per rendered frame.

const TICKS := 1200
const DT := 1.0 / 60.0
const SCENARIOS := ["baseline", "explosives", "boss"]
const MONITORS := {
	"process_ms": Performance.TIME_PROCESS, "physics_ms": Performance.TIME_PHYSICS_PROCESS,
	"draw_calls": Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME,
	"objects": Performance.RENDER_TOTAL_OBJECTS_IN_FRAME, "nodes": Performance.OBJECT_NODE_COUNT,
	"static_mib": Performance.MEMORY_STATIC, "peak_static_mib": Performance.MEMORY_STATIC_MAX,
}

class Fixture extends "res://scripts/main.gd":
	var tick := 0
	var target_count := 240
	var measured_update_ms := 0.0
	var measured_draw_ms := 0.0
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
		fill_crowd()
		var direction := Vector2.from_angle(TAU * tick / 240.0) if tick >= 120 else Vector2.ZERO
		super.step(dt, direction)
		measured_update_ms = (Time.get_ticks_usec() - start) / 1000.0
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
			spawn_one_enemy(types[ordinal % types.size()], "", pos, false)


var samples := {"frame_ms": [], "update_ms": [], "script_draw_ms": [], "viewport_cpu_ms": [], "viewport_gpu_ms": []}
var game: Fixture
var scenario := ""
var previous_end := 0


func _initialize() -> void:
	call_deferred("run_benchmark")


func run_benchmark() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[0] != "--scenario" or args[1] not in SCENARIOS or DisplayServer.get_name() == "headless":
		printerr("Usage (windowed): --script res://tests/bench.gd -- --scenario baseline|explosives|boss")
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
	game.set_process(false)
	root.add_child(game)
	game.set_process_input(false)
	game.set_process_unhandled_input(false)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 60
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
	game.set_run_boss("boss")
	game.run["wave"] = 9 if scenario == "boss" else 8
	game.run["bonus"]["hp"] += 10000.0
	game.run["p"]["hp"] = game.max_hp()
	var ids := ["dardos_cilantro", "escopeta_tortillas", "ametralladora_frijoles", "frijolera", "ballesta_ligera", "dardos_cilantro"]
	if scenario != "baseline":
		ids = ["pinas", "bomba_salsa_roja", "canon_arroz", "lanzaollas", "dardos_cilantro", "escopeta_tortillas"]
	game.run["weapons"].clear()
	for id in ids:
		game.run["weapons"].append(game.weapon_slot(id, 3, 0))
	game.recompute_weapon_classes()
	game.start_wave()
	if scenario == "boss":
		game.target_count = 150
		# Keep the real boss AI and attacks active through the entire fixture.
		var boss: Dictionary = game.run["spawn_warnings"][0]["enemy"]
		boss["hp"] *= 10.0
		boss["max_hp"] = boss["hp"]
	game.fill_crowd()
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	print("BENCH %s | %s | %s | %s | %s" % [scenario, Engine.get_version_info()["string"],
		RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(), root.size])
	await RenderingServer.frame_post_draw
	previous_end = Time.get_ticks_usec()
	game.set_process(true)
	for i in TICKS:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		samples["frame_ms"].append((now - previous_end) / 1000.0)
		previous_end = now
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
	if game.tick != TICKS or game.state != "wave" or game.paused or game.run["survived_s"] < 18.0:
		printerr("Combat ended early: %d ticks, state=%s, simulated=%.3fs" % [game.tick, game.state, game.run["survived_s"]])
		quit(1)
		return
	for key in samples:
		var values: Array = samples[key]
		values.sort()
		print("%s avg=%.3f p95=%.3f p99=%.3f max=%.3f" % [key, float(values.reduce(func(a, b): return a + b, 0.0)) / TICKS,
			values[ceili(TICKS * 0.95) - 1], values[ceili(TICKS * 0.99) - 1], values.back()])
	print("frames=%d >20ms=%d >33ms=%d | kills=%d enemies_peak=%d particles_peak=%d fx_peak=%d floaters_peak=%d" % [
		TICKS, samples["frame_ms"].filter(func(v): return v > 20.0).size(), samples["frame_ms"].filter(func(v): return v > 33.0).size(),
		game.run["kills"], game.peak_enemies, game.peak_particles, game.peak_fx, game.peak_floaters])
	game.queue_free()
	await process_frame
	quit()

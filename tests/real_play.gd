extends SceneTree
## Wall-clock soak using the production scene, inputs and simulation.

const ACTIONS := [&"move_left", &"move_right", &"move_up", &"move_down"]
const Data = preload("res://scripts/data.gd")

var game: Node2D
var samples: Array[float] = []
var held := [false, false, false, false]
var origin := 0
var last_frame := 0
var deaths := 0
var highest_wave := 0
var combat_seconds := 0.0
var peak_voices := 0
var peak_enemy := 0
var paused_seconds := 0.0
var controls_at := 0.0
var scratch := ""
var danger := 3
var manual := false


func run_soak(seconds: int, fullscreen: bool, disable_vsync: bool) -> void:
	var headless := DisplayServer.get_name() == "headless"
	seed(761218)
	scratch = OS.get_temp_dir().path_join("brochacho_real_%d.cfg" % OS.get_process_id())
	game = load("res://main.tscn").instantiate()
	game.save_best = false
	game.settings_path = scratch
	game.stats.path = ""
	game.bindings.path = ""
	root.add_child(game)
	for rng in [game.combat_rng, game.prop_rng, game.tamal_rng, game.fx_rng, game.sfx_rng, game.ground_rng, game.music_rng]:
		rng.seed = 761218
	var size := Vector2i(2560, 1440)
	game.settings.merge({"resolution": 3, "fullscreen": fullscreen, "fps_limit": 120, "vsync": not disable_vsync,
		"show_fps": true, "aim_mode": "auto", "effects_quality": 2, "screen_shake": true, "view": "follow",
		"danger": danger}, true)
	game.apply_fullscreen()
	game.apply_quality()
	print("REAL window=%s requested=%s scale_base=%s scale_mode=%d viewport=%s screen_hz=%.2f vsync=%d cap=%d physics_hz=%d " % [
		root.size, size, root.content_scale_size, root.content_scale_mode, root.get_visible_rect().size,
		DisplayServer.screen_get_refresh_rate(), DisplayServer.window_get_vsync_mode(), Engine.max_fps,
		Engine.physics_ticks_per_second] + "editor_debug=%s debug_build=%s audio=%s latency_ms=%.2f music_mute=%s sfx_mute=%s" % [
		EngineDebugger.is_active(), OS.is_debug_build(), AudioServer.get_driver_name(), AudioServer.get_output_latency() * 1000.0,
		AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX"))])
	if not manual and not play_from_menu():
		finish(1)
		return
	origin = Time.get_ticks_usec()
	last_frame = origin
	var next_report := 5.0
	while true:
		await process_frame
		var now := Time.get_ticks_usec()
		var delta := (now - last_frame) / 1000000.0
		var elapsed := (now - origin) / 1000000.0
		last_frame = now
		samples.append(delta * 1000.0)
		highest_wave = maxi(highest_wave, game.run.get("wave", 0))
		if game.state == "wave" and not game.paused:
			combat_seconds += delta
			peak_enemy = maxi(peak_enemy, game.run["enemies"].size())
			var voices := 0
			for voice in game.sfx_pool:
				voices += int(voice.playing)
			peak_voices = maxi(peak_voices, voices)
			if not manual and elapsed >= controls_at:
				controls_at = elapsed + 0.10
				move_player()
		elif game.paused:
			paused_seconds += delta
		elif not manual and game.state == "levelup":
			choose_upgrade()
		elif not manual and game.state == "shop":
			for i in game.run["offers"].size():
				press("Offer%d" % i)
			press("NextWave")
		elif not manual and game.state == "over":
			deaths += 1
			if not play_from_menu():
				finish(1)
				return
		if elapsed >= next_report or elapsed >= seconds:
			report(elapsed)
			next_report += 5.0
		if elapsed >= seconds:
			break
		if not manual and game.paused and not headless and root.has_focus():
			game.set_run_paused(false)
	print("REAL_END combat_s=%.1f paused_s=%.1f wall_s=%d highest_wave=%d restarts=%d total_music_loads=%d" % [
		combat_seconds, paused_seconds, seconds, highest_wave, deaths, game.music_loads])
	finish(0)


func press(id: String) -> bool:
	var button := game.ui.find_child(id, true, false) as Button
	if not is_instance_valid(button) or button.disabled or button.is_queued_for_deletion():
		return false
	button.pressed.emit()
	return true


func play_from_menu() -> bool:
	game.show_menu()
	for id in ["Play", "short", "ModeNext", "pastor", "Next", "escopeta_tortillas", "Next", "Danger%d" % danger, "Begin"]:
		if not press(id):
			printerr("REAL missing or disabled menu control: %s (state=%s)" % [id, game.state])
			return false
	return game.state == "wave"


func choose_upgrade() -> void:
	var priorities := {"regen": 4.0, "armor": 2.0, "hp": 0.3, "dmg": 10.0, "atk_speed": 10.0}
	var best := 0
	var rating := -INF
	for i in game.run["upgrade_offers"].size():
		var mods: Dictionary = game.run["upgrade_offers"][i]["mods"]
		var score := 0.0
		for key in mods:
			score += priorities.get(key, 0.1) * mods[key]
		if score > rating:
			best = i
			rating = score
	press("ChooseUpgrade%d" % best)


func move_player() -> void:
	# Move tangentially around the arena center, correcting inward near the edge.
	var pos: Vector2 = game.run["p"]["pos"]
	var radial := pos - Data.ARENA_RECT.get_center()
	var bounds := Data.ARENA_RECT.grow(-65.0)
	var orbit := radial.normalized().rotated(PI / 2.0)
	var direction := Vector2.RIGHT
	var best := -INF
	for i in 8:
		var candidate := Vector2.from_angle(i * TAU / 8.0)
		var target := pos + candidate * 105.0
		var score := 85.0 * candidate.dot(orbit) - 2.2 * target.distance_to(target.clamp(bounds.position, bounds.end))
		if radial.length() > 460.0:
			score -= 100.0 * radial.normalized().dot(candidate)
		for e in game.run["enemies"]:
			if e["hp"] <= 0.0:
				continue
			var enemy: Vector2 = e["pos"]
			var near := Geometry2D.get_closest_point_to_segment(enemy, pos, target)
			var gap := enemy.distance_to(near) - float(e["t"]["size"])
			if gap < 100.0:
				score -= (100.0 - gap) * (100.0 - gap) * 0.04
		for b in game.run["enemy_bullets"]:
			var future: Vector2 = b["pos"] + b["vel"] * 0.25
			score -= maxf(0.0, 65.0 - future.distance_to(pos.lerp(target, 0.5))) * 3.0
		if score > best:
			best = score
			direction = candidate
	var next := [direction.x < -0.35, direction.x > 0.35, direction.y < -0.35, direction.y > 0.35]
	for i in ACTIONS.size():
		if held[i] != next[i]:
			send_action(i, next[i])


func send_action(index: int, down: bool) -> void:
	held[index] = down
	var event := InputEventAction.new()
	event.action = ACTIONS[index]
	event.pressed = down
	event.strength = 1.0 if down else 0.0
	Input.parse_input_event(event)


func report(elapsed: float) -> void:
	samples.sort()
	var n := samples.size()
	var mean := float(samples.reduce(func(a, b): return a + b, 0.0)) / n
	print("REAL s=%.1f wave=%d state=%s paused=%s hp=%.1f avg=%.3f p99=%.3f max=%.3f nodes=%d orphans=%d mem_mib=%.2f enemies_peak=%d voices_peak=%d music_playing=%s path=%s" % [
		elapsed, game.run.get("wave", 0), game.state, game.paused, game.run.get("p", {}).get("hp", 0.0), mean, samples[ceili(n * 0.99) - 1], samples.back(),
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, peak_enemy, peak_voices, game.music_player.playing, game.music_path])
	peak_enemy = 0
	peak_voices = 0
	samples.clear()


func finish(status: int) -> void:
	for i in ACTIONS.size():
		if held[i]:
			send_action(i, false)
	if is_instance_valid(game):
		game.set_process(false)
		for player: AudioStreamPlayer in [game.music_player, game.music_fade_player] + game.sfx_pool:
			player.stop()
			player.stream = null
		# Let the audio driver retire active playbacks before destroying the scene.
		await create_timer(0.12, true, false, true).timeout
		game.queue_free()
		await process_frame
		await process_frame
	if FileAccess.file_exists(scratch):
		DirAccess.remove_absolute(scratch)
	quit(status)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var duration := 180
	for arg in args:
		if arg.begins_with("--seconds=") and arg.get_slice("=", 1).is_valid_int():
			duration = clampi(arg.get_slice("=", 1).to_int(), 1, 3600)
		if arg.begins_with("--danger=") and arg.get_slice("=", 1).is_valid_int():
			danger = clampi(arg.get_slice("=", 1).to_int(), 0, Data.DANGER.size() - 1)
	manual = "--manual" in args
	call_deferred("run_soak", duration, "--fullscreen" in args, "--vsync" not in args)

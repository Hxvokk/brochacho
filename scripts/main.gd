extends Node2D
# Brochacho - game logic, rendering and UI. Everything is built in code.

const Data = preload("res://scripts/data.gd")
const Stats = preload("res://scripts/stats.gd")
const Bindings = preload("res://scripts/bindings.gd")
const CombatGrid = preload("res://scripts/combat_grid.gd")

var stats := Stats.new()
var bindings := Bindings.new()
var rounds_total: int = Data.MODES["short"]

const UI_SCALE := Data.H / 640.0
const UI_SIZE := Vector2(Data.W, Data.H) / UI_SCALE
const WINDOW_RESOLUTIONS := [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440)]
const DEFAULT_RESOLUTION := 0
const VIEW_MODES := ["follow", "full"]
const VIEW_LABELS := ["Seguir al jugador", "Mapa completo"]
const AIM_MODES := ["auto", "manual"]
const AIM_LABELS := ["Automático", "Manual (mouse)"]
const ARENA_BORDER := 10.0

var state := "menu":         # menu | select_* | wave | shop | over
	set(value):
		state = value
		if state != "wave" and not run.is_empty():
			run["hitstop"] = 0.0
var selected_character := ""
var selected_weapon := ""
var selected_danger := 0
var paused := false:
	set(value):
		paused = value
		if paused and not run.is_empty():
			run["hitstop"] = 0.0
var won := false
var best := 0
var save_best := true     # tests turn this off
var sfx := {}                # name -> AudioStreamWAV
var sfx_pool: Array = []     # reusable players so overlapping sounds don't cut each other
var music_player: AudioStreamPlayer        # current track
var music_fade_player: AudioStreamPlayer   # previous track while it fades out
var music_dir := "res://assets/audio/music"     # tests point this at a temp folder
var music_catalog := {}      # stem -> Array of discovered track paths (nothing loaded)
var music_cache := {}        # path -> AudioStream; only the current and previous track
var prepared_music := {}     # candidates held until the next wave actually selects a track
var combat_stamps := {}
var music_path := ""         # path of the current track
var music_stem := ""         # stem the current track was chosen for
var music_last := {}         # stem -> last drawn path
var music_bags := {}         # stem -> remaining paths, in reverse draw order
var music_slot := ""         # resumable route of the current playback, independent of stem fallback
var music_resume := {}       # route -> saved path and position; never retains an audio stream
var music_loads := 0         # number of track loads (lazy loading is tested)
var music_plays := 0         # number of track switches (no needless restarts)
var music_rng := RandomNumberGenerator.new()
var music_tween: Tween
const JINGLE_STEMS := ["jingle_defeat", "jingle_victory"]
const SELECTION_MUSIC := "music_select_weapon"
const FRONTEND_MUSIC_SLOTS := ["music_lobby", SELECTION_MUSIC]
const CHARACTER_SELECT_TITLE := "ELIGE A TU BRO"
const MUSIC_STEMS := ["music_intro", "music", "music_lobby", "music_select", "music_boss",
	"music_select_mode", "music_select_character", SELECTION_MUSIC,
	"music_boss_carnicero", "music_boss_mariachi", "music_boss_luchador"] + JINGLE_STEMS
const MUSIC_MAX_VARIANTS := 10
const MUSIC_VOLUME_DB := -10.0
const SFX_BASE_DB := -11.0   # music sits above the per-cue starting levels
const SFX_OFFSET_DB := {"hit": -5.0, "zombie_die": -4.0, "shoot": -5.0, "swing": -4.0,
	"thrust_light": -5.0, "melee_heavy": -3.0, "throw_light": -5.0, "launch_heavy": -3.0, "impact_crit": -1.0,
	"click": -3.0, "buy": -3.0, "error": -3.0, "wave_start": 2.0, "boss": 2.0, "hurt": 1.0,
	"cursor": -4.0, "confirm": -2.0, "back": -4.0, "spit": -11.0}
const SFX_MIN_GAP_MS := {"thrust_light": 90, "swing": 100, "melee_heavy": 130, "throw_light": 105,
	"shoot": 105, "launch_heavy": 140, "explosion": 150, "hit": 85, "impact_crit": 125,
	"zombie_die": 60, "hurt": 120, "cursor": 40, "confirm": 120, "back": 120, "spit": 230}
const SFX_PITCH_VARIATION := ["hit", "zombie_die", "shoot", "swing", "thrust_light", "throw_light", "melee_heavy", "launch_heavy"]
const ATTACK_SFX := {"C": "thrust_light", "B": "swing", "G": "melee_heavy", "L": "throw_light", "D": "shoot", "H": "launch_heavy"}
const COMBAT_SFX_PRIORITY := {"hit": 1, "spit": 1, "thrust_light": 2, "swing": 2, "throw_light": 2, "shoot": 2,
	"melee_heavy": 3, "launch_heavy": 3, "zombie_die": 4, "impact_crit": 5, "explosion": 6}
const SINGLE_VOICE_SFX := ["thrust_light", "throw_light", "shoot", "spit"]
# The first four players never serve combat; the last two only serve explosion/crit.
const NON_COMBAT_VOICES := 4
const ORDINARY_COMBAT_END := 10
const SFX_VOICES := 12
const PRIORITY_RESERVE_MIN := 5
var sfx_rng := RandomNumberGenerator.new()
var sfx_last_ms := {}
var sfx_counts := {}         # name -> number of plays that started (tests)
var combat_sfx_frame := {}   # one request per cue, consumed within the current process frame
const MUSIC_FADE_TIME := 0.6
var settings_path := "user://settings.cfg"
const AUDIO_BUSES := ["Master", "Music", "SFX"]
const FPS_LIMITS := [30, 60, 120, 0]
const PERFORMANCE_DEFAULTS := {"vsync": false, "fps_limit": 0, "screen_shake": true, "effects_quality": 2, "show_fps": false}
var fps_counter: Label
var settings := {}
var options_from_pause := false
var ui_theme: Theme
var display_font: Font
var banner_layer: CanvasLayer
var banner_panel: PanelContainer
var banner_label: Label
var banner_time := 0.0
var boss_banner_pending := false
const BANNER_DURATION := 1.2
const FLOATER_CAP := 64
var tamal_drop_chance := Data.TAMAL_CHANCE
var tamal_rng := RandomNumberGenerator.new()
var prop_rng := RandomNumberGenerator.new()
var flash_textures := {}
var tamal_icon: Texture2D
var shop_rng := RandomNumberGenerator.new()
var upgrade_rng := RandomNumberGenerator.new()
var combat_rng := RandomNumberGenerator.new()
var item_icons := {}
var stats_tab := 0
const WEAPON_ICON_HIRES_DIR := "res://assets/icons/weapons_hires/"
var weapon_icons := {}       # weapon id -> optional Texture2D
var weapon_icons_hires := {}
var tex := {}                # name -> Texture2D (assets/sprites by category)
var anim_t := 0.0            # global animation clock
const SFX_NAMES := ["thrust_light", "melee_heavy", "throw_light", "launch_heavy", "impact_crit", "hit", "swing", "shoot", "explosion", "coin", "hurt", "zombie_die", "buy", "error", "click", "wave_start", "victory", "defeat", "boss", "cursor", "confirm", "back"]
var run := {}                # current run data
var next_id := 1
var ui: CanvasLayer
var screen_ui: Control
var world_draw_base := Transform2D.IDENTITY
var world_draw_rect := Rect2()
var combat_grid := CombatGrid.new()
var projectile_candidates: Array[int] = []
var explosion_candidates: Array[int] = []
var font: Font
var arena_ground: Texture2D
var arena_procedural: Texture2D
var arena_dir := "res://assets/backgrounds"     # tests point this at a temp folder
var ground_variants: Array[String] = []
var ground_cache := {}       # path -> Texture2D, loaded on first use
var ground_index := -1       # variant on the floor; -1 = ground.png or procedural
var ground_rng := RandomNumberGenerator.new()
var ground_dims := {}        # texture path -> dark overlay alpha that evens out brightness
var arena_ground_dim := 0.0  # overlay alpha for the ground on the floor
const GROUND_TARGET_LUMA := 0.15
const GROUND_MAX_DIM := 0.42
var arena_shade: Texture2D
var arena_marks: Array[PackedVector2Array] = []
var arena_stones: Array[Rect2] = []
const HUD_GOLD := Color("f1c878")
const HUD_MUTED := Color("a2b4aa")
const HUD_FOLDER := "res://assets/ui/hud"
const HUD_PIECES := [&"heart", &"coin"]
var hud_art := {}
var hud_bold: FontVariation
const SWING_TIME := 0.18
const THRUST_OUT := 0.08
const THRUST_HOLD := 1.0 / 60.0
const THRUST_BACK := 0.12
const THRUST_TIME := THRUST_OUT + THRUST_HOLD + THRUST_BACK
const RECOIL_TIME := 0.12
const RECOIL_DISTANCE := 12.0
const MUZZLE_TIME := 0.045
const HIT_FLASH_TIME := 0.08
const HIT_SQUASH_TIME := 0.10
const IMPACT_TIME := 0.12
const HIT_GREEN := Color("999a60")
const HIT_RED := Color("98574d")
const SHAKE_TIME := 0.20
const FX_CAP := 64
const WEAPON_SIZE := 48.0
const MUZZLE_DISTANCE := 25.0
const SHOT_ALIGN_TIME := 0.10
const TAMAL_ICON_SIZE := 36.0
const FX_FILES := {"slash": "slash_6f.png", "muzzle": "muzzle_4f.png",
	"impact": "impact_5f.png", "explosion": "explosion_6f.png", "trail": "trail.png"}
var slash_points := PackedVector2Array()
var fx_art := {}
var fx_rng := RandomNumberGenerator.new()
var stat_icon_dir := "res://assets/icons/stats"


func _ready() -> void:
	stats.load_file()
	bindings.load_file()
	font = ThemeDB.fallback_font
	ui_theme = Theme.new()
	var body_font := optional_font("res://assets/fonts/nunito.ttf")
	var readable_body := FontVariation.new()
	readable_body.base_font = body_font
	var weight := TextServerManager.get_primary_interface().name_to_tag("wght")
	readable_body.variation_opentype = {weight: 550}
	ui_theme.default_font = readable_body
	display_font = optional_font("res://assets/fonts/bangers_regular.ttf")
	hud_bold = FontVariation.new()
	hud_bold.base_font = body_font
	hud_bold.variation_opentype = {weight: 900}
	load_hud_art()
	load_shop_art()
	if DisplayServer.get_name() == "headless":
		tamal_rng.seed = 4712
	else:
		get_window().title = ProjectSettings.get_setting("application/config/name")
		var icon_path: String = ProjectSettings.get_setting("application/config/icon", "")
		if not icon_path.is_empty() and not ResourceLoader.exists(icon_path, "Texture2D") and FileAccess.file_exists(icon_path):
			var icon := Image.load_from_file(icon_path)
			if not icon.is_empty():
				DisplayServer.set_icon(icon)
	create_banner()
	slash_points.resize(26)
	ui = CanvasLayer.new()
	add_child(ui)
	screen_ui = make_screen_root(ui)
	var cfg := ConfigFile.new()
	if save_best and cfg.load("user://best.cfg") == OK:
		best = cfg.get_value("score", "best", 0)
	load_art()
	load_fx_art()
	prepare_combat_stamps()
	prepare_arena()
	setup_audio()
	create_fps_counter()
	load_settings()
	show_intro()


func _exit_tree() -> void:
	save_lifetime_stats()


func fx_sheet_cell(filename: String, size: Vector2i) -> int:
	var suffix := RegEx.create_from_string("^.+_([1-9][0-9]*)f\\.png$").search(filename)
	if suffix == null or size.y <= 0 or size.x % size.y != 0:
		return 0
	return size.y if size.x / size.y == suffix.get_string(1).to_int() else 0


func load_fx_art(folder := "res://assets/fx") -> void:
	fx_art.clear()
	for key in FX_FILES:
		var filename: String = FX_FILES[key]
		var path := folder.path_join(filename)
		if not ResourceLoader.exists(path, "Texture2D"):
			continue
		var texture := load(path) as Texture2D
		if texture == null:
			continue
		var size := Vector2i(texture.get_size())
		var cell := fx_sheet_cell(filename, size)
		if key == "trail" or cell > 0:
			fx_art[key] = {"texture": texture, "cell": cell, "frames": size.x / cell if cell > 0 else 1}


func optional_font(path: String) -> Font:
	if ResourceLoader.exists(path, "Font"):
		return load(path)
	var source := FontFile.new()
	if FileAccess.file_exists(path) and source.load_dynamic_font(path) == OK:
		return source
	return ThemeDB.fallback_font


# ------------------------------------------------------------------ audio
func load_art() -> void:
	var names: Array = ["pastor_walk0", "pastor_walk1", "pastor_walk2", "pastor_walk3"]
	for c in Data.CHARACTERS:
		names.append(c["id"])
	for k in Data.ENEMIES:
		names.append(k)
	for n in names.duplicate():
		if not n.begins_with("pastor_walk"):
			for i in 4:
				names.append("%s_walk%d" % [n, i])
	for id in Data.BOSSES:
		names.append(id)
		for i in 4:
			names.append("%s_walk%d" % [id, i])
		for i in 2:
			names.append("%s_attack%d" % [id, i])
	for kind in Data.PROPS:
		names.append("prop_" + kind)
	names.append_array(Data.PROJECTILE_SPRITE_IDS)
	for n: String in names:
		var family := n.get_slice("_walk", 0).get_slice("_attack", 0)
		var path := "res://assets/sprites/%s/%s.png" % [Data.sprite_folder(family), n]
		if ResourceLoader.exists(path):
			var texture: Texture2D = load(path)
			tex[n] = texture
			if Data.ENEMIES.has(family) or Data.BOSSES.has(family) or n.begins_with("prop_"):
				cache_flash_texture(texture)

	for id in Data.WEAPONS:
		var fallback := "res://assets/icons/weapons/%s.png" % id
		var path: String = Data.WEAPONS[id].get("icon", fallback)
		if path != "" and ResourceLoader.exists(path, "Texture2D"):
			weapon_icons[id] = load(path)
		elif path != fallback and ResourceLoader.exists(fallback, "Texture2D"):
			weapon_icons[id] = load(fallback)
		var hires: String = WEAPON_ICON_HIRES_DIR + id + ".png"
		if ResourceLoader.exists(hires, "Texture2D"):
			weapon_icons_hires[id] = load(hires)

	if ResourceLoader.exists("res://assets/icons/items/tamal.png", "Texture2D"):
		tamal_icon = load("res://assets/icons/items/tamal.png")
	for item in Data.ITEMS:
		var path: String = item.get("icon", "res://assets/icons/items/%s.png" % item["id"])
		if ResourceLoader.exists(path, "Texture2D"):
			item_icons[item["id"]] = load(path)


func setup_audio() -> void:
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, &"Master")
	for n in SFX_NAMES:
		var path := "res://assets/audio/sfx/%s.wav" % n
		if ResourceLoader.exists(path):
			sfx[n] = load(path)
	if sfx.has("throw_light"):
		sfx["spit"] = sfx["throw_light"]
	var sfx_bus := AudioServer.get_bus_index("SFX")
	if AudioServer.get_bus_effect_count(sfx_bus) == 0:
		var limiter := AudioEffectLimiter.new()
		limiter.ceiling_db = -2.0
		AudioServer.add_bus_effect(sfx_bus, limiter)
	for i in SFX_VOICES:
		var pl := AudioStreamPlayer.new()
		pl.bus = &"SFX"
		pl.volume_db = SFX_BASE_DB
		add_child(pl)
		sfx_pool.append(pl)
	music_player = AudioStreamPlayer.new()
	music_player.bus = &"Music"
	music_player.volume_db = MUSIC_VOLUME_DB
	add_child(music_player)
	music_fade_player = AudioStreamPlayer.new()
	music_fade_player.bus = &"Music"
	music_fade_player.volume_db = MUSIC_VOLUME_DB
	add_child(music_fade_player)
	music_rng.randomize()
	scan_music()


# Lists the tracks of every stem without loading them; the WAV files are large.
func scan_music() -> void:
	music_catalog = {}
	prepared_music.clear()
	for stem in MUSIC_STEMS:
		music_catalog[stem] = discover_music(stem, music_file_exists)
	music_last.clear()
	music_bags.clear()
	music_resume.clear()


func music_file_exists(path: String) -> bool:
	if path.begins_with("res://"):
		return ResourceLoader.exists(path)
	return FileAccess.file_exists(path)


func choose_music_path(stem: String, exists: Callable) -> String:
	for extension in ["ogg", "mp3", "wav"]:
		var path := "%s/%s.%s" % [music_dir, stem, extension]
		if exists.call(path):
			return path
	return ""


# The plain <stem> file plus numbered variants, each with ogg > mp3 > wav priority.
func discover_music(stem: String, exists: Callable) -> Array[String]:
	var paths: Array[String] = []
	for name in [stem] + range(1, MUSIC_MAX_VARIANTS + 1).map(func(i): return "%s_var%d" % [stem, i]):
		var path := choose_music_path(name, exists)
		if not path.is_empty():
			paths.append(path)
	return paths


func load_music(path: String, loop := true) -> AudioStream:
	if music_cache.has(path):
		return music_cache[path]
	var stream: AudioStream = prepared_music.get(path)
	if stream == null:
		stream = read_music_stream(path)
	if stream == null:
		push_warning("No se pudo cargar la música: " + path)
		return null
	configure_music_loop(stream, loop)
	# Keep only the playing track and the new one (the previous fades out).
	for cached in music_cache.keys():
		if cached != music_path:
			music_cache.erase(cached)
	music_cache[path] = stream
	return stream


func read_music_stream(path: String) -> AudioStream:
	var stream: AudioStream
	if path.begins_with("res://"):
		stream = ResourceLoader.load(path) as AudioStream
	elif FileAccess.file_exists(path):
		match path.get_extension().to_lower():
			"ogg": stream = AudioStreamOggVorbis.load_from_file(path)
			"mp3": stream = AudioStreamMP3.load_from_file(path)
			"wav": stream = AudioStreamWAV.load_from_file(path)
	if stream != null:
		music_loads += 1
	return stream


func configure_music_loop(stream: AudioStream, loop := true) -> void:
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED
		stream.loop_begin = 0
		# Imported WAV can be compressed; count samples from duration instead of data bytes.
		stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	elif stream is AudioStreamOggVorbis or stream is AudioStreamMP3:
		stream.loop = loop


func desired_music_stem() -> String:
	match state:
		"intro": return "music_intro"
		"menu", "help", "stats_summary", "stats_details", "options": return "music_lobby"
		"select_mode", "select_character", "select_weapon", "select_danger": return SELECTION_MUSIC
		"over": return "jingle_victory" if won else "jingle_defeat"
		"wave":
			if paused:
				return SELECTION_MUSIC
			if not run.is_empty():
				if Data.wave_untimed(run["wave"], active_rounds_total()):
					return boss_music_stem(run["wave"])
				return "music"
	return ""


func resolve_music_stem(stem: String) -> String:
	if not music_catalog.get(stem, []).is_empty():
		return stem
	if stem.begins_with("music_boss_"):
		return resolve_music_stem("music_boss")
	if stem == "music_boss":
		return resolve_music_stem("music")
	return ""


func draw_music_path(stem: String, paths: Array, jingle: bool) -> String:
	if paths.is_empty():
		return ""
	var last: String = music_last.get(stem, "")
	var path: String
	if jingle or stem == "music_intro":
		path = paths[Data.pick_variant(paths.size(), paths.find(last), music_rng.randf())]
	else:
		var bag: Array = music_bags.get(stem, [])
		if bag.is_empty() or not bag.all(func(candidate): return candidate in paths):
			bag = paths.duplicate()
			# Seeded Fisher–Yates; Array.shuffle() uses the unrelated global RNG.
			for i in range(bag.size() - 1, 0, -1):
				var j := music_rng.randi_range(0, i)
				var candidate: String = bag[i]
				bag[i] = bag[j]
				bag[j] = candidate
			if bag.size() > 1 and bag.back() == last:
				var j := music_rng.randi_range(0, bag.size() - 2)
				bag[bag.size() - 1] = bag[j]
				bag[j] = last
			music_bags[stem] = bag
		path = bag.pop_back()
	music_last[stem] = path
	return path


func boss_music_stem(wave: int) -> String:
	var id: String = run.get("final_boss", run["boss"]) if wave > Data.MODES["short"] else run["boss"]
	return Data.BOSSES.get(id, {}).get("music", "music_boss")


func combat_music_path(paths: Array, wave := -1) -> String:
	if paths.is_empty():
		return ""
	# Discovery puts the unnumbered fallback first, then variants in numeric order.
	var first: String = paths[0]
	var offset := 1 if paths.size() > 1 and first.get_file().get_basename() == "music" else 0
	var slot := posmod((int(run["wave"]) if wave < 0 else wave) - 1, Data.MODES["short"])
	return paths[offset + slot % (paths.size() - offset)]


# new_pick: a round start selects a track instead of resuming the last round.
func sync_music(new_pick := false) -> void:
	var desired := desired_music_stem()
	var jingle := desired in JINGLE_STEMS
	var stem := resolve_music_stem(desired)
	var paths: Array = music_catalog.get(stem, [])
	var slot := ""
	if state == "wave" and not paused:
		slot = "combat"
	elif state != "wave" and desired in FRONTEND_MUSIC_SLOTS:
		slot = desired

	# Lobby/selection bookmarks only live while navigating those screens.
	# The combat bookmark only lives until the current round ends or restarts.
	if slot not in FRONTEND_MUSIC_SLOTS:
		for front_slot in FRONTEND_MUSIC_SLOTS:
			music_resume.erase(front_slot)
	if state != "wave" or new_pick:
		music_resume.erase("combat")
	if slot != music_slot and music_player.playing:
		if (slot in FRONTEND_MUSIC_SLOTS and music_slot in FRONTEND_MUSIC_SLOTS) \
				or (state == "wave" and paused and music_slot == "combat"):
			music_resume[music_slot] = {"path": music_path, "position": music_player.get_playback_position()}
	music_slot = slot
	if stem == music_stem and not new_pick and (stem.is_empty() or music_path in paths):
		return
	music_stem = stem
	var saved: Dictionary = music_resume.get(slot, {})
	var saved_path: String = saved.get("path", "")
	if saved_path in paths:
		var resumed_stream := load_music(saved_path, true)
		if resumed_stream != null:
			play_music(saved_path, resumed_stream, false, saved["position"])
			return
	var path := combat_music_path(paths) if stem == "music" else draw_music_path(stem, paths, jingle)
	if path.is_empty():
		play_music("", null, jingle)
		return
	if path == music_path and music_player.stream != null:
		return
	var stream := load_music(path, not jingle)
	play_music(path if stream != null else "", stream, jingle)


# Move the outgoing track to the fade player; jingles enter at full volume.
func play_music(path: String, stream: AudioStream, jingle := false, resume_at := -1.0) -> void:
	if music_tween != null:
		music_tween.kill()
	music_fade_player.stop()
	music_fade_player.stream = null
	var fade := (stream != null or jingle) and music_player.playing and is_inside_tree()
	if fade:
		music_fade_player.stream = music_player.stream
		music_fade_player.volume_db = music_player.volume_db
		music_fade_player.play(music_player.get_playback_position())
	music_player.stop()
	music_path = path
	music_player.stream = stream
	var fade_in := not jingle and (fade or resume_at >= 0.0)
	music_player.volume_db = -40.0 if fade_in else MUSIC_VOLUME_DB
	if stream != null:
		music_plays += 1
		music_player.play(maxf(0.0, resume_at))
	if fade or fade_in:
		music_tween = create_tween().set_parallel(true).set_ignore_time_scale(true)
		if fade_in:
			music_tween.tween_property(music_player, "volume_db", MUSIC_VOLUME_DB, MUSIC_FADE_TIME)
		if fade:
			music_tween.tween_property(music_fade_player, "volume_db", -60.0, 0.2 if jingle else MUSIC_FADE_TIME)
			music_tween.chain().tween_callback(finish_music_fade)


func finish_music_fade() -> void:
	music_fade_player.stop()
	music_fade_player.stream = null


func load_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(settings_path)
	var resolution: Variant = cfg.get_value("display", "resolution", DEFAULT_RESOLUTION)
	if not (resolution is int and resolution >= 0 and resolution < WINDOW_RESOLUTIONS.size()):
		resolution = DEFAULT_RESOLUTION
	var view: Variant = cfg.get_value("display", "view", VIEW_MODES[0])
	if not (view is String and view in VIEW_MODES):
		view = VIEW_MODES[0]
	var danger: Variant = cfg.get_value("gameplay", "danger", 0)
	if not (danger is int and danger >= 0 and danger < Data.DANGER.size()):
		danger = 0
	var aim_mode: Variant = cfg.get_value("gameplay", "aim_mode", AIM_MODES[0])
	if not (aim_mode is String and aim_mode in AIM_MODES):
		aim_mode = AIM_MODES[0]
	settings = {
		"aim_mode": aim_mode,
		"danger": danger,
		"resolution": resolution,
		"view": view,
		"fullscreen": cfg.get_value("display", "fullscreen", false) == true,
	}
	for bus in AUDIO_BUSES:
		var value: Variant = cfg.get_value("audio", bus.to_lower(), 100)
		settings[bus] = int(clampf(value, 0, 100)) if (value is int or value is float) and is_finite(value) else 100
		apply_volume(bus)
	for key in PERFORMANCE_DEFAULTS:
		var fallback: Variant = PERFORMANCE_DEFAULTS[key]
		var value: Variant = cfg.get_value("performance", key, fallback) if key not in ["vsync", "effects_quality"] else fallback
		var valid := typeof(value) == typeof(fallback)
		if key == "fps_limit":
			valid = valid and value in FPS_LIMITS
		settings[key] = value if valid else fallback
	apply_fullscreen()
	apply_quality()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	for bus in AUDIO_BUSES:
		cfg.set_value("audio", bus.to_lower(), settings[bus])
	for key in PERFORMANCE_DEFAULTS:
		cfg.set_value("performance", key, settings[key])
	cfg.set_value("display", "fullscreen", settings["fullscreen"])
	cfg.set_value("display", "resolution", settings["resolution"])
	cfg.set_value("display", "view", settings["view"])
	cfg.set_value("gameplay", "danger", settings["danger"])
	cfg.set_value("gameplay", "aim_mode", settings["aim_mode"])
	var result := cfg.save(settings_path)
	if result != OK:
		push_warning("No se pudieron guardar las opciones: " + error_string(result))


func apply_volume(bus: String) -> void:
	var index := AudioServer.get_bus_index(bus)
	var percent: int = settings[bus]
	AudioServer.set_bus_mute(index, percent == 0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxi(1, percent) / 100.0))


func vsync_mode() -> DisplayServer.VSyncMode:
	return DisplayServer.VSYNC_ENABLED if settings["vsync"] else DisplayServer.VSYNC_DISABLED


func effective_effects() -> Dictionary:
	return Data.EFFECTS_QUALITY[settings["effects_quality"]]


func create_fps_counter() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	fps_counter = Label.new()
	fps_counter.name = "FpsCounter"
	fps_counter.theme = ui_theme
	fps_counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fps_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fps_counter.add_theme_font_size_override("font_size", 20)
	fps_counter.add_theme_color_override("font_color", MARKET_CREAM)
	fps_counter.add_theme_color_override("font_outline_color", Color("101917"))
	fps_counter.add_theme_constant_override("outline_size", 5)
	layer.add_child(fps_counter)
	fps_counter.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	fps_counter.offset_left = -132
	fps_counter.offset_right = -12
	fps_counter.offset_top = -40
	fps_counter.offset_bottom = -9


func update_fps_counter() -> void:
	fps_counter.text = "%d FPS" % Engine.get_frames_per_second()


func apply_quality() -> void:
	Engine.max_fps = settings["fps_limit"]
	fps_counter.visible = settings["show_fps"]
	if fps_counter.visible:
		update_fps_counter()
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(vsync_mode())
	if run.has("particles"):
		var particles: Array = run["particles"]
		if particles.size() > effective_effects()["particles"]:
			particles.resize(effective_effects()["particles"])
	queue_redraw()


func set_quality(value: Variant, key: String) -> void:
	settings[key] = value
	apply_quality()
	save_settings()


func apply_fullscreen() -> void:
	if DisplayServer.get_name() != "headless":
		var mode := Window.MODE_FULLSCREEN if settings["fullscreen"] else Window.MODE_WINDOWED
		if get_window().mode != mode:
			get_window().mode = mode
		if mode == Window.MODE_WINDOWED:
			apply_window_resolution()


func apply_window_resolution() -> void:
	if DisplayServer.get_name() == "headless" or settings["fullscreen"]:
		return
	var window := get_window()
	var usable := DisplayServer.screen_get_usable_rect(window.current_screen)
	var size: Vector2i = WINDOW_RESOLUTIONS[settings["resolution"]]
	# A preset larger than the usable screen shrinks to fit, keeping its 16:9 shape.
	var fit := minf(1.0, minf(float(usable.size.x) / size.x, float(usable.size.y) / size.y))
	window.size = Vector2i(floori(size.x * fit), floori(size.y * fit))
	window.position = usable.position + (usable.size - window.size) / 2


func set_resolution(index: int) -> void:
	if settings["fullscreen"] or index < 0 or index >= WINDOW_RESOLUTIONS.size():
		return
	settings["resolution"] = index
	apply_window_resolution()
	save_settings()


func set_view_mode(index: int) -> void:
	if index < 0 or index >= VIEW_MODES.size():
		return
	settings["view"] = VIEW_MODES[index]
	save_settings()
	queue_redraw()


func set_fullscreen(value: bool) -> void:
	settings["fullscreen"] = value
	apply_fullscreen()
	save_settings()
	var toggle := ui.find_child("Fullscreen", true, false) as CheckButton
	if toggle != null:
		toggle.set_pressed_no_signal(value)
		toggle.text = "SÍ" if value else "NO"
	var selector := ui.find_child("Resolution", true, false) as OptionButton
	if selector != null:
		selector.disabled = value


func combat_sfx_adjustment(weapon_count: int, name: String, attacks_per_second: float) -> float:
	var priority: int = COMBAT_SFX_PRIORITY.get(name, 0)
	if priority == 0:
		return 0.0
	var limit := 2.0 if priority >= PRIORITY_RESERVE_MIN else 6.0
	var reduction := minf(limit, 10.0 * log(clampi(weapon_count, 1, Data.MAX_WEAPONS)) / log(10.0))
	if priority == 2 or priority == 3: # normal/heavy attack, not contact or detonation
		reduction += 5.0 if attacks_per_second > 7.0 else (3.0 if attacks_per_second > 4.0 else 0.0)
	return -reduction


func request_combat_sfx(name: String, attacks_per_second := 0.0) -> void:
	var adjustment := combat_sfx_adjustment(run.get("weapons", []).size(), name, attacks_per_second)
	# If several weapons request the same cue, use the least attenuated attack.
	combat_sfx_frame[name] = maxf(adjustment, combat_sfx_frame.get(name, -INF))


func flush_combat_sfx(now := -1) -> void:
	if combat_sfx_frame.is_empty():
		return
	if now < 0:
		now = Time.get_ticks_msec()
	var cues := combat_sfx_frame.keys()
	cues.sort_custom(func(a, b): return COMBAT_SFX_PRIORITY[a] > COMBAT_SFX_PRIORITY[b])
	for name in cues:
		play_sfx(name, now, combat_sfx_frame[name])
	combat_sfx_frame.clear()


func combat_sfx_family(name: String) -> String:
	if name == "impact_crit":
		return "hit"
	return "throw_light" if name == "spit" else name


func combat_sfx_voice(name: String, priority: int) -> AudioStreamPlayer:
	var family := combat_sfx_family(name)
	var family_limit := 1 if name in SINGLE_VOICE_SFX else 2
	var family_count := 0
	var free: AudioStreamPlayer
	var free_reserved: AudioStreamPlayer
	var weakest: AudioStreamPlayer
	var weakest_priority := priority
	var weakest_family: AudioStreamPlayer
	var weakest_family_priority := priority
	for index in range(NON_COMBAT_VOICES, SFX_VOICES):
		var voice: AudioStreamPlayer = sfx_pool[index]
		var reserved := index >= ORDINARY_COMBAT_END
		var eligible := not reserved or priority >= PRIORITY_RESERVE_MIN
		if not voice.playing:
			if eligible and reserved and free_reserved == null:
				free_reserved = voice
			elif not reserved and free == null:
				free = voice
			continue
		var playing_name: String = voice.get_meta(&"sfx_cue", "")
		var same_family := combat_sfx_family(playing_name) == family
		if same_family:
			family_count += 1
		if not eligible:
			continue
		var playing_priority: int = COMBAT_SFX_PRIORITY.get(playing_name, 0)
		if playing_priority < weakest_priority:
			weakest = voice
			weakest_priority = playing_priority
		if same_family and playing_priority < weakest_family_priority:
			weakest_family = voice
			weakest_family_priority = playing_priority
	if family_count >= family_limit:
		return weakest_family
	# Priority cues prefer the reserve, leaving ordinary voices available to attacks.
	if free_reserved != null:
		return free_reserved
	return free if free != null else weakest


func play_sfx(name: String, now := -1, adjustment := 0.0) -> void:
	if not sfx.has(name):
		return
	if now < 0:
		now = Time.get_ticks_msec()
	if now - sfx_last_ms.get(name, -100000) < SFX_MIN_GAP_MS.get(name, 0):
		return
	var priority: int = COMBAT_SFX_PRIORITY.get(name, 0)
	var pl: AudioStreamPlayer
	if priority > 0:
		pl = combat_sfx_voice(name, priority)
	else:
		for i in NON_COMBAT_VOICES:
			if not sfx_pool[i].playing:
				pl = sfx_pool[i]
				break
	if pl == null:
		return
	if pl.playing:
		# Godot fades the stopped playback in the audio mixer; don't defer this frame's cue.
		pl.stop()
	sfx_last_ms[name] = now
	sfx_counts[name] = sfx_counts.get(name, 0) + 1
	pl.set_meta(&"sfx_cue", name)
	pl.stream = sfx[name]
	pl.pitch_scale = sfx_rng.randf_range(0.94, 1.06) if name in SFX_PITCH_VARIATION else 1.0
	pl.volume_db = SFX_BASE_DB + SFX_OFFSET_DB.get(name, 0.0) + adjustment
	pl.play()


# ------------------------------------------------------------------ run setup
# Prefer less-seen bosses; use the global RNG for ties unless a test injects one.
func pick_bosses(count: int, rng: RandomNumberGenerator = null) -> Array[String]:
	var faced: Dictionary = stats.snapshot()["bosses_faced"]
	var chosen: Array[String] = []
	var pool: Array = []
	for i in count:
		if pool.is_empty():
			pool = Data.BOSSES.keys()
		var least_faced: int = faced[pool[0]]
		var tied: Array[String] = []
		for candidate: String in pool:
			var times: int = faced[candidate]
			if times < least_faced:
				least_faced = times
				tied.clear()
			if times == least_faced:
				tied.append(candidate)
		var id: String = tied.pick_random() if rng == null else tied[rng.randi_range(0, tied.size() - 1)]
		chosen.append(id)
		pool.erase(id)
	return chosen


func set_mode(mode: String) -> bool:
	if not Data.MODES.has(mode):
		return false
	rounds_total = Data.MODES[mode]
	return true


func active_rounds_total() -> int:
	return run.get("rounds_total", rounds_total)


func current_boss_id() -> String:
	return run.get("final_boss", run.get("boss", "")) if run["wave"] > Data.MODES["short"] else run.get("boss", "")


func new_run(char_id: String, weapon_id := "", danger := 0) -> void:
	Engine.time_scale = 1.0
	prepared_music.clear()
	won = false
	var ch: Dictionary = Data.CHARACTERS[0]
	for c in Data.CHARACTERS:
		if c["id"] == char_id:
			ch = c
	stats_tab = 0
	var b := {}
	for key in Data.STATS:
		b[key] = 0.0
	for k in ch["stats"]:
		b[k] += ch["stats"][k]
	var starter: String = weapon_id if weapon_id in ch["weapons"] else ch["weapon"]
	var bosses := pick_bosses(1 if rounds_total == Data.MODES["short"] else 2)
	run = {
		"boss": bosses[0], "final_boss": bosses.back(), "rounds_total": rounds_total, "survived_s": 0.0,
		"ch": ch, "starter": starter, "danger": clampi(danger, 0, Data.DANGER.size() - 1), "wave": 0, "time_left": 0.0, "spawn_t": 0.0, "bonus": b,
		"level": 1, "xp": 0.0, "pending_upgrades": [], "upgrades": [], "upgrade_offers": [], "upgrade_total": 0, "coins": Data.START_COINS, "coin_reserve": 0, "score": 0, "kills": 0,
		"harvest_growth": 0, "harvest_paid": 0, "coins_earned": 0,
		"p": {"pos": Data.ARENA_RECT.get_center(), "hp": float(Data.BASE_HP) + b["hp"], "inv": 0.0, "face": 1.0, "moving": false},
		"weapons": [weapon_slot(starter, 1, price_of(Data.WEAPONS[starter]["price"], 1))],
		"enemies": [], "props": [], "bullets": [], "enemy_bullets": [], "shockwaves": [], "drops": [], "fx": [], "floaters": [],
		"particles": [], "shake": 0.0, "aim": 0.0, "visual_t": 0.0,
		"hitstop_ready_at": 0.0,
		"offers": [], "items": {}, "item_perks": {}, "coin_carry": 0.0, "rerolls": 0, "msg": "",
	}
	recompute_weapon_classes()
	start_wave()


func set_run_boss(id: String) -> bool:
	if run.is_empty() or run["wave"] >= Data.MODES["short"] or not Data.BOSSES.has(id):
		return false
	if active_rounds_total() > Data.MODES["short"] and id == run["final_boss"]:
		run["final_boss"] = run["boss"]
	run["boss"] = id
	return true


func max_hp(delta := 0.0) -> float:
	return maxf(10.0, Data.BASE_HP + run["bonus"]["hp"] + delta) + int(run["level"]) - 1


func start_wave() -> void:
	run["wave"] += 1
	stats.add("rounds_played")
	var total := active_rounds_total()
	var boss_round := Data.wave_untimed(run["wave"], total)
	run["hitstop"] = 0.0
	state = "wave"
	paused = false
	options_from_pause = false
	banner_layer.show()
	run["time_left"] = INF if boss_round else Data.wave_time(run["wave"])
	run["spawn_t"] = Data.SPAWN_START
	var rules: Dictionary = Data.DANGER[run["danger"]]
	var params := Data.spawn_params(run["wave"], total, run["danger"])
	run["spawn_params"] = params
	run["spawn_count"] = 0
	run["spawn_clock"] = 0.0
	run["spawn_warnings"] = []
	run["spawn_carry"] = 0.0
	run["spawn_slots"] = 0
	run["swarm_pending"] = false
	run["pressure_cursor"] = 0
	run["horde_pending"] = params["horde"] > 0
	run["enemies"] = []
	run["bullets"] = []
	run["enemy_bullets"] = []
	run["shockwaves"] = []
	run["fx"] = []
	run["particles"].clear()
	run["shake"] = 0.0
	for slot in run["weapons"]:
		slot["swing"] = 0.0
		slot["recoil"] = 0.0
		slot["muzzle"] = 0.0
	run["p"]["hp"] = minf(max_hp(), run["p"]["hp"])
	if boss_round:
		var boss_id := current_boss_id()
		if run["wave"] <= total:
			stats.record_boss_faced(boss_id)
			save_lifetime_stats()
		spawn_enemy("boss", boss_id, Vector2.INF, true)
		for type in ["runner", "runner", "runner", "zombie", "zombie", "bloater"]:
			spawn_enemy(type, "", Vector2.INF, true)
		if run["wave"] < total:
			for i in int(rules.get("mid_boss_escorts", 0)):
				spawn_enemy("runner" if i % 2 == 0 else "zombie", "", Vector2.INF, true)
		play_sfx("boss")
	else:
		play_sfx("wave_start")
	spawn_props()
	clear_ui()
	choose_ground()
	sync_music(true)
	prepared_music.clear()
	boss_banner_pending = boss_round
	show_banner("RONDA %d" % run["wave"])


# ------------------------------------------------------------------ loot props
const PROP_WARNING_TIME := 1.0
const PROP_STAGGER_TIME := 1.5
const PROP_REVEAL_TIME := 0.25


func prop_count(wave: int, mult: float) -> int:
	if Data.wave_untimed(wave, active_rounds_total()) or mult == 0.0:
		return 0
	return maxi(1, roundi((2 + floori(wave / 3.0)) * mult))


func spawn_props() -> void:
	run["props"].clear()
	var pending: Array = []
	run["prop_warnings"] = pending
	var count := prop_count(run["wave"], Data.DANGER[run["danger"]]["prop_mult"])
	if count == 0:
		return
	var bounds := Data.ARENA_RECT.grow(-120.0)
	var weights := PackedFloat32Array()
	var kinds := Data.PROPS.keys()
	for kind in kinds:
		weights.append(Data.PROPS[kind]["weight"])
	for i in count:
		var kind: String = kinds[prop_rng.rand_weighted(weights)]
		var t: Dictionary = Data.PROPS[kind]
		for attempt in 32:
			var pos := Vector2(prop_rng.randf_range(bounds.position.x, bounds.end.x), prop_rng.randf_range(bounds.position.y, bounds.end.y))
			if pos.distance_to(bounds.get_center()) < 350.0:
				continue
			if pending.any(func(w): return pos.distance_to(w["pos"]) < 250.0):
				continue
			if run["spawn_warnings"].any(func(w): return pos.distance_to(w["enemy"]["pos"]) <= t["size"] + 25.0):
				continue
			# Negative IDs share projectile hit tracking without touching enemy IDs.
			pending.append({"type": kind, "t": t, "id": -1 - i, "pos": pos})
			break

	# Fork the prop stream so timing never changes subsequent prop placement.
	var timing_rng := RandomNumberGenerator.new()
	timing_rng.state = prop_rng.state
	var slot := PROP_STAGGER_TIME / count
	for i in pending.size():
		var delay := (i + timing_rng.randf_range(0.0, 0.8)) * slot if i > 0 else 0.0
		pending[i]["start"] = run["spawn_clock"] + delay


func activate_prop_warnings(clock: float) -> void:
	var pending: Array = run["prop_warnings"]
	while not pending.is_empty():
		var warning: Dictionary = pending[0]
		var due: float = warning["start"] + PROP_WARNING_TIME
		if clock + 0.000001 < due:
			break
		pending.pop_front()
		run["props"].append({"type": warning["type"], "t": warning["t"], "id": warning["id"],
			"pos": warning["pos"], "hp": warning["t"]["hp"], "flash": 0.0, "revealed": due})


func damage_prop(p: Dictionary, dmg: float, crit := false, contact := Vector2.INF,
		absorb_hit := false, impact_scale := 1.0) -> void:
	if p["hp"] <= 0.0:
		return
	p["hp"] -= dmg
	p["flash"] = 0.12
	var pos: Vector2 = p["pos"]
	var t: Dictionary = p["t"]
	if crit or not absorb_hit:
		request_combat_sfx("impact_crit" if crit else "hit")
	emit_hit_sparks(pos, p["id"])
	emit_impact_sprite(pos if contact == Vector2.INF else contact, crit, impact_scale)
	add_floater(pos - Vector2(0, t["size"]), str(roundi(dmg)) + ("!" if crit else ""), "crit" if crit else "damage")
	if p["hp"] > 0.0:
		return
	run["props"].erase(p)
	add_combat_fx({"kind": "puff", "pos": pos, "r": t["size"], "life": 0.3, "max": 0.3, "color": Color("e5aa6c")})
	var loot: Array[Dictionary] = []
	# Attach the old XP parcels to coin drops without changing either total.
	for i in maxi(t["coins"], t["gems"]):
		loot.append({"v": t["coin"] if i < t["coins"] else 0,
			"xp": t["xp"] if i < t["gems"] else 0})
	var chance: float = t["tamal"] * Data.DANGER[run["danger"]]["heal_mult"]
	if chance > 0.0 and tamal_count() < Data.TAMAL_CAP and tamal_rng.randf() < chance:
		loot.append({"tamal": true})
	for i in loot.size():
		add_drop(pos + Vector2.from_angle(TAU * i / loot.size()) * 38.0, loot[i])


# ------------------------------------------------------------------ enemies
# The live wave queues a telegraph; immediate placement is available for combat fixtures.
func spawn_enemy(type: String, boss_id := "", spawn_at := Vector2.INF, warn := false, scheduled := false) -> void:
	if enemy_spawn_room() == 0:
		return
	if type != "boss":
		var limit: int = Data.ENEMIES[type].get("max_alive", 0)
		if limit > 0 and count_live_enemies(func(e): return e["type"] == type) >= limit:
			type = "zombie"
	var bounds := Data.ARENA_RECT.grow(-Data.ARENA_SPAWN_INSET)
	var player: Vector2 = run["p"]["pos"]
	var pos := spawn_at
	if pos != Vector2.INF:
		pos = pos.clamp(bounds.position, bounds.end)
	elif type == "boss":
		pos = Vector2(bounds.get_center().x, bounds.position.y + 60.0)
		if pos.distance_to(player) < Data.ARENA_SPAWN_MIN:
			pos.x += -520.0 if player.x >= pos.x else 520.0
	else:
		# Leave clearance for the full group so companions obey the same spawn limits.
		var offset: float = Data.ENEMIES["swarm"]["group_offset"] if type == "swarm" else 0.0
		pos = pick_spawn_position(bounds.grow(-offset), player, Data.ARENA_SPAWN_MIN + offset, Data.ARENA_SPAWN_MAX - offset)
	var leader := spawn_one_enemy(type, boss_id, pos, warn, -1, scheduled)
	if leader["type"] == "swarm":
		var offset: float = leader["t"]["group_offset"]
		for i in mini(leader["t"]["group_size"] - 1, enemy_spawn_room()):
			var companion := pos + Vector2.from_angle(randf() * TAU) * offset
			spawn_one_enemy("swarm", "", companion.clamp(bounds.position, bounds.end), warn, -1, scheduled)


func pick_spawn_position(bounds: Rect2, player: Vector2, minimum: float, maximum: float) -> Vector2:
	for i in 64:
		var at := Vector2(randf_range(bounds.position.x, bounds.end.x), randf_range(bounds.position.y, bounds.end.y))
		var distance := at.distance_to(player)
		if distance >= minimum and distance <= maximum:
			return at
	var farthest := bounds.position
	for corner: Vector2 in [bounds.end, Vector2(bounds.position.x, bounds.end.y), Vector2(bounds.end.x, bounds.position.y)]:
		if corner.distance_squared_to(player) > farthest.distance_squared_to(player):
			farthest = corner
	# If rejection sampling missed a thin valid band, find it along this segment.
	var nearest := player.clamp(bounds.position, bounds.end)
	if farthest.distance_to(player) > maximum and nearest.distance_to(player) <= maximum:
		for i in 24:
			var mid := nearest.lerp(farthest, 0.5)
			if mid.distance_to(player) > maximum:
				farthest = mid
			else:
				nearest = mid
		if nearest.distance_to(player) >= minimum:
			return nearest
	return farthest


func spawn_one_enemy(type: String, boss_id: String, pos: Vector2, warn: bool, owner_id := -1, scheduled := false) -> Dictionary:
	var rules: Dictionary = Data.DANGER[run["danger"]]
	var params: Dictionary = run["spawn_params"]
	var soft := Data.BOSS_ROUND_SOFT_CAP if Data.wave_untimed(run["wave"], active_rounds_total()) else Data.TIMED_ROUND_SOFT_CAP
	var pressure := scheduled and enemy_reservations() >= soft
	var elite := false
	# Personal summons are regular swarm; they do not advance the scheduled elite cadence.
	if type != "boss" and owner_id == -1:
		run["spawn_count"] += 1
		var first_wave: int = rules.get("elite_first_wave", Data.ELITE["first_wave"])
		var every: int = rules.get("elite_every", Data.ELITE["every"])
		elite = not pressure and rules["elites"] and run["wave"] >= first_wave and run["spawn_count"] % every == 0
	if elite:
		type = "zombie"
	var t: Dictionary = Data.ENEMIES[type] if type != "boss" else (
		Data.LEGACY_BOSS if boss_id.is_empty() else Data.BOSSES[boss_id])
	if elite:
		t = t.duplicate()
		t["size"] *= Data.ELITE["size"]
		t["coin"] *= Data.ELITE["coins"]
		t["xp"] *= Data.ELITE["xp"]
	var hp: float
	if type != "boss":
		hp = Data.enemy_round_health(t, params["hp"], params["late"]) * rules["hp"]
		if scheduled:
			hp *= params["escort_hp"]
		if params["speed"] != 1.0:
			if not elite:
				t = t.duplicate()
			for key in ["speed", "dash_speed", "wander_speed"]:
				if t.has(key):
					t[key] *= params["speed"]
	elif boss_id.is_empty():
		hp = t["hp"] * rules["hp"]
	else:
		hp = Data.boss_health(boss_id, run["wave"], active_rounds_total(), run["danger"])
	var damage: float = t["dmg"] * (params["boss_damage"] if type == "boss" else params["damage"])
	if pressure:
		hp *= Data.PRESSURE_ELITE_HP
		damage *= Data.PRESSURE_ELITE_DAMAGE
	if elite:
		hp *= Data.ELITE["hp"]
		damage *= Data.ELITE["damage"]
	var enemy := {"id": next_id, "type": type, "t": t, "pos": pos, "hp": hp, "max_hp": hp,
		"elite": elite or pressure, "dmg": damage,
		"kb": Vector2.ZERO, "ph": randf() * TAU, "flash": 0.0, "squash": 0.0}
	if not boss_id.is_empty():
		enemy["boss_id"] = boss_id
		enemy["ai"] = {"phase": "idle", "move": "", "elapsed": 0.0, "index": 0, "clock": 0.0, "rush_left": 0,
			"summon_at": t.get("summon_period", INF)}
	if owner_id != -1:
		enemy["owner_id"] = owner_id
	if warn:
		run["spawn_warnings"].append({"enemy": enemy, "due": run["spawn_clock"] + Data.ARENA_SPAWN_WARNING})
	else:
		run["enemies"].append(enemy)
	next_id += 1
	return enemy


func activate_spawn_warnings() -> void:
	var pending: Array = run["spawn_warnings"]
	while not pending.is_empty() and pending[0]["due"] <= run["spawn_clock"] + 0.000001:
		run["enemies"].append(pending.pop_front()["enemy"])


func count_live_enemies(matches: Callable) -> int:
	var count := 0
	for e in run["enemies"]:
		if e["hp"] > 0.0 and matches.call(e):
			count += 1
	for w in run["spawn_warnings"]:
		if matches.call(w["enemy"]):
			count += 1
	return count


func enemy_reservations() -> int:
	return run["enemies"].size() + run["spawn_warnings"].size()


func enemy_spawn_room() -> int:
	return maxi(0, Data.ENEMY_HARD_CAP - enemy_reservations())


func reinforce_enemy(type: String) -> void:
	# Rotate through reservations, preferring the scheduled species. Never upgrade a boss.
	var count := enemy_reservations()
	var live: Array = run["enemies"]
	var pending: Array = run["spawn_warnings"]
	var candidate: Dictionary = {}
	var chosen := 0
	for offset in count:
		var index: int = (run["pressure_cursor"] + offset) % count
		var e: Dictionary = live[index] if index < live.size() else pending[index - live.size()]["enemy"]
		if e["type"] == "boss" or e["hp"] <= 0.0:
			continue
		if candidate.is_empty() or e["type"] == type:
			candidate = e
			chosen = index
		if e["type"] == type:
			break
	if candidate.is_empty():
		return
	run["pressure_cursor"] = chosen + 1
	if not candidate.get("reinforced", false):
		var extra: float = candidate["max_hp"] * (Data.SATURATION_HP - 1.0)
		candidate["max_hp"] += extra
		candidate["hp"] += extra
		candidate["dmg"] *= Data.SATURATION_DAMAGE
		candidate["elite"] = true
		candidate["reinforced"] = true
	else:
		candidate["hp"] = minf(candidate["max_hp"], candidate["hp"] + candidate["max_hp"] * Data.SATURATION_RESTORE)


func spawn_scheduled(slots: int, last_batch := false) -> void:
	run["spawn_slots"] += slots
	while run["spawn_slots"] > 0:
		var type := "swarm" if run["swarm_pending"] else pick_type()
		var room := enemy_spawn_room()
		if room == 0:
			reinforce_enemy(type)
			run["swarm_pending"] = false
			run["spawn_slots"] -= 1
			continue
		# Hold a swarm pick until its group fits, except at the hard ceiling or at wave end.
		if type == "swarm" and mini(room, run["spawn_slots"]) < Data.ENEMIES["swarm"]["group_size"]:
			if not last_batch and room >= Data.ENEMIES["swarm"]["group_size"]:
				run["swarm_pending"] = true
				return
			type = "zombie"
		run["swarm_pending"] = false
		var before: int = run["spawn_count"]
		spawn_enemy(type, "", Vector2.INF, true, true)
		run["spawn_slots"] -= run["spawn_count"] - before


func pick_type() -> String:
	var pool: Array = run["spawn_params"]["mix"]
	return pool[randi() % pool.size()]


func cache_flash_texture(texture: Texture2D) -> void:
	# Cache alpha-preserving white masks once, never during combat drawing.
	var image := texture.get_image()
	if image.is_compressed() and image.decompress() != OK:
		return
	image.clear_mipmaps()
	image.convert(Image.FORMAT_RGBA8)
	var pixels := image.get_data()
	for i in range(0, pixels.size(), 4):
		pixels[i] = 255
		pixels[i + 1] = 255
		pixels[i + 2] = 255
	var mask := Image.create_from_data(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8, pixels)
	flash_textures[texture] = ImageTexture.create_from_image(mask)


func damage_enemy(e: Dictionary, dmg: float, kb: Vector2, crit := false, contact := Vector2.INF,
		absorb_hit := false, impact_scale := 1.0) -> void:
	if e["hp"] <= 0:
		return
	stats.add("damage_dealt", minf(dmg, e["hp"]))
	e["hp"] -= dmg
	var boss: bool = e["type"] == "boss"
	if boss and e["hp"] <= 0.0 and state == "wave" and not paused:
		var simulated_time: float = run["survived_s"]
		if simulated_time >= run["hitstop_ready_at"]:
			run["hitstop"] = Data.HITSTOP_BOSS_DEATH
			run["hitstop_ready_at"] = simulated_time + Data.HITSTOP_COOLDOWN
	e["kb"] += kb * e["t"].get("kb_scale", 1.0)
	e["flash"] = HIT_FLASH_TIME
	e["squash"] = HIT_SQUASH_TIME
	emit_hit_sparks(e["pos"], e["id"])
	emit_impact_sprite(e["pos"] if contact == Vector2.INF else contact, crit, impact_scale)
	if crit:
		emit_hit_sparks(e["pos"], e["id"], 6, Color("ffcf53"), true)
	if crit:
		request_combat_sfx("impact_crit")
	elif e["hp"] <= 0.0:
		request_combat_sfx("zombie_die")
	elif not absorb_hit:
		request_combat_sfx("hit")
	add_floater(e["pos"] + Vector2(0, -e["t"]["size"]), str(roundi(dmg)) + ("!" if crit else ""), "crit" if crit else "damage")
	if e["hp"] <= 0:
		add_combat_fx({"kind": "puff", "pos": e["pos"], "r": e["t"]["size"] * 1.8, "life": 0.3, "max": 0.3})
		run["kills"] += 1
		stats.record_kill(e.get("boss_id", e["type"]))
		add_score(500 if e["type"] == "boss" else 10)
		add_drop(e["pos"], {"v": e["t"].get("coin", 0), "xp": e["t"].get("xp", 0)})
		if run["item_perks"].has("extra_coin") and roll_chance(0.20):
			add_drop(e["pos"] + Vector2(12.0, 0.0), {"v": 1, "xp": 0})
		if e["type"] != "boss" and tamal_count() < Data.TAMAL_CAP:
			var chance := effective_tamal_chance(tamal_drop_chance, run["bonus"]["luck"], run["danger"])
			if chance >= 1.0 or (chance > 0.0 and tamal_rng.randf() < chance):
				add_drop(e["pos"] + Vector2(9.0, 9.0), {"tamal": true})


func effective_tamal_chance(base: float, luck: float, danger: int) -> float:
	return clampf(base * (1.0 + 0.25 * clampf(luck, -0.25, 1.0)), 0.0, 1.0) * Data.DANGER[danger]["heal_mult"]


func add_drop(pos: Vector2, drop: Dictionary) -> void:
	var at := pos.clamp(Data.ARENA_RECT.position, Data.ARENA_RECT.end)
	var drops: Array = run["drops"]
	if not drop.has("tamal") and drops.size() >= Data.DROP_MERGE_START:
		var count := 0
		var nearest: Dictionary = {}
		var best := INF
		for existing: Dictionary in drops:
			if existing.has("tamal"):
				continue
			count += 1
			var distance := at.distance_squared_to(existing["pos"])
			if distance < best:
				best = distance
				nearest = existing
		if count >= Data.DROP_HARD_CAP or (count >= Data.DROP_MERGE_START and best <= Data.DROP_MERGE_RADIUS ** 2):
			nearest["v"] = int(nearest.get("v", 0)) + int(drop.get("v", 0))
			nearest["xp"] = nearest.get("xp", 0) + drop.get("xp", 0)
			return
	drop["pos"] = at
	drops.append(drop)


func tamal_count() -> int:
	var count := 0
	for drop in run["drops"]:
		if drop.has("tamal"):
			count += 1
	return count


func add_floater(pos: Vector2, caption: String, kind := "damage", life := 0.6) -> void:
	if kind in ["damage", "crit"]:
		life *= effective_effects()["damage_life"]
	var entries: Array = run["floaters"]
	if entries.size() >= FLOATER_CAP:
		entries.pop_front()
	entries.append({"pos": pos, "txt": caption, "life": life, "kind": kind, "levelup": kind == "levelup"})


func heal_player(amount: float) -> void:
	var p: Dictionary = run["p"]
	if p["hp"] <= 0.0:
		return
	var healed := minf(amount, max_hp() - p["hp"])
	if healed > 0.0:
		p["hp"] += healed
		add_floater(p["pos"] + Vector2(0, -40), "+%d" % maxi(1, roundi(healed)), "heal")


func roll_chance(chance: float) -> bool:
	return chance > 0.0 and (chance >= 1.0 or combat_rng.randf() < chance)


func hit_with_weapon(e: Dictionary, dmg: float, kb: Vector2, w: Dictionary, contact := Vector2.INF,
		absorb_hit := false, impact_scale := 1.0) -> void:
	if e["hp"] <= 0:
		return
	var bonus: Dictionary = run["bonus"]
	var crit := roll_chance(effective_stat("crit"))
	dmg *= 2.0 if crit else 1.0
	if e["id"] < 0:
		damage_prop(e, dmg, crit, contact, absorb_hit, impact_scale)
		return
	damage_enemy(e, dmg, kb, crit, contact, absorb_hit, impact_scale)
	if roll_chance(bonus["lifesteal"]):
		heal_player(1.0)
	if e["hp"] <= 0:
		return
	if w.has("stun"):
		e["stun_left"] = maxf(e.get("stun_left", 0.0), w["stun"])
	if w.has("slow"):
		e["slow_left"] = maxf(e.get("slow_left", 0.0), w["slow"])
	if w.has("burn"):
		if e.get("burn_left", 0.0) <= 0.0:
			e["burn_progress"] = 0.0
		e["burn_left"] = w["burn"]
		e["burn_dps"] = w["burn_dps"]


# ------------------------------------------------------------------ weapons
func weapon_damage(w: Dictionary) -> float:
	var stat := "ranged_dmg" if w["type"] == "ranged" else "melee_dmg"
	var m: float = 1.0 + run["bonus"]["dmg"] + effective_stat(stat)
	return maxf(1.0, w["dmg"] * m)


func nearest_enemy() -> Dictionary:
	return nearest_target(run["enemies"])


func nearest_target(targets: Array, reach := INF, melee := false) -> Dictionary:
	var best_e := {}
	var bd := 1e9
	for e in targets:
		if e["hp"] <= 0:
			continue
		var d: float = run["p"]["pos"].distance_to(e["pos"])
		if d < bd and d <= reach + (e["t"]["size"] if melee else 0.0):
			bd = d
			best_e = e
	if best_e.is_empty():
		return {}
	return {"e": best_e, "d": bd}


func show_manual_crosshair() -> bool:
	return state == "wave" and not paused and settings.get("aim_mode") == "manual"


func sync_mouse_mode() -> void:
	var mode := Input.MOUSE_MODE_HIDDEN if show_manual_crosshair() else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != mode:
		Input.mouse_mode = mode


func manual_aim_angle(cursor: Vector2) -> float:
	# Canvas-local mouse coordinates already account for window/content stretch.
	var world := world_transform().affine_inverse() * cursor - shake_offset()
	return (world - run["p"]["pos"]).angle()


func fire_weapons(dt: float, cursor := Vector2.INF) -> void:
	var near := nearest_enemy()
	var pp: Vector2 = run["p"]["pos"]
	var aspd := maxf(0.1, 1.0 + effective_stat("atk_speed"))
	var idle_aim: float = PI if run["p"]["face"] < 0.0 else 0.0
	var manual: bool = settings.get("aim_mode") == "manual"
	var manual_aim := manual_aim_angle(get_local_mouse_position() if cursor == Vector2.INF else cursor) if manual else 0.0
	run["aim"] = manual_aim if manual else (idle_aim if near.is_empty() else (near["e"]["pos"] - pp).angle())
	var boss := {}
	for enemy in run["enemies"]:
		if enemy["type"] == "boss" and enemy["hp"] > 0.0:
			boss = enemy
			break
	var slots: Array = run["weapons"]
	for i in slots.size():
		var slot: Dictionary = slots[i]
		slot["t"] -= dt
		if slot["t"] > 0.0 or (near.is_empty() and run["props"].is_empty()):
			continue
		var w := Data.tier_stats(Data.WEAPONS[slot["id"]], slot.get("tier", 1))
		var melee: bool = w["type"] == "melee"
		var target := near
		var boss_in_range: bool = not melee and not boss.is_empty() and pp.distance_to(boss["pos"]) <= w["range"]
		if manual and melee:
			target = nearest_target(run["enemies"] + run["props"], w["range"], true)
		elif not manual and boss_in_range:
			target = {"e": boss, "d": pp.distance_to(boss["pos"])}
		elif target.is_empty() or target["d"] > w["range"] + (target["e"]["t"]["size"] if melee else 0.0):
			target = nearest_target(run["props"], w["range"], melee)
			# Do not retarget to scenery when a larger enemy still overlaps melee reach.
			if not target.is_empty() and melee and not near.is_empty() and not nearest_target(run["enemies"], w["range"], true).is_empty():
				continue
		if target.is_empty():
			continue
		var aim: float = manual_aim if manual else (target["e"]["pos"] - pp).angle()
		if not manual and near.is_empty():
			run["aim"] = aim
		slot["t"] = w["cd"] / aspd
		var cue: String = ATTACK_SFX[w["sfx"]]
		var rate := 1.0 / float(slot["t"])
		if melee:
			if w["anim"] != "swing":
				request_combat_sfx(cue, rate)
			var half := deg_to_rad(w["arc"] / 2.0)
			var contact := false
			for e in run["enemies"] + run["props"]:
				if e["hp"] <= 0:
					continue
				var d: float = pp.distance_to(e["pos"])
				if d > w["range"] + e["t"]["size"]:
					continue
				var ang: float = (e["pos"] - pp).angle()
				if half < PI and (manual or d > e["t"]["size"] + 15.0) and absf(angle_difference(aim, ang)) > half:
					continue
				var impact_scale := 1.18 if not contact and w["sfx"] == "G" else 1.0
				hit_with_weapon(e, weapon_damage(w), Vector2.from_angle(ang) * w["kb"], w, Vector2.INF, false, impact_scale)
				contact = true
			if contact and w["anim"] == "swing":
				request_combat_sfx(cue, rate)
				if DisplayServer.get_name() != "headless":
					run["shake"] = maxf(run["shake"], SHAKE_TIME * 0.45)
			slot["aim"] = aim
			slot["swing"] = THRUST_TIME if w["anim"] == "thrust" else SWING_TIME
		else:
			request_combat_sfx(cue, rate)
			slot["aim"] = aim
			slot["recoil"] = RECOIL_TIME
			slot["muzzle"] = MUZZLE_TIME
			var offset := weapon_slot_offset(i, slots.size()) + Vector2.from_angle(aim) * (MUZZLE_DISTANCE - RECOIL_DISTANCE)
			for pellet in w["pellets"]:
				var a: float = aim + deg_to_rad(randf_range(-w["spread"], w["spread"]))
				var direction := Vector2.from_angle(a)
				var toward_boss: bool = boss_in_range and w["explode"] == 0.0
				if toward_boss and manual:
					var closest := Geometry2D.get_closest_point_to_segment(boss["pos"], pp, pp + direction * float(w["range"]))
					toward_boss = closest.distance_to(boss["pos"]) <= boss["t"]["size"] + 6.0
				run["bullets"].append({"pos": pp, "vel": direction * w["speed"], "dmg": weapon_damage(w),
					"pierce": w["pierce"], "explode": w["explode"], "left": w["range"], "age": 0.0, "visual_offset": offset, "color": projectile_color(w),
					"weapon": w, "returning": false, "hit": [], "boss_shot": toward_boss})


func explode_at(b: Dictionary, indexed_targets: Array = []) -> void:
	request_combat_sfx("explosion")
	var w: Dictionary = b["weapon"]
	if DisplayServer.get_name() != "headless":
		run["shake"] = SHAKE_TIME
	var hit := false
	var targets: Array = run["enemies"] + run["props"] if indexed_targets.is_empty() else indexed_targets
	var candidates: Array = range(targets.size()) if indexed_targets.is_empty() else combat_grid.query(b["pos"], b["explode"], explosion_candidates)
	for index in candidates:
		var e: Dictionary = targets[index]
		if e["hp"] > 0 and b["pos"].distance_to(e["pos"]) <= b["explode"] + e["t"]["size"]:
			hit_with_weapon(e, b["dmg"], Vector2.ZERO, w, Vector2.INF, true)
			hit = hit or e["id"] > 0
	if hit and w.has("heal_on_hit"):
		heal_player(w["heal_on_hit"])
	add_combat_fx({"kind": "boom", "pos": b["pos"], "r": b["explode"], "life": 0.22, "max": 0.22,
		"color": projectile_color(w), "dark": true})


func update_bullets(dt: float) -> void:
	# Preserve the existing combat envelope relative to the arena, not the viewport.
	if run["bullets"].is_empty():
		return
	var bounds := Data.ARENA_RECT.grow(Data.ARENA_PROJECTILE_MARGIN)
	var targets: Array = run["enemies"] + run["props"]
	# Building the index only pays off for multiple queries in a crowd.
	var use_grid: bool = targets.size() >= 64 and run["bullets"].size() >= 4
	if use_grid:
		combat_grid.rebuild(targets)
	var all_indices := range(targets.size())
	for i in range(run["bullets"].size() - 1, -1, -1):
		var b: Dictionary = run["bullets"][i]
		b["age"] += dt
		var dead := false
		var caught := false
		var w: Dictionary = b["weapon"]
		var returns: bool = w.get("returns", false)
		if b["returning"]:
			var to_player: Vector2 = run["p"]["pos"] - b["pos"]
			b["vel"] = to_player.normalized() * w["speed"]
			caught = to_player.length() <= w["speed"] * dt
			b["pos"] += to_player if caught else b["vel"] * dt
		else:
			b["pos"] += b["vel"] * dt
			b["left"] -= b["vel"].length() * dt
		var p: Vector2 = b["pos"]
		var boss_shot: bool = b.get("boss_shot", false) and not b["returning"]
		var turn := false
		if not b["returning"] and (b["left"] <= 0 or p != p.clamp(bounds.position, bounds.end)):
			turn = returns
			dead = not returns
		# Boss-directed shots use their original swept collision, not the point query.
		if dead and not boss_shot:
			run["bullets"].remove_at(i)
			continue
		var candidates: Array = combat_grid.query(p, 6.0, projectile_candidates) if use_grid and not boss_shot else all_indices
		for index in candidates:
			var e: Dictionary = targets[index]
			var boss_contact: bool = boss_shot and e["type"] == "boss"
			if dead and not boss_contact:
				if boss_shot:
					continue
				break
			# Keep scenery collision and return-flight behavior unchanged.
			if boss_shot and not boss_contact and e["id"] > 0:
				continue
			var contact := p
			if boss_contact:
				var previous: Vector2 = p - b["vel"] * dt
				var end: Vector2 = p + b["vel"].normalized() * minf(0.0, b["left"])
				contact = Geometry2D.get_closest_point_to_segment(e["pos"], previous, end)
			if e["hp"] <= 0 or contact.distance_to(e["pos"]) > e["t"]["size"] + 6.0 or b["hit"].has(e["id"]):
				continue
			b["hit"].append(e["id"])
			if b["explode"] > 0:
				explode_at(b, targets if use_grid else [])
				dead = true
			else:
				hit_with_weapon(e, b["dmg"], b["vel"] * 0.15, w, contact)
				emit_hit_sparks(contact, e["id"], 5, Color("fff3c4"), true)
				if not returns:
					b["pierce"] -= 1
					if b["pierce"] < 0:
						dead = true
		if turn:
			b["returning"] = true
			b["hit"].clear()
		if dead or caught:
			run["bullets"].remove_at(i)


func projectile_color(w: Dictionary) -> Color:
	return Data.PROJECTILE_COLORS.get(w["id"], Data.WEAPON_FAMILY_COLORS.get(w["owner"], Color.WHEAT))


func slash_color(w: Dictionary) -> Color:
	if w.has("burn"): return Color("ff973b")
	if w.has("slow"): return Color("ffe465")
	if w.has("stun"): return Color("89d7ff")
	return projectile_color(w).lerp(Color.WHITE, 0.45)


func thrust_extension(w: Dictionary, elapsed: float) -> float:
	var extension := smoothstep(0.0, THRUST_OUT, elapsed)
	if elapsed >= THRUST_OUT:
		extension = 1.0 - smoothstep(THRUST_OUT + THRUST_HOLD, THRUST_TIME, elapsed)
	return w["range"] * 0.45 * extension


func swing_angle(w: Dictionary, progress: float) -> float:
	if w["anim"] == "spin":
		return TAU * progress
	var half := deg_to_rad(w["arc"] * 0.5)
	if progress < 0.18:
		return -half * smoothstep(0.0, 0.18, progress)
	if progress < 0.40:
		return lerpf(-half, 0.0, inverse_lerp(0.18, 0.40, progress))
	if progress < 0.68:
		return half * inverse_lerp(0.40, 0.68, progress)
	return half * (1.0 - smoothstep(0.68, 1.0, progress))


func recoil_distance(remaining: float) -> float:
	var kick := clampf(remaining / RECOIL_TIME, 0.0, 1.0)
	return RECOIL_DISTANCE * kick * kick


func enemy_hit_scale(e: Dictionary) -> float:
	var elapsed := HIT_SQUASH_TIME - float(e.get("squash", 0.0))
	var pop := smoothstep(0.0, 0.025, elapsed) * (1.0 - smoothstep(0.025, HIT_SQUASH_TIME, elapsed))
	return 1.0 + 0.15 * pop


func enemy_flash_color(e: Dictionary, base: Color) -> Color:
	return Color.WHITE if e["flash"] > 0.0 else base


func weapon_slot_offset(i: int, count: int) -> Vector2:
	var angle := TAU * float(i) / count - PI / 4.0
	return Vector2.from_angle(angle) * 48.0 + Vector2(0, sin(run["visual_t"] * 4.0 + angle) * 2.5)


func add_combat_fx(effect: Dictionary) -> void:
	var fx: Array = run["fx"]
	if fx.size() >= FX_CAP:
		fx.pop_front()
	fx.append(effect)


func emit_impact_sprite(pos: Vector2, crit: bool, scale := 1.0) -> void:
	if fx_art.has("impact"):
		add_combat_fx({"kind": "impact", "pos": pos, "life": IMPACT_TIME, "max": IMPACT_TIME,
			"angle": fx_rng.randf_range(0.0, TAU), "size": fx_rng.randf_range(25.0, 34.0) * scale * (1.5 if crit else 1.0),
			"color": Color("ffdc72") if crit else Color.WHITE})


func emit_hit_sparks(pos: Vector2, enemy_id: int, count := 4, color := HIT_GREEN, bright := false) -> void:
	var particles: Array = run["particles"]
	var phase: float = enemy_id * 2.4 + run["visual_t"] * 13.0
	for i in mini(count, effective_effects()["particles"] - particles.size()):
		var vel := Vector2.from_angle(phase + i * TAU / count) * (45.0 + i * 11.0)
		var life := IMPACT_TIME if bright else 0.15
		var tint := HIT_RED if not bright and i % 2 == 1 else color
		particles.append({"pos": pos + vel * (0.09 if bright else 0.05), "vel": vel,
			"life": life, "color": tint, "bright": bright})


func advance_combat_visuals(dt: float) -> void:
	run["visual_t"] += dt
	run["shake"] = maxf(0.0, run["shake"] - dt)
	for p in run["props"]:
		p["flash"] = maxf(0.0, p["flash"] - dt)
	for slot in run["weapons"]:
		slot["swing"] = maxf(0.0, slot.get("swing", 0.0) - dt)
		slot["recoil"] = maxf(0.0, slot.get("recoil", 0.0) - dt)
		slot["muzzle"] = maxf(0.0, slot.get("muzzle", 0.0) - dt)
	for key in ["fx", "particles"]:
		var entries: Array = run[key]
		# Stable compaction keeps draw order while avoiding repeated array shifts.
		var kept := 0
		for entry in entries:
			entry["life"] -= dt
			if entry["life"] > 0.0:
				if key == "particles":
					entry["pos"] += entry["vel"] * dt
				entries[kept] = entry
				kept += 1
		entries.resize(kept)


func shake_offset() -> Vector2:
	if not settings["screen_shake"]:
		return Vector2.ZERO
	var strength: float = run["shake"] / SHAKE_TIME
	var t: float = run["visual_t"] * 95.0
	return Vector2(sin(t), cos(t * 1.31)) * (3.0 * strength)


# ------------------------------------------------------------------ update
func _process(dt: float) -> void:
	if fps_counter.visible:
		update_fps_counter()
	advance_menu_card(dt)
	dt = minf(dt, 0.05 * Engine.time_scale)
	if not paused:
		anim_t += dt
		advance_banner(dt / Engine.time_scale)
	update(dt)
	flush_combat_sfx()
	sync_mouse_mode()
	queue_redraw()


func update(dt: float) -> void:
	if state != "wave" or paused:
		return
	var dir := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	step(dt, dir)


# Advances the simulation by dt. `dir` is the movement input (separate so tests can drive it).
# ------------------------------------------------------------------ boss combat
func hurt_player(damage: float) -> void:
	var p: Dictionary = run["p"]
	if p["inv"] > 0.0:
		return
	if combat_rng.randf() < clampf(run["bonus"]["dodge"], 0.0, 0.60):
		add_floater(p["pos"] + Vector2(0, -20), "ESQUIVA", "dodge")
		return
	var armor := effective_stat("armor")
	var multiplier := 15.0 / (15.0 + absf(armor))
	if armor < 0.0:
		multiplier = 2.0 - multiplier
	var incoming := damage * multiplier
	p["hp"] -= incoming
	p["inv"] = 0.5
	play_sfx("hurt")
	add_floater(p["pos"] + Vector2(0, -20), "-%.1f" % incoming, "hurt")


func boss_aoe(center: Vector2, radius: float, damage: float) -> void:
	if center.distance_to(run["p"]["pos"]) <= radius:
		hurt_player(damage)


func add_enemy_bullet(origin: Vector2, dir: Vector2, speed: float, damage: float, kind: String) -> void:
	if run["enemy_bullets"].size() < Data.ENEMY_BULLET_CAP:
		run["enemy_bullets"].append({"pos": origin, "vel": dir * speed, "dmg": damage, "kind": kind})


func update_enemy_bullets(dt: float) -> void:
	var bullets: Array = run["enemy_bullets"]
	var player: Vector2 = run["p"]["pos"]
	for i in range(bullets.size() - 1, -1, -1):
		var b: Dictionary = bullets[i]
		var next: Vector2 = b["pos"] + b["vel"] * dt
		if player.distance_to(Geometry2D.get_closest_point_to_segment(player, b["pos"], next)) <= 19.0:
			hurt_player(b["dmg"])
			add_acid_splash(b, Geometry2D.get_closest_point_to_segment(player, b["pos"], next))
			bullets.remove_at(i)
		elif not Data.ARENA_RECT.has_point(next):
			add_acid_splash(b, next.clamp(Data.ARENA_RECT.position, Data.ARENA_RECT.end))
			bullets.remove_at(i)
		else:
			b["pos"] = next


func add_acid_splash(b: Dictionary, at: Vector2) -> void:
	if b["kind"] == "spit":
		add_combat_fx({"kind": "acid_splash", "pos": at, "life": 0.85, "max": 0.85})


func boss_enraged(e: Dictionary) -> bool:
	return Data.boss_enraged(e["hp"], e["max_hp"])


func boss_warning(e: Dictionary, move: String) -> void:
	var ai: Dictionary = e["ai"]
	var rule: Dictionary = Data.BOSS_MOVES[move]
	var origin: Vector2 = e["pos"]
	var player: Vector2 = run["p"]["pos"]
	var bounds := Data.ARENA_RECT.grow(-20.0)
	ai["phase"] = "telegraph"
	ai["move"] = move
	ai["elapsed"] = 0.0
	ai["origin"] = origin
	ai["target"] = player
	ai["angle"] = origin.angle_to_point(player)
	if rule.has("reach"):
		ai["target"] = Data.aimed_endpoint(origin, player, rule["reach"], bounds)
	elif move == "jump":
		ai["target"] = player.clamp(bounds.position, bounds.end)


func boss_ring(e: Dictionary, count: int, angle: float, speed: float, kind: String) -> void:
	for i in count:
		var dir := Vector2.from_angle(angle + TAU * i / count)
		add_enemy_bullet(e["pos"] + dir * 30.0, dir, speed, e["dmg"] * 0.65, kind)


func boss_attack_start(e: Dictionary) -> void:
	var ai: Dictionary = e["ai"]
	var rule: Dictionary = Data.BOSS_MOVES[ai["move"]]
	ai["phase"] = "attack"
	ai["elapsed"] = 0.0
	ai["shot"] = 0
	match ai["move"]:
		"cleaver":
			boss_aoe(ai["target"], rule["radius"], e["dmg"] * 1.45)
		"summon":
			ai["summon_at"] += e["t"]["summon_period"]
			# Summons share the boss-round live-enemy cap with regular spawns.
			for i in mini(3, enemy_spawn_room()):
				spawn_enemy("zombie", "", e["pos"] + Vector2.from_angle(TAU * i / 3) * 57.0, true)
		"radial":
			boss_ring(e, 14, ai["angle"], 115.0, "note")
		"triple":
			for i in [-1, 0, 1]:
				var dir := Vector2.from_angle(ai["angle"] + 0.23 * i)
				add_enemy_bullet(e["pos"] + dir * 30.0, dir, 216.0, e["dmg"] * 0.8, "note")


func update_boss(e: Dictionary, dt: float, walking_time: float) -> void:
	var ai: Dictionary = e["ai"]
	var t: Dictionary = e["t"]
	var player: Vector2 = run["p"]["pos"]
	ai["clock"] += dt
	ai["elapsed"] += dt
	var enraged := boss_enraged(e)
	var bounds := Data.ARENA_RECT.grow(-20.0)
	var rule: Dictionary = Data.BOSS_MOVES.get(ai["move"], {})
	match ai["phase"]:
		"idle", "recover":
			var origin: Vector2 = e["pos"]
			var toward := origin.direction_to(player)
			var distance := origin.distance_to(player)
			var move_dir := toward if distance > t["size"] + 23.0 else Vector2.ZERO
			if t.has("kite"):
				move_dir = -toward if distance < t["kite"] - 19.0 else (toward if distance > t["kite"] + 19.0 else Vector2.ZERO)
				# Slide sideways if retreating directly would pin the Mariachi to a wall.
				var retreat := origin + move_dir * 35.0
				if distance < t["kite"] - 19.0 and not bounds.has_point(retreat):
					move_dir = move_dir.orthogonal()
					if not bounds.has_point(origin + move_dir * 35.0):
						move_dir = -move_dir
			e["pos"] = (origin + (move_dir * t["speed"] + e["kb"] * 0.25) * walking_time).clamp(bounds.position, bounds.end)
			var summon_in: float = ai["summon_at"] - ai["clock"]
			if summon_in <= Data.BOSS_MOVES["summon"]["warn"] + 0.00001:
				boss_warning(e, "summon")
			elif ai["elapsed"] >= (2.0 if ai["phase"] == "idle" else Data.boss_recovery(t["recover"], enraged)):
				var move: String = t["moves"][ai["index"] % t["moves"].size()]
				var plan: Dictionary = Data.BOSS_MOVES[move]
				# Leave a clear warning window for summons at 8, 16, 24… seconds.
				if summon_in > plan["warn"] + plan["duration"] + Data.BOSS_MOVES["summon"]["warn"] + dt:
					ai["index"] += 1
					ai["rush_left"] = 3 if move == "rush" else 0
					boss_warning(e, move)
		"telegraph":
			if ai["elapsed"] + 0.00001 >= rule["warn"]:
				boss_attack_start(e)
		"attack":
			match ai["move"]:
				"charge", "rush", "jump":
					var old: Vector2 = e["pos"]
					var origin: Vector2 = ai["origin"]
					e["pos"] = origin.lerp(ai["target"], minf(1.0, ai["elapsed"] / rule["duration"]))
					if ai["move"] != "jump" and player.distance_to(Geometry2D.get_closest_point_to_segment(player, old, e["pos"])) <= t["size"] + 14.0:
						hurt_player(e["dmg"] * 1.1)
				"radial":
					if enraged and ai["shot"] == 0 and ai["elapsed"] >= 0.26:
						ai["shot"] = 1
						boss_ring(e, 14, ai["angle"] + PI / 14.0, 129.0, "note")
				"spiral":
					while ai["shot"] * 0.11 < minf(ai["elapsed"], rule["duration"]):
						var dir := Vector2.from_angle(ai["angle"] + ai["shot"] * 0.44)
						add_enemy_bullet(e["pos"] + dir * 30.0, dir, 146.0, e["dmg"] * 0.65, "note")
						ai["shot"] += 1
			if ai["elapsed"] + 0.00001 >= rule["duration"]:
				if ai["move"] == "rush" and ai["rush_left"] > 1:
					ai["rush_left"] -= 1
					boss_warning(e, "rush")
					return
				if ai["move"] == "jump":
					boss_aoe(e["pos"], rule["radius"], e["dmg"] * 1.45)
					run["shockwaves"].append({"pos": e["pos"], "r": rule["radius"], "dmg": e["dmg"], "hit": false})
					if enraged:
						boss_ring(e, 8, ai["angle"] + PI / 8.0, 108.0, "star")
				ai["phase"] = "recover"
				ai["elapsed"] = 0.0
	# Warnings never do contact damage; a dash only hits on its moving segment.
	var active_landing: bool = ai["phase"] == "recover" and ai["move"] == "jump" and ai["elapsed"] <= 0.32
	if (ai["phase"] == "idle" or ai["phase"] == "recover") and not active_landing:
		boss_aoe(e["pos"], t["size"] + 14.0, e["dmg"])


func update_shockwaves(dt: float) -> void:
	for i in range(run["shockwaves"].size() - 1, -1, -1):
		var ring: Dictionary = run["shockwaves"][i]
		var old: float = ring["r"]
		ring["r"] += 205.0 * dt
		var distance: float = ring["pos"].distance_to(run["p"]["pos"])
		if not ring["hit"] and distance >= old - 9.0 and distance <= minf(258.0, ring["r"]) + 9.0:
			ring["hit"] = true
			hurt_player(ring["dmg"])
		if ring["r"] >= 258.0:
			run["shockwaves"].remove_at(i)


func looter_velocity(e: Dictionary, to_player: Vector2, bounds: Rect2, dt: float) -> Vector2:
	var t: Dictionary = e["t"]
	if to_player.length() > t["flee_range"]:
		e.erase("flee_heading")
		return Vector2.from_angle(e["ph"] + 0.9 * e["age"]) * float(t["wander_speed"])
	return flee_heading(e, to_player, bounds, dt) * float(t["speed"]) * flee_boost(to_player.length())


func flee_boost(distance: float) -> float:
	return Data.FLEE_PANIC_BOOST if distance < Data.FLEE_PANIC_RADIUS else 1.0


# Cached once; flee_heading scores these plus the exact escape and its two tangents.
var flee_dirs := PackedVector2Array()


# Wall-aware flee direction shared by the looter and the spitter. Each candidate is scored by the
# distance it gains from the player (passing close to the player costs), the wall clearance at its
# probe point (squared per wall, extra in corners), and, near walls, by the open side of the arena and
# tangential escapes around the player. The stored heading turns toward the winner at a bounded rate.
func flee_heading(e: Dictionary, to_player: Vector2, bounds: Rect2, dt: float) -> Vector2:
	if flee_dirs.is_empty():
		for i in Data.FLEE_SAMPLES:
			flee_dirs.append(Vector2.from_angle(TAU * i / Data.FLEE_SAMPLES))
	var at: Vector2 = e["pos"]
	var player := at + to_player
	var distance := to_player.length()
	var away := -to_player / distance if distance > 0.001 else Vector2.RIGHT
	var heading: Vector2 = e.get("flee_heading", Vector2.ZERO)
	var margin := Data.FLEE_WALL_MARGIN
	var probe := Data.FLEE_PROBE
	var room_x := minf(at.x - bounds.position.x, bounds.end.x - at.x)
	var room_y := minf(at.y - bounds.position.y, bounds.end.y - at.y)
	# 0 in the open, 1 against a wall.
	var pressure := clampf(1.0 - minf(room_x, room_y) / (2.0 * margin), 0.0, 1.0)
	var open := bounds.get_center() - at
	open = open / open.length() if open.length() > 1.0 else Vector2.ZERO
	var best := away
	var best_score := -INF
	for i in Data.FLEE_SAMPLES + 3:
		var d := away
		if i < Data.FLEE_SAMPLES:
			d = flee_dirs[i]
		elif i > Data.FLEE_SAMPLES:
			d = away.orthogonal() * (1.0 if i == Data.FLEE_SAMPLES + 1 else -1.0)
		var q := at + d * probe
		var closest := Geometry2D.get_closest_point_to_segment(player, at, q).distance_to(player)
		var score := (q.distance_to(player) - distance - 2.0 * (distance - closest)) / probe
		var wall_x := maxf(0.0, 1.0 - minf(q.x - bounds.position.x, bounds.end.x - q.x) / margin)
		var wall_y := maxf(0.0, 1.0 - minf(q.y - bounds.position.y, bounds.end.y - q.y) / margin)
		score -= 1.6 * (wall_x * wall_x + wall_y * wall_y) + 2.0 * wall_x * wall_y
		score += pressure * (0.6 * d.dot(open) + 0.4 * (1.0 - absf(d.dot(away))))
		score += 0.25 * d.dot(heading)
		if score > best_score:
			best_score = score
			best = d
	if heading.is_zero_approx():
		heading = best
	else:
		var limit := Data.FLEE_TURN_RATE * maxf(0.0, dt)
		heading = heading.rotated(clampf(heading.angle_to(best), -limit, limit))
	e["flee_heading"] = heading
	return heading


func charger_bounds(e: Dictionary) -> Rect2:
	return Data.ARENA_RECT.grow(-e["t"]["size"])


func charge_end(at: Vector2, direction: Vector2, distance: float, bounds: Rect2) -> Vector2:
	var wall := bounds.end
	if direction.x < 0.0:
		wall.x = bounds.position.x
	if direction.y < 0.0:
		wall.y = bounds.position.y
	if not is_zero_approx(direction.x):
		distance = minf(distance, (wall.x - at.x) / direction.x)
	if not is_zero_approx(direction.y):
		distance = minf(distance, (wall.y - at.y) / direction.y)
	return (at + direction * maxf(0.0, distance)).clamp(bounds.position, bounds.end)


func update_charger(e: Dictionary, dt: float, move_ratio: float) -> void:
	var bounds := charger_bounds(e)
	var t: Dictionary = e["t"]
	var player: Vector2 = run["p"]["pos"]
	var phase: String = e.get("charge_phase", "chase")
	var left: float = e.get("charge_left", 0.0)
	var cooldown: float = e.get("charge_cd", 0.0)
	while dt > 0.000001:
		var at: Vector2 = e["pos"]
		if phase == "chase":
			var to := player - at
			if cooldown > 0.000001 or to.length() > t["charge_range"]:
				var walk := minf(dt, cooldown) if cooldown > 0.000001 else dt
				e["pos"] = at.move_toward(player, t["speed"] * walk * move_ratio).clamp(bounds.position, bounds.end)
				cooldown -= walk
				dt -= walk
				continue
			phase = "telegraph"
			left = t["telegraph"]
			cooldown = t["cooldown"]
			e["charge_dir"] = to.normalized() if not to.is_zero_approx() else Vector2.RIGHT
			e["charge_hit"] = false
		var elapsed := minf(left, dt)
		if phase == "dash":
			var end := charge_end(at, e["charge_dir"], t["dash_speed"] * elapsed, bounds)
			e["pos"] = end
			var nearest := at if at == end else Geometry2D.get_closest_point_to_segment(player, at, end)
			if not e["charge_hit"] and nearest.distance_to(player) < (t["size"] + 14.0) * Data.ENTITY_VISUAL_SCALE:
				e["charge_hit"] = true
				hurt_player(e["dmg"])
		dt -= elapsed
		left -= elapsed
		cooldown -= elapsed
		if left <= 0.000001:
			match phase:
				"telegraph":
					phase = "dash"
					left = t["dash_time"]
				"dash":
					phase = "recover"
					left = t["recover"]
				"recover":
					phase = "chase"
	e["charge_phase"] = phase
	e["charge_left"] = left
	e["charge_cd"] = maxf(0.0, cooldown)


func spitter_travel(e: Dictionary, to: Vector2, moving_time: float, travel: float,
		bounds := Rect2(Data.ARENA_RECT.position, Data.ARENA_RECT.size - Vector2.ONE)) -> Vector2:
	var t: Dictionary = e["t"]
	var distance := to.length()
	var direction := Vector2.RIGHT if to.is_zero_approx() else to.normalized()
	var approach := maxf(0.0, distance - t["shot_range"])
	var elapsed: float = e.get("shot_elapsed", 0.0)
	var windup: float = e.get("spit_windup", 0.0)
	var period: float = t["shot_period"] - run["danger"] * Data.SPIT_DANGER_PERIOD_STEP
	var to_windup := period - Data.SPIT_WINDUP
	var available := moving_time
	if windup <= 0.0 and approach > 0.0:
		if approach >= travel:
			return direction * travel
		available *= 1.0 - approach / travel
	var origin: Vector2 = e["pos"] + direction * minf(approach, travel)
	if not e.get("spit_engaged", false):
		# The first glob follows a short delay instead of a full cadence.
		e["spit_engaged"] = true
		elapsed = maxf(elapsed, to_windup - (Data.SPIT_FIRST_SHOT - Data.SPIT_WINDUP))
	while available > 0.000001:
		if windup <= 0.0:
			var charge := minf(available, maxf(0.0, to_windup - elapsed))
			elapsed += charge
			available -= charge
			if elapsed + 0.000001 < to_windup:
				break
			windup = Data.SPIT_WINDUP
			e["spit_direction"] = direction
		var advance := minf(windup, available)
		windup -= advance
		available -= advance
		if windup <= 0.000001:
			var from: Vector2 = e["pos"] if e.get("spit_windup", 0.0) > 0.0 else origin
			add_enemy_bullet(from, e["spit_direction"], t["shot_speed"], e["dmg"] * t["shot_damage"], "spit")
			request_combat_sfx("spit")
			windup = 0.0
			elapsed = 0.0
			if distance > t["shot_range"]:
				break
	e["shot_elapsed"] = elapsed
	e["spit_windup"] = windup
	if windup > 0.0 and approach > travel:
		return Vector2.ZERO
	# A chased spitter flees with the shared steering, still shooting, until the player drops back.
	var fleeing: bool = distance < t["flee_near"] or (e.get("spit_fleeing", false) and distance <= t["flee_release"])
	e["spit_fleeing"] = fleeing
	if fleeing:
		var heading := flee_heading(e, to, bounds, moving_time)
		return heading * minf(travel * flee_boost(distance), maxf(0.0, t["shot_near"] - distance))
	e.erase("flee_heading")
	var retreat := maxf(0.0, t["shot_near"] - distance)
	return direction * (minf(approach, travel) - minf(retreat, travel))


func update_summoner(e: Dictionary, dt: float, bounds: Rect2) -> void:
	var t: Dictionary = e["t"]
	var elapsed: float = e.get("summon_elapsed", 0.0) + dt
	if elapsed + 0.000001 >= t["summon_period"]:
		elapsed = fposmod(elapsed + 0.000001, t["summon_period"])
		var owned := count_live_enemies(func(child): return child.get("owner_id") == e["id"])
		var count := mini(t["summon_count"], mini(t["summon_limit"] - owned, enemy_spawn_room()))
		for i in count:
			var at: Vector2 = e["pos"] + Vector2.from_angle(randf() * TAU) * (sqrt(randf()) * t["summon_radius"])
			spawn_one_enemy("swarm", "", at.clamp(bounds.position, bounds.end), true, e["id"])
	e["summon_elapsed"] = elapsed


func step(dt: float, dir: Vector2) -> void:
	if state != "wave" or paused:
		return
	if run["hitstop"] > 0.0:
		var frozen := minf(dt, run["hitstop"])
		run["hitstop"] -= frozen
		dt -= frozen
		if run["hitstop"] > 0.0:
			return
		check_wave_end()
		if state != "wave" or dt <= 0.0:
			return
	var p: Dictionary = run["p"]
	advance_combat_visuals(dt)
	var sp: float = Data.BASE_SPEED * maxf(0.3, 1.0 + run["bonus"]["speed"])
	var before: Vector2 = p["pos"]
	var pos := before + dir.normalized() * sp * dt
	var bounds := Data.ARENA_RECT.grow(-Data.ARENA_PLAYER_MARGIN)
	p["pos"] = pos.clamp(bounds.position, bounds.end)
	stats.add("time_played_s", dt)
	run["survived_s"] += dt
	stats.add("distance_walked", before.distance_to(p["pos"]))
	stats.record_bests(run["survived_s"], run["score"])
	p["moving"] = dir != Vector2.ZERO
	if dir.x != 0.0:
		p["face"] = signf(dir.x)
	p["inv"] = maxf(0.0, p["inv"] - dt)
	p["hp"] = minf(max_hp(), p["hp"] + effective_stat("regen") * dt)

	run["time_left"] -= dt
	run["spawn_t"] -= dt
	run["spawn_clock"] += dt
	var params: Dictionary = run["spawn_params"]
	if run["time_left"] > 0.0:
		var trickle := Data.BOSS_TRICKLE_MULT if Data.wave_untimed(run["wave"], active_rounds_total()) else 1.0
		while run["spawn_t"] <= 0.0:
			run["spawn_t"] += params["interval"]
			var budget: float = trickle * params["rate"] * params["interval"] + run["spawn_carry"]
			var slots := floori(budget + 0.000001)
			run["spawn_carry"] = maxf(0.0, budget - slots)
			spawn_scheduled(slots, not run["horde_pending"] and run["spawn_t"] >= run["time_left"])
		if run["horde_pending"] and run["time_left"] <= Data.wave_time(run["wave"]) - Data.HORDE_AT:
			run["horde_pending"] = false
			spawn_scheduled(params["horde"])
			# Breathing room after the burst.
			run["spawn_t"] += Data.HORDE_PAUSE

	var enemy_bounds := Rect2(Data.ARENA_RECT.position, Data.ARENA_RECT.size - Vector2.ONE)
	var kb_retention := pow(0.001, dt)
	for j in range(run["enemies"].size() - 1, -1, -1):
		var e: Dictionary = run["enemies"][j]
		if e["hp"] <= 0:
			run["enemies"].remove_at(j)
			continue
		e["flash"] = maxf(0.0, e["flash"] - dt)
		e["squash"] = maxf(0.0, e.get("squash", 0.0) - dt)
		var burn: float = e.get("burn_left", 0.0)
		if burn > 0.0:
			e["burn_left"] = maxf(0.0, burn - dt)
			# Refreshing the duration does not reset the cadence of damage ticks.
			var progress: float = e["burn_progress"] + minf(dt, burn)
			var ticks := floori(progress + 0.00001)
			e["burn_progress"] = maxf(0.0, progress - ticks)
			if ticks > 0:
				damage_enemy(e, e["burn_dps"] * ticks, Vector2.ZERO)
				if e["hp"] <= 0.0:
					run["enemies"].remove_at(j)
					continue
		var stun: float = e.get("stun_left", 0.0)
		var slow: float = e.get("slow_left", 0.0)
		if stun > 0.0:
			e["stun_left"] = maxf(0.0, stun - dt)
		if slow > 0.0:
			e["slow_left"] = maxf(0.0, slow - dt)
		var moving_time := maxf(0.0, dt - stun)
		var slowed_time := maxf(0.0, minf(dt, slow) - stun)
		if e.has("ai"):
			update_boss(e, dt, moving_time - 0.5 * slowed_time)
			e["kb"] *= kb_retention
			continue
		var t: Dictionary = e["t"]
		var move_time := moving_time - 0.5 * slowed_time
		if e["type"] == "charger":
			update_charger(e, dt, move_time / dt if dt > 0.0 else 0.0)
			e["kb"] *= kb_retention
			continue
		var to: Vector2 = p["pos"] - e["pos"]
		var direction := to.normalized()
		var travel: float = t["speed"] * move_time
		if e["type"] == "looter":
			e["age"] = e.get("age", 0.0) + dt
			if e["age"] + 0.000001 >= t["escape_time"]:
				add_combat_fx({"kind": "puff", "pos": e["pos"], "r": t["size"], "life": 0.3, "max": 0.3})
				run["enemies"].remove_at(j)
				continue
			var velocity := looter_velocity(e, to, enemy_bounds, move_time)
			direction = velocity.normalized()
			travel = velocity.length() * move_time
		elif e["type"] == "summoner":
			var distance := to.length()
			if distance < t["near"]:
				direction = -direction if distance > 0.0 else Vector2.RIGHT
				travel = minf(travel, t["near"] - distance)
			else:
				travel = minf(travel, maxf(0.0, distance - t["far"]))
		var movement := spitter_travel(e, to, moving_time, travel, enemy_bounds) if e["type"] == "spitter" else direction * travel
		e["pos"] += movement + e["kb"] * moving_time
		e["pos"] = e["pos"].clamp(enemy_bounds.position, enemy_bounds.end)
		e["kb"] *= kb_retention
		if e["type"] == "summoner":
			update_summoner(e, dt, enemy_bounds)
		var contact: float = (t["size"] + 14.0) * Data.ENTITY_VISUAL_SCALE
		if e["dmg"] > 0.0 and p["inv"] <= 0.0 and p["pos"].distance_to(e["pos"]) < contact:
			hurt_player(e["dmg"])

	fire_weapons(dt)
	update_bullets(dt)
	update_enemy_bullets(dt)
	update_shockwaves(dt)

	update_drops(dt, p["pos"])

	var floaters: Array = run["floaters"]
	var kept := 0
	for floater: Dictionary in floaters:
		floater["pos"].y -= 30.0 * dt
		floater["life"] -= dt
		if floater["life"] > 0.0:
			floaters[kept] = floater
			kept += 1
	floaters.resize(kept)

	activate_spawn_warnings()
	activate_prop_warnings(run["spawn_clock"])
	if run["hitstop"] <= 0.0:
		check_wave_end()


func pickup_scale() -> float:
	return maxf(0.1, 1.0 + effective_stat("pickup"))


func pickup_radius() -> float:
	return Data.PICKUP_MAGNET_RADIUS * pickup_scale()


func update_drops(dt: float, player_pos: Vector2) -> void:
	var scale_by := pickup_scale()
	var catch_squared := (Data.PICKUP_CATCH_RADIUS * scale_by) ** 2
	var magnet_squared := pickup_radius() ** 2
	var tamal_squared := (Data.TAMAL_MAGNET_RADIUS * scale_by) ** 2
	var drops: Array = run["drops"]
	for i in range(drops.size() - 1, -1, -1):
		var drop: Dictionary = drops[i]
		var distance := player_pos.distance_squared_to(drop["pos"])
		if distance < catch_squared:
			collect_drop(drop, true)
			drops.remove_at(i)
		elif drop.has("tamal"):
			if distance < tamal_squared:
				drop["pos"] = drop["pos"].move_toward(player_pos, Data.TAMAL_PULL_SPEED * dt)
		elif distance < magnet_squared:
			drop["pos"] = drop["pos"].move_toward(player_pos, Data.PICKUP_PULL_SPEED * dt)


func check_wave_end() -> void:
	if run["p"]["hp"] <= 0:
		end_run(false)
	elif run["time_left"] <= 0 or (Data.wave_untimed(run["wave"], active_rounds_total())
			and not run["enemies"].any(func(e): return e.has("ai") and e["hp"] > 0.0)
			and not run["spawn_warnings"].any(func(w): return w["enemy"].has("ai"))):
		end_wave()


func award_drop(value: int) -> void:
	var earned: float = value * maxf(0.0, 1.0 + run["bonus"]["coin_gain"]) + run["coin_carry"]
	var whole := floori(earned + 0.000001)
	credit_coins(whole)
	run["coin_carry"] = maxf(0.0, earned - whole)


func credit_coins(amount: int) -> void:
	run["coins"] += amount
	run["coins_earned"] += amount
	stats.add("coins_earned", amount)


func collect_drop(drop: Dictionary, during_wave: bool) -> void:
	if drop.has("tamal"):
		if during_wave:
			heal_player(max_hp() * Data.TAMAL_HEAL)
		return
	var value: int = drop.get("v", 0)
	if value > 0:
		var bonus := 0
		if during_wave and state == "wave":
			bonus = mini(value, run["coin_reserve"])
			run["coin_reserve"] -= bonus
			add_score(value)
		award_drop(value + bonus)
	var xp: float = drop.get("xp", 0)
	if xp > 0.0:
		gain_xp(xp, during_wave)


func xp_hud_data() -> Dictionary:
	var target := Data.xp_to_next(run["level"], active_rounds_total())
	return {"level": run["level"], "xp": run["xp"], "target": target,
		"fill": float(run["xp"]) / target}


func gain_xp(base: float, notify := true, apply_bonus := true) -> void:
	run["xp"] += base * (maxf(0.0, 1.0 + run["bonus"]["xp_gain"]) if apply_bonus else 1.0)
	var gained := 0
	var target := Data.xp_to_next(run["level"], active_rounds_total())
	while run["xp"] >= target:
		run["xp"] -= target
		run["level"] += 1
		run["pending_upgrades"].append(run["level"])
		if run["p"]["hp"] > 0.0:
			run["p"]["hp"] = minf(max_hp(), run["p"]["hp"] + 1.0)
		gained += 1
		target = Data.xp_to_next(run["level"], active_rounds_total())
	if gained > 0 and notify:
		var caption := "¡MÁS NIVEL!" if gained == 1 else "¡MÁS NIVEL! ×%d" % gained
		add_floater(run["p"]["pos"] + Vector2(0, -67), caption, "levelup", 1.0)
		play_sfx("click")


func harvest_income() -> int:
	return int(run["bonus"]["harvest"]) + int(run["harvest_growth"])


func harvest_caption() -> String:
	return "+%d recolección" % run["harvest_paid"]


func end_wave() -> void:
	if state != "wave":
		return
	var final_wave: bool = run["wave"] >= active_rounds_total()
	for d in run["drops"]:
		if d.has("tamal"):
			continue
		if final_wave:
			# The last drops can't be collected from the reserve in another round.
			collect_drop(d, false)
			add_score(d.get("v", 0))
		else:
			run["coin_reserve"] += d.get("v", 0)
			var xp: float = d.get("xp", 0)
			if xp > 0.0:
				gain_xp(xp, false)
	run["drops"] = []
	run["enemies"] = []
	run["props"].clear()
	run["prop_warnings"].clear()
	run["spawn_warnings"].clear()
	run["bullets"] = []
	run["enemy_bullets"] = []
	run["shockwaves"] = []
	run["floaters"].clear()
	add_score(100 * run["wave"])
	var harvest := harvest_income()
	run["harvest_paid"] = maxi(harvest, 0)
	if harvest > 0:
		credit_coins(harvest)
		gain_xp(harvest, false, false)
		run["harvest_growth"] += ceili(harvest / (2.0 * active_rounds_total()))
	stats.add("rounds_won")
	if final_wave:
		run["pending_upgrades"].clear()
		run["upgrade_offers"].clear()
		run["upgrade_total"] = 0
		end_run(true)
		return
	save_lifetime_stats()
	run["upgrade_total"] = run["pending_upgrades"].size()
	if run["upgrade_total"] > 0:
		open_upgrade_choice()
	else:
		finish_wave_rewards()
	boss_banner_pending = false
	show_banner("¡RONDA COMPLETADA!" + ("\n" + harvest_caption() if harvest > 0 else ""))


func finish_wave_rewards() -> void:
	if run["wave"] >= active_rounds_total():
		end_run(true)
		return
	run["rerolls"] = 0
	run["msg"] = ""
	state = "shop"
	roll_offers()
	prepare_next_wave()
	show_shop()


func prepare_next_wave() -> void:
	var wave: int = run["wave"] + 1
	# Peek without consuming either the ground or music RNG. Playback still selects
	# through sync_music, with its ordinary shuffle bag and bookmarks unchanged.
	var ground_state := ground_rng.state
	var next_ground := next_ground_index()
	ground_rng.state = ground_state
	ground_for_index(next_ground)
	var desired := boss_music_stem(wave) if Data.wave_untimed(wave, active_rounds_total()) else "music"
	var stem := resolve_music_stem(desired)
	var candidates: Array = music_catalog.get(stem, [])
	if stem == "music" and not candidates.is_empty():
		candidates = [combat_music_path(candidates, wave)]
	prepared_music.clear()
	for path: String in candidates:
		if not music_cache.has(path):
			var stream := read_music_stream(path)
			if stream != null:
				prepared_music[path] = stream


func add_score(amount: int) -> void:
	run["score"] += amount
	stats.record_bests(run["survived_s"], run["score"])


func save_lifetime_stats() -> void:
	if not run.is_empty():
		stats.record_bests(run["survived_s"], run["score"])
	stats.save_file()


func end_run(victory: bool) -> void:
	if state == "over":
		return
	if not victory and state == "wave":
		stats.add("rounds_lost")
	save_lifetime_stats()
	Engine.time_scale = 1.0
	paused = false
	state = "over"
	run["props"].clear()
	run["prop_warnings"].clear()
	boss_banner_pending = false
	banner_panel.hide()
	won = victory
	sync_music()
	if music_stem.is_empty():
		play_sfx("victory" if victory else "defeat")
	if run["score"] > best:
		best = run["score"]
		if save_best:
			var cfg := ConfigFile.new()
			cfg.set_value("score", "best", best)
			cfg.save("user://best.cfg")
	show_over()


# ------------------------------------------------------------------ shop
func price_of(base: int, wave := -1) -> int:
	var index: int = run["wave"] if wave < 0 else wave
	var total := active_rounds_total()
	var priced_round := float(index) if total == Data.MODES["short"] else Data.curve_round(index, total)
	return roundi(base * (1.0 + priced_round * 0.08))


# Odds are ordered from common to legendary. Percent stats are fractions.
static func rarity_odds(wave: int, luck: float, total: int = Data.WAVES) -> Array[float]:
	var progress := Data.round_progress(wave, total)
	var shift := clampf(luck, -0.25, 1.0)
	var rare := 0.20 + 0.10 * progress + 0.08 * shift
	var epic := 0.07 + 0.11 * progress + 0.09 * shift
	var legendary := 0.02 + 0.06 * progress + 0.07 * shift
	return [1.0 - rare - epic - legendary, rare, epic, legendary]


func roll_item(wave: int, luck: float, excluded: Array = []) -> Dictionary:
	var odds := rarity_odds(wave, luck, active_rounds_total())
	var pools := [[], [], [], []]
	for item in Data.ITEMS:
		if item["id"] not in excluded:
			pools[item["rarity"] - 1].append(item)
	var total := 0.0
	for i in pools.size():
		if not pools[i].is_empty():
			total += odds[i]
	var draw := shop_rng.randf() * total
	var chosen: Array = []
	for i in pools.size():
		if pools[i].is_empty():
			continue
		chosen = pools[i]
		draw -= odds[i]
		if draw < 0.0:
			break
	return {} if chosen.is_empty() else chosen[shop_rng.randi_range(0, chosen.size() - 1)]


func roll_offers(replace_unlocked := false) -> void:
	var offers: Array = [{}, {}, {}, {}]
	var taken := []
	var excluded := []
	var ids: Array = run["ch"]["weapons"]
	var previous: Array = run["offers"]
	for i in previous.size():
		var offer: Dictionary = previous[i]
		if offer.get("locked", false) and not offer["sold"]:
			offers[i] = offer
			taken.append(offer["ref"]["id"])
		elif replace_unlocked:
			excluded.append(offer["ref"]["id"])
	for item in Data.ITEMS:
		if at_item_cap(item):
			excluded.append(item["id"])
	for i in offers.size():
		if not offers[i].is_empty():
			continue
		var unavailable := taken + excluded
		var item := {} if shop_rng.randf() < 0.5 else roll_item(run["wave"], run["bonus"]["luck"], unavailable)
		if item.is_empty():
			var choices := ids.filter(func(id): return id not in unavailable)
			var weapon: Dictionary = Data.WEAPONS[choices[shop_rng.randi_range(0, choices.size() - 1)]]
			# Derive a seeded tier draw without perturbing the item/weapon roll stream.
			var tier_rng := RandomNumberGenerator.new()
			tier_rng.seed = shop_rng.state
			var tier := Data.weapon_tier(run["wave"], run["bonus"]["luck"], tier_rng.randf(), active_rounds_total())
			offers[i] = make_offer("weapon", weapon, weapon["price"], tier)
		else:
			offers[i] = make_offer("item", item, Data.ITEM_PRICES[item["rarity"] - 1])
		taken.append(offers[i]["ref"]["id"])
	run["offers"] = offers


func make_offer(kind: String, ref: Dictionary, base: int, tier := 1) -> Dictionary:
	var offer := {"kind": kind, "ref": ref, "price": price_of(base), "sold": false, "locked": false}
	if kind == "weapon":
		offer["tier"] = tier
		offer["price"] = price_of(Data.weapon_tier_price(base, tier))
	return offer


func class_bonus_at(weapon_class: Dictionary, count: int) -> float:
	for threshold in [6, 4, 2]:
		if count >= threshold:
			return weapon_class["bonuses"][threshold]
	return 0.0


func recompute_weapon_classes() -> void:
	var counts := {}
	for slot in run["weapons"]:
		var id: String = Data.WEAPONS[slot["id"]]["class"]
		counts[id] = counts.get(id, 0) + 1
	var bonuses := {}
	for id in counts:
		var weapon_class: Dictionary = Data.WEAPON_CLASSES[id]
		var stat: String = weapon_class["stat"]
		bonuses[stat] = bonuses.get(stat, 0.0) + class_bonus_at(weapon_class, counts[id])
	# Keep derived bonuses apart from permanent mods so removing a slot cannot accumulate rounding error.
	run["class_counts"] = counts
	run["class_bonus"] = bonuses


func effective_stat(key: String) -> float:
	return run["bonus"].get(key, 0.0) + run["class_bonus"].get(key, 0.0)


func weapon_slot(id: String, tier: int, paid: int) -> Dictionary:
	return {"id": id, "tier": tier, "t": 0.0, "paid": paid}


func matching_weapon(slot: Dictionary, skip := -1) -> int:
	var tier: int = slot.get("tier", 1)
	if tier >= Data.WEAPON_TIERS.size():
		return -1
	var slots: Array = run["weapons"]
	for i in slots.size():
		if i != skip and slots[i]["id"] == slot["id"] and slots[i].get("tier", 1) == tier:
			return i
	return -1


func can_combine(i: int) -> bool:
	var slots: Array = run["weapons"]
	return i >= 0 and i < slots.size() and matching_weapon(slots[i], i) >= 0


func promote_weapon(i: int) -> void:
	var slot: Dictionary = run["weapons"][i]
	var id: String = slot["id"]
	var tier: int = slot.get("tier", 1) + 1
	var nominal_price := price_of(Data.weapon_tier_price(Data.WEAPONS[id]["price"], tier))
	run["weapons"][i] = weapon_slot(id, tier, nominal_price)


func combine(i: int) -> bool:
	if not can_combine(i):
		return false
	var slots: Array = run["weapons"]
	var partner := matching_weapon(slots[i], i)
	promote_weapon(mini(i, partner))
	slots.remove_at(maxi(i, partner))
	recompute_weapon_classes()
	run["msg"] = "Combinaste dos armas."
	return true


func recycle_value(slot: Dictionary) -> int:
	var basis: int = slot.get("paid", Data.weapon_tier_price(Data.WEAPONS[slot["id"]]["price"], slot.get("tier", 1)))
	return maxi(1, floori(basis * 0.5))


func recycle(i: int) -> bool:
	var slots: Array = run["weapons"]
	if i < 0 or i >= slots.size():
		return false
	if slots.size() == 1:
		run["msg"] = "No puedes reciclar tu última arma."
		return false
	var refund := recycle_value(slots[i])
	slots.remove_at(i)
	recompute_weapon_classes()
	run["coins"] += refund
	run["msg"] = "Reciclaste un arma por %d monedas." % refund
	return true


func at_item_cap(item: Dictionary) -> bool:
	return item.has("max") and run["items"].get(item["id"], 0) >= item["max"]


func toggle_lock(i: int) -> void:
	var offer: Dictionary = run["offers"][i]
	if not offer["sold"]:
		offer["locked"] = not offer.get("locked", false)
		play_sfx("click")


func buy(i: int) -> bool:
	var o: Dictionary = run["offers"][i]
	if o["sold"]:
		return false
	if run["coins"] < o["price"]:
		run["msg"] = "No te alcanza el dinero."
		play_sfx("error")
		return false
	var ref: Dictionary = o["ref"]
	var combined := false
	if o["kind"] == "weapon":
		var slot := weapon_slot(ref["id"], o.get("tier", 1), o["price"])
		if run["weapons"].size() >= Data.MAX_WEAPONS:
			var match_index := matching_weapon(slot)
			if match_index < 0:
				run["msg"] = "Ya tienes %d armas." % Data.MAX_WEAPONS
				play_sfx("error")
				return false
			promote_weapon(match_index)
			combined = true
		else:
			run["weapons"].append(slot)
		recompute_weapon_classes()
	else:
		if at_item_cap(ref):
			run["msg"] = "Ya alcanzaste el límite de %s." % ref["name"]
			play_sfx("error")
			return false
		apply_item(ref)
	spend_coins(o["price"])
	o["sold"] = true
	o["locked"] = false
	run["msg"] = ("Compraste y combinaste %s." if combined else "Compraste %s.") % ref["name"]
	play_sfx("buy")
	return true


func apply_item(item: Dictionary) -> void:
	var special: String = item.get("special", "")
	if special == "heal":
		run["p"]["hp"] = max_hp()
		return
	var id: String = item["id"]
	run["items"][id] = run["items"].get(id, 0) + 1
	apply_stat_mods(item["mods"])
	match special:
		"rebate":
			credit_coins(8)
		"extra_coin":
			run["item_perks"][special] = true


func apply_stat_mods(mods: Dictionary) -> void:
	var old_max := max_hp()
	for key in mods:
		run["bonus"][key] += mods[key]
	run["p"]["hp"] = clampf(run["p"]["hp"] + max_hp() - old_max, 1.0, max_hp())


func spend_coins(amount: int) -> void:
	run["coins"] -= amount
	stats.add("coins_spent", amount)


func repeat_cost(attempts: int) -> int:
	return Data.REROLL_BASE + Data.REROLL_STEP * attempts


func reroll_cost() -> int:
	return repeat_cost(run["rerolls"])


func shop_repeat_label() -> String:
	var key: InputEventKey = InputMap.action_get_events(&"reroll")[0]
	return "REPETIR (%s) - %d" % [OS.get_keycode_string(key.keycode).to_upper(), reroll_cost()]


func repeat_shop_offers() -> void:
	if state == "shop" and not screen_ui.has_node("WeaponPopup"):
		reroll()
		show_shop()


func reroll() -> bool:
	var cost := reroll_cost()
	if run["coins"] < cost:
		run["msg"] = "No te alcanza para repetir."
		play_sfx("error")
		return false
	spend_coins(cost)
	stats.add("shop_rerolls")
	run["rerolls"] += 1
	roll_offers(true)
	run["msg"] = ""
	play_sfx("click")
	return true


# ------------------------------------------------------------------ UI
# Preserve the 640-unit layout height and widen the design space to 16:9.
func make_screen_root(layer: CanvasLayer) -> Control:
	var control := Control.new()
	control.name = "ScreenUI"
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(control)
	control.size = UI_SIZE
	control.scale = Vector2.ONE * UI_SCALE
	return control


func clear_ui() -> void:
	menu_card_host = null
	clear_children(screen_ui)


# Builds a full-screen dark overlay and returns the VBox where content goes.
func make_overlay(color := Color(0.08, 0.04, 0.0, 0.94)) -> VBoxContainer:
	clear_ui()
	sync_music()
	var bg := ColorRect.new()
	bg.theme = ui_theme
	bg.color = color
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen_ui.add_child(bg)
	var center := CenterContainer.new()
	center.theme = ui_theme
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen_ui.add_child(center)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vb)
	return vb


func add_label(parent: Control, text: String, size := 18, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	if size >= 26:
		l.add_theme_font_override("font", display_font)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l


func add_card(parent: Control, emoji: String, text: String, cb: Callable, disabled := false, icon: Texture2D = null) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(165, 230)
	b.disabled = disabled
	b.pressed.connect(cb)
	b.pressed.connect(play_sfx.bind("click"))
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(vb)
	if icon != null:
		var tr := TextureRect.new()
		tr.texture = icon
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(0, 96)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(tr)
	else:
		var e := add_label(vb, emoji, 44)
		e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := add_label(vb, text, 14)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(150, 0)
	parent.add_child(b)
	return b



func pregame_button(parent: Control, id: String, caption: String, action: Callable, primary := false) -> Button:
	var button := pause_button(parent, id, caption, action)
	button.custom_minimum_size.y = 48
	button.add_theme_font_size_override("font_size", 18)
	for mode in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(8)
		style.set_border_width_all(2)
		style.bg_color = Color("202f2d")
		style.border_color = Color("455a52")
		if mode == "disabled":
			style.bg_color = Color("172120")
			style.border_color = Color("2e3a37")
		elif mode == "focus":
			style.draw_center = false
			style.border_color = Color("fff2c7")
		elif primary or mode in ["hover", "pressed", "hover_pressed"]:
			style.bg_color = Color("454131") if mode != "hover" else Color("52503c")
			style.border_color = HUD_GOLD
		button.add_theme_stylebox_override(mode, style)
	return button


func pregame_column(panel: Control, width: float, height := 0.0) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(width, height)
	col.add_theme_constant_override("separation", 10)
	pause_box(panel, Color("172424"), 16).add_child(col)
	return col


func large_weapon_icon(id: String) -> Texture2D:
	return weapon_icons_hires.get(id, weapon_icons.get(id))


func pregame_art(parent: Control, icon: Texture2D, fallback: String, extent: Vector2) -> void:
	if icon == null:
		var label := add_label(parent, fallback, int(minf(extent.x, extent.y) * 0.55))
		label.custom_minimum_size = extent
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return
	var preview := TextureRect.new()
	preview.texture = icon
	if icon.resource_path.begins_with(WEAPON_ICON_HIRES_DIR):
		preview.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.custom_minimum_size = extent
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(preview)


func pregame_tile(grid: GridContainer, id: String, caption: String, icon: Texture2D, fallback: String,
		extent: Vector2, action: Callable) -> Button:
	var button := pregame_button(grid, id, "", action)
	button.custom_minimum_size = extent
	button.tooltip_text = caption
	button.toggle_mode = true
	var body := VBoxContainer.new()
	button.add_child(body)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_left = 6
	body.offset_right = -6
	body.add_theme_constant_override("separation", 3)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pregame_art(body, icon, fallback, Vector2(extent.x - 16, extent.y - (64 if icon != null else 52)))
	var label := add_label(body, caption, 13 if icon != null else 15)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return button


const MARKET_CREAM := Color("f8e3b5")
const MARKET_GOLD := Color("edbd64")
const MARKET_TEAL := Color("203b40")
const MARKET_INK := Color("211b15")
var market_textures := {}
var badge_ink := {}
var ribbon_fonts := {}
const MENU_CARD_RECT := Rect2(166, 130, 568, 880)
const MENU_CARD_FADE := 0.4
var menu_card_index := 0
var menu_card_elapsed := 0.0
var menu_card_host: Control
var menu_card_front: Control
var menu_card_back: Control
var menu_card_fading := false


func market_texture(stem: String) -> Texture2D:
	if not market_textures.has(stem):
		var relative := stem if "/" in stem else "skin/" + stem
		var path := "res://assets/ui/%s.png" % relative
		var texture: Texture2D
		if ResourceLoader.exists(path, "Texture2D"):
			texture = load(path)
		var image: Image
		if texture != null:
			image = texture.get_image()
		elif FileAccess.file_exists(path):
			image = Image.load_from_file(path)
		if image != null and not image.is_empty() and (texture == null or not image.has_mipmaps()):
			image.generate_mipmaps()
			texture = ImageTexture.create_from_image(image)
		market_textures[stem] = texture
	return market_textures[stem]


func market_flat(fill: Color, border: Color, width := 2) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(9)
	return style


func market_slice(stem: String, margins: Vector4i, fill: Color) -> StyleBox:
	var texture := market_texture(stem)
	if texture == null:
		return market_flat(fill, MARKET_GOLD)
	var style := StyleBoxTexture.new()
	style.texture = texture
	for side in 4:
		style.set_texture_margin(side, margins[side])
	return style


func make_panel(stem := "panel") -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", market_slice(stem,
		Data.UI_PANEL_MARGINS if stem == "panel" else Data.UI_BUTTON_MARGINS, MARKET_TEAL))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel


func skin_button(button: Button, stem := "button") -> void:
	var states := {"normal": "normal", "hover": "normal", "pressed": "pressed", "hover_pressed": "pressed",
		"disabled": "disabled", "focus": "focused"}
	for mode in states:
		var fill := MARKET_TEAL
		if mode in ["disabled", "pressed", "hover_pressed"]:
			fill = fill.darkened(0.45)
		elif mode == "hover":
			fill = fill.lightened(0.16)
		var style := market_slice(stem + "_" + states[mode], Data.UI_BUTTON_MARGINS, fill)
		for side in 4:
			style.set_content_margin(side, 24 if side in [SIDE_LEFT, SIDE_RIGHT] else 4)
		if style is StyleBoxTexture and mode == "hover":
			style.modulate_color = Color(1.22, 1.22, 1.16)
		elif mode == "focus":
			style.draw_center = false
		button.add_theme_stylebox_override(mode, style)
	for mode in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(mode, MARKET_GOLD if mode == "font_focus_color" else MARKET_CREAM)
	button.add_theme_color_override("font_disabled_color", Color("a9a18a"))
	button.add_theme_font_size_override("font_size", 36)


func make_button(id: String, caption: String, action: Callable, stem := "button") -> Button:
	var button := Button.new()
	button.name = id
	button.text = caption.to_upper()
	button.pressed.connect(action)
	skin_button(button, stem)
	return button


# Cancel the legacy 640-unit scale on these two pages. The canvas_items stretch
# then applies the window scale without resampling a low-resolution UI viewport.
func market_root(with_stalls := false) -> Control:
	clear_ui()
	sync_music()
	var page := Control.new()
	screen_ui.add_child(page)
	page.scale = Vector2.ONE / UI_SCALE
	page.size = Vector2(Data.W, Data.H)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	page.theme = Theme.new()
	var bold := FontVariation.new()
	bold.base_font = ui_theme.default_font
	bold.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 850}
	bold.variation_transform = Transform2D(Vector2(0.93, 0), Vector2(0, 1), Vector2.ZERO)
	page.theme.default_font = bold
	page.theme.default_font_size = 30
	market_background(page, with_stalls)
	var paper := market_art(page, "PapelPicado", market_texture("papel_picado_banner"), Rect2(0, 0, 1920, 120))
	paper.stretch_mode = TextureRect.STRETCH_TILE
	return page


func market_place(parent: Control, node: Control, rect: Rect2) -> void:
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size


func market_art(parent: Control, id: String, texture: Texture2D, rect: Rect2) -> TextureRect:
	var image := TextureRect.new()
	image.name = id
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	market_place(parent, image, rect)
	return image


func fit_font_size(text: String, width: float, max_size: int, min_size: int, face: Font = null) -> int:
	if face == null:
		face = screen_ui.get_theme_font("font")
	var points := max_size
	while points > min_size and face.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > width + 2.0:
		points -= 1
	return points


func market_label(parent: Control, caption: String, rect: Rect2, points: int, color := MARKET_CREAM,
		comic := false) -> Label:
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", points)
	if comic:
		label.add_theme_font_override("font", display_font)
	label.set_meta("text_area", rect.size)
	market_place(parent, label, rect)
	return label


func market_background(page: Control, with_stalls: bool) -> void:
	var backdrop := ColorRect.new()
	var shader := Shader.new()
	shader.code = """
		shader_type canvas_item;
		void fragment() {
			vec3 teal = mix(vec3(0.04, 0.08, 0.10), vec3(0.13, 0.24, 0.26), sin(UV.y * 3.0));
			float vignette = smoothstep(0.15, 0.65, length((UV - vec2(0.5, 0.48)) * vec2(1.1, 0.9)));
			COLOR = vec4(mix(teal, vec3(0.025, 0.037, 0.045), vignette * 0.9), 1.0);
		}"""
	var material := ShaderMaterial.new()
	material.shader = shader
	backdrop.material = material
	market_place(page, backdrop, Rect2(Vector2.ZERO, page.size))
	if with_stalls:
		market_stalls(page)
	var cords := Node2D.new()
	var lamps := Node2D.new()
	page.add_child(cords)
	page.add_child(lamps)
	var bulbs := PackedVector2Array()
	for arc in [Vector3(-36, 230, 660), Vector3(590, 250, 750), Vector3(1290, 234, 660),
			Vector3(-130, 488, 800), Vector3(1210, 445, 850)]:
		var wire := PackedVector2Array()
		for i in 25:
			var t := i / 24.0
			var point := Vector2(arc.x + t * arc.z, arc.y + sin(t * PI) * 108.0)
			wire.append(point)
			if i % 4 == 2:
				bulbs.append(point + Vector2(0, 11))
		cords.draw.connect(func(): cords.draw_polyline(wire, Color("111718"), 4, true))
	lamps.draw.connect(func():
		for point in bulbs:
			for radius in [26, 20, 15, 11]:
				lamps.draw_circle(point, radius, Color(1.0, 0.65, 0.24, 0.045), true, -1, true)
			lamps.draw_circle(point, 5.5, MARKET_GOLD, true, -1, true)
			lamps.draw_circle(point, 2.8, MARKET_CREAM, true, -1, true))
	var twinkle := lamps.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	twinkle.tween_property(lamps, "modulate:a", 0.76, 2.4)
	twinkle.tween_property(lamps, "modulate:a", 1.0, 2.8)


func market_stalls(page: Control) -> void:
	var stalls := Node2D.new()
	page.add_child(stalls)
	stalls.draw.connect(func():
		stalls.draw_colored_polygon(PackedVector2Array([Vector2(0, 1000), Vector2(758, 604),
			Vector2(1230, 604), Vector2(1920, 946), Vector2(1920, 1080), Vector2(0, 1080)]), Color("263031"))
		for i in 7:
			var y := 650.0 + 7.6 * i * i
			stalls.draw_line(Vector2(maxf(0, 765.0 - (y - 604) * 2), y),
				Vector2(minf(1920, 1230.0 + (y - 604) * 2), y), Color("172124"), 2, true)
		for side in [0, 1]:
			stalls.draw_set_transform(Vector2(1920 * side, 0), 0, Vector2(1 - 2 * side, 1))
			for i in [2, 1, 0]:
				var x := float(i * 151)
				var y := float(287 + i * 85 + side * 65)
				var width: float = 382.0 - i * 58
				var roof := PackedVector2Array([Vector2(x - 82, y), Vector2(x + width - 84, y + 112),
					Vector2(x + width, y + 199), Vector2(x - 82, y + 88)])
				stalls.draw_colored_polygon(roof, Color("553b35").darkened(i * 0.18))
				for stripe in [0, 2, 4]:
					var a: float = stripe / 6.0
					var b: float = (stripe + 1) / 6.0
					stalls.draw_colored_polygon(PackedVector2Array([roof[0].lerp(roof[1], a), roof[0].lerp(roof[1], b),
						roof[3].lerp(roof[2], b), roof[3].lerp(roof[2], a)]), Color("736045").darkened(i * 0.18))
				stalls.draw_line(roof[3], roof[2], Color("181d1c"), 9, true)
				for pole in [x + 11, x + width - 24]:
					stalls.draw_line(Vector2(pole, y + 145), Vector2(pole, 944 - i * 78), Color("272522"), 15 - i * 3, true)
				var counter_y: float = 753.0 - i * 17.0 + side * 42.0
				stalls.draw_rect(Rect2(x - 64, counter_y, width + 44, 151 - i * 23), Color("342d26"))
				stalls.draw_rect(Rect2(x - 68, counter_y, width + 50, 14), Color("67503a").darkened(i * 0.19))
				for plank in 7:
					var px := x + (width - 38) * plank / 7.0
					stalls.draw_line(Vector2(px, counter_y + 14), Vector2(px, counter_y + 151 - i * 23), Color("242520"), 3)
		stalls.draw_set_transform(Vector2.ZERO))


func frame_badge(frame: Rect2, area: Rect2) -> Rect2:
	return Rect2(frame.position + frame.size * Data.UI_CARD_BADGE_CENTER - area.size / 2, area.size)


func market_number(parent: Control, digit: String, badge: Rect2, points: int, color: Color,
		font: Font = null) -> Label:
	var number := Label.new()
	number.text = digit
	# Keep the semantic label, but position its visible glyph using the rasterized ink.
	number.add_theme_color_override("font_color", Color.TRANSPARENT)
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	market_place(parent, number, badge)
	font = display_font if font == null else font
	var code := digit.unicode_at(0)
	var rid := font.get_rids()[0]
	var key := [rid, code, points]
	if not badge_ink.has(key):
		var server := TextServerManager.get_primary_interface()
		var glyph := server.font_get_glyph_index(rid, points, code, 0)
		var size_key := Vector2i(points, 0)
		server.font_render_glyph(rid, size_key, glyph)
		var ink := Rect2(server.font_get_glyph_offset(rid, size_key, glyph),
			server.font_get_glyph_size(rid, size_key, glyph))
		var atlas_index := server.font_get_glyph_texture_idx(rid, size_key, glyph)
		if atlas_index >= 0:
			var atlas := server.font_get_texture_image(rid, size_key, atlas_index)
			var uv := Rect2i(server.font_get_glyph_uv_rect(rid, size_key, glyph))
			var bounds := Rect2i()
			for y in uv.size.y:
				for x in uv.size.x:
					if atlas.get_pixel(uv.position.x + x, uv.position.y + y).a >= 0.5:
						var pixel := Rect2i(x, y, 1, 1)
						bounds = bounds.merge(pixel) if bounds.has_area() else pixel
			if bounds.has_area():
				var unit := ink.size / Vector2(uv.size)
				ink = Rect2(ink.position + Vector2(bounds.position) * unit, Vector2(bounds.size) * unit)
		badge_ink[key] = ink
	var ink: Rect2 = badge_ink[key]
	var baseline := badge.size / 2 - ink.get_center()
	number.set_meta("text_ink", Rect2(baseline + ink.position, ink.size))
	number.draw.connect(func(): font.draw_char(number.get_canvas_item(), baseline, code, points, color))
	return number


func hero_card_texture(id: String) -> Texture2D:
	for suffix in ["_card", "_portrait"]:
		var art := market_texture("cards/" + id + suffix)
		if art != null:
			return art
	return tex.get(id)


func hero_card_area(card: Rect2, enlarged := false) -> Rect2:
	var opening := Data.UI_CARD_OPENING
	var top := maxf(opening.position.y, Data.UI_CARD_BADGE.end.y + Data.UI_CARD_ART_GAP)
	var ribbon_top := Data.UI_HERO_NAME_RIBBON.position.y / 880.0 if enlarged else Data.UI_CARD_RIBBON.position.y
	var bottom := minf(opening.end.y, ribbon_top - Data.UI_CARD_ART_GAP)
	return Rect2(card.position + Vector2(opening.position.x, top) * card.size,
		Vector2(opening.size.x, bottom - top) * card.size)


var hero_name_frame_material: ShaderMaterial


func hero_name_frame(parent: Control, id: String, card: Rect2) -> TextureRect:
	var frame := market_art(parent, id, market_texture("lottery_frame"), card)
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	if frame.texture == null:
		return frame
	if hero_name_frame_material == null:
		# The scroll is baked into the frame. Enlarge its face uniformly, easing the
		# folded ends back into the fixed side rails and leaving the bottom rim intact.
		var shader := Shader.new()
		shader.code = """
			shader_type canvas_item;
			uniform float zoom;
			varying vec4 tint;
			void vertex() { tint = COLOR; }
			void fragment() {
				vec2 p = UV / TEXTURE_PIXEL_SIZE;
				float side = abs(p.x - 284.0);
				float shoulder = 144.0 * zoom;
				float inner = side / zoom;
				if (side > shoulder) {
					inner = mix(144.0, 237.0, (side - shoulder) / (237.0 - shoulder));
				}
				float x = mix(p.x, 284.0 + sign(p.x - 284.0) * inner,
					smoothstep(645.0, 668.0, p.y) * (1.0 - smoothstep(834.0, 856.0, p.y)));
				float y = 780.0 + (p.y - 752.0) / zoom;
				if (p.y < 668.0) {
					y = mix(620.0, 780.0 + (668.0 - 752.0) / zoom, clamp((p.y - 620.0) / 48.0, 0.0, 1.0));
				} else if (p.y > 840.0) {
					y = mix(780.0 + (840.0 - 752.0) / zoom, 856.0, clamp((p.y - 840.0) / 16.0, 0.0, 1.0));
				}
				float inside = 1.0 - smoothstep(184.0, 237.0, side);
				if (p.y > 620.0 && p.y < 856.0 && side < 237.0) {
					COLOR = texture(TEXTURE, vec2(x, mix(p.y, y, inside)) * TEXTURE_PIXEL_SIZE) * tint;
				}
			}"""
		hero_name_frame_material = ShaderMaterial.new()
		hero_name_frame_material.shader = shader
		hero_name_frame_material.set_shader_parameter("zoom", Data.UI_HERO_NAME_SCALE)
	frame.material = hero_name_frame_material
	var scale_by := card.size / frame.texture.get_size()
	var ribbon := Data.UI_HERO_NAME_RIBBON
	frame.set_meta("hero_name_ribbon", Rect2(ribbon.position * scale_by, ribbon.size * scale_by))
	return frame


func make_menu_hero(index: int, id: String) -> Control:
	var layer := Control.new()
	layer.name = id
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_card_host.add_child(layer)
	var hero: Dictionary = Data.CHARACTERS[index]
	var card := MENU_CARD_RECT
	var framed := market_texture("lottery_frame") != null
	var area := hero_card_area(card, framed)
	var art := market_art(layer, "HeroArt", hero_card_texture(hero.id), area)
	if art.texture == null:
		market_label(layer, hero.emoji, area, 150)
	var badge := Rect2(189, 176, 112, 76)
	var number := market_number(layer, str(index + 1), frame_badge(card, badge) if framed else badge, 50,
		MARKET_INK if framed else MARKET_CREAM)
	number.name = "HeroNumber"
	number.z_index = 2
	var ribbon := Rect2(271, 903, 358, 64) if framed else Rect2(211, 916, 478, 64)
	var points := 55 if framed else 42
	while display_font.get_string_size(hero.card_title, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > ribbon.size.x:
		points -= 1
	var title := market_label(layer, hero.card_title, ribbon, points,
		MARKET_INK if framed else MARKET_CREAM, framed)
	curve_card_title(title, card, true)
	title.name = "HeroTitle"
	title.z_index = 2
	return layer


func refresh_menu_fade() -> void:
	var progress := clampf(menu_card_elapsed / MENU_CARD_FADE, 0.0, 1.0)
	menu_card_front.modulate.a = progress if is_instance_valid(menu_card_back) else 1.0
	if is_instance_valid(menu_card_back):
		if progress >= 1.0:
			menu_card_host.remove_child(menu_card_back)
			menu_card_back.queue_free()
			menu_card_back = null
			menu_card_fading = false
		else:
			menu_card_back.modulate.a = 1.0 - progress


func advance_menu_card(dt: float) -> void:
	if state != "menu" or not is_instance_valid(menu_card_host):
		return
	menu_card_elapsed += dt
	var steps := floori((menu_card_elapsed + 0.000001) / Data.MENU_CARD_PERIOD)
	if steps > 0:
		menu_card_elapsed = maxf(0.0, menu_card_elapsed - steps * Data.MENU_CARD_PERIOD)
		clear_children(menu_card_host)
		menu_card_index = (menu_card_index + steps) % Data.CHARACTERS.size()
		menu_card_fading = menu_card_elapsed < MENU_CARD_FADE
		if menu_card_fading:
			menu_card_back = make_menu_hero(posmod(menu_card_index - 1, Data.CHARACTERS.size()), "MenuHeroOutgoing")
		else:
			menu_card_back = null
		menu_card_front = make_menu_hero(menu_card_index, "MenuHero")
	refresh_menu_fade()


func quit_game() -> void:
	save_lifetime_stats()
	get_tree().quit()


func show_intro() -> void:
	state = "intro"
	var page := market_root(true)
	market_art(page, "StudioLogo", market_texture("frontend/studio_logo"), Rect2(823, 136, 274, 274))
	market_art(page, "TitlePlaque", market_texture("title_plaque"), Rect2(332, 322, 1256, 477))
	var prompt := Control.new()
	prompt.name = "ContinuePrompt"
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	market_place(page, prompt, Rect2(625, 894, 670, 112))
	market_art(prompt, "Scroll", market_texture("shop/scroll_title"), Rect2(0, 0, 670, 112))
	market_label(prompt, "PULSA PARA CONTINUAR", Rect2(78, 16, 514, 78), 46, MARKET_INK, true)
	var blink := prompt.create_tween().set_loops()
	blink.tween_property(prompt, "modulate:a", 0.18, 0.52).set_delay(0.7)
	blink.tween_property(prompt, "modulate:a", 1.0, 0.33)


func show_menu() -> void:
	character_from_mode = false
	Engine.time_scale = 1.0
	paused = false
	state = "menu"
	banner_layer.show()
	options_from_pause = false
	boss_banner_pending = false
	banner_panel.hide()
	var page := market_root(true)
	market_place(page, make_panel(), MENU_CARD_RECT.grow(-8))
	menu_card_host = Control.new()
	menu_card_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(menu_card_host)
	menu_card_back = null
	if menu_card_fading:
		menu_card_back = make_menu_hero(posmod(menu_card_index - 1, Data.CHARACTERS.size()), "MenuHeroOutgoing")
	menu_card_front = make_menu_hero(menu_card_index, "MenuHero")
	refresh_menu_fade()
	hero_name_frame(page, "LoteriaFrame", MENU_CARD_RECT).z_index = 1
	var title := market_art(page, "TitlePlaque", market_texture("title_plaque"), Rect2(910, 121, 900, 312))
	if title.texture == null:
		market_label(page, "BROCHACHO", Rect2(title.position, title.size), 118, MARKET_GOLD, true)
	var index := 0
	for item in [["Play", "Jugar", open_mode_select], ["HowTo", "Cómo jugar", show_how_to],
			["Options", "Opciones", show_options], ["Statistics", "Estadísticas", show_stats_summary],
			["Quit", "Salir", quit_game]]:
		var button := make_button(item[0], item[1], item[2])
		button.add_theme_font_size_override("font_size", 44)
		market_place(page, button, Rect2(1108, 437 + index * 100, 504, 86))
		if index == 0:
			if not shop_art.is_empty():
				ornate_gold_button(button, 44)
			button.grab_focus()
		index += 1
	var plate := Rect2(1143, 947, 434, 69)
	var best_plate := make_panel("button_normal")
	market_place(page, best_plate, plate)
	var score_area := plate.grow_individual(-34, 0, -34, 0)
	var score := "MEJOR PUNTUACIÓN: %d" % maxi(best, stats.snapshot()["best_score"])
	market_label(page, score, score_area, fit_font_size(score, score_area.size.x, 29, 12, page.get_theme_font("font")),
		MARKET_GOLD).name = "BestScore"


func market_control_icon(body: String, width: int, height: int) -> Texture2D:
	var image := Image.new()
	image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">%s</svg>' % [width, height, body])
	return ImageTexture.create_from_image(image)


const OPTION_TABS := {"sound": "Sonido", "video": "Video", "controls": "Controles", "gameplay": "Jugabilidad"}
const CONTROL_CAPTIONS := {&"move_up": "Arriba", &"move_down": "Abajo",
	&"move_left": "Izquierda", &"move_right": "Derecha", &"pause": "Pausa",
	&"reroll": "REPETIR TIENDA"}
var binding_action := &""


func front_button_style(button: Button, stem: String, points: int, ink: Color) -> void:
	for part in ["normal", "hover", "pressed", "hover_pressed"]:
		var style := market_slice("frontend/" + stem, Vector4i.ZERO, MARKET_TEAL)
		for side in 4:
			style.set_content_margin(side, 8 if side in [SIDE_LEFT, SIDE_RIGHT] else 0)
		if part == "hover" and style is StyleBoxTexture:
			style.modulate_color = Color(1.12, 1.12, 1.10)
		button.add_theme_stylebox_override(part, style)
	for part in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(part, ink)
	button.add_theme_font_size_override("font_size", points)
	screen_gold_focus(button)


func frontend_line(parent: Control, point: Vector2, extent: Vector2) -> void:
	var line := ColorRect.new()
	line.color = Color("99784470")
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	market_place(parent, line, Rect2(point, extent))


func show_options() -> void:
	options_from_pause = state == "wave" and paused
	if not options_from_pause:
		state = "options"
	var page := market_root(true)
	var board := make_panel()
	market_place(page, board, Rect2(158, 225, 1604, 728))
	var paper := screen_parchment(board, Rect2(18, 190, 1568, 518))
	screen_ribbon(page, "OPCIONES", Rect2(570, 77, 780, 226), 88, true)
	var i := 0
	for tab in OPTION_TABS:
		var tab_id: String = "Tab" + tab.capitalize()
		var button := make_button(tab_id, OPTION_TABS[tab], select_options_tab.bind(tab))
		market_place(board, button, Rect2(166 + i * 321, 103, 310, 89))
		var panel := Control.new()
		panel.name = tab_id + "Content"
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		market_place(paper, panel, Rect2(78, 39, 1412, 440))
		i += 1
	var audio := page.find_child("TabSoundContent", true, false) as Control
	add_volume_option(audio, "Master", "Volumen general", 30)
	add_volume_option(audio, "Music", "Música", 162)
	add_volume_option(audio, "SFX", "Efectos", 294)
	for y in [122, 254]:
		frontend_line(audio, Vector2(29, y), Vector2(1354, 2))
	var display := page.find_child("TabVideoContent", true, false) as Control
	for y in [113, 209, 305]:
		frontend_line(display, Vector2(29, y), Vector2(1354, 2))
	market_toggle(display, "Fullscreen", "Pantalla completa (F11)", 35, settings["fullscreen"], set_fullscreen)
	var sizes := PackedStringArray()
	for size in WINDOW_RESOLUTIONS:
		sizes.append("%dx%d" % [size.x, size.y])
	var selector := market_selector(display, "Resolution", "Resolución de ventana", 131,
		sizes, settings["resolution"], set_resolution)
	selector.disabled = settings["fullscreen"]
	market_selector(display, "FpsLimit", "Límite de FPS", 227, PackedStringArray(["30", "60", "120", "Sin límite"]),
		FPS_LIMITS.find(settings["fps_limit"]), func(index: int): set_quality(FPS_LIMITS[index], "fps_limit"))
	market_toggle(display, "ShowFps", "Mostrar FPS", 323, settings["show_fps"], set_quality.bind("show_fps"))
	var gameplay := page.find_child("TabGameplayContent", true, false) as Control
	market_selector(gameplay, "ViewMode", "Vista de la arena", 50, PackedStringArray(VIEW_LABELS),
		VIEW_MODES.find(settings["view"]), set_view_mode)
	frontend_line(gameplay, Vector2(29, 120), Vector2(1354, 2))
	var hint := market_label(gameplay, "Acerca la cámara al personaje o encuadra toda la arena.",
		Rect2(29, 132, 1100, 54), 28, MARKET_INK)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	market_selector(gameplay, "AimMode", "Apuntado", 210, PackedStringArray(AIM_LABELS),
		AIM_MODES.find(settings.get("aim_mode", "auto")), func(index: int):
			settings["aim_mode"] = AIM_MODES[index]
			save_settings())
	build_binding_table(page.find_child("TabControlsContent", true, false))
	selection_button(page, "ResetBindings", "Restablecer", reset_binding_options, Rect2(1390, 971, 362, 82))
	var back := selection_button(page, "CloseOptions", "Atrás", close_options, Rect2(164, 971, 266, 82))
	market_label(page, "Los cambios se guardan automáticamente", Rect2(470, 981, 900, 64), 28)
	select_options_tab("sound")
	back.grab_focus()


func select_options_tab(tab: String) -> void:
	binding_action = &""
	for key in OPTION_TABS:
		var id: String = "Tab" + key.capitalize()
		var active: bool = key == tab
		var button := screen_ui.find_child(id, true, false) as Button
		front_button_style(button, "options_tab_active" if active else "options_tab_inactive", 38,
			MARKET_INK if active else MARKET_CREAM)
		screen_ui.find_child(id + "Content", true, false).visible = active
	screen_ui.find_child("ResetBindings", true, false).visible = tab == "controls"
	refresh_binding_caps()


const BINDING_ROW_HEIGHT := 58
const BINDING_TABLE_TOP := 62


# Rows scroll under a fixed header; the themed bar only appears when the actions overflow.
func build_binding_table(parent: Control, captions: Dictionary = CONTROL_CAPTIONS) -> ScrollContainer:
	var header := Rect2(836, 0, 420, 58)
	market_place(parent, make_panel("button_normal"), header)
	market_label(parent, "JUGADOR 1", header, 33, MARKET_CREAM, true)
	var scroll := ScrollContainer.new()
	scroll.name = "BindingScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.follow_focus = true
	market_scrollbar(scroll.get_v_scroll_bar())
	market_place(parent, scroll, Rect2(0, BINDING_TABLE_TOP, parent.size.x, parent.size.y - BINDING_TABLE_TOP))
	var rows := Control.new()
	rows.name = "BindingRows"
	rows.mouse_filter = Control.MOUSE_FILTER_PASS
	rows.custom_minimum_size.y = captions.size() * BINDING_ROW_HEIGHT
	scroll.add_child(rows)
	var i := 0
	for action in captions:
		var y := i * BINDING_ROW_HEIGHT
		frontend_line(rows, Vector2(29, y + 1), Vector2(1354, 2))
		market_field_label(rows, captions[action], Rect2(29, y + 4, 740, 52), 34)
		var key := make_button("Key_" + String(action), "", listen_for_binding.bind(action))
		key.accessibility_name = captions[action]
		market_place(rows, key, Rect2(956, y + 7, 180, 46))
		i += 1
	return scroll


func market_scrollbar(bar: ScrollBar) -> void:
	bar.custom_minimum_size.x = 16
	var track := market_flat(Color(MARKET_INK, 0.16), Color(MARKET_INK, 0.35), 1)
	bar.add_theme_stylebox_override("scroll", track)
	bar.add_theme_stylebox_override("scroll_focus", track)
	for pair in [["grabber", MARKET_TEAL], ["grabber_highlight", MARKET_TEAL.lightened(0.18)],
			["grabber_pressed", MARKET_GOLD.darkened(0.15)]]:
		bar.add_theme_stylebox_override(pair[0], market_flat(pair[1], MARKET_GOLD, 2))


func listen_for_binding(action: StringName) -> void:
	binding_action = action
	refresh_binding_caps()


func refresh_binding_caps() -> void:
	for action in CONTROL_CAPTIONS:
		var cap := screen_ui.find_child("Key_" + String(action), true, false) as Button
		var keys := InputMap.action_get_events(action)
		var listening: bool = action == binding_action
		cap.text = "PULSA UNA TECLA..." if listening else OS.get_keycode_string(keys[0].keycode).to_upper()
		cap.tooltip_text = "Tecla alternativa: " + OS.get_keycode_string(keys[1].keycode) if keys.size() > 1 else ""
		var width := 330.0 if listening else 144.0
		var points := fit_font_size(cap.text, width - 34, 27, 12, cap.get_theme_font("font"))
		front_button_style(cap, "keycap_listening" if listening else "keycap", points,
			MARKET_INK if listening else MARKET_CREAM)
		cap.position.x = 1046.0 - width / 2.0
		cap.size.x = width


func reset_binding_options() -> void:
	bindings.reset_defaults()
	binding_action = &""
	refresh_binding_caps()


func market_toggle(parent: Control, id: String, caption: String, y: int,
		enabled: bool, change: Callable) -> void:
	market_field_label(parent, caption, Rect2(29, y, 900, 61))
	var toggle := CheckButton.new()
	toggle.name = id
	toggle.accessibility_name = caption
	toggle.text = "SÍ" if enabled else "NO"
	toggle.toggled.connect(func(value: bool): toggle.text = "SÍ" if value else "NO")
	toggle.set_pressed_no_signal(enabled)
	toggle.toggled.connect(change)
	skin_button(toggle)
	for mode in ["normal", "hover", "pressed", "hover_pressed"]:
		var style := market_flat(MARKET_TEAL.lightened(0.10) if mode == "hover" else MARKET_TEAL, Color("997844"), 3)
		style.content_margin_left = 18
		style.content_margin_right = 10
		toggle.add_theme_stylebox_override(mode, style)
	var square := '<rect x="2" y="2" width="40" height="40" rx="7" fill="#203b40" stroke="#ad884c" stroke-width="3"/>'
	toggle.add_theme_icon_override("unchecked", market_control_icon(square, 44, 44))
	toggle.add_theme_icon_override("checked", market_control_icon(square +
		'<path d="M10 22l8 8 16-17" fill="none" stroke="#edbd64" stroke-width="5"/>', 44, 44))
	toggle.add_theme_font_size_override("font_size", 30)
	market_place(parent, toggle, Rect2(1250, y, 133, 61))


func market_field_label(parent: Control, caption: String, rect: Rect2, max_points := 36) -> void:
	var points := fit_font_size(caption.to_upper(), rect.size.x, max_points, 20, parent.get_theme_font("font"))
	market_label(parent, caption.to_upper(), rect, points, MARKET_INK).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT


func market_selector(parent: Control, id: String, title: String, y: int, choices: PackedStringArray,
		selected: int, change: Callable) -> OptionButton:
	market_field_label(parent, title, Rect2(29, y, 390, 61))
	var selector := OptionButton.new()
	selector.name = id
	selector.accessibility_name = title
	for choice in choices:
		selector.add_item(choice)
	selector.select(selected)
	selector.item_selected.connect(change)
	skin_button(selector)
	for mode in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var fill := MARKET_TEAL.lightened(0.1) if mode == "hover" else MARKET_TEAL
		if mode in ["pressed", "hover_pressed", "disabled"]:
			fill = fill.darkened(0.3)
		var style := market_flat(fill, MARKET_GOLD if mode == "focus" else Color("997844"), 3)
		style.draw_center = mode != "focus"
		style.content_margin_left = 18
		selector.add_theme_stylebox_override(mode, style)
	selector.add_theme_font_size_override("font_size", 30)
	selector.add_theme_constant_override("arrow_margin", 18)
	selector.add_theme_icon_override("arrow", market_control_icon('<path d="M1 2h22L12 14z" fill="#edbd64"/>', 24, 16))
	var popup := selector.get_popup()
	popup.add_theme_stylebox_override("panel", market_flat(MARKET_TEAL, MARKET_GOLD))
	popup.add_theme_stylebox_override("hover", market_flat(Color("405453"), MARKET_GOLD))
	popup.add_theme_color_override("font_color", MARKET_CREAM)
	popup.add_theme_color_override("font_hover_color", MARKET_GOLD)
	popup.add_theme_constant_override("v_separation", 12)
	market_place(parent, selector, Rect2(975, y, 408, 61))
	return selector


func add_volume_option(parent: Control, bus: String, caption: String, y: int) -> void:
	var glyphs := {
		"Master": "M22 40V8q8 6 19 9v9q-6-2-12-6v22c0 8-6 13-14 13-7 0-11-4-11-9 0-7 8-12 18-10z",
		"Music": "M19 37V13l34-7v33c0 7-6 12-13 12-6 0-10-3-10-8 0-6 7-11 16-10V20l-20 4v19c0 8-6 13-13 13-6 0-10-4-10-9 0-6 7-11 16-10z",
		"SFX": "M24 5q3 18 20 23-17 4-20 22Q21 32 4 28 21 23 24 5z M48 3q2 8 9 10-7 2-9 10-2-8-9-10 7-2 9-10z M46 35q2 8 9 10-7 2-9 10-2-8-9-10 7-2 9-10z",
	}
	var icon := market_control_icon('<path d="%s" fill="#e5ae54" stroke="#543921" stroke-width="2.5" stroke-linejoin="round"/>' % glyphs[bus], 60, 60)
	market_art(parent, bus + "VolumeIcon", icon, Rect2(32, y - 3, 60, 60))
	market_field_label(parent, caption, Rect2(110, y, 349, 54))
	var percent := market_label(parent, "%d%%" % settings[bus], Rect2(1287, y, 96, 54), 30, MARKET_INK)
	var slider := HSlider.new()
	slider.name = bus + "Volume"
	slider.focus_mode = Control.FOCUS_ALL
	slider.accessibility_name = caption
	percent.name = bus + "VolumePercent"
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = settings[bus]
	var track := market_flat(MARKET_TEAL, Color("8a663a"), 4)
	track.content_margin_top = 14
	track.content_margin_bottom = 14
	var fill := track.duplicate() as StyleBoxFlat
	fill.bg_color = MARKET_GOLD
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	var knob := '<circle cx="22" cy="22" r="19" fill="#edbd64" stroke="#211b15" stroke-width="3"/>'
	slider.add_theme_icon_override("grabber", market_control_icon(knob, 44, 44))
	slider.add_theme_icon_override("grabber_highlight", market_control_icon(knob +
		'<circle cx="22" cy="22" r="12" fill="none" stroke="#fff0c7" stroke-width="3"/>', 44, 44))
	slider.add_theme_stylebox_override("focus", market_flat(Color.TRANSPARENT, MARKET_GOLD, 3))
	market_place(parent, slider, Rect2(530, y + 5, 728, 44))
	slider.value_changed.connect(func(value: float):
		settings[bus] = int(value)
		percent.text = "%d%%" % int(value)
		apply_volume(bus)
		save_settings())


func close_options() -> void:
	binding_action = &""
	if options_from_pause:
		options_from_pause = false
		clear_ui()
		show_pause()
	else:
		show_menu()


class CurvedRibbonTitle extends Control:
	var ribbon: TextureRect
	var font: Font
	var paint_font: Font
	var points: int
	var outline: int
	var glyphs: Array[Dictionary] = []
	var caption := ""
	var half_width: float
	var ink_area := Rect2()
	var glyph_width_scale := 1.0
	var fill: Color
	var outline_color: Color

	func fit(label: Label, area: Rect2, texture_size: Vector2, center: float,
			source_radius: float, source_sag: float, safe_radius: float, ink_height_limit: float,
			readable := false) -> void:
		caption = label.text
		font = label.get_theme_font("font")
		fill = label.get_theme_color("font_color")
		outline = label.get_theme_constant("outline_size")
		outline_color = label.get_theme_color("font_outline_color") if readable else MARKET_INK
		var scale_by := area.size / texture_size
		position = area.position - label.position
		size = area.size
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		name = "CurvedTitle"
		var codes := caption.to_utf32_buffer().to_int32_array()
		if readable:
			var cream := Data.UI_HERO_NAME_FACE
			ink_area = Rect2(cream.position * scale_by, cream.size * scale_by)
			half_width = ink_area.size.x * 0.5
			fit_hero_name(codes, scale_by)
			return
		points = label.get_theme_font_size("font_size")
		half_width = safe_radius * scale_by.x
		var radius := source_radius * scale_by.x
		var sag := source_sag * scale_by.y
		var width := 0.0
		var ink := Vector2.ZERO
		while true:
			width = text_advance(codes)
			# Extra room for italic overhang and the rotated outline.
			var width_limit := half_width - outline - points * 0.17
			glyph_width_scale = minf(1.0, width_limit / maxf(1.0, width * 0.5))
			if glyph_width_scale >= 1.0 or points == 1:
				ink = ink_height(codes)
				if ink.y - ink.x + outline <= ink_height_limit * scale_by.y or points == 1:
					break
			points -= 1
		var baseline := center * scale_by.y - (ink.x + ink.y) * 0.5
		append_line(codes, width, baseline, radius, sag, false, 0)

	func fit_hero_name(codes: PackedInt32Array, scale_by: Vector2) -> void:
		var target := roundi(Data.UI_HERO_NAME_SHORT_POINTS * scale_by.x)
		var minimum := roundi(target * 24.0 / 30.0)
		var radius := Data.UI_CARD_SCROLL_RADIUS * Data.UI_HERO_NAME_SCALE * scale_by.x
		var sag := -6.0 * scale_by.y
		for candidate in range(target, 0, -1):
			points = candidate
			glyphs.clear()
			append_line(codes, text_advance(codes), 0.0, radius, sag, true, 0)
			var offset := ink_area.get_center().y - line_ink_bounds().get_center().y
			for glyph in glyphs:
				glyph.at.y += offset
			if ink_area.encloses(line_ink_bounds()):
				break
		if points < minimum:
			var single := glyphs.duplicate()
			if not fit_two_lines(scale_by.y, target, radius, sag):
				glyphs.assign(single)

	func text_advance(codes: PackedInt32Array) -> float:
		var width := 0.0
		for code in codes:
			width += font.get_char_size(code, points).x
		return width

	func fit_two_lines(scale_y: float, short_points: int, radius: float, sag: float) -> bool:
		var splits: Array[Array] = []
		for i in range(1, caption.length() - 1):
			if caption[i] == " ":
				splits.append([caption.left(i).to_utf32_buffer().to_int32_array(),
					caption.substr(i + 1).to_utf32_buffer().to_int32_array()])
		var single_points := points
		var gap := Data.UI_HERO_NAME_LINE_GAP * scale_y
		for candidate in range(short_points, single_points, -1):
			points = candidate
			var best_width := INF
			var best: Array[Dictionary] = []
			for split in splits:
				var first_width := text_advance(split[0])
				var second_width := text_advance(split[1])
				var widest := maxf(first_width, second_width)
				if widest >= best_width:
					continue
				glyphs.clear()
				append_line(split[0], first_width, 0.0, radius, sag, true, 0)
				append_line(split[1], second_width, 0.0, radius, sag, true, 1)
				var first := line_ink_bounds(0)
				var second := line_ink_bounds(1)
				var height := first.size.y + gap + second.size.y
				var top := ink_area.get_center().y - height * 0.5
				var offsets := Vector2(top - first.position.y, top + first.size.y + gap - second.position.y)
				for glyph in glyphs:
					glyph.at.y += offsets[glyph.line]
				if ink_area.encloses(line_ink_bounds()):
					best.assign(glyphs)
					best_width = widest
			if not best.is_empty():
				glyphs = best
				return true
		glyphs.clear()
		points = single_points
		return false

	func append_line(codes: PackedInt32Array, width: float, baseline: float, radius: float,
			sag: float, readable: bool, line: int) -> void:
		var x := -width * 0.5 * glyph_width_scale
		for code in codes:
			var half_advance := font.get_char_size(code, points).x * 0.5
			var u := x + half_advance * glyph_width_scale
			var angle := atan(2.0 * sag * u / (radius * radius))
			if readable:
				angle = clampf(angle, -PI / 30, PI / 30)
			glyphs.append({"code": code, "at": Vector2(u, baseline + sag * pow(u / radius, 2)),
				"angle": angle, "advance": half_advance, "line": line})
			x += 2.0 * half_advance * glyph_width_scale

	# Unlike line metrics, the ink bounds include the raised accents in CRÉDITOS and CÓMO.
	func ink_height(codes: PackedInt32Array) -> Vector2:
		var server := TextServerManager.get_primary_interface()
		var rid := font.get_rids()[0]
		var key := Vector2i(points, 0)
		var top := 0.0
		var bottom := 0.0
		for code in codes:
			var glyph := server.font_get_glyph_index(rid, points, code, 0)
			server.font_render_glyph(rid, key, glyph)
			var y := server.font_get_glyph_offset(rid, key, glyph).y
			top = minf(top, y)
			bottom = maxf(bottom, y + server.font_get_glyph_size(rid, key, glyph).y)
		return Vector2(top, bottom)

	func line_ink_bounds(line := -1) -> Rect2:
		var server := TextServerManager.get_primary_interface()
		var rid := font.get_rids()[0]
		var extents := Rect2()
		var key := Vector2i(points, 0)
		for glyph in glyphs:
			if line != -1 and glyph.line != line:
				continue
			var index := server.font_get_glyph_index(rid, points, glyph.code, 0)
			server.font_render_glyph(rid, key, index)
			var origin := Vector2(-glyph.advance, 0) + server.font_get_glyph_offset(rid, key, index)
			var ink := Rect2(origin, server.font_get_glyph_size(rid, key, index))
			if not ink.has_area():
				continue
			var transform := Transform2D(glyph.angle, Vector2(glyph_width_scale, 1.0), 0.0,
				Vector2(size.x * 0.5, 0) + glyph.at)
			var bounds: Rect2 = transform * ink.grow(outline if ink_area.has_area() else outline * 0.5)
			extents = extents.merge(bounds) if extents.has_area() else bounds
		return extents

	func text_overflow_bounds() -> Array:
		var safe := ink_area if ink_area.has_area() else Rect2(size.x / 2 - half_width, 0, half_width * 2, size.y)
		return [line_ink_bounds(), safe, caption, ink_area.has_area()]

	func _draw() -> void:
		for draw_outline in [true, false]:
			for glyph in glyphs:
				draw_set_transform(Vector2(size.x * 0.5, 0) + glyph.at, glyph.angle, Vector2(glyph_width_scale, 1.0))
				var start := Vector2(-glyph.advance, 0)
				if not draw_outline:
					paint_font.draw_char(get_canvas_item(), start, glyph.code, points, fill)
				elif outline > 0:
					paint_font.draw_char_outline(get_canvas_item(), start, glyph.code, points, outline, outline_color)
		draw_set_transform(Vector2.ZERO)


func ribbon_paint_font(font: Font) -> Font:
	if not ribbon_fonts.has(font):
		var variation := font as FontVariation
		var source := (variation.base_font if variation != null else font) as FontFile
		if source == null:
			return font
		# Keep the original raster metrics for fitting. Only rotated drawing uses MSDF.
		var paint := source.duplicate() as FontFile
		paint.multichannel_signed_distance_field = true
		paint.msdf_pixel_range = 16
		paint.msdf_size = 96
		if variation != null:
			var copy := variation.duplicate() as FontVariation
			copy.base_font = paint
			ribbon_fonts[font] = copy
		else:
			ribbon_fonts[font] = paint
	return ribbon_fonts[font]


func screen_ribbon(parent: Control, caption: String, area: Rect2, points: int, red := false) -> Label:
	var art := market_art(parent, "Ribbon", market_texture("hud/round_ribbon"), area)
	art.stretch_mode = TextureRect.STRETCH_SCALE
	if red:
		# Recolor the blue fabric without tinting the gold trim or the black outline.
		var shader := Shader.new()
		shader.code = """
			shader_type canvas_item;
			void fragment() {
				vec4 ink = texture(TEXTURE, UV);
				float cloth = smoothstep(0.0, 0.055, ink.b - ink.r);
				COLOR = vec4(mix(ink.rgb, ink.rgb * vec3(2.6, 0.67, 0.59), cloth), ink.a);
			}"""
		var material := ShaderMaterial.new()
		material.shader = shader
		art.material = material
	var label := market_label(parent, caption, Rect2(area.position, area.size * Vector2(1, 0.66)), points, MARKET_GOLD, red)
	label.add_theme_color_override("font_outline_color", MARKET_INK)
	label.add_theme_constant_override("outline_size", 8 if red else 4)
	if art.texture != null and (not red or (display_font != null and display_font != ThemeDB.fallback_font)):
		var curve := CurvedRibbonTitle.new()
		curve.ribbon = art
		curve.fit(label, art.get_rect(), art.texture.get_size(), Data.SCREEN_RIBBON_CENTER,
			Data.SCREEN_RIBBON_SAG_RADIUS, Data.SCREEN_RIBBON_SAG, Data.SCREEN_RIBBON_SAFE_RADIUS,
			Data.SCREEN_RIBBON_INK_HEIGHT)
		attach_curved_title(label, curve)
	return label


func curve_card_title(label: Label, frame: Rect2, readable := false) -> void:
	var texture := market_texture("lottery_frame")
	if readable:
		label.add_theme_font_override("font", hud_bold)
		label.add_theme_constant_override("outline_size", 1)
		label.add_theme_color_override("font_color", Color("2a1a10"))
		label.add_theme_color_override("font_outline_color", Color("fff1d6"))
	elif texture != null and display_font != null and display_font != ThemeDB.fallback_font:
		label.add_theme_font_override("font", display_font)
		label.add_theme_constant_override("outline_size", 0)
	else:
		return
	if texture == null:
		return
	var curve := CurvedRibbonTitle.new()
	curve.fit(label, frame, texture.get_size(), Data.UI_CARD_SCROLL_CENTER,
		Data.UI_CARD_SCROLL_RADIUS, Data.UI_CARD_SCROLL_SAG, Data.UI_CARD_SCROLL_RADIUS,
		Data.UI_CARD_SCROLL_INK_HEIGHT, readable)
	attach_curved_title(label, curve, readable)


func attach_curved_title(label: Label, curve: CurvedRibbonTitle, use_raster := false) -> void:
	# At the hero names' shallow angles, use the same hinted glyphs as the body text.
	curve.paint_font = curve.font if use_raster else ribbon_paint_font(curve.font)
	label.add_child(curve)
	label.self_modulate.a = 0.0  # The full caption stays on the original Label.


func screen_parchment(page: Control, area: Rect2) -> Panel:
	var frame := make_panel()
	var border := frame.get_theme_stylebox("panel") as StyleBoxTexture
	border.draw_center = false
	var paper := AtlasTexture.new()
	paper.atlas = market_texture("shop/scroll_title")
	paper.region = Rect2(66, 4, 498, 86)
	paper.filter_clip = true
	market_place(page, frame, area)
	var backing := market_art(frame, "Parchment", paper, Rect2(Vector2.ZERO, area.size).grow(-32))
	backing.stretch_mode = TextureRect.STRETCH_SCALE
	return frame


func screen_back(page: Control, id: String) -> void:
	var back := make_button(id, "Atrás", show_menu)
	if not shop_art.is_empty():
		shop_button_skin(back, "gold_button", 41, MARKET_INK)
		screen_gold_focus(back)
	market_place(page, back, Rect2(790, 956, 340, 96))
	back.grab_focus()


func screen_gold_focus(button: Button) -> void:
	var ring := market_flat(Color.TRANSPARENT, MARKET_GOLD, 3)
	ring.draw_center = false
	for side in 4:
		ring.set_expand_margin(side, 3)
	button.add_theme_stylebox_override("focus", ring)


func screen_has_frame() -> bool:
	return market_texture("panel") != null and market_texture("hud/round_ribbon") != null \
		and market_texture("shop/scroll_title") != null


func show_how_to() -> void:
	state = "help"
	sync_music()
	var icons: Array[Texture2D] = []
	for i in range(1, 7):
		icons.append(market_texture("screens/help_%d" % i))
	if screen_has_frame() and not icons.has(null):
		var page := market_root()
		var panel := screen_parchment(page, Rect2(346, 218, 1228, 724))
		panel.name = "HelpPanel"
		screen_ribbon(page, "CÓMO JUGAR", Rect2(582, 38, 756, 235), 91, true)
		var lessons := ["MUÉVETE CON WASD O LAS FLECHAS", "TUS ARMAS APUNTAN Y ATACAN SOLAS",
			"RECOGE FICHAS DORADAS: DAN MONEDAS Y EXPERIENCIA", "SUBE DE NIVEL Y ELIGE UNA MEJORA",
			"COMPRA ARMAS Y OBJETOS EN LA TIENDA", "SOBREVIVE 10 RONDAS Y VENCE AL JEFE FINAL"]
		for i in lessons.size():
			var row := Panel.new()
			row.name = "HelpRow%d" % (i + 1)
			row.add_theme_stylebox_override("panel", market_flat(Color("e9d8ac"), Color("b69a6d"), 2))
			market_place(panel, row, Rect2(97, 88 + i * 97, 1056, 74))
			market_art(row, "Icon", icons[i], Rect2(-20, -10, 94, 94))
			var badge := Panel.new()
			badge.add_theme_stylebox_override("panel", market_flat(Color("dbc292"), Color("a68a60")))
			market_place(row, badge, Rect2(83, 14, 48, 46))
			market_label(row, str(i + 1), Rect2(83, 14, 48, 46), 29, MARKET_INK).name = "Number"
			var lesson := market_label(row, lessons[i], Rect2(148, 0, 888, 74), 28, MARKET_INK)
			lesson.name = "Lesson"
			lesson.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		screen_back(page, "CloseHelp")
		return
	menu_card_host = null
	for id in ["Play", "HowTo", "Options", "Quit"]:
		var button := ui.find_child(id, true, false) as Button
		if button != null:
			button.focus_mode = Control.FOCUS_NONE
	var shade := ColorRect.new()
	shade.theme = ui_theme
	# The card's labels use z=2 so the reusable frame can sit between them and the art.
	shade.z_index = 3
	shade.color = Color(0.02, 0.035, 0.03, 0.88)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen_ui.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var body := pregame_column(center, 680)
	body.add_theme_constant_override("separation", 3)
	body.get_parent().name = "HelpPanel"
	add_label(body, "Cómo jugar", 34, HUD_GOLD)
	for line in [
		"WASD o flechas: muévete. La estadística Esquiva evita hasta el 60 % de los golpes.",
		"Elige Picante 0–5 antes de empezar. A mayor Picante, más fuertes y numerosos son los enemigos.",
		"Tus armas apuntan y atacan automáticamente.",
		"P o Esc: pausa o reanuda la ronda. F11: pantalla completa.",
		"En Opciones puedes cambiar la vista y la resolución de ventana.",
		"Recoge Tamales para recuperar PS.",
		"Recoge monedas para comprar armas u objetos. Las que dejes pasan a una reserva que duplica futuras recogidas hasta agotarse.",
		"Bloquear guarda la oferta. Repetir (R por defecto) cambia las demás: 3 monedas, luego +1.",
		"En la tienda, pulsa un arma equipada para combinar dos copias del mismo nivel o reciclarla. Conserva al menos un arma.",
		"Las fichas doradas dan monedas y XP. Cada nivel da +1 PS máximo.",
		"Fin de ronda: Recolección paga monedas y XP. Elige mejoras antes de ir a la tienda.",
		"Repetir mejoras cuesta 3 monedas, luego +1; se reinicia en cada nivel. Sobrevive %d rondas." % rounds_total,
		"En la última aparece uno de tres jefes: sal de las zonas rojas antes del ataque.",
	]:
		var label := add_label(body, line, 17)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pregame_button(body, "CloseHelp", "Atrás", show_menu).grab_focus()


var selected_mode := "short"
var character_from_mode := false


func open_mode_select() -> void:
	selected_mode = "standard" if rounds_total == Data.MODES["standard"] else "short"
	show_mode_select()


func show_mode_select() -> void:
	state = "select_mode"
	var page := selection_page("ELIGE TU MODO", show_menu, "ModeNext", "Siguiente", confirm_mode, true)
	var grid := selection_grid(page, "ModeGrid", 2, Vector2(506, 270), 68)
	var extent := Vector2(420, 576)
	for mode in Data.MODES:
		var short: bool = mode == "short"
		var caption := "MODO CORTO" if short else "MODO ESTÁNDAR"
		var tile := selection_card(grid, mode, extent, choose_mode.bind(mode, grid))
		tile.accessibility_name = "%s, %d rondas" % [caption, Data.MODES[mode]]
		var face := tile.get_node("Face") as Control
		market_place(face, make_panel(), Rect2(6, 7, 408, 563))
		market_art(face, "Frame", market_texture("lottery_frame"), Rect2(Vector2.ZERO, extent)).stretch_mode = TextureRect.STRETCH_SCALE
		market_art(face, "Emblem", market_texture("frontend/mode_" + mode), Rect2(63, 96, 294, 299))
		var title := Rect2(42, 41, 336, 70)
		market_art(face, "Scroll", market_texture("shop/scroll_title"), title).stretch_mode = TextureRect.STRETCH_SCALE
		market_label(face, caption, title, 41, MARKET_INK, true)
		var detail := Rect2(37, 384, 346, 132)
		market_art(face, "ModeDescription", market_texture("shop/scroll_title"), detail).stretch_mode = TextureRect.STRETCH_SCALE
		market_label(face, "%d RONDAS\n%s" % [Data.MODES[mode],
			"PARTIDAS RÁPIDAS" if short else "EL RETO COMPLETO"], detail.grow(-10), 34, MARKET_INK, true)
		var badge := market_art(face, "SelectedBadge", market_texture("shop/gold_button"), Rect2(74, 530, 272, 64))
		market_label(badge, "SELECCIONADO", Rect2(30, 7, 212, 49), 32, MARKET_INK, true)
	var footer := screen_parchment(page, Rect2(420, 901, 960, 144))
	market_label(footer, "¡SOBREVIVE AL MERCADO NOCTURNO Y DERROTA A LAS HORDAS DE ZOMBIS!",
		Rect2(48, 26, 864, 89), 28, MARKET_INK, true)
	choose_mode(selected_mode, grid)
	grid.get_node(selected_mode).grab_focus()


func choose_mode(mode: String, grid: GridContainer) -> void:
	selected_mode = mode
	select_tile(grid, mode)
	for tile in grid.get_children():
		tile.get_node("Face/SelectedBadge").visible = tile.name == mode


func confirm_mode() -> void:
	if set_mode(selected_mode):
		character_from_mode = true
		begin_selection()


func back_from_character() -> void:
	if character_from_mode:
		show_mode_select()
	else:
		show_menu()


const STATS_ROWS := [
	["kills_total", "Zombis eliminados", "frontend/enemy_zombie"], ["time_played_s", "Tiempo jugado", "atk_speed"],
	["longest_survived_s", "Mayor tiempo sobrevivido", "frontend/mode_short"], ["rounds_played", "Rondas jugadas", "melee_dmg"],
	["rounds_won", "Rondas ganadas", "screens/victory_result"], ["rounds_lost", "Rondas perdidas", "screens/defeat_result"],
	["damage_dealt", "Daño infligido", "dmg"], ["distance_walked", "Distancia recorrida", "speed"],
	["coins_earned", "Dinero obtenido", "hud/coin"], ["coins_spent", "Dinero gastado", "coin_gain"],
	["shop_rerolls", "Rerolls en tienda", "luck"], ["upgrade_rerolls", "Rerolls de mejoras", "xp_gain"],
]


func stats_count(value: int) -> String:
	var digits := str(value)
	for i in range(digits.length() - 3, 0, -3):
		digits = digits.insert(i, " ")
	return digits


func stats_value(key: String, value: Variant) -> String:
	if key in ["time_played_s", "longest_survived_s"]:
		var seconds := int(value)
		@warning_ignore("integer_division")
		var minutes := seconds / 60
		@warning_ignore("integer_division")
		var hours := minutes / 60
		if key == "time_played_s" or hours > 0:
			return "%02d:%02d:%02d" % [hours, minutes % 60, seconds % 60]
		return "%02d:%02d" % [minutes, seconds % 60]
	if key == "distance_walked":
		# T28 records arena world units, not a calibrated physical distance.
		return stats_count(int(value)) + " u"
	return stats_count(int(value))


func stats_page(title: String, back: Callable) -> Panel:
	var page := market_root(true)
	var paper := screen_parchment(page, Rect2(160, 230, 1600, 728))
	screen_ribbon(page, title, Rect2(497, 83, 926, 237), 77, true)
	selection_button(page, "StatsBack", "Atrás", back, Rect2(164, 975, 268, 82)).grab_focus()
	frontend_line(paper, Vector2(799, 105), Vector2(2, 529))
	return paper


func show_stats_summary() -> void:
	state = "stats_summary"
	var snapshot := stats.snapshot()
	var paper := stats_page("ESTADÍSTICAS", show_menu)
	for i in STATS_ROWS.size():
		var row: Array = STATS_ROWS[i]
		var x := 91 if i < 6 else 842
		var y := 116 + (i % 6) * 88
		var host: Control = paper
		if i == 0:
			var button := make_button("KillsDetails", "", show_stats_details)
			button.accessibility_name = "Zombis eliminados: " + stats_value(row[0], snapshot[row[0]])
			for part in ["normal", "hover", "pressed"]:
				button.add_theme_stylebox_override(part, StyleBoxEmpty.new())
			screen_gold_focus(button)
			market_place(paper, button, Rect2(x - 4, y, 689, 77))
			button.grab_focus()
			host = button
			x = 4
			y = 0
			market_label(host, "›", Rect2(648, 0, 30, 74), 49, MARKET_INK)
		var icon := market_texture(row[2]) if "/" in row[2] else stat_icon(row[2])
		market_art(host, "StatIcon", icon, Rect2(x, y + 5, 62, 62))
		market_field_label(host, row[1], Rect2(x + 76, y, 452, 74))
		var value := stats_value(row[0], snapshot[row[0]])
		var area := Rect2(x + 510, y, 136 if i == 0 else 166, 74)
		var label := market_label(host, value, area, fit_font_size(value, area.size.x, 38, 11, display_font), MARKET_INK, true)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.name = row[0]
		if i % 6 != 5:
			frontend_line(host, Vector2(x, y + 76), Vector2(675, 2))


func show_stats_details() -> void:
	state = "stats_details"
	var snapshot := stats.snapshot()
	var counts: Dictionary = snapshot["kills_by_enemy"]
	var maximum := 1
	for count in counts.values():
		maximum = maxi(maximum, count)
	var paper := stats_page("ZOMBIS ELIMINADOS", show_stats_summary)
	var ids := Data.ENEMIES.keys() + Data.BOSSES.keys()
	for i in ids.size():
		var id: String = ids[i]
		var x := 92 if i < 6 else 839
		var y := 93 + (i % 6) * 92
		var icon := market_texture("frontend/enemy_" + id)
		market_art(paper, "EnemyIcon_" + id, icon, Rect2(x + 4, y + 5, 68, 68))
		var title: String = Data.ENEMIES.get(id, Data.BOSSES.get(id))["name"]
		market_field_label(paper, title, Rect2(x + 91, y, 425, 42), 30)
		var value := stats_count(counts[id])
		var label := market_label(paper, value, Rect2(x + 507, y, 161, 42),
			fit_font_size(value, 161, 34, 11, display_font), MARKET_INK, true)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var bar := ProgressBar.new()
		bar.name = "Kills_" + id
		bar.show_percentage = false
		bar.max_value = maximum
		bar.value = counts[id]
		bar.add_theme_stylebox_override("background", market_flat(Color("8d7959"), MARKET_INK, 2))
		var fills := [Color("bc5433"), Color("d97b3c"), MARKET_GOLD, Color("a6ad66"), Color("8caa42"), MARKET_GOLD]
		bar.add_theme_stylebox_override("fill", market_flat(fills[i % fills.size()], MARKET_INK, 2))
		market_place(paper, bar, Rect2(x + 91, y + 46, 577, 25))
	var page := paper.get_parent() as Control
	var total := Rect2(674, 891, 572, 87)
	market_art(page, "TotalScroll", market_texture("shop/scroll_title"), total).stretch_mode = TextureRect.STRETCH_SCALE
	var caption := "TOTAL: " + stats_count(snapshot["kills_total"])
	market_label(page, caption, total.grow(-12), fit_font_size(caption, 460, 51, 13, display_font), MARKET_INK, true).name = "KillsTotal"


func begin_selection() -> void:
	selected_character = ""
	selected_weapon = ""
	selected_danger = settings["danger"]
	show_character_select()


func selection_layout(step_number: int, title: String, back: Callable) -> VBoxContainer:
	var vb := make_overlay(Color("0d1716"))
	vb.custom_minimum_size.x = 818
	var row := HBoxContainer.new()
	vb.add_child(row)
	pregame_button(row, "Back", "Atrás", selection_action("back", back)).custom_minimum_size.x = 100
	var heading := add_label(row, title, 36, HUD_GOLD)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var step_label := add_label(row, "%02d / 03" % step_number, 18, HUD_MUTED)
	step_label.custom_minimum_size.x = 100
	return vb


func selection_next(vb: VBoxContainer, id: String, title: String, action: Callable) -> Button:
	var button := pregame_button(vb, id, title, selection_action("confirm", action), true)
	button.size_flags_horizontal = Control.SIZE_SHRINK_END
	button.custom_minimum_size.x = 190
	return button


func selection_action(cue: String, action: Callable) -> Callable:
	return func():
		play_sfx(cue)
		action.call()


# Track the highlighted tile separately from the confirmed choice (hover only previews).
# Connect after initial focus/selection so opening a screen is quiet.
func wire_selection_cursor(grid: GridContainer, initial: String) -> void:
	grid.set_meta("cursor_tile", initial if not initial.is_empty() else str(grid.get_child(0).name))
	for tile: Button in grid.get_children():
		if tile.name == &"Random":
			continue
		var move := move_selection_cursor.bind(grid, str(tile.name))
		tile.mouse_entered.connect(move)
		tile.focus_entered.connect(move)


func move_selection_cursor(grid: GridContainer, id: String) -> void:
	if not grid.has_meta("cursor_tile") or grid.get_meta("cursor_tile") == id:
		return
	grid.set_meta("cursor_tile", id)
	play_sfx("cursor")


func selection_has_art(stems: Array) -> bool:
	for stem in stems + ["shop/stats_panel", "papel_picado_banner", "hud/round_ribbon", "shop/gold_button"]:
		if market_texture(stem) == null:
			return false
	return true


func selection_page(title: String, back: Callable, id: String, caption: String, forward: Callable,
		with_stalls := false) -> Control:
	var page := market_root(with_stalls)
	screen_ribbon(page, title, Rect2(498, 26, 924, 232), 83, true)
	selection_button(page, "Back", "Atrás", selection_action("back", back), Rect2(64, 972, 284, 76))
	selection_button(page, id, caption, selection_action("confirm", forward), Rect2(1410, 958, 446, 94), true)
	return page


func selection_button(page: Control, id: String, caption: String, action: Callable,
		area: Rect2, gold := false) -> Button:
	var button := make_button(id, caption, action)
	if gold:
		ornate_gold_button(button, 42)
	else:
		screen_gold_focus(button)
	market_place(page, button, area)
	return button


func selection_grid(page: Control, id: String, columns: int, origin: Vector2, gap: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.name = id
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", gap)
	grid.add_theme_constant_override("v_separation", gap)
	market_place(page, grid, Rect2(origin, Vector2.ZERO))
	return grid


func selection_card(grid: GridContainer, id: String, extent: Vector2, action: Callable,
		inset := Vector2.ZERO) -> Button:
	var button := Button.new()
	button.name = id
	button.toggle_mode = true
	button.custom_minimum_size = extent
	for part in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		button.add_theme_stylebox_override(part, StyleBoxEmpty.new())
	button.pressed.connect(action)
	grid.add_child(button)
	var face := Control.new()
	face.name = "Face"
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	market_place(button, face, Rect2(Vector2.ZERO, extent))
	var glow := Panel.new()
	glow.name = "SelectionGlow"
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ring := market_flat(Color.TRANSPARENT, MARKET_GOLD, 3)
	ring.draw_center = false
	ring.shadow_color = Color(1.0, 0.64, 0.18, 0.75)
	ring.shadow_size = 15
	glow.add_theme_stylebox_override("panel", ring)
	var edge := Rect2(inset, extent - 2 * inset)
	market_place(face, glow, edge.grow(3))
	var focus := Panel.new()
	focus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var outline := market_flat(Color.TRANSPARENT, MARKET_CREAM, 2)
	outline.draw_center = false
	focus.add_theme_stylebox_override("panel", outline)
	market_place(face, focus, edge.grow(5))
	focus.hide()
	button.focus_entered.connect(focus.show)
	button.focus_exited.connect(focus.hide)
	return button


func selection_detail(page: Control, id: String, area: Rect2) -> VBoxContainer:
	var panel := shop_panel(page, "stats_panel", area)
	var body := VBoxContainer.new()
	body.name = id
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var padding := Vector2(33, 13)
	market_place(panel, body, Rect2(padding, area.size - 2 * padding))
	return body


func selection_fit(label: Label, width: float, points: int, height := 0.0) -> void:
	var font := label.get_theme_font("font")
	while points > 10:
		var fits := true
		if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
			for line in label.text.split("\n"):
				fits = fits and font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x <= width
		if height > 0:
			var measured := font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, width, points)
			fits = fits and measured.y <= height
		if fits:
			break
		points -= 1
	label.add_theme_font_size_override("font_size", points)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_market_character_select() -> void:
	var page := selection_page(CHARACTER_SELECT_TITLE, back_from_character, "Next", "Siguiente", show_weapon_select)
	var grid := selection_grid(page, "CharacterGrid", 5, Vector2(140, 284), 25)
	var preview := selection_detail(page, "CharacterPreview", Rect2(342, 739, 1236, 199))
	preview.set_meta("market_selection", true)
	var next := page.get_node("Next") as Button
	next.disabled = selected_character.is_empty()
	var extent := Vector2(308, 421)
	for i in Data.CHARACTERS.size():
		var c: Dictionary = Data.CHARACTERS[i]
		var id: String = c["id"]
		var tile := selection_card(grid, id, extent, choose_character.bind(c, grid, preview, next))
		var face := tile.get_node("Face") as Control
		market_place(face, make_panel(), Rect2(10, 8, 288, 405))
		var card := Rect2(Vector2.ZERO, extent)
		market_art(face, "Portrait", hero_card_texture(id), hero_card_area(card, market_texture("lottery_frame") != null))
		hero_name_frame(face, "Loteria", card)
		var badge := Rect2(14, 12, 57, 55)
		if market_texture("lottery_frame") != null:
			badge = frame_badge(Rect2(Vector2.ZERO, extent), badge)
		market_number(face, str(i + 1), badge, 37, MARKET_INK).name = "Number"
		var title := market_label(face, c["card_title"], Rect2(51, 368, 206, 30), 24, MARKET_INK)
		selection_fit(title, 202, 24)
		title.size = Vector2(206, 30)
		title.name = "HeroTitle"
		curve_card_title(title, Rect2(Vector2.ZERO, extent), true)
		tile.mouse_entered.connect(show_character_preview.bind(preview, c))
		tile.mouse_exited.connect(restore_character_preview.bind(preview))
	selection_button(page, "Random", "⚄ Aleatorio",
		func(): choose_character(Data.CHARACTERS.pick_random(), grid, preview, next), Rect2(798, 972, 324, 76))
	select_tile(grid, selected_character)
	var selected := grid.get_node_or_null(NodePath(selected_character)) as Button
	(selected if selected != null else grid.get_child(0)).grab_focus()
	wire_selection_cursor(grid, selected_character)
	restore_character_preview(preview)


func show_market_character_preview(preview: VBoxContainer, c: Dictionary) -> void:
	if c.is_empty():
		add_label(preview, "Elige un personaje para ver sus estadísticas", 31, MARKET_GOLD)
		return
	add_label(preview, c["card_title"], 36, MARKET_GOLD).name = "PreviewName"
	var desc := add_label(preview, c["desc"], 25, MARKET_CREAM)
	desc.name = "PreviewDescription"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	preview.add_child(row)
	var stats: Dictionary = c["stats"]
	var damage := "ranged_dmg" if stats.has("ranged_dmg") else "dmg"
	var extra := "regen" if stats.has("regen") else ("atk_speed" if stats.has("atk_speed") else "armor")
	for key in ["hp", "speed", damage, extra]:
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", market_flat(MARKET_TEAL, MARKET_GOLD.darkened(0.28)))
		row.add_child(chip)
		var content := HBoxContainer.new()
		content.add_theme_constant_override("separation", 6)
		chip.add_child(content)
		add_stat_icon(content, key, 30)
		var value: float = stats.get(key, 0.0)
		var amount := str(roundi(Data.BASE_HP + value)) if key == "hp" else upgrade_value(key, value)
		add_label(content, "%s: %s  " % [Data.STATS[key][0], amount], 21, MARKET_CREAM)


func show_character_select() -> void:
	state = "select_character"
	if selection_has_art(["lottery_frame"]) and Data.CHARACTERS.all(func(c): return hero_card_texture(c.id) != null):
		show_market_character_select()
		return
	var vb := selection_layout(1, CHARACTER_SELECT_TITLE, back_from_character)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)
	var choices := pregame_column(row, 348, 442)
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	add_label(choices, "LOS CINCO GUERREROS", 16, HUD_MUTED)
	var grid := GridContainer.new()
	grid.name = "CharacterGrid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	choices.add_child(grid)
	add_label(choices, "Explora los retratos y confirma tu elección.", 15, HUD_MUTED)
	var preview := pregame_column(row, 392, 442)
	preview.alignment = BoxContainer.ALIGNMENT_CENTER
	preview.name = "CharacterPreview"
	var next := selection_next(vb, "Next", "Continuar", show_weapon_select)
	next.disabled = selected_character.is_empty()
	for c in Data.CHARACTERS:
		var id: String = c["id"]
		var tile := pregame_tile(grid, id, c["name"], tex.get(id), c["emoji"], Vector2(110, 138),
			choose_character.bind(c, grid, preview, next))
		tile.set_pressed_no_signal(id == selected_character)
		tile.mouse_entered.connect(show_character_preview.bind(preview, c))
		tile.mouse_exited.connect(restore_character_preview.bind(preview))
	pregame_tile(grid, "Random", "Al azar", null, "?", Vector2(110, 138),
		func(): choose_character(Data.CHARACTERS.pick_random(), grid, preview, next))
	restore_character_preview(preview)
	wire_selection_cursor(grid, selected_character)


func character_by_id(id: String) -> Dictionary:
	for c in Data.CHARACTERS:
		if c["id"] == id:
			return c
	return {}


func choose_character(c: Dictionary, grid: GridContainer, preview: VBoxContainer, next: Button) -> void:
	move_selection_cursor(grid, c["id"])
	if selected_character != c["id"]:
		selected_weapon = c["weapon"]
	selected_character = c["id"]
	select_tile(grid, selected_character)
	next.disabled = false
	show_character_preview(preview, c)


func select_tile(grid: GridContainer, id: String) -> void:
	for tile: Button in grid.get_children():
		var selected := tile.name == id
		tile.set_pressed_no_signal(selected)
		var face := tile.get_node_or_null("Face") as Control
		if face != null:
			face.position.y = -10 if selected else 0
			face.modulate = Color.WHITE if selected else Color(0.81, 0.81, 0.81)
			face.get_node("SelectionGlow").visible = selected
			if selected:
				tile.grab_focus()


func restore_character_preview(preview: VBoxContainer) -> void:
	show_character_preview(preview, character_by_id(selected_character))


func clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func show_character_preview(preview: VBoxContainer, c: Dictionary) -> void:
	clear_children(preview)
	if preview.has_meta("market_selection"):
		show_market_character_preview(preview, c)
		return
	if c.is_empty():
		add_label(preview, "FICHA DE PERSONAJE", 16, HUD_MUTED)
		pregame_art(preview, null, "?", Vector2(0, 162))
		add_label(preview, "¿Quién entra a la arena?", 26, HUD_GOLD)
		add_label(preview, "Pasa el cursor por un retrato para ver sus bonos.", 16, HUD_MUTED)
		return
	pregame_art(preview, tex.get(c["id"]), c["emoji"], Vector2(0, 150))
	add_label(preview, c["name"], 29, HUD_GOLD).name = "PreviewName"
	var desc := add_label(preview, c["desc"], 16)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var labels := {"hp": "PS máximos", "speed": "% de velocidad", "atk_speed": "% de velocidad de ataque",
		"dmg": "% de daño", "melee_dmg": "% de daño cuerpo a cuerpo",
		"ranged_dmg": "% de daño a distancia", "regen": "PS/s de regeneración"}
	if c["stats"].is_empty():
		add_label(preview, "Sin modificadores", 16, HUD_MUTED)
	for stat in c["stats"]:
		var value: float = c["stats"][stat]
		var amount := value if stat in ["hp", "regen"] else value * 100.0
		add_label(preview, "%+d %s" % [roundi(amount), labels[stat]], 17,
			Color("a6e695") if value > 0.0 else Color("ff9a92"))
	add_label(preview, "ARSENAL", 14, HUD_MUTED)
	var icons := HBoxContainer.new()
	icons.alignment = BoxContainer.ALIGNMENT_CENTER
	preview.add_child(icons)
	for wid in c["weapons"]:
		var slot := CenterContainer.new()
		slot.tooltip_text = Data.WEAPONS[wid]["name"]
		pause_box(icons, Color("202f2d"), 3).add_child(slot)
		pregame_art(slot, weapon_icons.get(wid), Data.WEAPONS[wid]["emoji"], Vector2(34, 34))


func show_weapon_select() -> void:
	var c := character_by_id(selected_character)
	if c.is_empty():
		show_character_select()
		return
	state = "select_weapon"
	if selected_weapon not in c["weapons"]:
		selected_weapon = c["weapon"]
	if selection_has_art(["shop/common_card", "shop/class_chip", "shop/stats_panel"]):
		show_market_weapon_select(c)
		return
	var vb := selection_layout(2, "Elige tu arma inicial", show_character_select)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)
	var choices := pregame_column(row, 460, 360)
	add_label(choices, c["name"], 22, HUD_GOLD)
	var grid := GridContainer.new()
	grid.name = "WeaponGrid"
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	choices.add_child(grid)
	add_label(choices, "Las demás armas aparecen en la tienda.", 15, HUD_MUTED)
	var preview := pregame_column(row, 280, 360)
	for wid: String in c["weapons"]:
		var w: Dictionary = Data.WEAPONS[wid]
		pregame_tile(grid, wid, w["name"], large_weapon_icon(wid), w["emoji"], Vector2(109, 139),
			choose_weapon.bind(wid, grid, preview))
	choose_weapon(selected_weapon, grid, preview)
	selection_next(vb, "Next", "Continuar", show_danger_select)
	wire_selection_cursor(grid, selected_weapon)


func show_market_weapon_select(c: Dictionary) -> void:
	var page := selection_page("ELIGE TU ARMA INICIAL", show_character_select, "Next", "Comenzar", show_danger_select)
	var grid := selection_grid(page, "WeaponGrid", 4, Vector2(64, 278), 22)
	var preview := selection_detail(page, "WeaponPreview", Rect2(1344, 271, 511, 669))
	preview.set_meta("market_selection", true)
	var extent := Vector2(298, 318)
	var common := market_texture("shop/common_card")
	var strip := AtlasTexture.new()
	strip.atlas = common
	strip.region = Rect2(0, 0, 330, 235)
	strip.filter_clip = true
	var paper := AtlasTexture.new()
	paper.atlas = common
	paper.region = Rect2(0, 235, 330, 265)
	paper.filter_clip = true
	for id: String in c["weapons"]:
		var w: Dictionary = Data.WEAPONS[id]
		var card := selection_card(grid, id, extent, choose_weapon.bind(id, grid, preview))
		var face := card.get_node("Face") as Control
		var common_frame := market_art(face, "CommonFrame", strip, Rect2(0, 0, 298, 242))
		common_frame.stretch_mode = TextureRect.STRETCH_SCALE
		market_art(face, "NameStrip", paper, Rect2(0, 242, 298, 76)).stretch_mode = TextureRect.STRETCH_SCALE
		market_label(face, "COMÚN", Rect2(75, 1, 148, 41), 25).set_meta("text_frame", common_frame)
		selection_icon(face, large_weapon_icon(id), w["emoji"], Rect2(51, 50, 196, 185))
		var title := market_label(face, w["name"].to_upper(), Rect2(15, 244, 268, 38), 26, MARKET_INK)
		selection_fit(title, 264, 26)
		title.size = Vector2(268, 38)
		shop_panel(face, "class_chip", Rect2(55, 285, 188, 29))
		market_label(face, weapon_select_type(w), Rect2(55, 285, 188, 29), 18)
	choose_weapon(selected_weapon, grid, preview)
	wire_selection_cursor(grid, selected_weapon)


func weapon_select_type(w: Dictionary) -> String:
	return "CUERPO A CUERPO" if w["type"] == "melee" else "A DISTANCIA"


func selection_icon(parent: Control, icon: Texture2D, fallback: String, area: Rect2) -> void:
	if icon != null:
		var image := market_art(parent, "Icon", icon, area)
		if icon.resource_path.begins_with(WEAPON_ICON_HIRES_DIR):
			image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	else:
		market_label(parent, fallback, area, 64).mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_market_weapon_preview(preview: VBoxContainer, w: Dictionary) -> void:
	var title := add_label(preview, w["name"], 35, MARKET_GOLD)
	title.name = "PreviewName"
	selection_fit(title, preview.size.x - 8, 35)
	var portrait := Control.new()
	portrait.custom_minimum_size = Vector2(248, 235)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	preview.add_child(portrait)
	shop_panel(portrait, "slot", Rect2(0, 0, 248, 232))
	selection_icon(portrait, large_weapon_icon(w["id"]), w["emoji"], Rect2(18, 13, 212, 204))
	var kind: Dictionary = Data.WEAPON_CLASSES[w["class"]]
	var lines := [["dmg", "", "Daño: %s" % w["dmg"], MARKET_CREAM],
		["atk_speed", "◷", "Recarga: %.2f s" % w["cd"], MARKET_CREAM],
		["", "◎", "Alcance: %s px" % w["range"], MARKET_CREAM],
		["", "", "CLASE: %s" % kind["name"].to_upper(), MARKET_CREAM]]
	for i in lines.size():
		var info: Array = lines[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var chip := PanelContainer.new()
		if i == lines.size() - 1:
			chip.add_theme_stylebox_override("panel", class_chip_style(6))
		else:
			var style := market_flat(MARKET_TEAL, MARKET_GOLD.darkened(0.45))
			style.content_margin_top = 6
			style.content_margin_bottom = 6
			chip.add_theme_stylebox_override("panel", style)
		preview.add_child(chip)
		chip.add_child(row)
		if i == lines.size() - 1:
			add_class_icon(row, w["class"], 27)
		elif info[0] != "":
			add_stat_icon(row, info[0], 27)
		else:
			add_label(row, info[1], 25)
		add_label(row, info[2], 26, info[3]).name = "WeaponStat%d" % i
	var details := weapon_effects(w)
	if w["type"] != "melee":
		details.insert(0, "Velocidad: %s px/s · Perdigones: %d" % [w["speed"], w["pellets"]])
	var note := add_label(preview, "\n".join(details) if not details.is_empty() else "Sin efecto especial", 20)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func choose_weapon(id: String, grid: GridContainer, preview: VBoxContainer) -> void:
	move_selection_cursor(grid, id)
	selected_weapon = id
	select_tile(grid, id)
	clear_children(preview)
	var w: Dictionary = Data.WEAPONS[id]
	if preview.has_meta("market_selection"):
		show_market_weapon_preview(preview, w)
		return
	var melee: bool = w["type"] == "melee"
	pregame_art(preview, large_weapon_icon(id), w["emoji"], Vector2(0, 105))
	var title := add_label(preview, w["name"], 25, HUD_GOLD)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_label(preview, "Cuerpo a cuerpo" if melee else "A distancia", 16, HUD_MUTED)
	add_label(preview, "Daño: %s   ·   Recarga: %.2f s" % [w["dmg"], w["cd"]], 17)
	add_label(preview, "Alcance: %s px" % w["range"], 17)
	if not melee:
		add_label(preview, "Velocidad: %s px/s · Perdigones: %d" % [w["speed"], w["pellets"]], 15)
	var effects := weapon_effects(w)
	var effect := add_label(preview, "\n".join(effects) if not effects.is_empty() else "Sin efecto especial", 16, HUD_MUTED)
	effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func weapon_effects(w: Dictionary) -> PackedStringArray:
	var effects: PackedStringArray = []
	if w.has("stun"): effects.append("Aturde durante %s s." % w["stun"])
	if w.has("burn"): effects.append("Quema %s s (%s de daño/s)." % [w["burn"], w["burn_dps"]])
	if w.has("slow"): effects.append("Ralentiza durante %s s." % w["slow"])
	if w.has("heal_on_hit"): effects.append("Cura %s PS al acertar." % w["heal_on_hit"])
	if w.get("returns", false): effects.append("Regresa e impacta de vuelta.")
	if w["id"] == "pinas":
		effects.append("Explota al primer impacto (radio: %d px)." % w["explode"])
	elif w.get("explode", 0) > 0:
		effects.append("Explosión de %s px de radio." % w["explode"])
	if w.get("pierce", 0) > 0: effects.append("Perforación: %s." % w["pierce"])
	if w["type"] == "melee" and w["arc"] == 360.0: effects.append("Golpea en un arco de 360°.")
	return effects


func show_danger_select() -> void:
	if not Data.WEAPONS.has(selected_weapon):
		show_weapon_select()
		return
	state = "select_danger"
	var stems := ["cards/card_frame_1"]
	for i in Data.DANGER.size():
		stems.append("screens/picante_%d" % (i + 1))
	if selection_has_art(stems):
		show_market_danger_select()
		return
	var vb := selection_layout(3, "ELIGE TU PICANTE", show_weapon_select)
	add_label(vb, "%s  /  %s" % [character_by_id(selected_character)["name"],
		Data.WEAPONS[selected_weapon]["name"]], 18, HUD_MUTED)
	var grid := GridContainer.new()
	grid.name = "DangerGrid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	vb.add_child(grid)
	for danger in Data.DANGER.size():
		var card := pregame_button(grid, "Danger%d" % danger, "", choose_danger.bind(danger, grid))
		card.custom_minimum_size = Vector2(272, 155)
		card.toggle_mode = true
		var body := VBoxContainer.new()
		card.add_child(body)
		body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		body.offset_left = 12
		body.offset_right = -12
		body.alignment = BoxContainer.ALIGNMENT_CENTER
		body.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_label(body, danger_text(danger), 22, HUD_GOLD).mouse_filter = Control.MOUSE_FILTER_IGNORE
		var desc := add_label(body, Data.DANGER[danger]["desc"], 14)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	select_tile(grid, "Danger%d" % selected_danger)
	grid.get_child(selected_danger).grab_focus()
	add_label(vb, "Flechas o mando para navegar  ·  Teclas 0–%d para elegir" % (Data.DANGER.size() - 1),
		15, HUD_MUTED)
	selection_next(vb, "Begin", "¡Empezar!",
		func(): new_run(selected_character, selected_weapon, selected_danger))
	wire_selection_cursor(grid, "Danger%d" % selected_danger)


func show_market_danger_select() -> void:
	var page := selection_page("ELIGE TU PICANTE", show_weapon_select, "Begin", "Empezar",
		func(): new_run(selected_character, selected_weapon, selected_danger))
	var grid := selection_grid(page, "DangerGrid", 6, Vector2(103, 271), 15)
	var panel := selection_detail(page, "DangerPreview", Rect2(342, 733, 1236, 209))
	add_label(panel, "", 33, MARKET_GOLD).name = "DangerName"
	var description := add_label(panel, "", 18, MARKET_CREAM)
	description.name = "DangerDescription"
	description.add_theme_constant_override("line_spacing", 0)
	var extent := Vector2(273, 445)
	var hues := [Color("7bba6a"), Color("b1c65a"), Color("f7a24d"), Color("fa793d"), Color("ff5945"), Color("ff392a")]
	for i in Data.DANGER.size():
		var card := selection_card(grid, "Danger%d" % i, extent, choose_danger.bind(i, grid), Vector2(17, 28))
		var face := card.get_node("Face") as Control
		var heat := GradientTexture2D.new()
		heat.gradient = Gradient.new()
		heat.gradient.colors = PackedColorArray([hues[i], hues[i].darkened(0.78)])
		heat.fill = GradientTexture2D.FILL_RADIAL
		heat.fill_from = Vector2(0.5, 0.5)
		heat.fill_to = Vector2(1.0, 1.0)
		market_art(face, "Heat", heat, Rect2(53, 41, 167, 167)).stretch_mode = TextureRect.STRETCH_SCALE
		market_art(face, "Loteria", market_texture("cards/card_frame_1"), Rect2(Vector2.ZERO, extent)).stretch_mode = TextureRect.STRETCH_SCALE
		market_art(face, "Emblem", market_texture("screens/picante_%d" % (i + 1)), Rect2(63, 53, 147, 147))
		var badge := Panel.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", market_flat(MARKET_CREAM, MARKET_GOLD, 2))
		market_place(face, badge, Rect2(28, 41, 39, 40))
		market_number(badge, str(i), Rect2(0, 0, 39, 40), 28, MARKET_INK).name = "Number"
		market_label(face, Data.DANGER[i]["name"].to_upper(), Rect2(37, 199, 199, 36), 26, MARKET_INK)
		var area := Rect2(39, 261, 195, 119)
		var rules := market_label(face, Data.DANGER[i]["desc"], area, 17)
		rules.name = "Rules"
		rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rules.add_theme_constant_override("line_spacing", 0)
		selection_fit(rules, area.size.x, 17, area.size.y)
		rules.size = area.size
	show_danger_preview(selected_danger, grid)
	wire_selection_cursor(grid, "Danger%d" % selected_danger)


func show_danger_preview(danger: int, grid: GridContainer) -> void:
	select_tile(grid, "Danger%d" % danger)
	var panel := grid.get_parent().find_child("DangerPreview", true, false)
	if panel != null:
		var title := panel.get_node("DangerName") as Label
		title.text = danger_text(danger).to_upper()
		var description := panel.get_node("DangerDescription") as Label
		description.text = Data.DANGER[danger]["desc"]
		var safe_height: float = panel.size.y - 24.0 - title.get_minimum_size().y - panel.get_theme_constant("separation")
		selection_fit(description, panel.size.x, 18, safe_height)


func choose_danger(danger: int, grid: GridContainer) -> void:
	move_selection_cursor(grid, "Danger%d" % danger)
	selected_danger = danger
	show_danger_preview(danger, grid)
	if settings["danger"] != danger:
		settings["danger"] = danger
		save_settings()


func danger_text(danger: int) -> String:
	return "Picante %d · %s" % [danger, Data.DANGER[danger]["name"]]



const STAT_POSITIVE := Color("a7e6ae")
const STAT_NEGATIVE := Color("ff9d98")


func stat_color(value: float) -> Color:
	return STAT_POSITIVE if value > 0 else (STAT_NEGATIVE if value < 0 else Color.WHITE)


func roll_upgrades(previous_first := "") -> void:
	var pool := Data.UPGRADES.duplicate()
	var offers := []
	for i in mini(4, pool.size()):
		var index := upgrade_rng.randi_range(0, pool.size() - 1)
		if i == 0 and pool.size() > 1 and pool[index]["id"] == previous_first:
			index = (index + upgrade_rng.randi_range(1, pool.size() - 1)) % pool.size()
		var card: Dictionary = pool.pop_at(index).duplicate(true)
		var tier := Data.upgrade_tier(run["wave"], run["bonus"]["luck"], upgrade_rng.randf())
		card["tier"] = tier
		for key in card["mods"]:
			card["mods"][key] *= tier
		offers.append(card)
	run["upgrade_offers"] = offers


func open_upgrade_choice() -> void:
	state = "levelup"
	run["rerolls"] = 0
	run["msg"] = ""
	roll_upgrades()
	show_levelup()


func choose_upgrade(index: int) -> bool:
	if state != "levelup" or index < 0 or index >= run["upgrade_offers"].size():
		return false
	var choice: Dictionary = run["upgrade_offers"][index]
	apply_stat_mods(choice["mods"])
	choice["level"] = run["pending_upgrades"].pop_front()
	run["upgrades"].append(choice)
	run["upgrade_offers"] = []
	play_sfx("buy")
	if run["pending_upgrades"].is_empty():
		finish_wave_rewards()
	else:
		open_upgrade_choice()
	return true


func upgrade_reroll_cost() -> int:
	return repeat_cost(run["rerolls"]) if state == "levelup" else 0


func reroll_upgrade() -> bool:
	if state != "levelup":
		return false
	var cost := upgrade_reroll_cost()
	if run["coins"] < cost:
		run["msg"] = "No te alcanza para repetir."
		play_sfx("error")
		show_levelup()
		return false
	spend_coins(cost)
	stats.add("upgrade_rerolls")
	run["rerolls"] += 1
	roll_upgrades(run["upgrade_offers"][0]["id"])
	run["msg"] = ""
	play_sfx("click")
	show_levelup()
	return true


const UPGRADE_CARD_SIZE := Vector2(312, 468)
const UPGRADE_CARD_GAP := 32.0
var card_frame_dir := "res://assets/ui/cards"


func upgrade_plate(parent: Control, rect: Rect2, fill: Color, edge: Color, width := 3) -> void:
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", market_flat(fill, edge, width))
	market_place(parent, panel, rect)


func upgrade_value(key: String, value: float) -> String:
	return Data.stat_value(key, value).replace(".0 %", "%").replace(" %", "%").replace(".0/s", "/s").trim_suffix(".0")


func stat_icon(key: String) -> Texture2D:
	var path := stat_icon_dir.path_join(key + ".png")
	return load(path) as Texture2D if ResourceLoader.exists(path, "Texture2D") else null


func add_stat_icon(row: HBoxContainer, key: String, points: float) -> TextureRect:
	var texture := stat_icon(key)
	if texture == null:
		return null
	var icon := TextureRect.new()
	icon.name = "StatIcon_" + key
	icon.texture = texture
	icon.custom_minimum_size = Vector2.ONE * points
	icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	return icon


func upgrade_effect_line(row: HBoxContainer, label_text: String, delta: String,
		preview: String, tint: Color, points: int, width: float) -> RichTextLabel:
	var effects := RichTextLabel.new()
	effects.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effects.bbcode_enabled = true
	effects.scroll_active = false
	effects.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	effects.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	effects.add_theme_color_override("default_color", MARKET_CREAM)
	effects.fit_content = true
	effects.autowrap_mode = TextServer.AUTOWRAP_OFF
	effects.text = "%s [color=#%s]%s[/color]" % [label_text, tint.to_html(false), delta]
	if not preview.is_empty():
		effects.text += "\n[color=#dcc496]%s[/color]" % preview
	row.add_child(effects)
	for font_size in range(points, 13, -1):
		effects.add_theme_font_size_override("normal_font_size", font_size)
		if effects.get_content_width() <= width:
			break
	return effects


func upgrade_effects(button: Button, card: Dictionary, index: int, box: Rect2, framed: bool) -> void:
	var mods: Dictionary = card["mods"]
	if not framed:
		upgrade_plate(button, box, Color("28221e"), Color("8c704e"), 2)
	var rows := VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.alignment = BoxContainer.ALIGNMENT_CENTER
	market_place(button, rows, box.grow(-4))
	for key in mods:
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		rows.add_child(row)
		var icon := add_stat_icon(row, key, 28.0 if mods.size() == 1 else 23.0)
		var available := box.size.x - 8
		if icon != null:
			available -= icon.custom_minimum_size.x + row.get_theme_constant("separation")
		var preview := ""
		var delta: float = mods[key]
		if mods.size() == 1:
			var before := max_hp() if key == "hp" else effective_stat(key)
			var after := max_hp(delta) if key == "hp" else before + delta
			preview = "%s -> %s" % [upgrade_value(key, before).trim_prefix("+"), upgrade_value(key, after).trim_prefix("+")]
		var effects := upgrade_effect_line(row, Data.STATS[key][0], upgrade_value(key, delta),
			preview, stat_color(delta), 21 if mods.size() == 1 else 17, available if framed else 219.0)
		if key == mods.keys()[0]:
			effects.name = "UpgradeEffects%d" % index


func make_upgrade_card(card: Dictionary, index: int, texture: Texture2D) -> Button:
	var tier: int = card["tier"] - 1
	# IV is red in the level-up mockup; the shop palette remains unchanged.
	var accent: Color = Color("ff7770") if tier == 3 else Data.RARITY_COLORS[tier]
	var fill := accent.darkened(0.66)
	var button := Button.new()
	button.name = "ChooseUpgrade%d" % index
	button.tooltip_text = "Elegir: " + card["name"]
	button.pivot_offset = UPGRADE_CARD_SIZE / 2.0
	button.pressed.connect(choose_upgrade.bind(index))
	for mode in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var down: bool = mode in ["pressed", "hover_pressed"]
		if texture != null and mode != "focus":
			var art := StyleBoxTexture.new()
			art.texture = texture
			art.modulate_color = Color(0.71, 0.71, 0.71) if down else (Color(1.12, 1.12, 1.12) if mode == "hover" else Color.WHITE)
			button.add_theme_stylebox_override(mode, art)
			continue
		var style := market_flat(fill.darkened(0.38) if down else fill, accent if mode == "normal" else MARKET_GOLD, 5)
		style.set_corner_radius_all(21)
		style.shadow_color = Color(0, 0, 0, 0.48)
		style.shadow_size = 6 if mode != "focus" else 0
		style.shadow_offset = Vector2(0, 5)
		style.draw_center = mode != "focus"
		button.add_theme_stylebox_override(mode, style)
	var refresh := func():
		if button.has_meta("lift"):
			(button.get_meta("lift") as Tween).kill()
		var target := 1.03 if button.is_hovered() or button.has_focus() else 1.0
		var lift := button.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		button.set_meta("lift", lift)
		lift.tween_property(button, "scale", Vector2.ONE * target, 0.11)
	button.mouse_entered.connect(refresh)
	button.mouse_exited.connect(refresh)
	button.focus_entered.connect(refresh)
	button.focus_exited.connect(refresh)
	return button


func card_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position * UPGRADE_CARD_SIZE, rect.size * UPGRADE_CARD_SIZE)


func decorate_upgrade_card(button: Button, card: Dictionary, index: int, framed: bool) -> void:
	var badge := Rect2(20, 24, 60, 50)
	var slot := Rect2(48, 53, 214, 214)
	var ribbon := Rect2(23, 271, 264, 46)
	var tier_box := Rect2(62, 409, 186, 32)
	var effects := Rect2(25, 322, 260, 84)
	if framed:
		var center := Data.CARD_ICON_CENTER * UPGRADE_CARD_SIZE
		var radius := Data.CARD_ICON_RADIUS * UPGRADE_CARD_SIZE.x
		var side := radius * 1.84
		slot = Rect2(center - Vector2.ONE * side / 2, Vector2.ONE * side)
		# Back the transparent opening so background lights do not compete with the icon.
		var well := Panel.new()
		var lining := market_flat(Color("142629"), Color.TRANSPARENT, 0)
		var well_radius := ceili(radius) + 6
		lining.set_corner_radius_all(well_radius)
		well.add_theme_stylebox_override("panel", lining)
		well.mouse_filter = Control.MOUSE_FILTER_IGNORE
		well.show_behind_parent = true
		var offset := Vector2.ONE * well_radius
		market_place(button, well, Rect2(center - offset, offset * 2))
		badge = Rect2(50, 68, 36, 36)
		var chip := Panel.new()
		var medallion := market_flat(Color("20292a"), MARKET_GOLD, 2)
		medallion.set_corner_radius_all(18)
		chip.add_theme_stylebox_override("panel", medallion)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		market_place(button, chip, badge)
		ribbon = card_rect(Data.CARD_NAME_RECT)
		var panel := card_rect(Data.CARD_TEXT_RECT)
		tier_box = Rect2(panel.position, Vector2(panel.size.x, 32))
		effects = Rect2(panel.position + Vector2(0, 32), panel.size - Vector2(0, 32))
	else:
		var frame_area := Rect2(8, 8, 294, 452)
		var frame := market_art(button, "LoteriaFrame", market_texture("lottery_frame"), frame_area)
		frame.stretch_mode = TextureRect.STRETCH_SCALE
		if frame.texture != null:
			badge = frame_badge(frame_area, badge)
		upgrade_plate(button, ribbon, Color("ead19b"), Color("9d7542"))
		ribbon = ribbon.grow(-6)
	market_number(button, str(index + 1), badge, 27 if framed else 41,
		MARKET_GOLD if framed else MARKET_INK).name = "UpgradeBadge%d" % index
	var path := "res://assets/icons/upgrades/%s.png" % card["id"]
	var icon_id := "UpgradeIcon%d" % index
	if ResourceLoader.exists(path, "Texture2D"):
		market_art(button, icon_id, load(path), slot)
	else:
		market_label(button, card["emoji"], slot, 76 if framed else 133, Color.WHITE).name = icon_id
	var caption: String = card["name"].to_upper()
	var points := 30
	if framed:
		points = fit_font_size(caption, ribbon.size.x, points, 12, display_font)
		while display_font.get_height(points) > ribbon.size.y + 2.0 and points > 12:
			points -= 1
	market_label(button, caption, ribbon, points, MARKET_INK, true).name = "UpgradeName%d" % index
	var level := "MEJORAR " + str(Data.UPGRADE_TIERS[card["tier"] - 1])
	market_label(button, level, tier_box, 24 if framed else 25, MARKET_GOLD if framed else MARKET_INK,
		true).name = "UpgradeTier%d" % index
	upgrade_effects(button, card, index, effects, framed)


func show_levelup() -> void:
	var page := market_root()
	var level: int = run["pending_upgrades"][0]
	var total: int = run["upgrade_total"]
	var index: int = total - run["pending_upgrades"].size() + 1
	upgrade_plate(page, Rect2(485, 137, 950, 100), Color("531d23"), Color("a57b48"), 5)
	var plaque := Rect2(524, 111, 872, 136)
	upgrade_plate(page, plaque, Color("902e2d"), MARKET_GOLD, 6)
	var title := market_label(page, "¡SUBISTE DE NIVEL!", plaque, 93, MARKET_GOLD, true)
	title.name = "UpgradeTitle"
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_color_override("font_outline_color", Color("481a1c"))
	var subtitle := Rect2(754, 259, 412, 53)
	upgrade_plate(page, subtitle, Color("ead19b"), Color("9d7542"))
	market_label(page, "✦   ELIGE UNA MEJORA   ✦", subtitle, 34, MARKET_INK, true)
	if total > 1:
		var pending := Rect2(1190, 265, 125, 41)
		upgrade_plate(page, pending, Color("302820"), Color("9d7542"))
		market_label(page, "%d DE %d" % [index, total], pending, 25).name = "UpgradePending"
	market_label(page, "RONDA %d  /  BONO LV.%d   ·   +1 PS máximo por nivel   ·   %d monedas" %
		[run["wave"], level, run["coins"]], Rect2(460, 318, 1000, 40), 26).name = "UpgradeContext"

	var offers: Array = run["upgrade_offers"]
	var row := Control.new()
	row.name = "UpgradeCards"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var width := UPGRADE_CARD_SIZE.x * offers.size() + UPGRADE_CARD_GAP * maxi(0, offers.size() - 1)
	market_place(page, row, Rect2((Data.W - width) / 2.0, 382, width, UPGRADE_CARD_SIZE.y))
	for i in offers.size():
		var path := card_frame_dir.path_join("card_frame_%d.png" % offers[i]["tier"])
		var texture := load(path) as Texture2D if ResourceLoader.exists(path, "Texture2D") else null
		var button := make_upgrade_card(offers[i], i, texture)
		market_place(row, button, Rect2(Vector2(i * (UPGRADE_CARD_SIZE.x + UPGRADE_CARD_GAP), 0), UPGRADE_CARD_SIZE))
		decorate_upgrade_card(button, offers[i], i, texture != null)
	var repeat := make_button("RepeatUpgrade", "REPETIR - %d" % upgrade_reroll_cost(), reroll_upgrade)
	market_place(page, repeat, Rect2(700, 881, 520, 82))
	var footer := Rect2(630, 987, 660, 46)
	var message: String = run["msg"]
	upgrade_plate(page, footer, Color("ead19b"), Color("9d7542"))
	market_label(page, message if not message.is_empty() else "Pulsa 1–4 o selecciona una mejora para continuar.",
		footer, 25, MARKET_INK).name = "UpgradeHint"


const SHOP_FOLDER := "res://assets/ui/shop"
const SHOP_FRAMES := ["common_card", "rare_card", "epic_card", "legendary_card"]
var shop_art := {}


func load_shop_art(folder := SHOP_FOLDER) -> void:
	shop_art.clear()
	var pieces := Data.SHOP_MARGINS.keys() + SHOP_FRAMES + ["scroll_title", "icon_button", "padlock", "slot"]
	for stem in pieces:
		var path := folder.path_join(stem + ".png")
		if not ResourceLoader.exists(path, "Texture2D"):
			shop_art.clear()
			return
		shop_art[stem] = load(path)


func shop_style(stem: String, tint := Color.WHITE, padding := 0) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = shop_art[stem]
	style.modulate_color = tint
	var margins: Vector4i = Data.SHOP_MARGINS.get(stem, Vector4i.ZERO)
	for side in 4:
		style.set_texture_margin(side, margins[side])
		style.set_content_margin(side, padding)
	return style


var ornate_gold_face: Texture2D


func get_ornate_gold_face() -> Texture2D:
	if ornate_gold_face != null:
		return ornate_gold_face
	var frame := market_texture("button_normal")
	if frame == null or not shop_art.has("gold_button"):
		return null
	var face := frame.get_image().duplicate() as Image
	var gold: Image = shop_art["gold_button"].get_image()
	var center := face.get_size() / 2
	var teal := face.get_pixelv(center)
	var fill := gold.get_pixelv(gold.get_size() / 2)
	# Tint only the connected teal interior. The original frame, ornaments and alpha stay intact.
	var pending: Array[Vector2i] = [center]
	var bounds := Rect2i(Vector2i.ZERO, face.get_size())
	while not pending.is_empty():
		var pixel := pending.pop_back() as Vector2i
		if not bounds.has_point(pixel):
			continue
		var color := face.get_pixelv(pixel)
		if color.a8 < 241 or color.b <= color.r:
			continue
		var gold_pixel := fill.lightened(clampf((color.g - teal.g) * 2.0, 0.0, 1.0)) if color.g >= teal.g \
			else fill.darkened(clampf((teal.g - color.g) * 4.0, 0.0, 1.0))
		gold_pixel.a = color.a
		face.set_pixelv(pixel, gold_pixel)
		for direction in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			pending.append(pixel + direction)
	face.generate_mipmaps()
	ornate_gold_face = ImageTexture.create_from_image(face)
	return ornate_gold_face


func ornate_gold_button(button: Button, points: int) -> void:
	button.add_theme_font_size_override("font_size", points)
	var texture := get_ornate_gold_face()
	if texture == null:
		return
	var tints := {"normal": Color.WHITE, "hover": Color(1.12, 1.12, 1.08),
		"pressed": Color(0.85, 0.83, 0.79), "hover_pressed": Color(0.94, 0.92, 0.88)}
	for mode in tints:
		var face := button.get_theme_stylebox(mode).duplicate() as StyleBoxTexture
		face.texture = texture
		face.modulate_color = tints[mode]
		button.add_theme_stylebox_override(mode, face)
		# Brighten the whole face on keyboard focus; a sliced overlay would highlight rectangular strips.
		button.focus_entered.connect(face.set_modulate.bind(tints[mode] * Color(1.24, 1.18, 1.1)))
		button.focus_exited.connect(face.set_modulate.bind(tints[mode]))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for color in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(color, MARKET_INK)


func shop_button_skin(button: Button, stem: String, points: int, ink := MARKET_CREAM, lit := false) -> void:
	button.custom_minimum_size = Vector2.ZERO
	button.add_theme_font_size_override("font_size", points)
	for mode in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var tint := Color.WHITE if mode == "normal" else Color(1.15, 1.12, 1.05)
		if lit:
			tint *= Color(1.35, 1.18, 0.82)
		if mode == "disabled":
			tint = Color(0.58, 0.58, 0.58)
		button.add_theme_stylebox_override(mode, shop_style(stem, tint))
	for state_color in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state_color, ink)


func shop_panel(parent: Control, stem: String, area: Rect2, id := "") -> Panel:
	var panel := Panel.new()
	if id != "":
		panel.name = id
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", shop_style(stem))
	market_place(parent, panel, area)
	return panel


func show_textured_shop() -> void:
	var page := market_root()
	var paper := page.get_node("PapelPicado") as TextureRect
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.position = Vector2(66, 116)
	paper.size = Vector2(1788, 90)
	shop_panel(page, "header", Rect2(48, 34, 1824, 133))
	market_art(page, "ShopTitlePlate", shop_art["scroll_title"], Rect2(76, 50, 636, 100))
	market_label(page, "TIENDA (RONDA %d)" % run["wave"], Rect2(134, 57, 520, 86), 54, MARKET_INK, true)
	market_art(page, "ShopCoin", market_texture("hud/coin"), Rect2(1115, 52, 50, 50))
	var wallet_text := "%d monedas  ·  PS %d/%d" % [run["coins"], ceili(run["p"]["hp"]), roundi(max_hp())]
	var wallet := market_label(page, wallet_text, Rect2(1174, 49, 336, 55),
		fit_font_size(wallet_text, 336, 27, 14, page.get_theme_font("font")), MARKET_GOLD)
	wallet.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if run["harvest_paid"] > 0:
		market_label(page, harvest_caption(), Rect2(1106, 103, 180, 42), 19, MARKET_GOLD)
	if run["coin_reserve"] > 0:
		market_label(page, "Reserva: %d" % run["coin_reserve"], Rect2(1290, 103, 182, 42), 19, MARKET_GOLD).name = "CoinReserve"
	var repeat := pregame_button(page, "Reroll", shop_repeat_label(), repeat_shop_offers)
	shop_button_skin(repeat, "bronze_button", 24, MARKET_INK)
	repeat.position = Vector2(1516, 62)
	repeat.size = Vector2(324, 76)

	var offers := Control.new()
	offers.name = "Offers"
	offers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	market_place(page, offers, Rect2(62, 226, 1240, 622))
	for i in run["offers"].size():
		shop_card(offers, i, true)
	var message: String = run["msg"]
	market_label(page, message if not message.is_empty() else "Haz clic en una oferta para comprarla.",
		Rect2(62, 845, 1240, 36), 22, MARKET_GOLD)
	var inventory := HBoxContainer.new()
	inventory.name = "ShopInventory"
	inventory.add_theme_constant_override("separation", 18)
	market_place(page, inventory, Rect2(62, 888, 1240, 157))
	shop_inventory(inventory, true)

	var class_height := 268 if run["class_counts"].size() > 4 else 194
	var class_top := 980 - class_height
	var stats_height := class_top - 230
	var stats := shop_panel(page, "stats_panel", Rect2(1334, 220, 530, stats_height))
	var contents := VBoxContainer.new()
	market_place(stats, contents, Rect2(33, 21, 464, stats_height - 42))
	build_stats(contents, 464, true, 7)
	var classes := shop_panel(page, "class_strip", Rect2(1310, class_top, 576, class_height), "ShopClasses")
	var class_body := VBoxContainer.new()
	market_place(classes, class_body, Rect2(11, 9, 554, class_height - 18))
	add_class_summary(class_body, false, true)
	var next := pregame_button(page, "NextWave", "Ir (Ronda %d)" % (run["wave"] + 1), func(): play_sfx("click"); start_wave(), true)
	shop_button_skin(next, "gold_button", 32, MARKET_INK)
	next.position = Vector2(1334, 986)
	next.size = Vector2(530, 59)


func show_shop() -> void:
	if not shop_art.is_empty():
		show_textured_shop()
		return
	var page := make_overlay(Color("111b1a"))
	page.add_theme_constant_override("separation", 12)
	var header := HBoxContainer.new()
	page.add_child(header)
	var title := add_label(header, "Tienda (Ronda %d)" % run["wave"], 28, HUD_GOLD)
	title.custom_minimum_size.x = 275
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var wallet := VBoxContainer.new()
	wallet.alignment = BoxContainer.ALIGNMENT_CENTER
	wallet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(wallet)
	add_label(wallet, "%d monedas  ·  PS %d/%d" % [
		run["coins"], ceili(run["p"]["hp"]), roundi(max_hp())], 20)
	if run["harvest_paid"] > 0:
		add_label(wallet, harvest_caption(), 16, HUD_GOLD)
	if run["coin_reserve"] > 0:
		var reserve := add_label(header, "Reserva: %d" % run["coin_reserve"], 20, HUD_GOLD)
		reserve.name = "CoinReserve"
	var repeat := pregame_button(header, "Reroll", shop_repeat_label(), repeat_shop_offers)
	repeat.custom_minimum_size.x = 216
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	page.add_child(columns)
	var market := VBoxContainer.new()
	market.add_theme_constant_override("separation", 10)
	columns.add_child(market)
	var row := HBoxContainer.new()
	row.name = "Offers"
	row.add_theme_constant_override("separation", 8)
	market.add_child(row)
	for i in run["offers"].size():
		shop_card(row, i)
	var message: String = run["msg"]
	shop_line(market, message if not message.is_empty() else "Haz clic en una oferta para comprarla.", 15, HUD_GOLD)
	var inventory := HBoxContainer.new()
	inventory.add_theme_constant_override("separation", 8)
	market.add_child(inventory)
	shop_inventory(inventory)

	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 10)
	columns.add_child(side)
	var stats_panel := pause_box(side, Color("202f2d"), 10)
	stats_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	build_stats(stats_panel, 204)
	pregame_button(side, "NextWave", "Ir (Ronda %d)" % (run["wave"] + 1), func(): play_sfx("click"); start_wave(), true)


func shop_line(parent: Control, caption: String, size_px: int, color: Color, wrap := false) -> Label:
	var line := add_label(parent, caption, size_px, color)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return line


func shop_card(parent: Control, i: int, textured := false) -> void:
	var slot: Control
	if textured:
		slot = Control.new()
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		market_place(parent, slot, Rect2(i * 313, 0, 301, 622))
	else:
		slot = VBoxContainer.new()
		slot.add_theme_constant_override("separation", 5)
		parent.add_child(slot)
	var offer: Dictionary = run["offers"][i]
	var ref: Dictionary = offer["ref"]
	var is_weapon: bool = offer["kind"] == "weapon"
	var tier: int = offer.get("tier", 1)
	var rarity: int = tier if is_weapon else ref["rarity"]
	var accent: Color = Data.RARITY_COLORS[rarity - 1]
	var card := pregame_button(slot, "Offer%d" % i, "", func(): buy(i); show_shop())
	card.custom_minimum_size = Vector2(168, 296)
	card.disabled = offer["sold"]
	if textured:
		shop_button_skin(card, SHOP_FRAMES[rarity - 1], 22)
		card.size = Vector2(301, 580)
	elif is_weapon:
		frame_weapon_button(card, accent)
	else:
		for mode in ["normal", "hover", "pressed"]:
			var style := card.get_theme_stylebox(mode).duplicate() as StyleBoxFlat
			style.border_color = accent
			style.border_width_top = 4
			card.add_theme_stylebox_override(mode, style)
	var body := VBoxContainer.new()
	card.add_child(body)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_left = 10
	body.offset_right = -10
	body.offset_top = 9
	body.offset_bottom = -9
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 2)
	var icon: Texture2D = (weapon_icons if is_weapon else item_icons).get(ref["id"])
	if textured:
		var regions := Data.SHOP_CARD_AREAS
		var rarity_area: Rect2 = regions["tab"]
		var rarity_text: String = Data.RARITY_NAMES[rarity - 1].to_upper()
		var rarity_rect := Rect2(rarity_area.position * card.size, rarity_area.size * card.size)
		market_label(card, rarity_text, rarity_rect,
			fit_font_size(rarity_text, rarity_rect.size.x, 19, 12, card.get_theme_font("font")))
		var icon_area: Rect2 = regions["icon"]
		var art := Control.new()
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		market_place(card, art, Rect2(icon_area.position * card.size, icon_area.size * card.size))
		var extent := art.size - Vector2(22, 14)
		if is_weapon:
			tier_weapon_art(art, ref, tier, extent).position = Vector2(11, 7)
		else:
			pregame_art(art, icon, ref["emoji"], extent)
		var parchment: Rect2 = regions["parchment"]
		body.set_anchors_preset(Control.PRESET_TOP_LEFT)
		body.position = parchment.position * card.size
		body.size = parchment.size * card.size
	elif is_weapon:
		tier_weapon_art(body, ref, tier, Vector2(58, 46)).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	elif icon != null:
		pregame_art(body, icon, ref["emoji"], Vector2(0, 46))
	else:
		# The system emoji font rasterizes some glyphs at a fixed small size.
		var art := CenterContainer.new()
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.custom_minimum_size.y = 46
		body.add_child(art)
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(44, 28)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.add_child(holder)
		var emoji := add_label(holder, ref["emoji"], 22)
		emoji.mouse_filter = Control.MOUSE_FILTER_IGNORE
		emoji.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		emoji.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		emoji.pivot_offset = Vector2(22, 14)
		emoji.scale = Vector2(2.2, 2.2)
	var title := shop_line(body, String(ref["name"]).to_upper() if textured else ref["name"], 16, Color.WHITE, true)
	title.custom_minimum_size.y = 46
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if is_weapon:
		shop_line(body, weapon_tier_tag(ref, tier), 12, accent).name = "WeaponTierTag"
		add_weapon_class_tag(body, ref, "WeaponClassTag", 34 if textured else 20)
	else:
		var kind := shop_line(body, "Objeto · %s" % Data.RARITY_NAMES[ref["rarity"] - 1], 13, accent)
		if textured:
			kind.name = "ShopItemTag"
			kind.add_theme_color_override("font_color", MARKET_CREAM)
	var stats := VBoxContainer.new()
	stats.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats.add_theme_constant_override("separation", 1)
	body.add_child(stats)
	if is_weapon:
		var scaled := Data.tier_stats(ref, tier)
		add_weapon_stats(stats, scaled)
		var effects := weapon_effects(scaled)
		if run["weapons"].size() >= Data.MAX_WEAPONS:
			var match_index := matching_weapon({"id": ref["id"], "tier": tier})
			effects.insert(0, "La compra combinará dos copias." if match_index >= 0 else "Sin espacio ni pareja compatible.")
		card.tooltip_text = "\n".join(effects)
	else:
		for key in ref["mods"]:
			shop_line(stats, Data.mod_text(key, ref["mods"][key]), 13, stat_color(ref["mods"][key]), true)
		if ref.has("special"):
			shop_line(stats, Data.SPECIAL_TEXT[ref["special"]], 13, STAT_POSITIVE, true)
		card.tooltip_text = item_tooltip(ref)
	if textured:
		shop_card_ink(body, title, stats)
		add_shop_price(card, offer, i)
	else:
		var badge := pause_box(body, Color("171d1b"), 3)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shop_line(badge, "VENDIDO" if offer["sold"] else "%d monedas" % offer["price"], 15, accent).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var locked: bool = offer.get("locked", false)
	var lock_button := pregame_button(slot, "Lock%d" % i, "🔒 Bloqueado" if locked else "Bloquear",
		func(): toggle_lock(i); show_shop(), locked)
	lock_button.custom_minimum_size.y = 32
	lock_button.add_theme_font_size_override("font_size", 14)
	lock_button.toggle_mode = true
	lock_button.set_pressed_no_signal(locked)
	lock_button.disabled = offer["sold"]
	if textured:
		shop_button_skin(lock_button, "lock_button", 20, MARKET_CREAM, locked)
		lock_button.text = "Bloqueado" if locked else "Bloquear"
		for mode in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			var face := lock_button.get_theme_stylebox(mode)
			face.content_margin_left = 38
			face.content_margin_right = 10
		lock_button.size = Vector2(156, 42)
		lock_button.position = Data.SHOP_CARD_AREAS["lock"] * card.size - lock_button.size * 0.5
		var padlock := market_art(lock_button, "LockIcon", shop_art["padlock"], Rect2(13, 10, 22, 22))
		padlock.self_modulate = Color(0.55, 0.55, 0.55) if lock_button.disabled else (
			Color.WHITE if locked else Color(0.8, 0.8, 0.8))


func shop_card_ink(body: VBoxContainer, title: Label, stats: VBoxContainer) -> void:
	title.custom_minimum_size.y = 36
	body.add_theme_constant_override("separation", 1)
	stats.add_theme_constant_override("separation", 0)
	for line in body.find_children("*", "Label", true, false):
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var tint: Color = line.get_theme_color("font_color")
		if line.name == &"WeaponClassTag":
			continue
		if line.name == &"ShopItemTag":
			line.add_theme_stylebox_override("normal", shop_style("class_chip", Color.WHITE, 2))
		else:
			line.add_theme_color_override("font_color", Color("245d31") if tint == STAT_POSITIVE else (
				Color("8d3024") if tint == STAT_NEGATIVE else MARKET_INK))
		var points := 18
		if line == title:
			points = 23
			line.add_theme_font_override("font", display_font)
		elif line.get_parent() == stats:
			line.add_theme_font_override("font", ui_theme.default_font)
			points = 18 if stats.get_child_count() <= 4 else (17 if stats.get_child_count() <= 6 else 15)
		var font: Font = line.get_theme_font("font")
		var height_limit := 130.0 / maxi(stats.get_child_count(), 1) if line.get_parent() == stats else INF
		while points > 12 and (font.get_height(points) > height_limit or
				font.get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > body.size.x - 8):
			points -= 1
		line.add_theme_font_size_override("font_size", points)
		line.autowrap_mode = TextServer.AUTOWRAP_OFF


func add_shop_price(card: Button, offer: Dictionary, i: int) -> void:
	var price := PanelContainer.new()
	price.name = "Price%d" % i
	price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price.add_theme_stylebox_override("panel", shop_style("price"))
	var available: bool = run["coins"] >= offer["price"] and not offer["sold"]
	if not available:
		price.self_modulate = Color(0.65, 0.65, 0.65)
	var extent := Vector2(196, 57)
	market_place(card, price, Rect2(Data.SHOP_CARD_AREAS["price"] * card.size - extent * 0.5, extent))
	var inner := Control.new()
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price.add_child(inner)
	if not offer["sold"]:
		market_art(inner, "Coin", market_texture("hud/coin"), Rect2(38, 10, 38, 38))
	var caption := "VENDIDO" if offer["sold"] else str(offer["price"])
	var amount := market_label(inner, caption, Rect2(0 if offer["sold"] else 66, 0,
		196 if offer["sold"] else 88, 57), 29, MARKET_INK if available else Color("4d1310"))
	amount.name = "PriceAmount%d" % i
	amount.mouse_filter = Control.MOUSE_FILTER_IGNORE


func weapon_tier_tag(w: Dictionary, tier: int) -> String:
	var category := "Cuerpo a cuerpo" if w["type"] == "melee" else "A distancia"
	return "%s · Nivel %s" % [category, Data.WEAPON_TIERS[tier - 1]]


func frame_weapon_button(button: Button, accent: Color) -> void:
	for mode in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var style := button.get_theme_stylebox(mode).duplicate() as StyleBoxFlat
		style.border_color = accent.darkened(0.45) if mode == "disabled" else accent
		button.add_theme_stylebox_override(mode, style)


func tier_weapon_art(parent: Control, w: Dictionary, tier: int, extent: Vector2) -> Control:
	var art := Control.new()
	art.custom_minimum_size = extent
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(art)
	var icon := large_weapon_icon(w["id"]) if minf(extent.x, extent.y) > 100.0 else weapon_icons.get(w["id"]) as Texture2D
	pregame_art(art, icon, w["emoji"], extent)
	var badge := shop_line(art, Data.WEAPON_TIERS[tier - 1], 12, Data.RARITY_COLORS[tier - 1])
	badge.name = "TierBadge"
	badge.add_theme_constant_override("outline_size", 6)
	badge.add_theme_color_override("font_outline_color", Color("101917"))
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	badge.position = Vector2(extent.x - 20, extent.y - 16)
	badge.custom_minimum_size.x = 20
	return art


func class_caption(weapon_class: Dictionary) -> String:
	return weapon_class["name"]


func add_class_icon(row: HBoxContainer, id: String, points: float) -> void:
	var path := Data.class_icon_path(id)
	if not ResourceLoader.exists(path, "Texture2D"):
		return
	var texture := load(path) as Texture2D
	if texture == null:
		return
	var icon := TextureRect.new()
	icon.name = "ClassIcon"
	icon.texture = texture
	icon.custom_minimum_size = Vector2.ONE * points
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)


func add_weapon_class_tag(parent: Control, w: Dictionary, tag_name: String, icon_size: int) -> void:
	var weapon_class: Dictionary = Data.WEAPON_CLASSES[w["class"]]
	var chip := PanelContainer.new()
	chip.name = tag_name + "Chip"
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face := market_flat(MARKET_TEAL.darkened(0.36), MARKET_GOLD.darkened(0.32), 2)
	face.content_margin_left = 10
	face.content_margin_right = 12
	face.content_margin_top = 2
	face.content_margin_bottom = 2
	chip.add_theme_stylebox_override("panel", face)
	parent.add_child(chip)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	chip.add_child(row)
	add_class_icon(row, w["class"], icon_size)
	var caption := shop_line(row, class_caption(weapon_class), 18 if icon_size >= 32 else 13, weapon_class["color"])
	caption.name = tag_name
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func class_chip_style(vertical_padding: int) -> StyleBox:
	var style := market_slice("button_normal", Data.UI_BUTTON_MARGINS, MARKET_TEAL)
	for side in 4:
		style.set_content_margin(side, 6 if side in [SIDE_LEFT, SIDE_RIGHT] else vertical_padding)
	return style


func add_class_summary(parent: Control, active_only: bool, textured := false) -> void:
	var title := "Clases activas" if active_only else "Clases"
	var prefix := "PauseClass_" if active_only else "ShopClass_"
	var section := VBoxContainer.new()
	section.add_theme_constant_override("separation", 4 if textured else 2)
	var heading := shop_line(section, title.to_upper(), 17 if textured else 13, MARKET_GOLD)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var chips := GridContainer.new()
	chips.columns = 2 if textured else 1
	if textured:
		chips.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var column_gap := 8
	chips.add_theme_constant_override("h_separation", column_gap)
	chips.add_theme_constant_override("v_separation", 7 if textured else 3)
	section.add_child(chips)
	for id in Data.WEAPON_CLASSES:
		var count: int = run["class_counts"].get(id, 0)
		if count == 0:
			continue
		var weapon_class: Dictionary = Data.WEAPON_CLASSES[id]
		var bonus := class_bonus_at(weapon_class, count)
		if active_only and bonus == 0.0:
			continue
		var caption := class_caption(weapon_class).to_upper()
		if not active_only:
			caption += "  %d/%d" % [count, Data.MAX_WEAPONS]
		var chip := PanelContainer.new()
		chip.name = prefix + id
		chip.size_flags_horizontal = Control.SIZE_FILL if textured else Control.SIZE_EXPAND_FILL
		chip.add_theme_stylebox_override("panel", shop_style("class_chip", Color.WHITE, 7) if textured else class_chip_style(1))
		if textured:
			chip.custom_minimum_size = Vector2(floorf((parent.size.x - column_gap) / 2.0), 70)
		chips.add_child(chip)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(row)
		add_class_icon(row, id, 44 if textured else 40)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.name = "Copy"
		copy.alignment = BoxContainer.ALIGNMENT_CENTER
		copy.add_theme_constant_override("separation", 0)
		row.add_child(copy)
		var label := shop_line(copy, caption, 22 if textured else 14, MARKET_CREAM)
		label.name = "ClassName"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if bonus > 0.0 and textured:
			var stat: String = weapon_class["stat"]
			var bonus_text := Data.mod_text(stat, bonus)
			if stat == "melee_dmg":
				bonus_text = "%s Daño C. a C." % Data.stat_value(stat, bonus)
			var effect := shop_line(copy, bonus_text, 18, MARKET_GOLD)
			effect.name = "ClassBonus"
			effect.add_theme_font_override("font", ui_theme.default_font)
			effect.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		elif bonus > 0.0:
			var effect := HBoxContainer.new()
			effect.alignment = BoxContainer.ALIGNMENT_CENTER
			effect.add_theme_constant_override("separation", 2)
			copy.add_child(effect)
			var icon := add_stat_icon(effect, weapon_class["stat"], 11)
			if icon != null:
				icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			shop_line(effect, Data.mod_text(weapon_class["stat"], bonus), 11, MARKET_GOLD).name = "ClassBonus"
	if chips.get_child_count() > 0:
		parent.add_child(section)
	else:
		section.free()


func add_weapon_stats(parent: Control, w: Dictionary) -> void:
	var crit := effective_stat("crit")
	shop_line(parent, "Daño: %.1f" % weapon_damage(w), 13, STAT_POSITIVE)
	if crit > 0:
		shop_line(parent, "Crítico ×2: %s" % Data.stat_value("crit", minf(1.0, crit)), 13, STAT_POSITIVE)
	shop_line(parent, "Recarga: %.2f s" % (w["cd"] / maxf(0.1, 1.0 + effective_stat("atk_speed"))), 13, STAT_POSITIVE)
	shop_line(parent, "Alcance: %d px" % w["range"], 13, STAT_POSITIVE)
	if w["type"] == "ranged":
		shop_line(parent, "Velocidad: %d px/s" % w["speed"], 13, STAT_POSITIVE)
	for effect in shop_weapon_effects(w):
		shop_line(parent, effect, 12, HUD_MUTED)


func shop_weapon_effects(w: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	if w.has("stun"): lines.append("Aturde: %s s" % w["stun"])
	if w.has("burn"): lines.append("Quema: %s/s · %s s" % [w["burn_dps"], w["burn"]])
	if w.has("slow"): lines.append("Ralentiza: %s s" % w["slow"])
	if w.has("heal_on_hit"): lines.append("Cura: %s PS" % w["heal_on_hit"])
	if w.get("returns", false): lines.append("Impacta al regresar")
	if w.get("explode", 0) > 0: lines.append("Explosión: %d px" % w["explode"])
	if w.get("pierce", 0) > 0: lines.append("Perforación: %d" % w["pierce"])
	if w.get("arc", 0) == 360.0: lines.append("Barrido de 360°")
	return lines


func item_tooltip(item: Dictionary) -> String:
	var details := "%s · %s\n%s" % [item["name"], Data.RARITY_NAMES[item["rarity"] - 1], Data.item_description(item)]
	return details + ("\nLímite: %d" % item["max"] if item.has("max") else "")


func shop_inventory(parent: Control, textured := false) -> void:
	for is_weapon in [false, true]:
		var panel := pause_box(parent, Color("202f2d"), 8)
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var content := VBoxContainer.new()
		content.custom_minimum_size.y = 0 if textured else 170
		panel.add_child(content)
		var caption := "Armas (%d/%d)" % [run["weapons"].size(), Data.MAX_WEAPONS] if is_weapon else "Objetos"
		var heading := shop_line(content, caption, 24 if textured else 20, HUD_GOLD)
		var grid := GridContainer.new()
		grid.columns = 2 if is_weapon and not textured else (Data.MAX_WEAPONS if is_weapon else 7)
		if textured:
			heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			panel.add_theme_stylebox_override("panel", shop_style("inventory_panel", Color.WHITE, 17))
			grid.add_theme_constant_override("h_separation", 7)
			grid.name = "ShopWeaponSlots" if is_weapon else "ShopItemSlots"
			var scroll := ScrollContainer.new()
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if is_weapon else ScrollContainer.SCROLL_MODE_AUTO
			scroll.custom_minimum_size.y = 73
			scroll.follow_focus = true
			content.add_child(scroll)
			var center := CenterContainer.new()
			center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			scroll.add_child(center)
			center.add_child(grid)
		if is_weapon:
			var equipped: HBoxContainer
			if not textured:
				equipped = HBoxContainer.new()
				equipped.add_theme_constant_override("separation", 10)
				content.add_child(equipped)
				equipped.add_child(grid)
			for i in run["weapons"].size():
				var slot: Dictionary = run["weapons"][i]
				var w: Dictionary = Data.WEAPONS[slot["id"]]
				var tier: int = slot.get("tier", 1)
				var tile := pregame_button(grid, "WeaponSlot%d" % i, "", open_weapon_popup.bind(i))
				tile.custom_minimum_size = Vector2(72, 40)
				tile.tooltip_text = "%s\n%s\n%s" % [w["name"], weapon_tier_tag(w, tier), class_caption(Data.WEAPON_CLASSES[w["class"]])]
				frame_weapon_button(tile, Data.RARITY_COLORS[tier - 1])
				if textured:
					tile.custom_minimum_size = Vector2(73, 73)
					add_slot_art(tile, Vector2(73, 73))
					tier_weapon_art(tile, w, tier, Vector2(61, 61)).position = Vector2(6, 6)
				else:
					tier_weapon_art(tile, w, tier, Vector2(52, 37)).position = Vector2(10, 1)
			if not textured:
				add_class_summary(equipped, false)
		else:
			if not textured:
				content.add_child(grid)
			if not textured and run["items"].is_empty():
				shop_line(content, "Aún no tienes objetos.", 14, HUD_MUTED)
			for item in Data.ITEMS:
				var count: int = run["items"].get(item["id"], 0)
				if count > 0:
					inventory_tile(grid, item, item_icons.get(item["id"]), item_tooltip(item), count,
						Data.RARITY_COLORS[item["rarity"] - 1], textured)
		if textured:
			while grid.get_child_count() < grid.columns:
				var empty := Control.new()
				empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
				empty.custom_minimum_size = Vector2(73, 73)
				grid.add_child(empty)
				add_slot_art(empty, empty.custom_minimum_size)


func add_slot_art(tile: Control, extent: Vector2) -> void:
	market_art(tile, "SlotArt", shop_art["slot"], Rect2(Vector2.ONE * 3, extent - Vector2.ONE * 6))


func open_weapon_popup(i: int) -> void:
	var anchor := ui.find_child("WeaponSlot%d" % i, true, false) as Button
	var slot: Dictionary = run["weapons"][i]
	var tier: int = slot.get("tier", 1)
	var w := Data.tier_stats(Data.WEAPONS[slot["id"]], tier)
	var accent: Color = Data.RARITY_COLORS[tier - 1]
	var shade := ColorRect.new()
	shade.name = "WeaponPopup"
	shade.theme = ui_theme
	shade.color = Color(0.025, 0.04, 0.035, 0.66)
	screen_ui.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.name = "WeaponDetailPanel"
	shade.add_child(panel)
	panel.scale = Vector2.ONE / UI_SCALE
	var frame := market_slice("panel", Data.UI_PANEL_MARGINS, MARKET_TEAL)
	for side in 4:
		frame.set_content_margin(side, 34)
	panel.add_theme_stylebox_override("panel", frame)
	var body := VBoxContainer.new()
	body.custom_minimum_size.x = 360
	body.add_theme_constant_override("separation", 10)
	panel.add_child(body)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 16)
	body.add_child(heading)
	pregame_art(heading, large_weapon_icon(w["id"]), w["emoji"], Vector2(114, 114))
	var titles := VBoxContainer.new()
	titles.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	heading.add_child(titles)
	shop_line(titles, w["name"], 30, MARKET_CREAM)
	shop_line(titles, weapon_tier_tag(w, tier), 23, accent)
	add_weapon_class_tag(titles, w, "WeaponDetailClass", 34)
	var stats := VBoxContainer.new()
	stats.add_theme_constant_override("separation", 2)
	body.add_child(stats)
	add_weapon_stats(stats, w)
	for line in stats.get_children():
		line.add_theme_font_size_override("font_size", 23)

	# A wrapper keeps the tooltip accessible even when the button is disabled.
	var hint := VBoxContainer.new()
	hint.name = "CombineHint"
	hint.mouse_filter = Control.MOUSE_FILTER_STOP
	body.add_child(hint)
	var merge := pregame_button(hint, "CombineWeapon", "Combinar", func(): combine(i); show_shop(), true)
	merge.disabled = not can_combine(i)
	if merge.disabled:
		hint.tooltip_text = "Nivel IV es el máximo." if tier == Data.WEAPON_TIERS.size() else "Necesitas otra copia de esta arma del mismo nivel."
		merge.tooltip_text = hint.tooltip_text
		merge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		merge.tooltip_text = "Combina dos copias para obtener Nivel %s." % Data.WEAPON_TIERS[tier]
	var sell := pregame_button(body, "RecycleWeapon", "Reciclar +%d monedas" % recycle_value(slot), func(): recycle(i); show_shop())
	if run["weapons"].size() == 1:
		sell.tooltip_text = "No puedes reciclar tu última arma."
	var cancel := pregame_button(body, "CancelWeapon", "Cancelar", func():
		shade.queue_free()
		screen_ui.remove_child(shade)
		anchor.grab_focus()
	)
	for button in [merge, sell, cancel]:
		skin_button(button)
		button.custom_minimum_size.y = 58
		button.add_theme_font_size_override("font_size", 25)
	ornate_gold_button(merge, 25)
	var buttons := [sell, cancel] if merge.disabled else [merge, sell, cancel]
	for j in buttons.size():
		var button: Button = buttons[j]
		button.focus_next = button.get_path_to(buttons[(j + 1) % buttons.size()])
		button.focus_previous = button.get_path_to(buttons[posmod(j - 1, buttons.size())])
		button.focus_neighbor_top = button.focus_previous
		button.focus_neighbor_bottom = button.focus_next
		button.focus_neighbor_left = button.focus_previous
		button.focus_neighbor_right = button.focus_next
	cancel.grab_focus()
	panel.size = panel.get_combined_minimum_size()
	var extent := panel.size / UI_SCALE
	var to_overlay := shade.get_global_transform().affine_inverse() * anchor.get_global_transform()
	var at := to_overlay * Rect2(Vector2.ZERO, anchor.size)
	var highlight := Panel.new()
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = accent
	ring.set_corner_radius_all(8)
	ring.set_border_width_all(2)
	highlight.add_theme_stylebox_override("panel", ring)
	highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.add_child(highlight)
	shade.move_child(highlight, 0)
	highlight.position = at.position
	highlight.size = at.size
	var bounds := shade.size
	panel.position = Vector2(
		clampf(at.get_center().x - extent.x * 0.5, 8, bounds.x - extent.x - 8),
		clampf(at.position.y - extent.y - 8, 8, bounds.y - extent.y - 8))


func inventory_tile(grid: GridContainer, ref: Dictionary, icon: Texture2D, details: String, count: int, accent: Color,
		textured := false) -> void:
	var tile := pause_box(grid, Color("141d1c"), 2)
	var border := tile.get_theme_stylebox("panel") as StyleBoxFlat
	border.border_color = accent.darkened(0.55)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP
	tile.tooltip_text = details
	var art := Control.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.custom_minimum_size = Vector2(69, 69) if textured else Vector2(42, 30)
	tile.add_child(art)
	if textured:
		border.border_color = accent
		border.set_border_width_all(2)
		add_slot_art(art, art.custom_minimum_size)
		var holder := Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		market_place(art, holder, Rect2(9, 7, 51, 51))
		pregame_art(holder, icon, ref["emoji"], holder.size)
	else:
		pregame_art(art, icon, ref["emoji"], Vector2(42, 30))
	if count > 1:
		var stack := shop_line(art, "×%d" % count, 11, accent)
		stack.add_theme_constant_override("outline_size", 5)
		stack.position = Vector2(5, 50) if textured else Vector2(2, 19)


func build_stats(panel: Control, width: float, textured := false, textured_spacing := 11) -> void:
	var stats := VBoxContainer.new()
	stats.custom_minimum_size.x = width
	panel.add_child(stats)
	if textured:
		stats.size_flags_vertical = Control.SIZE_EXPAND_FILL
	else:
		add_label(stats, "Estadísticas", 21, HUD_GOLD)
	var tabs := TabContainer.new()
	tabs.name = "StatsTabs"
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if textured:
		tabs.tab_alignment = TabBar.ALIGNMENT_CENTER
		for state in ["tab_selected", "tab_unselected", "tab_hovered"]:
			var stem := "active_tab" if state == "tab_selected" else "inactive_tab"
			var tint := Color(1.2, 1.2, 1.2) if state == "tab_hovered" else Color.WHITE
			var tab_style := shop_style(stem, tint, 25)
			tab_style.set_content_margin(SIDE_LEFT, 34)
			tab_style.set_content_margin(SIDE_RIGHT, 34)
			tabs.add_theme_stylebox_override(state, tab_style)
		var rows := StyleBoxEmpty.new()
		rows.set_content_margin(SIDE_LEFT, 12)
		rows.set_content_margin(SIDE_RIGHT, 22)
		tabs.add_theme_stylebox_override("panel", rows)
		tabs.add_theme_color_override("font_selected_color", MARKET_INK)
		tabs.add_theme_color_override("font_unselected_color", MARKET_CREAM)
		tabs.add_theme_font_size_override("font_size", 23)
	stats.add_child(tabs)
	var groups := [
		["level", "hp", "regen", "dmg", "melee_dmg", "ranged_dmg", "atk_speed", "crit"],
		["lifesteal", "armor", "dodge", "speed", "pickup", "coin_gain", "harvest", "xp_gain", "luck"],
	]
	for i in groups.size():
		var entries := VBoxContainer.new()
		entries.name = ["Principal", "Secundaria"][i]
		entries.add_theme_constant_override("separation", textured_spacing if textured else 8)
		tabs.add_child(entries)
		if textured:
			var gap := Control.new()
			gap.custom_minimum_size.y = 5
			entries.add_child(gap)
		for key in groups[i]:
			var line := HBoxContainer.new()
			entries.add_child(line)
			var icon := add_stat_icon(line, key, 27.0 if textured else 13.0)
			if icon != null:
				icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var value: float = harvest_income() if key == "harvest" else effective_stat(key)
			var points := 23 if textured else 13
			var caption: String = "Nivel" if key == "level" else Data.STATS[key][0]
			if key == "pickup" and paused:
				caption = "Rango de recolección"
			var label := shop_line(line, caption, points, MARKET_CREAM if textured else HUD_MUTED)
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var number := Data.stat_value(key, value) if key != "level" else str(run["level"])
			if key == "hp":
				number = str(roundi(max_hp()))
			elif key == "pickup" and paused:
				number = "%d px" % roundi(pickup_radius())
			add_label(line, number, points, stat_color(value)).name = "StatValue_" + key
	tabs.current_tab = stats_tab
	tabs.tab_changed.connect(func(index: int): stats_tab = index)


const RESULT_EMBLEMS := ["screens/defeat_result", "screens/victory_result"]


class ResultConfetti extends Control:
	var cap: int
	const PALETTE := [Color("e7ad4d"), Color("b74e45"), Color("68a092"), Color("e3cf83")]
	var papers := PackedVector4Array()
	var elapsed := 0.0

	func _ready() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 3801
		papers.resize(cap)
		for i in cap:
			papers[i] = Vector4(rng.randf_range(0, Data.W), rng.randf_range(0, Data.H),
				rng.randf_range(25, 68), rng.randf_range(-PI, PI))

	func _process(dt: float) -> void:
		elapsed += dt
		queue_redraw()

	func _draw() -> void:
		for i in papers.size():
			var p := papers[i]
			var t := elapsed + p.w
			var at := Vector2(p.x + 18 * sin(t), fposmod(p.y + elapsed * p.z, Data.H + 24) - 12)
			draw_set_transform(at, p.w + t * 0.45)
			draw_rect(Rect2(-5, -3, 10, 3 + 4 * absf(cos(t))), PALETTE[i % PALETTE.size()])
		draw_set_transform(Vector2.ZERO)


func show_over() -> void:
	var skull := market_texture(RESULT_EMBLEMS[0])
	var trophy := market_texture(RESULT_EMBLEMS[1])
	if skull == null or trophy == null or market_texture("panel") == null or market_texture("lottery_frame") == null \
			or market_texture("hud/round_ribbon") == null or market_texture("shop/scroll_title") == null \
			or shop_art.is_empty():
		show_flat_result()
		return
	var page := market_root()
	page.name = "ResultScreen"
	var paper := page.get_node("PapelPicado") as TextureRect
	if not won:
		var gray := Shader.new()
		gray.code = """shader_type canvas_item;
			void fragment() {
				vec4 ink = COLOR;
				float gray = dot(ink.rgb, vec3(0.299, 0.587, 0.114));
				COLOR = vec4(mix(vec3(gray), ink.rgb, 0.36) * vec3(0.63, 0.70, 0.75), ink.a);
			}"""
		var material := ShaderMaterial.new()
		material.shader = gray
		paper.material = material
		result_light(page, Rect2(0, 0, Data.W, Data.H), Color("091424bb"), true)
		paper.move_to_front()
		var cracks := Node2D.new()
		page.add_child(cracks)
		cracks.draw.connect(func():
			for corner in [Vector2(0, 0), Vector2(Data.W, 0), Vector2(0, Data.H), Vector2(Data.W, Data.H)]:
				var inward := Vector2(1 if corner.x == 0 else -1, 1 if corner.y == 0 else -1)
				var fork: Vector2 = corner + Vector2(50, 136) * inward
				cracks.draw_polyline(PackedVector2Array([corner + Vector2(102, 0) * inward,
					fork, corner + Vector2(0, 236) * inward]), Color("b4c6cf35"), 1.6, true)
				cracks.draw_line(fork, corner + Vector2(160, 192) * inward, Color("b4c6cf28"), 1.4, true))
	else:
		result_light(page, Rect2(18, 176, 864, 904), Color("ffbd5370"))
		var confetti := ResultConfetti.new()
		confetti.name = "ResultConfetti"
		confetti.cap = effective_effects()["confetti"]
		confetti.mouse_filter = Control.MOUSE_FILTER_IGNORE
		market_place(page, confetti, Rect2(Vector2.ZERO, page.size))
	build_result_card(page, trophy if won else skull)
	var ribbon := Rect2(575, 53, 786, 260) if won else Rect2(976, 95, 680, 228)
	screen_ribbon(page, "¡VICTORIA!" if won else "¡HAS CAÍDO!", ribbon, 96 if won else 112, true).name = "ResultTitle"
	build_result_summary(page)
	var retry: Callable = begin_selection if won else new_run.bind(run["ch"]["id"], run["starter"], run["danger"])
	var primary := make_button("ResultPrimary", "JUGAR DE NUEVO" if won else "REINTENTAR", retry)
	var face := page.get_theme_font("font")
	# Leave room for the stars and tapered end caps baked into the button skins.
	shop_button_skin(primary, "gold_button", fit_font_size(primary.text, 215, 38, 18, face), MARKET_INK)
	screen_gold_focus(primary)
	market_place(page, primary, Rect2(938, 925, 365, 90))
	primary.set_meta("text_area", Vector2(219, 90))
	var menu := make_button("ResultMenu", "MENÚ PRINCIPAL", show_menu)
	menu.add_theme_font_size_override("font_size", fit_font_size(menu.text, 276, 36, 18, face))
	market_place(page, menu, Rect2(1325, 925, 369, 90))
	# The overflow audit subtracts the 24 px style margin on each side.
	menu.set_meta("text_area", Vector2(328, 90))
	primary.focus_neighbor_right = primary.get_path_to(menu)
	menu.focus_neighbor_left = menu.get_path_to(primary)
	primary.grab_focus()


func result_light(page: Control, area: Rect2, color: Color, vignette := false) -> void:
	var light := GradientTexture2D.new()
	light.width = 128
	light.height = 128
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5, 0.5)
	light.fill_to = Vector2(0.98, 0.88) if vignette else Vector2(1.0, 0.5)
	light.gradient = Gradient.new()
	var clear := Color(color, 0)
	light.gradient.colors = PackedColorArray([clear, color] if vignette else [color, clear])
	market_art(page, "ResultLight", light, area).stretch_mode = TextureRect.STRETCH_SCALE


func build_result_card(page: Control, emblem: Texture2D) -> void:
	var card := Rect2(195, 300, 468, 726) if won else Rect2(166, 133, 557, 864)
	var hero: Dictionary = run["ch"]
	var tint := Color.WHITE if won else Color("87999f")
	market_place(page, make_panel(), card.grow(-8))
	var art := market_art(page, "HeroArt", hero_card_texture(hero.id), hero_card_area(card))
	art.modulate = tint
	if art.texture == null:
		market_label(page, hero.emoji, hero_card_area(card), 150)
	var border := market_art(page, "LoteriaFrame", market_texture("lottery_frame"), card)
	border.modulate = Color(1.23, 1.13, 0.88) if won else tint
	var plate := Rect2(card.position + Vector2(0.18, 0.884) * card.size, Vector2(0.64, 0.073) * card.size)
	var title := market_label(page, hero.card_title, plate,
		fit_font_size(hero.card_title, plate.size.x, 39, 12, display_font), MARKET_INK, true)
	title.name = "HeroTitle"
	curve_card_title(title, card)
	var badge := Rect2(card.position + Vector2(0.04, 0.025) * card.size, Vector2(0.20, 0.10) * card.size)
	if border.texture != null:
		badge = frame_badge(card, badge)
	market_number(page, str(Data.CHARACTERS.find(hero) + 1), badge, 44, MARKET_INK).name = "HeroNumber"
	var stamp := 130 if won else 154
	market_art(page, "ResultEmblem", emblem, Rect2(card.end.x - stamp - 14, card.position.y + 50, stamp, stamp))


func build_result_summary(page: Control) -> void:
	var panel := screen_parchment(page, Rect2(880, 354, 872, 544))
	panel.name = "ResultSummary"
	screen_ribbon(panel, "RESUMEN", Rect2(248, -37, 376, 120), 51, true)
	var rows := Control.new()
	rows.name = "ResultRows"
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	market_place(panel, rows, Rect2(60, 79, 752, 394))
	var danger: int = run["danger"]
	var entries := [
		["RONDAS SUPERADAS" if won else "RONDA ALCANZADA", "%d / %d" % [active_rounds_total() if won else run["wave"], active_rounds_total()], market_texture("hud/end_skull")],
		["ZOMBIS ELIMINADOS", str(run["kills"]), stat_icon("dmg")],
		["MONEDAS GANADAS", str(run["coins_earned"]), market_texture("hud/coin")],
		["NIVEL FINAL", str(run["level"]), stat_icon("xp_gain")],
		["PICANTE", "%d · %s" % [danger, Data.DANGER[danger].name.to_upper()], market_texture("screens/picante_%d" % (danger + 1))],
		["MEJOR PUNTUACIÓN", str(best), market_texture(RESULT_EMBLEMS[1])],
	]
	var face := page.get_theme_font("font")
	for i in entries.size():
		var row := Control.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		market_place(rows, row, Rect2(0, i * 66, 752, 66))
		market_art(row, "Icon", entries[i][2], Rect2(4, 10, 46, 46))
		var caption: String = entries[i][0]
		var value: String = entries[i][1]
		var heading := market_label(row, caption, Rect2(62, 0, 408, 64), fit_font_size(caption, 408, 33, 18, face), MARKET_INK)
		heading.name = "Caption"
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var amount := market_label(row, value, Rect2(480, 0, 266, 64), fit_font_size(value, 266, 36, 18, face), MARKET_INK)
		amount.name = "Value"
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if i < entries.size() - 1:
			var line := ColorRect.new()
			line.color = Color("6b492a50")
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			market_place(row, line, Rect2(0, 65, 752, 2))


func show_flat_result() -> void:
	var vb := make_overlay()
	add_label(vb, ("🏆 ¡Ganaste! Sobreviviste las %d rondas" % active_rounds_total()) if won else ("💀 Te comieron en la ronda %d" % run["wave"]), 30)
	add_label(vb, "Personaje: %s %s  /  %s" % [run["ch"]["emoji"], run["ch"]["name"], danger_text(run["danger"])])
	add_label(vb, "Enemigos derrotados: %d" % run["kills"])
	add_label(vb, "Monedas ganadas: %d   ·   Nivel: %d" % [run["coins_earned"], run["level"]])
	add_label(vb, "Puntuación: %d   ·   Mejor: %d" % [run["score"], best], 22, Color(1, 0.84, 0.3))
	var b := Button.new()
	b.name = "FlatResultMenu"
	b.text = "Volver al menú"
	b.pressed.connect(show_menu)
	vb.add_child(b)


func pause_box(parent: Control, color: Color, padding: int) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color("455a52")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		style.set_content_margin(side, padding)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel


func pause_button(parent: Control, id: String, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.name = id
	button.text = caption
	button.custom_minimum_size.y = 36
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func set_run_paused(value: bool) -> void:
	if state != "wave" or paused == value:
		return
	if options_from_pause and not value:
		clear_ui()
		options_from_pause = false
	paused = value
	sync_music()
	banner_layer.visible = not paused
	if paused:
		show_pause()
	else:
		close_pause()


func close_pause() -> void:
	var overlay := screen_ui.get_node_or_null("PauseOverlay")
	if overlay != null:
		overlay.queue_free()
		screen_ui.remove_child(overlay)


func restart_from_pause() -> void:
	close_pause()
	new_run(run["ch"]["id"], run["starter"], run["danger"])


func leave_from_pause() -> void:
	close_pause()
	show_menu()


func show_pause() -> void:
	var bg := ColorRect.new()
	bg.name = "PauseOverlay"
	bg.theme = ui_theme
	bg.color = Color(0.015, 0.026, 0.026, 0.77)
	screen_ui.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if screen_has_frame() and not shop_art.is_empty():
		show_market_pause(bg)
		return
	var center := CenterContainer.new()
	bg.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := pause_box(center, Color("172424"), 20)
	panel.name = "PausePanel"
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	panel.add_child(body)
	add_label(body, "PAUSA", 32, HUD_GOLD)
	add_label(body, pause_summary(), 16, HUD_MUTED).name = "RunSummary"
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	body.add_child(columns)
	var actions := VBoxContainer.new()
	actions.custom_minimum_size.x = 220
	actions.add_theme_constant_override("separation", 8)
	pause_box(columns, Color("202f2d"), 12).add_child(actions)
	for item in pause_actions(false):
		var button := pause_button(actions, item[0], item[1], item[2])
		if item[0] == "Continue":
			button.grab_focus()
	add_label(actions, "Velocidad de juego", 14, HUD_MUTED)
	var speeds := HBoxContainer.new()
	speeds.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_child(speeds)
	build_speed_buttons(speeds, false)

	var weapons := VBoxContainer.new()
	weapons.custom_minimum_size.x = 210
	pause_box(columns, Color("202f2d"), 12).add_child(weapons)
	add_label(weapons, "Armas (%d/%d)" % [run["weapons"].size(), Data.MAX_WEAPONS], 20, HUD_GOLD)
	for slot in run["weapons"]:
		var w: Dictionary = Data.WEAPONS[slot["id"]]
		var row := HBoxContainer.new()
		weapons.add_child(row)
		tier_weapon_art(row, w, slot.get("tier", 1), Vector2(36, 34))
		add_label(row, w["name"], 14)
	add_class_summary(weapons, true)

	build_stats(pause_box(columns, Color("202f2d"), 12), 220)
	add_label(body, "P / Esc para continuar", 14, HUD_MUTED)


func pause_summary() -> String:
	return "%s  /  RONDA %02d  /  %s  /  PTS %d" % [run["ch"]["name"], run["wave"], danger_text(run["danger"]), run["score"]]


func pause_actions(textured: bool) -> Array:
	return [["Continue", "Continuar", set_run_paused.bind(false)], ["Restart", "Reiniciar", restart_from_pause],
		["PauseOptions", "Opciones", show_options],
		["MainMenu", "Menú principal" if textured else "Volver al menú principal", leave_from_pause]]


func build_speed_buttons(speeds: HBoxContainer, textured: bool) -> void:
	var rates := {"1": 1.0, "1.5": 1.5, "2": 2.0}
	for rate in rates:
		var speed: float = rates[rate]
		var button := pause_button(speeds, "Speed" + rate.replace(".", "_"), rate + "x", set_game_speed.bind(speed, speeds))
		if textured:
			skin_button(button)
			button.add_theme_font_size_override("font_size", 28)
			var active := shop_style("gold_button")
			# The full-size gold endcaps would consume this entire 121 px button.
			# Preserve the corners but scale the artwork around the speed label.
			active.set_texture_margin(SIDE_LEFT, 16)
			active.set_texture_margin(SIDE_RIGHT, 16)
			var active_hover := active.duplicate() as StyleBoxTexture
			active_hover.modulate_color = Color(1.15, 1.12, 1.05)
			button.add_theme_stylebox_override("pressed", active)
			button.add_theme_stylebox_override("hover_pressed", active_hover)
			button.add_theme_color_override("font_pressed_color", MARKET_INK)
			button.add_theme_color_override("font_hover_pressed_color", MARKET_INK)
		button.custom_minimum_size = Vector2(121, 60) if textured else Vector2(60, 36)
		button.toggle_mode = true
		button.set_meta("rate", speed)
		button.set_pressed_no_signal(Engine.time_scale == speed)


func show_market_pause(bg: Control) -> void:
	var page := Control.new()
	page.scale = Vector2.ONE / UI_SCALE
	market_place(bg, page, Rect2(0, 0, Data.W, Data.H))
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.name = "PausePanel"
	var style := market_slice("panel", Data.UI_PANEL_MARGINS, MARKET_TEAL)
	for side in 4:
		style.set_content_margin(side, 0)
	panel.add_theme_stylebox_override("panel", style)
	market_place(page, panel, Rect2(127, 237, 1666, 763))
	var body := Control.new()
	panel.add_child(body)
	screen_ribbon(page, "PAUSA", Rect2(655, 71, 610, 222), 104, true)
	market_label(body, pause_summary(), Rect2(41, 66, 1584, 43), 29, MARKET_GOLD).name = "RunSummary"
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 18)
	market_place(body, actions, Rect2(78, 126, 432, 0))
	for item in pause_actions(true):
		var button := make_button(item[0], item[1], item[2])
		actions.add_child(button)
		if item[0] == "Continue":
			ornate_gold_button(button, 38)
			button.grab_focus()
		button.custom_minimum_size.y = 82
	var speed_panel := shop_panel(body, "class_strip", Rect2(77, 576, 434, 130))
	screen_ribbon(speed_panel, "VELOCIDAD DE JUEGO", Rect2(31, -21, 372, 60), 23)
	var speeds := HBoxContainer.new()
	speeds.alignment = BoxContainer.ALIGNMENT_CENTER
	speeds.add_theme_constant_override("separation", 11)
	market_place(speed_panel, speeds, Rect2(0, 43, 434, 60))
	build_speed_buttons(speeds, true)

	var weapons := shop_panel(body, "inventory_panel", Rect2(551, 125, 515, 384), "PauseWeapons")
	screen_ribbon(weapons, "ARMAS (%d/%d)" % [run["weapons"].size(), Data.MAX_WEAPONS],
		Rect2(109, -24, 297, 65), 29).name = "WeaponHeading"
	for i: int in run["weapons"].size():
		var slot: Dictionary = run["weapons"][i]
		var w: Dictionary = Data.WEAPONS[slot["id"]]
		var pitch := mini(78, 330 / maxi(1, run["weapons"].size()))
		var tall := pitch - 7
		var row := Control.new()
		row.name = "WeaponRow%d" % i
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		market_place(weapons, row, Rect2(24, 42 + i * pitch, 465, tall))
		var name_plate := market_art(row, "WeaponPlate", shop_art["scroll_title"], Rect2(82, 0, 383, tall))
		name_plate.stretch_mode = TextureRect.STRETCH_SCALE
		var tier: int = slot.get("tier", 1) - 1
		var tile := Panel.new()
		tile.name = "WeaponTile"
		tile.add_theme_stylebox_override("panel", market_flat(MARKET_TEAL, Data.RARITY_COLORS[tier]))
		market_place(row, tile, Rect2(0, 0, tall, tall))
		pregame_art(tile, weapon_icons.get(w["id"]), w["emoji"], Vector2.ONE * tall)
		var weapon_name: String = w["name"].to_upper()
		var caption := market_label(row, weapon_name, Rect2(111, 0, 280, tall),
			fit_font_size(weapon_name, 280, 23, 14, weapons.get_theme_font("font")), MARKET_INK)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		market_label(row, Data.WEAPON_TIERS[tier], Rect2(397, 0, 46, tall), 23, MARKET_INK).name = "TierBadge"
	var class_panel := shop_panel(body, "class_strip", Rect2(521, 520, 576, 192), "PauseClasses")
	var classes := VBoxContainer.new()
	market_place(class_panel, classes, Rect2(11, 9, 554, 174))
	add_class_summary(classes, true, true)
	var stats := shop_panel(body, "stats_panel", Rect2(1107, 111, 477, 595))
	var stat_host := VBoxContainer.new()
	market_place(stats, stat_host, Rect2(30, 20, 417, 551))
	build_stats(stat_host, 417, true)
	market_art(page, "PauseFooter", shop_art["scroll_title"], Rect2(701, 956, 518, 84)).stretch_mode = TextureRect.STRETCH_SCALE
	market_label(page, "P / ESC PARA CONTINUAR", Rect2(733, 956, 454, 84), 28, MARKET_INK)


func bonus_percent(value: float) -> String:
	var percent := roundi(value * 100.0)
	return ("+" if percent > 0 else "") + str(percent) + "%"


func set_game_speed(speed: float, buttons: HBoxContainer) -> void:
	Engine.time_scale = speed
	for button in buttons.get_children():
		button.set_pressed_no_signal(button.get_meta("rate") == speed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		set_run_paused(true)


const ESCAPE_BACK_BUTTONS := {
	"select_character": "Back", "select_weapon": "Back", "select_danger": "Back",
	"select_mode": "Back", "stats_summary": "StatsBack", "stats_details": "StatsBack",
	"options": "CloseOptions", "help": "CloseHelp",
}


func _input(event: InputEvent) -> void:
	var key_press: bool = event is InputEventKey and event.pressed and not event.echo
	if state == "intro" and (key_press or (event is InputEventMouseButton and event.pressed
			and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE])):
		get_viewport().set_input_as_handled()
		show_menu()
		return
	if not key_press:
		return
	if not binding_action.is_empty() and (state == "options" or options_from_pause):
		get_viewport().set_input_as_handled()
		if event.keycode == KEY_ESCAPE or bindings.set_key(binding_action, event.keycode):
			binding_action = &""
			refresh_binding_caps()
		return
	if event.keycode == KEY_F11:
		set_fullscreen(not settings["fullscreen"])
		get_viewport().set_input_as_handled()
	elif state == "shop" and not screen_ui.has_node("WeaponPopup") and event.is_action_pressed(&"reroll"):
		get_viewport().set_input_as_handled()
		repeat_shop_offers()
	elif event.keycode == KEY_ESCAPE:
		var id: String = "CloseOptions" if options_from_pause else ESCAPE_BACK_BUTTONS.get(state, "")
		if state == "shop" and screen_ui.has_node("WeaponPopup"):
			id = "CancelWeapon"
		if not id.is_empty():
			var back := screen_ui.find_child(id, true, false) as Button
			if back != null and not back.disabled:
				# Consume before the button builds and focuses the destination screen.
				get_viewport().set_input_as_handled()
				back.pressed.emit()


func _unhandled_input(event: InputEvent) -> void:
	# Godot's default directional actions support the D-pad, but ui_accept may lack A.
	if state in ["select_character", "select_weapon", "select_danger"] and event is InputEventJoypadButton and event.pressed \
			and event.button_index == JOY_BUTTON_A and not event.is_action("ui_accept"):
		var focused := get_viewport().gui_get_focus_owner() as Button
		if focused != null and screen_ui.is_ancestor_of(focused) and not focused.disabled:
			focused.pressed.emit()
			get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed and not event.echo:
		if state == "select_danger" and event.keycode >= KEY_0 and event.keycode < KEY_0 + Data.DANGER.size():
			var grid := screen_ui.find_child("DangerGrid", true, false) as GridContainer
			var danger: int = event.keycode - KEY_0
			choose_danger(danger, grid)
			grid.get_child(danger).grab_focus()
			get_viewport().set_input_as_handled()
		elif state in ["select_character", "select_weapon"] and event.keycode >= KEY_1 and event.keycode <= KEY_9:
			var grid_name := "CharacterGrid" if state == "select_character" else "WeaponGrid"
			var grid := screen_ui.find_child(grid_name, true, false) as GridContainer
			var index: int = event.keycode - KEY_1
			if index < grid.get_child_count():
				var tile := grid.get_child(index) as Button
				if tile.name != &"Random":
					tile.grab_focus()
					tile.pressed.emit()
					get_viewport().set_input_as_handled()
		elif state == "levelup" and event.keycode >= KEY_1 and event.keycode <= KEY_4:
			if choose_upgrade(event.keycode - KEY_1):
				get_viewport().set_input_as_handled()
		elif not options_from_pause and event.is_action_pressed(&"pause") and state == "wave":
			set_run_paused(not paused)
			get_viewport().set_input_as_handled()


func create_banner() -> void:
	banner_layer = CanvasLayer.new()
	banner_layer.layer = 2
	add_child(banner_layer)
	var banner_root := make_screen_root(banner_layer)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.theme = ui_theme
	banner_root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	center.offset_top = 150
	center.offset_bottom = 215
	banner_panel = pause_box(center, Color("172424"), 9)
	banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_label = add_label(banner_panel, "", 46, HUD_GOLD)
	banner_label.custom_minimum_size.x = 310
	banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_panel.hide()


func show_banner(caption: String, accent := HUD_GOLD) -> void:
	var center := banner_panel.get_parent() as CenterContainer
	var top := 134.0 if caption.begins_with("¡JEFE!:") else 99.0
	center.offset_top = top
	center.offset_bottom = top + 65.0
	banner_time = 0.0
	banner_label.text = caption
	banner_label.add_theme_color_override("font_color", accent)
	banner_label.show()
	banner_panel.modulate.a = 0.0
	banner_panel.show()


func advance_banner(dt: float) -> void:
	if not banner_panel.visible:
		return
	banner_time += dt
	if banner_time >= BANNER_DURATION:
		if boss_banner_pending:
			boss_banner_pending = false
			show_banner("¡JEFE!: %s" % Data.BOSSES[current_boss_id()]["name"], Color("ff957b"))
			if DisplayServer.get_name() != "headless":
				run["shake"] = SHAKE_TIME
		else:
			banner_panel.hide()
			banner_label.hide()
	else:
		var opacity := minf(banner_time / 0.18, (BANNER_DURATION - banner_time) / 0.30)
		banner_panel.modulate.a = clampf(opacity, 0.0, 1.0)


# ------------------------------------------------------------------ render
func txt(pos: Vector2, text: String, size: int, color := Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER,
		outline := 0, width := -1.0) -> void:
	var w := 400.0 if width < 0 else width
	if audit_hud_text:
		record_hud_text(text, font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 2 * outline, w)
	var x := pos.x - w / 2.0 if align == HORIZONTAL_ALIGNMENT_CENTER else pos.x
	var baseline := Vector2(x, pos.y + size / 3.0)
	if outline > 0:
		draw_string_outline(font, baseline, text, align, w, size, outline, Color("141112"))
	draw_string(font, baseline, text, align, w, size, color)


# Returns the walk-cycle frame of a sprite (falls back to its static image).
func walk_frame(id: String, t: float) -> Texture2D:
	var key := "%s_walk%d" % [id, int(t) % 4]
	return tex[key] if tex.has(key) else tex.get(id)


# Draws a sprite centered at pos with height h; adds shadow, walk bob/sway and horizontal flip.
func draw_sprite(t: Texture2D, pos: Vector2, h: float, flip: bool, phase: float, tint: Color, moving: bool, shadow_opacity := 1.0) -> void:
	var w: float = t.get_width() * h / t.get_height()
	# Cover rotated/bobbing sprites as well as the elliptical ground shadow.
	if not world_draw_rect.grow(maxf(w, h)).has_point(pos):
		return
	var stride := sin(phase * 9.0) if moving else 0.0
	var bob := absf(stride) * h * 0.05
	var sway := stride * 0.07
	var shadow_radius := Vector2(0.3, 0.09) * h * (66.0 / 64.0)
	var shadow_center := pos + Vector2(0, h * 0.46)
	draw_texture_rect(combat_stamps["disk"], Rect2(shadow_center - shadow_radius, shadow_radius * 2.0), false,
		Color(0, 0, 0, 0.35 * shadow_opacity))
	draw_world_local(pos + Vector2(0, -bob), sway, Vector2(-1.0 if flip else 1.0, 1.0))
	draw_texture_rect(t, Rect2(-w / 2.0, -h / 2.0, w, h), false, tint)
	draw_world_local()


# Generate the dirt, vignette and rubble once; this RNG never affects combat.
func prepare_arena() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 284617
	var size := Data.ARENA_RECT.size
	ground_rng.randomize()
	scan_ground()
	var dirt := Image.create_empty(int(size.x / 2), int(size.y / 2), false, Image.FORMAT_RGB8)
	var noise := FastNoiseLite.new()
	noise.seed = 284617
	noise.frequency = 0.052
	var base := Color("444236")
	for y in dirt.get_height():
		for x in dirt.get_width():
			var grain := 0.085 * noise.get_noise_2d(x, y) + rng.randf_range(-0.019, 0.019)
			dirt.set_pixel(x, y, base + Color(grain, grain, grain * 0.8, 0))
	arena_procedural = ImageTexture.create_from_image(dirt)
	arena_ground = fallback_ground()
	var shade := Image.create_empty(80, 64, false, Image.FORMAT_RGBA8)
	for y in shade.get_height():
		for x in shade.get_width():
			var uv := Vector2(x / 79.0, y / 63.0) * 2.0 - Vector2.ONE
			shade.set_pixel(x, y, Color(0.025, 0.037, 0.032, clampf(uv.length_squared() * 0.28 - 0.06, 0, 0.46)))
	arena_shade = ImageTexture.create_from_image(shade)
	var inset := Data.ARENA_RECT.grow(-22)
	for i in 235:
		var at := Vector2(rng.randf_range(inset.position.x, inset.end.x), rng.randf_range(inset.position.y, inset.end.y))
		var radius := rng.randf_range(2.0, 7.0)
		if i % 8 == 0:
			arena_marks.append(PackedVector2Array([at, at + Vector2(-radius, 5), at + Vector2(radius, 12), at + Vector2(radius * 0.5, 21)]))
		else:
			arena_marks.append(PackedVector2Array([at, at + Vector2(radius, -2), at + Vector2(radius + 2, 2)]))
	var edge := Data.ARENA_RECT
	for horizontal in [true, false]:
		var length := edge.size.x if horizontal else edge.size.y
		var d := 0.0
		while d < length:
			var block := minf(length - d, rng.randf_range(12.0, 34.0))
			var thickness := rng.randf_range(9.0, 14.0)
			for side in 2:
				var offset := rng.randf_range(-1.5, 1.5)
				var at := Vector2(edge.position.x + d, [edge.position.y, edge.end.y][side] + offset)
				var dimensions := Vector2(maxf(1.0, block - 2), thickness)
				if not horizontal:
					at = Vector2([edge.position.x, edge.end.x][side] + offset, edge.position.y + d)
					dimensions = Vector2(thickness, maxf(1.0, block - 2))
				arena_stones.append(Rect2(at - dimensions * (Vector2(0, 0.5) if horizontal else Vector2(0.5, 0)), dimensions))
			d += block


# Ground variants are only listed here; each texture loads on first use.
func scan_ground() -> void:
	ground_variants = []
	ground_index = -1
	for i in range(1, 9):
		var path := "%s/ground_%d.png" % [arena_dir, i]
		if texture_file_exists(path):
			ground_variants.append(path)


func texture_file_exists(path: String) -> bool:
	if path.begins_with("res://"):
		return ResourceLoader.exists(path, "Texture2D")
	return FileAccess.file_exists(path)


func load_ground(path: String) -> Texture2D:
	if not ground_cache.has(path):
		var texture: Texture2D
		if path.begins_with("res://"):
			texture = load(path) as Texture2D
		else:
			var image := Image.load_from_file(path)
			if image != null and not image.is_empty():
				texture = ImageTexture.create_from_image(image)
		if texture == null:
			return null
		ground_cache[path] = texture
	return ground_cache[path]


# Without variants: assets/backgrounds/ground.png, then the procedural dirt.
func fallback_ground() -> Texture2D:
	var slot := arena_dir + "/ground.png"
	if texture_file_exists(slot):
		var texture := load_ground(slot)
		if texture != null:
			return texture
	return arena_procedural


# Called at every round start; uses its own RNG so combat seeds are unaffected.
func choose_ground() -> void:
	set_ground_variant(next_ground_index())


func next_ground_index() -> int:
	return Data.pick_variant(ground_variants.size(), ground_index, ground_rng.randf())


func ground_for_index(index: int) -> Texture2D:
	if index < 0 or index >= ground_variants.size():
		return null
	var path: String = ground_variants[index]
	var texture := load_ground(path)
	if texture != null and not ground_dims.has(path):
		ground_dims[path] = ground_dim_for(texture)
	return texture


func set_ground_variant(index: int) -> void:
	var texture := ground_for_index(index)
	ground_index = index if texture != null else -1
	arena_ground = texture if texture != null else fallback_ground()
	arena_ground_dim = 0.0
	for path in ground_cache:
		if ground_cache[path] == arena_ground:
			if not ground_dims.has(path):
				ground_dims[path] = ground_dim_for(arena_ground)
			arena_ground_dim = ground_dims[path]
			break


# Painted grounds vary in brightness; darken brighter ones so sprites and
# projectiles keep the same contrast as on the darkest variant.
static func ground_dim_for(texture: Texture2D) -> float:
	var image := texture.get_image()
	if image == null or image.is_empty():
		return 0.0
	if image.is_compressed():
		image.decompress()
	image.resize(16, 16, Image.INTERPOLATE_LANCZOS)
	var luma := 0.0
	for y in 16:
		for x in 16:
			luma += image.get_pixel(x, y).get_luminance()
	luma /= 256.0
	return 0.0 if luma <= 0.0 else clampf(1.0 - GROUND_TARGET_LUMA / luma, 0.0, GROUND_MAX_DIM)


func world_transform() -> Transform2D:
	var frame := Data.ARENA_RECT.grow(ARENA_BORDER)
	if settings.get("view") != "full":
		var screen_center := Vector2(Data.W, Data.H) * 0.5
		var frame_center := frame.get_center()
		var target: Vector2 = run["p"]["pos"] if not run.is_empty() else frame_center
		# An axis smaller than the visible span has zero room to scroll.
		var limit := (frame.size * 0.5 - screen_center / Data.CAMERA_ZOOM).max(Vector2.ZERO)
		var center := target.clamp(frame_center - limit, frame_center + limit)
		return Transform2D(0.0, Vector2.ONE * Data.CAMERA_ZOOM, 0.0, screen_center - center * Data.CAMERA_ZOOM)
	# In full mode, keep the original fit and side gutters.
	var playable := Rect2(270, 36, Data.W - 540, Data.H - 72)
	var fit := playable.size / frame.size
	var world_scale := minf(fit.x, fit.y)
	var world_offset := playable.get_center() - frame.get_center() * world_scale
	return Transform2D(0.0, Vector2.ONE * world_scale, 0.0, world_offset)


func hud_transform() -> Transform2D:
	return Transform2D.IDENTITY


func draw_world_local(at := Vector2.ZERO, angle := 0.0, scale := Vector2.ONE) -> void:
	# Sprite poses compose with the world projection rather than replacing it.
	draw_set_transform_matrix(world_draw_base * Transform2D(angle, scale, 0.0, at))


func draw_wave_backdrop() -> void:
	for band in 40:
		var height := Data.H / 40.0
		draw_rect(Rect2(0, band * height, Data.W, height), Color("101917").lerp(Color("20322d"), band / 39.0))


func draw_arena() -> void:
	var arena := Data.ARENA_RECT
	draw_rect(arena.grow(ARENA_BORDER), Color("0c1311"))
	if arena_ground == arena_procedural:
		draw_texture_rect(arena_ground, arena, false)
	else:
		# Reflect alternate tiles so painted edges meet without a hard seam.
		var tile := arena.size * 0.5
		for y in 2:
			for x in 2:
				var center := arena.position + (Vector2(x, y) + Vector2(0.5, 0.5)) * tile
				draw_world_local(center, 0.0, Vector2(1 - 2 * x, 1 - 2 * y))
				draw_texture_rect(arena_ground, Rect2(-tile * 0.5, tile), false)
		draw_world_local()
	if arena_ground_dim > 0.0:
		draw_rect(arena, Color(0.025, 0.035, 0.03, arena_ground_dim))
	# Painted grounds bring their own detail; the scratches suit the procedural dirt.
	for i in arena_marks.size() if arena_ground == arena_procedural else 0:
		var mark := arena_marks[i]
		if mark.size() == 4:
			draw_polyline(mark, Color(0.08, 0.09, 0.06, 0.5), 1.3, true)
		else:
			draw_colored_polygon(mark, Color(0.63, 0.59, 0.46, 0.16) if i % 3 == 0 else Color(0.08, 0.09, 0.07, 0.25))
	draw_texture_rect(arena_shade, arena, false)
	for i in arena_stones.size():
		var stone := arena_stones[i]
		if not stone.grow(2.0).intersects(world_draw_rect):
			continue
		draw_rect(stone, Color("37413a").lerp(Color("586057"), (i * 7 % 11) / 10.0))
		draw_line(stone.position, Vector2(stone.end.x, stone.position.y), Color(0.7, 0.73, 0.62, 0.24))
		draw_line(Vector2(stone.position.x, stone.end.y), stone.end, Color(0.04, 0.07, 0.04, 0.55))


func hud_bar(rect: Rect2, fill: float, color: Color) -> void:
	draw_rect(rect.grow(2), Color("090f0e"))
	draw_rect(rect, Color("25352f"))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(fill, 0.0, 1.0), rect.size.y)), color)


func load_hud_art(folder := HUD_FOLDER) -> void:
	hud_art.clear()
	for stem in HUD_PIECES:
		var path := folder.path_join(String(stem) + ".png")
		var texture := load(path) as Texture2D if ResourceLoader.exists(path, "Texture2D") else null
		if texture == null:
			hud_art.clear()
			return
		hud_art[stem] = texture


func hud_uses_textures() -> bool:
	return hud_art.size() == HUD_PIECES.size()


func hud_fill_width(width: float, value: float, maximum: float) -> float:
	return width * clampf(value / maximum, 0.0, 1.0) if maximum > 0.0 else 0.0


func hud_ribbon_text(wave: int) -> String:
	return "RONDA %d" % wave


func hud_countdown_text(seconds: float) -> String:
	return "JEFE" if is_inf(seconds) else str(maxi(0, ceili(seconds)))


func hud_reserve_text(reserve: int) -> String:
	return "x2: %d" % reserve if reserve > 0 else ""


func hud_progress_state(node: int, wave: int) -> int:
	return 1 if node == wave else (2 if node < wave else 0)


# Layout uses only the screen's base canvas; window stretching is handled by Godot.
func hud_bounds(part: StringName, viewport: Vector2) -> Rect2:
	var scale := minf(viewport.x / Data.W, viewport.y / Data.H)
	var right := viewport.x / scale - 18.0
	var rect: Rect2
	match part:
		&"vitals": rect = Rect2(18, 18, 258, 104)
		&"round": rect = Rect2(right - 157, 18, 130, 74)
		&"boss": rect = Rect2(right - 257, 98, 230, 46)
		&"rail": rect = Rect2(right - 18, 18, 18, 18 + (active_rounds_total() - 1) * hud_rail_pitch())
	var bounds := Rect2(rect.position * scale, rect.size * scale)
	if audit_hud_positions:
		hud_screen_bounds[part] = get_screen_transform() * bounds
	return bounds


func hud_rail_pitch() -> float:
	return 12.0 if active_rounds_total() == Data.MODES["short"] else 9.0


var audit_hud_positions := false
var hud_screen_bounds := {}
var audit_hud_text := false
var hud_text_overflows := PackedStringArray()
var hud_text_count := 0
var hud_captions := PackedStringArray()


func record_hud_text(caption: String, width: float, available: float) -> void:
	if audit_hud_text:
		hud_text_count += 1
		if width > available + 2.0:
			hud_text_overflows.append("%s: %.1f > %.1f" % [caption, width, available])


func hud_text(area: Rect2, caption: String, points: int, tint: Color, face: Font,
		align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	if caption.is_empty():
		return
	if audit_hud_text:
		hud_captions.append(caption)
	var width := face.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
	if width > area.size.x:
		points = fit_font_size(caption, area.size.x, points, 1, face)
	record_hud_text(caption, face.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x, area.size.x)
	var baseline := Vector2(area.position.x, area.get_center().y
		+ (face.get_ascent(points) - face.get_descent(points)) * 0.5).round()
	var outline := maxi(2, roundi(points * 0.08))
	draw_string_outline(face, baseline, caption, align, area.size.x, points, outline, Color("101113"))
	draw_string(face, baseline, caption, align, area.size.x, points, tint)


var hud_backing := market_flat(Color(0.045, 0.075, 0.07, 0.70), Color.TRANSPARENT, 0)


func draw_compact_hud_bar(rect: Rect2, value: float, maximum: float, tint: Color) -> void:
	draw_rect(rect, Color("26332f"))
	var fill := hud_fill_width(rect.size.x, value, maximum)
	if fill > 0.0:
		draw_rect(Rect2(rect.position, Vector2(fill, rect.size.y)), tint)


func draw_hud() -> void:
	var viewport := Vector2(Data.W, Data.H)
	var vitals := hud_bounds(&"vitals", viewport)
	var origin := vitals.position
	draw_style_box(hud_backing, vitals)
	var use_art := hud_uses_textures()
	if use_art:
		draw_texture_rect(hud_art[&"heart"], Rect2(origin + Vector2(10, 10), Vector2(26, 26)), false)
		draw_texture_rect(hud_art[&"coin"], Rect2(origin + Vector2(10, 73), Vector2(24, 24)), false)
	else:
		draw_circle(origin + Vector2(22, 85), 9, HUD_GOLD, true, -1.0, true)
		hud_text(Rect2(origin + Vector2(9, 10), Vector2(26, 26)), "+", 22, Color("f78578"), hud_bold)
	var maximum := max_hp()
	var hp := clampf(run["p"]["hp"], 0.0, maximum)
	var flash := clampf((run["p"]["inv"] - 0.36) / 0.14, 0.0, 1.0)
	var health := Rect2(origin + Vector2(44, 11), Vector2(202, 25))
	draw_compact_hud_bar(health, hp, maximum, Color("ad3542").lightened(flash * 0.35))
	hud_text(health, "%d/%d" % [ceili(hp), roundi(maximum)], 19, MARKET_CREAM, hud_bold)

	var xp := xp_hud_data()
	var experience := Rect2(origin + Vector2(89, 44), Vector2(157, 18))
	draw_compact_hud_bar(experience, xp["xp"], xp["target"], Color("278a80"))
	hud_text(Rect2(origin + Vector2(12, 44), Vector2(69, 18)), "LV. %d" % xp["level"],
		18, MARKET_CREAM, hud_bold, HORIZONTAL_ALIGNMENT_LEFT)
	hud_text(experience, "%d/%d XP" % [floori(xp["xp"]), xp["target"]], 15, MARKET_CREAM, hud_bold)

	var coins := str(run["coins"])
	var coin_width := minf(100.0, hud_bold.get_string_size(coins, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x)
	hud_text(Rect2(origin + Vector2(41, 73), Vector2(coin_width, 24)), coins, 22, HUD_GOLD, hud_bold, HORIZONTAL_ALIGNMENT_LEFT)
	var reserve_x := 41.0 + coin_width + 10.0
	hud_text(Rect2(origin + Vector2(reserve_x, 73), Vector2(246.0 - reserve_x, 24)),
		hud_reserve_text(run["coin_reserve"]), 16, HUD_GOLD, hud_bold, HORIZONTAL_ALIGNMENT_LEFT)

	var wave: int = run["wave"]
	var round_panel := hud_bounds(&"round", viewport)
	draw_style_box(hud_backing, round_panel)
	hud_text(Rect2(round_panel.position + Vector2(6, 5), Vector2(118, 24)),
		hud_ribbon_text(wave), 22, MARKET_CREAM, display_font)
	var countdown := hud_countdown_text(run["time_left"])
	hud_text(Rect2(round_panel.position + Vector2(6, 28), Vector2(118, 39)), countdown,
		32 if countdown == "JEFE" else 38, HUD_GOLD, display_font)

	for boss in run["enemies"]:
		if not boss.has("ai") or boss["hp"] <= 0.0:
			continue
		var boss_panel := hud_bounds(&"boss", viewport)
		draw_style_box(hud_backing, boss_panel)
		var enraged := boss_enraged(boss)
		var caption: String = boss["t"]["name"]
		hud_text(Rect2(boss_panel.position + Vector2(7, 2), Vector2(216, 26)),
			caption + (" · FURIA" if enraged else ""), 18, Color("ff957b") if enraged else MARKET_CREAM, hud_bold)
		draw_compact_hud_bar(Rect2(boss_panel.position + Vector2(9, 31), Vector2(212, 8)),
			boss["hp"], boss["max_hp"], Color("f78578") if enraged else Color("c35264"))
		break

	var rail := hud_bounds(&"rail", viewport)
	draw_style_box(hud_backing, rail)
	var at := rail.position + Vector2(9, 9)
	draw_line(at, Vector2(at.x, rail.end.y - 9), Color("7e7968"), 1.0, true)
	var total := active_rounds_total()
	for i in range(1, total + 1):
		var progress := hud_progress_state(i, wave)
		var tint := HUD_GOLD if progress == 1 else (Color("c3a774") if progress == 2 else Color("8c968d"))
		if Data.wave_untimed(i, total):
			draw_hud_boss_marker(at, tint)
		else:
			draw_circle(at, 3.6 if progress == 1 else 2.6, tint, true, -1.0, true)
		at.y += hud_rail_pitch()


func draw_hud_boss_marker(at: Vector2, tint: Color) -> void:
	draw_circle(at - Vector2(0, 0.7), 3.8, tint, true, -1.0, true)
	draw_rect(Rect2(at + Vector2(-2.3, 1), Vector2(4.6, 2.8)), tint)
	for x in [-1.4, 1.4]:
		draw_circle(at + Vector2(x, -0.6), 0.9, Color("101917"), true, -1.0, true)


func draw_weapon_icon(w: Dictionary, pos: Vector2, facing: float, size: float, flip := false) -> void:
	var icon: Texture2D = weapon_icons.get(w["id"])
	if icon == null:
		txt(pos, w["emoji"], int(size * 0.48))
		return
	# The artwork points up-right. Mirroring Y changes that baseline to down-right.
	draw_world_local(pos, facing + (-PI / 4.0 if flip else PI / 4.0), Vector2(1, -1 if flip else 1))
	draw_texture_rect(icon, Rect2(-size / 2.0, -size / 2.0, size, size), false)
	draw_world_local()


func draw_fx_frame(key: String, pos: Vector2, angle: float, rect: Rect2,
		progress: float, tint := Color.WHITE) -> bool:
	if not fx_art.has(key):
		return false
	var sheet: Dictionary = fx_art[key]
	var cell: int = sheet["cell"]
	var frame := clampi(floori(progress * sheet["frames"]), 0, sheet["frames"] - 1)
	draw_world_local(pos, angle)
	draw_texture_rect_region(sheet["texture"], rect, Rect2(frame * cell, 0, cell, cell), tint)
	draw_world_local()
	return true


func projectile_trail_rect(vel: Vector2, age: float, width: float, index: int) -> Rect2:
	if index >= effective_effects()["trails"]:
		return Rect2()
	var length := minf(60.0, vel.length() * minf(age, 0.065))
	return Rect2(-length, -width, length, 2.0 * width)


func draw_projectile(b: Dictionary, offset: Vector2, index: int) -> void:
	var w: Dictionary = b["weapon"]
	var age: float = b["age"]
	# Blend the visual origin from the muzzle into the unchanged gameplay trajectory.
	var pos: Vector2 = b["pos"] + offset + b["visual_offset"] * maxf(0.0, 1.0 - age / SHOT_ALIGN_TIME)
	if not world_draw_rect.grow(72.0).has_point(pos):
		return
	var vel: Vector2 = b["vel"]
	var dir := vel.normalized()
	var color: Color = b["color"]
	var width := 6.0 if b["explode"] > 0.0 else 3.0
	var length := 16.0 if w["pierce"] > 0 or b["explode"] > 0.0 else 11.0
	var trail_scale := 0.65 if w["sfx"] == "L" else (1.3 if w["sfx"] == "H" else 1.0)
	var trail_alpha := 0.72 if w["sfx"] == "L" else 1.0
	if fx_art.has("trail"):
		var rect := projectile_trail_rect(vel, age, width * trail_scale, index)
		if rect.has_area():
			var fade := minf(1.0, age / 0.025)
			if not w.get("returns", false):
				fade *= clampf(b["left"] / 55.0, 0.0, 1.0)
			draw_world_local(pos, vel.angle())
			draw_texture_rect(fx_art["trail"]["texture"], rect, false, Color(color.lerp(Color.WHITE, 0.65), 0.68 * fade * trail_alpha))
			draw_world_local()
	elif index < effective_effects()["trails"]:
		var trail := dir * minf(length, vel.length() * minf(age, 0.025))
		draw_line(pos - trail - dir * length * 0.5, pos, Color(color, 0.38 * trail_alpha), width * trail_scale, true)
	if w.get("returns", false):
		draw_weapon_icon(w, pos, age * 21.0, 34.0)
		return
	if b["explode"] > 0.0:
		draw_circle(pos, width + 1.0, Color("431c19"), true, -1.0, true)
		draw_circle(pos, width - 1.0, color, true, -1.0, true)
		draw_circle(pos - dir * 2.0, 2.0, Color.WHEAT, true, -1.0, true)
	else:
		draw_line(pos - dir * length, pos, color, width + 1.5, true)
		draw_line(pos - dir * length * 0.65, pos, color.lerp(Color.WHITE, 0.70), 2.0, true)


func draw_slash(w: Dictionary, pos: Vector2, aim: float, progress: float) -> void:
	var reach: float = w["range"]
	var facing := aim + swing_angle(w, progress)
	var size := reach * 1.05
	if draw_fx_frame("slash", pos + Vector2.from_angle(facing) * reach * 0.60, facing,
			Rect2(Vector2.ONE * -size * 0.5, Vector2.ONE * size), progress, Color(1.0, 0.97, 0.86, 0.82)):
		return
	if progress <= 0.22 or progress >= 0.93:
		return
	var head := swing_angle(w, minf(0.68, progress))
	var tail := swing_angle(w, maxf(0.18, minf(0.68, progress) - 0.23))
	if head - tail < 0.005:
		return
	var color := slash_color(w)
	var alpha := (1.0 - smoothstep(0.55, 0.93, progress)) * 0.66
	for i in 13:
		var t := i / 12.0
		var dir := Vector2.from_angle(aim + lerpf(tail, head, t))
		slash_points[i] = pos + dir * reach
		slash_points[25 - i] = pos + dir * (reach - lerpf(1.0, 12.0, t))
		if i > 0:
			draw_line(slash_points[i - 1], slash_points[i], Color(color, alpha * t), 2.0, true)
	draw_colored_polygon(slash_points, Color(color, 0.74 * alpha))


func draw_equipped_weapons(pp: Vector2) -> void:
	var slots: Array = run["weapons"]
	for i in slots.size():
		var slot: Dictionary = slots[i]
		var w := Data.tier_stats(Data.WEAPONS[slot["id"]], slot.get("tier", 1))
		var orbit := weapon_slot_offset(i, slots.size())
		var pos := pp + orbit
		var aim: float = manual_aim_angle(get_local_mouse_position()) if show_manual_crosshair() else run["aim"]
		var swing: float = slot.get("swing", 0.0)
		var recoil: float = slot.get("recoil", 0.0)
		var muzzle: float = slot.get("muzzle", 0.0)
		var facing := aim
		if swing > 0.0:
			aim = slot["aim"]
			facing = aim
			if w["anim"] == "thrust":
				var elapsed := THRUST_TIME - swing
				var dir := Vector2.from_angle(aim)
				pos += dir * thrust_extension(w, elapsed)
				if elapsed >= 0.055 and elapsed < 0.125:
					draw_fx_frame("slash", pos + dir * MUZZLE_DISTANCE, aim,
						Rect2(-16, -16, 32, 32), (elapsed - 0.055) / 0.07, Color(1, 1, 0.87, 0.8))
			else:
				var progress := 1.0 - swing / SWING_TIME
				var angle := swing_angle(w, progress)
				facing += angle
				if w["anim"] == "spin":
					pos = pp + orbit.rotated(angle)
					draw_circle(pp, orbit.length(), Color(slash_color(w), 0.34 * sin(PI * progress)), false, 2.0, true)
				else:
					var reach: float = w["range"] - WEAPON_SIZE * 0.34
					var attack := smoothstep(0.0, 0.32, progress) * (1.0 - smoothstep(0.68, 1.0, progress))
					pos = pos.lerp(pp + Vector2.from_angle(facing) * reach, attack)
					draw_slash(w, pp, aim, progress)
		elif recoil > 0.0:
			facing = slot["aim"]
			pos -= Vector2.from_angle(facing) * recoil_distance(recoil)
		# Keep the handedness fixed through a swing so a full turn doesn't snap midway.
		var flip := cos(aim if swing > 0.0 else facing) < 0.0
		draw_weapon_icon(w, pos, facing, WEAPON_SIZE, flip)
		if muzzle > 0.0:
			var dir := Vector2.from_angle(facing)
			var tip := pos + dir * MUZZLE_DISTANCE
			var power := muzzle / MUZZLE_TIME
			var size := 50.0 if w["pellets"] > 1 else 38.0
			var flash_scale := 0.72 if w["sfx"] == "L" else (1.28 if w["sfx"] == "H" else 1.0)
			var alpha := 0.72 if w["sfx"] == "L" else 1.0
			var length := size * flash_scale
			var height := size * flash_scale
			if draw_fx_frame("muzzle", tip, facing, Rect2(-length * 0.28, -height * 0.5, length, height), 1.0 - power, Color(1, 1, 1, alpha)):
				continue
			var color := Color(projectile_color(w).lerp(Color.WHEAT, 0.65), power * alpha)
			var flash_size := (1.3 if w["pellets"] > 1 else 1.0) * (0.4 + 0.6 * power) * flash_scale
			draw_line(tip - dir * 3.0, tip + dir * 16.0 * flash_size, color, 3.0, true)
			draw_line(tip - dir.orthogonal() * 7.0 * flash_size, tip + dir.orthogonal() * 7.0 * flash_size, color, 2.0, true)
			draw_circle(tip, 4.0 * flash_size, Color(Color.WHITE, power), true, -1.0, true)


func draw_orb(at: Vector2, value: int, has_xp: bool) -> void:
	var tier := 0
	for threshold: int in Data.DROP_VALUE_STEPS:
		if value < threshold:
			break
		tier += 1
	var radius: float = Data.DROP_VISUAL_RADII[tier]
	radius += 0.5 * sin(anim_t * 5.0 + at.x * 0.07 + at.y * 0.04)
	if has_xp:
		draw_circle(at, radius + 3.0, Color("ffd27b65"), false, 1.5, true)
	draw_circle(at + Vector2(0, 1), radius, Color("39200f"), true, -1.0, true)
	draw_circle(at, radius - 1.5, Color("ae6724"), true, -1.0, true)
	draw_circle(at, radius - 3.2, Color("f4bb51"), true, -1.0, true)
	draw_arc(at, radius - 4.3, PI * 1.06, PI * 1.78, 12, Color("fff1b4"), 1.5, true)


func draw_tamal(at: Vector2) -> void:
	if tamal_icon != null:
		var size := TAMAL_ICON_SIZE
		draw_world_local(at + Vector2(0, size * 0.36), 0.0, Vector2(1.0, 0.32))
		draw_circle(Vector2.ZERO, size * 0.42, Color(0, 0, 0, 0.4))
		draw_world_local()
		draw_texture_rect(tamal_icon, Rect2(at - Vector2(size, size) / 2.0, Vector2(size, size)), false)
		return
	draw_circle(at, 13, Color("192b24"), true, -1.0, true)
	var husk := PackedVector2Array([at + Vector2(-10, -2), at + Vector2(5, -8),
		at + Vector2(11, 2), at + Vector2(-4, 8)])
	draw_colored_polygon(husk, Color("f1c878"))
	draw_line(at + Vector2(-2, -5), at + Vector2(4, 5), Color("859442"), 4, true)
	draw_line(at + Vector2(8, -11), at + Vector2(16, -11), Color("8effb9"), 2, true)
	draw_line(at + Vector2(12, -15), at + Vector2(12, -7), Color("8effb9"), 2, true)


func draw_charge_lane(origin: Vector2, target: Vector2, width: float, fill: Color, edge: Color) -> void:
	# A lane whose endpoints are both off-screen can still cross the camera.
	if not Rect2(origin, target - origin).abs().grow(width + 12.0).intersects(world_draw_rect):
		return
	var angle := origin.angle_to_point(target)
	var zone := PackedVector2Array()
	for i in 13:
		zone.append(target + Vector2.from_angle(angle - PI / 2.0 + PI * i / 12.0) * width)
	for i in 13:
		zone.append(origin + Vector2.from_angle(angle + PI / 2.0 + PI * i / 12.0) * width)
	var arena := Data.ARENA_RECT
	var frame := PackedVector2Array([arena.position, Vector2(arena.end.x, arena.position.y),
		arena.end, Vector2(arena.position.x, arena.end.y)])
	for part in Geometry2D.intersect_polygons(zone, frame):
		draw_colored_polygon(part, fill)
		var outline: PackedVector2Array = part.duplicate()
		outline.append(part[0])
		draw_polyline(outline, Color(edge, 0.6), 2.0, true)
	draw_line(origin, target, Color("66141e"), 10.0, true)
	draw_dashed_line(origin, target, edge, 3.0, 12.0, true, true)


func draw_boss_mark(e: Dictionary, offset: Vector2) -> Vector2:
	var ai: Dictionary = e["ai"]
	var phase: String = ai["phase"]
	var move: String = ai["move"]
	if phase != "telegraph" and not (phase == "attack" and move in ["jump", "cleaver"]):
		return Vector2.INF
	var rule: Dictionary = Data.BOSS_MOVES[move]
	var origin: Vector2 = ai["origin"] + offset
	var target: Vector2 = ai["target"] + offset
	var pulse := 0.5 + 0.5 * sin(ai["elapsed"] * 19.0)
	var fill := Color(0.53, 0.035, 0.065, 0.40 + pulse * 0.14)
	var edge := Color("ff7d78")
	var label_pos := origin + Vector2(0, -86)
	if move in ["charge", "rush"]:
		draw_charge_lane(origin, target, e["t"]["size"] + 14.0, fill, edge)
	elif move == "triple":
		for i in [-1, 0, 1]:
			var dir := Vector2.from_angle(ai["angle"] + 0.23 * i)
			draw_line(origin, origin + dir * 186.0, fill, 12.0, true)
			draw_dashed_line(origin, origin + dir * 186.0, edge, 2.0, 10.0, true, true)
	else:
		var center := target if move in ["cleaver", "jump"] else origin
		var radius: float = rule["radius"]
		draw_circle(center, radius, fill, true, -1.0, true)
		draw_circle(center, radius, edge, false, 3.0, true)
		draw_circle(center, radius - 6.0, Color(edge, 0.45), false, 1.0, true)
		if move in ["cleaver", "jump"]:
			draw_line(center - Vector2(10, 0), center + Vector2(10, 0), edge, 2.0, true)
			draw_line(center - Vector2(0, 10), center + Vector2(0, 10), edge, 2.0, true)
			var player_y: float = run["p"]["pos"].y + offset.y
			var label_dx := 34.0 if origin.x <= center.x else -34.0
			label_pos = center + Vector2(label_dx, (radius + 13) * (-1.0 if player_y >= center.y else 1.0))
	return label_pos.clamp(Data.ARENA_RECT.position + Vector2(96, 37), Data.ARENA_RECT.end - Vector2(96, 16))


func draw_boss_sprite(e: Dictionary, player: Vector2, offset: Vector2) -> void:
	var id: String = e["boss_id"]
	var ai: Dictionary = e["ai"]
	var phase: String = ai.get("phase", "idle")
	var active := phase in ["attack", "telegraph"]
	var et: Texture2D = walk_frame(id, (anim_t + e["ph"]) * 6.0)
	if active:
		et = tex.get("%s_attack%d" % [id, int(phase == "attack")], et)
	var substitute := et == null and id != "boss"
	if substitute:
		et = walk_frame("boss", (anim_t + e["ph"]) * 6.0)
	var tint := Color.WHITE
	if substitute:
		tint = Color("9766ce") if id == "mariachi" else Color("7299d9")
	if phase == "telegraph":
		tint = tint.lerp(Color("ff806b"), 0.30 + 0.25 * sin(ai["elapsed"] * 21.0))
	tint = enemy_flash_color(e, tint)
	if e["flash"] > 0.0:
		et = flash_textures.get(et, et)
	var h: float = e["t"]["size"] * 3.4 * enemy_hit_scale(e)
	var pos: Vector2 = e["pos"] + offset
	if phase == "attack" and ai["move"] == "jump":
		var progress := clampf(ai["elapsed"] / Data.BOSS_MOVES["jump"]["duration"], 0.0, 1.0)
		draw_world_local(pos, 0.0, Vector2(1, 0.35))
		draw_circle(Vector2.ZERO, 28.0, Color(0.08, 0.03, 0.04, 0.72), true, -1, true)
		draw_world_local()
		pos.y -= sin(PI * progress) * 102.0
	if et == null:
		txt(pos, "🧟", int(h * 0.6), tint)
	else:
		draw_sprite(et, pos, h, player.x < e["pos"].x, anim_t + e["ph"], tint, not active and not substitute)
	if substitute and id == "mariachi":
		var hat := pos + Vector2(0, -h * 0.38)
		var crown := PackedVector2Array([hat + Vector2(-24, 0), hat + Vector2(-16, -24), hat + Vector2(12, -27),
			hat + Vector2(25, 0)])
		draw_colored_polygon(crown, Color("3d2553"))
		draw_polyline(crown, Color("c38d5c"), 2.0, true)
		draw_world_local(hat, -0.08, Vector2(1, 0.22))
		draw_circle(Vector2.ZERO, 47, Color("24142f"), true, -1, true)
		draw_circle(Vector2.ZERO, 46, Color("e4ae69"), false, 3, true)
		draw_world_local()
		draw_line(hat + Vector2(-20, -6), hat + Vector2(20, -9), Color("d8a261"), 3, true)
	elif substitute and id == "luchador":
		var facing := -1.0 if player.x < e["pos"].x else 1.0
		var mask := pos + Vector2(12.0 * facing, -h * 0.37)
		draw_colored_polygon(PackedVector2Array([mask + Vector2(-15, -4), mask + Vector2(14, -6),
			mask + Vector2(12, 6), mask + Vector2(2, 10), mask + Vector2(-10, 4)]), Color("a52845"))
		for x in [-6, 6]:
			draw_line(mask + Vector2(x - 3, -2), mask + Vector2(x + 3, 0), Color("ffe3ad"), 2, true)


# Bake the invariant small circles once. Positions/radii/colors match the original
# commands; supersampling leaves only subpixel edge differences.
func combat_stamp(bounds: Rect2, shapes: String) -> Texture2D:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="%s %s %s %s">%s</svg>' % [
		bounds.size.x, bounds.size.y, bounds.position.x, bounds.position.y, bounds.size.x, bounds.size.y, shapes]
	var image := Image.new()
	image.load_svg_from_string(svg, 4.0)
	return ImageTexture.create_from_image(image)


func prepare_combat_stamps() -> void:
	combat_stamps["disk"] = combat_stamp(Rect2(-66, -66, 132, 132), '<circle r="64" fill="white"/>')
	var splat := '<circle r="%s" fill="#%s"/><circle r="%s" fill="#%s"/><circle cx="-4" cy="-5" r="4" fill="#f3ffbb"/>' % [
		Data.SPIT_RADIUS, Data.SPIT_INK.to_html(false), Data.SPIT_RADIUS - 3.0, Data.SPIT_COLOR.to_html(false)]
	combat_stamps["spit"] = combat_stamp(Rect2(-19, -19, 38, 38), splat)
	var trail := ""
	for i in range(3, 0, -1):
		trail += '<circle cx="%s" r="%s" fill="#%s" opacity="%s"/>' % [
			-Data.SPIT_RADIUS * 0.8 * i, 10.0 - 2.0 * i, Data.SPIT_COLOR.to_html(false), 0.82 - 0.16 * i]
	combat_stamps["trail"] = combat_stamp(Rect2(-48, -10, 48, 20), trail)
	combat_stamps["note"] = note_stamp("f58de8")
	combat_stamps["star"] = note_stamp("ff956f")


func note_stamp(ink: String) -> Texture2D:
	return combat_stamp(Rect2(-12, -12, 24, 24), '<circle r="11" fill="#30172c"/><circle r="10" fill="none" stroke="#%s" stroke-width="1.5"/>' % ink)


func enemy_bullet_visible(at: Vector2, view: Rect2) -> bool:
	return view.grow(maxf(12.0, Data.SPIT_RADIUS * 2.4 + 12.0)).has_point(at)


func draw_enemy_bullet(b: Dictionary, offset: Vector2) -> void:
	var at: Vector2 = b["pos"] + offset
	if not enemy_bullet_visible(at, world_draw_rect):
		return
	if b["kind"] == "spit":
		var velocity: Vector2 = b["vel"]
		if velocity != Vector2.ZERO:
			draw_world_local(at, velocity.angle())
			draw_texture_rect(combat_stamps["trail"], Rect2(-48, -10, 48, 20), false)
			draw_world_local()
		# A zero-velocity spit has all its trail circles entirely under the body.
		draw_texture_rect(combat_stamps["spit"], Rect2(at - Vector2(19, 19), Vector2(38, 38)), false)
		return
	var note: bool = b["kind"] == "note"
	draw_texture_rect(combat_stamps["note" if note else "star"], Rect2(at - Vector2(12, 12), Vector2(24, 24)), false)
	var icon: Texture2D = tex.get("proj_note" if note else "proj_star")
	var color := Color("f58de8") if note else Color("ff956f")
	if icon != null:
		draw_texture_rect(icon, Rect2(at - Vector2(9, 9), Vector2(18, 18)), false)
	elif b["kind"] == "note":
		draw_circle(at + Vector2(-2, 4), 3, color, true, -1.0, true)
		draw_polyline(PackedVector2Array([at + Vector2(0, 4), at + Vector2(0, -6), at + Vector2(5, -3)]), color, 2, true)
	else:
		var vertices := PackedVector2Array()
		for i in 10:
			vertices.append(at + Vector2.from_angle(i * TAU / 10.0 - PI * 0.5) * (7.5 if i % 2 == 0 else 3.2))
		draw_colored_polygon(vertices, color)


func draw_prop(p: Dictionary, offset: Vector2) -> void:
	var pos: Vector2 = p["pos"] + offset
	var texture: Texture2D = tex.get("prop_" + p["type"])
	if texture == null:
		return
	var flash: float = p["flash"] / 0.12
	var at := pos + Vector2(sin(flash * 15.0) * flash * 6.0, 0.0)
	var clock: float = run["spawn_clock"]
	var reveal := clampf((clock - p.get("revealed", clock - PROP_REVEAL_TIME)) / PROP_REVEAL_TIME, 0.0, 1.0)
	if reveal <= 0.0:
		return
	var height := texture.get_height() * (1.0 + 0.07 * flash) * lerpf(0.7, 1.0, reveal)
	draw_sprite(texture, at, height, false, 0.0, Color(1, 1, 1, reveal), false, reveal)
	if flash > 0.0 and flash_textures.has(texture):
		var size := texture.get_size() * (height / texture.get_height())
		draw_texture_rect(flash_textures[texture], Rect2(at - size * 0.5, size), false, Color(1, 1, 1, reveal * flash * 0.85))
	if p["hp"] < p["t"]["hp"]:
		hud_bar(Rect2(pos + Vector2(-25, -texture.get_height() * 0.5 - 11), Vector2(50, 6)), p["hp"] / p["t"]["hp"], Color("ffc477"))


func draw_spawn_x(at: Vector2, remaining: float, outline: Color, ink: Color, fade := 1.0) -> void:
	var pulse := 0.5 + 0.5 * cos(remaining * 25.0)
	var arm := 11.0 + 4.0 * pulse
	outline.a = fade
	ink.a = fade * (0.75 + 0.25 * pulse)
	for stroke in [Vector2(arm, arm), Vector2(arm, -arm)]:
		draw_line(at - stroke, at + stroke, outline, 8.0, true)
		draw_line(at - stroke, at + stroke, ink, 4.0, true)


func _draw() -> void:
	if state != "wave" or run.is_empty():
		return
	if audit_hud_text:
		hud_text_overflows.clear()
		hud_text_count = 0
		hud_captions.clear()
	draw_wave_backdrop()
	world_draw_base = world_transform()
	world_draw_rect = world_draw_base.affine_inverse() * Rect2(0, 0, Data.W, Data.H)
	draw_world_local()
	draw_arena()

	# Only the combat plane shakes; the arena frame, HUD and menus stay fixed.
	var offset := shake_offset()
	var small_fx_view := world_draw_rect.grow(64.0)
	for f in run["fx"]:
		if f["kind"] == "acid_splash":
			var at: Vector2 = f["pos"] + offset
			if not small_fx_view.has_point(at):
				continue
			var alpha: float = minf(1.0, f["life"] * 2.5)
			draw_circle(at, 17.0, Color(Data.SPIT_INK, alpha), true, -1.0, true)
			draw_circle(at, 13.0, Color(Data.SPIT_COLOR, alpha * 0.85), true, -1.0, true)
			for i in 5:
				var splat := at + Vector2.from_angle(i * TAU / 5.0) * (16.0 + 2.5 * i)
				draw_circle(splat, 5.0 - i * 0.65, Color(Data.SPIT_COLOR, alpha), true, -1.0, true)
	for p in run["props"]:
		draw_prop(p, offset)
	var clock: float = run["spawn_clock"]
	for entry in run["prop_warnings"]:
		if clock >= entry["start"]:
			var remaining: float = entry["start"] + PROP_WARNING_TIME - clock
			draw_spawn_x(entry["pos"] + offset, remaining, Color("102c1c"), Color("8dff72"),
				clampf(remaining / 0.14, 0.0, 1.0))
	for entry in run["spawn_warnings"]:
		draw_spawn_x(entry["enemy"]["pos"] + offset, entry["due"] - clock,
			Color("52151f"), Color(1.0, 0.30, 0.30))
	var warning_pos := Vector2.INF
	var warning_label := ""
	for e in run["enemies"]:
		if e.has("ai"):
			warning_pos = draw_boss_mark(e, offset)
			if warning_pos != Vector2.INF:
				warning_label = Data.BOSS_MOVES[e["ai"]["move"]]["label"]
		elif e.get("charge_phase") == "telegraph":
			var t: Dictionary = e["t"]
			var at: Vector2 = e["pos"]
			var end := charge_end(at, e["charge_dir"], t["dash_speed"] * t["dash_time"], charger_bounds(e))
			var pulse := 0.5 + 0.5 * sin(e["charge_left"] * 19.0)
			draw_charge_lane(at + offset, end + offset, t["size"], Color(0.53, 0.035, 0.065, 0.42 + 0.16 * pulse), Color("ff7d78"))
		elif e.get("spit_windup", 0.0) > 0.0:
			var at: Vector2 = e["pos"] + offset
			var end: Vector2 = at + e["spit_direction"] * e["t"]["shot_range"]
			draw_line(at, end, Color(Data.SPIT_INK, 0.85), 5.0, true)
			draw_line(at, end, Color(Data.SPIT_COLOR, 0.80), 2.0, true)
	for ring in run["shockwaves"]:
		draw_circle(ring["pos"] + offset, ring["r"], Color(0.55, 0.03, 0.10, 0.55), false, 18.0, true)
		draw_circle(ring["pos"] + offset, ring["r"], Color("ff9c87"), false, 3.0, true)
	for d in run["drops"]:
		var at: Vector2 = d["pos"] + offset
		if not small_fx_view.has_point(at):
			continue
		if d.has("tamal"):
			draw_tamal(at)
		else:
			draw_orb(at, d.get("v", 0), d.get("xp", 0) > 0)
	# Keep enemy silhouettes and their white hit flash above the fireball.
	var textured_boom := fx_art.has("explosion")
	if textured_boom:
		for f in run["fx"]:
			if f["kind"] == "boom":
				var at: Vector2 = f["pos"] + offset
				if not world_draw_rect.grow(f["r"] + 1.0).has_point(at):
					continue
				var size: Vector2 = Vector2.ONE * f["r"] * 2.0
				draw_fx_frame("explosion", at, 0.0, Rect2(-size / 2.0, size),
					1.0 - f["life"] / f["max"], Color(1, 1, 1, 0.80))
	var pp: Vector2 = run["p"]["pos"]
	for e in run["enemies"]:
		if e.has("ai"):
			draw_boss_sprite(e, pp, offset)
			continue
		var type: String = e["type"]
		var phase: String = e.get("charge_phase", "")
		var fps: float = e["t"].get("walk_fps", 10.0 if type == "runner" or type == "swarm" else 6.0)
		var et: Texture2D = tex.get(type) if phase == "telegraph" or phase == "recover" else (
			walk_frame(type, (anim_t + e["ph"]) * fps))
		var eh: float = e["t"]["size"] * 3.4 * Data.ENTITY_VISUAL_SCALE * enemy_hit_scale(e)
		var pos: Vector2 = e["pos"] + offset
		var base_tint: Color = Data.ELITE["tint"] if e["elite"] else Color.WHITE
		var tint := enemy_flash_color(e, base_tint)
		if et != null:
			if e["flash"] > 0.0:
				et = flash_textures.get(et, et)
			draw_sprite(et, pos, eh, pp.x < e["pos"].x, anim_t + e["ph"], tint, true)
		elif world_draw_rect.grow(eh).has_point(pos):
			txt(pos, "🧟", roundi(eh / 1.7), tint)
		if e.get("spit_windup", 0.0) > 0.0 and small_fx_view.has_point(pos):
			var glow: Vector2 = pos + e["spit_direction"] * 9.0 + Vector2(0, -9)
			var charge: float = 1.0 - e["spit_windup"] / Data.SPIT_WINDUP
			draw_circle(glow, 10.0 + 7.0 * charge, Color(Data.SPIT_INK, 0.9), true, -1.0, true)
			draw_circle(glow, 7.0 + 7.0 * charge, Color(Data.SPIT_COLOR, 0.7 + 0.3 * charge), true, -1.0, true)
	for i in run["bullets"].size():
		draw_projectile(run["bullets"][i], offset, i)
	for b in run["enemy_bullets"]:
		draw_enemy_bullet(b, offset)
	for f in run["fx"]:
		if f["kind"] == "acid_splash":
			continue
		var al: float = maxf(0.0, f["life"] / f["max"])
		var pos: Vector2 = f["pos"] + offset
		if f["kind"] == "impact":
			if not world_draw_rect.grow(f["size"] + 1.0).has_point(pos):
				continue
			var size: Vector2 = Vector2.ONE * f["size"]
			draw_fx_frame("impact", pos, f["angle"], Rect2(-size / 2.0, size), 1.0 - al, f["color"])
			continue
		if f["kind"] == "boom" and textured_boom:
			continue
		if not world_draw_rect.grow(f["r"] * 1.4 + 4.0).has_point(pos):
			continue
		if f["kind"] == "puff":
			draw_circle(pos, f["r"] * (1.4 - al * 0.6), Color(f.get("color", Color(0.5, 0.8, 0.3)), 0.5 * al))
		else:
			var radius: float = f["r"] * lerpf(0.22, 1.0, 1.0 - al * al)
			var color: Color = f["color"]
			var details: bool = f["kind"] != "boom" or effective_effects()["explosion_details"]
			if details and f.get("dark", false):
				for i in 3:
					var drift := Vector2.from_angle(i * TAU / 3.0) * radius * 0.27
					draw_circle(pos + drift, radius * (0.37 + 0.04 * i), Color(0.14, 0.10, 0.10, al * 0.50), true, -1.0, true)
			draw_circle(pos, radius, Color(color, al * 0.85), false, 3.0 * al + 1.0, true)
			if details:
				draw_circle(pos, radius * 0.80, Color(color.lerp(Color.WHITE, 0.6), al * 0.30), false, 2.0, true)

	var p: Dictionary = run["p"]
	var cid: String = run["ch"]["id"]
	var pt: Texture2D = tex.get(cid)
	if p["moving"]:
		pt = walk_frame(cid, anim_t * 8.0)
	if pt != null:
		var ptint := Color(1, 0.4, 0.4, 1.0) if p["inv"] > 0.0 else Color.WHITE
		draw_sprite(pt, pp + offset, 84.0 * Data.ENTITY_VISUAL_SCALE, p["face"] < 0.0, anim_t, ptint, p["moving"] and cid != "pastor")
	else:
		txt(pp + offset, run["ch"]["emoji"], roundi(40 * Data.ENTITY_VISUAL_SCALE))
	draw_equipped_weapons(pp + offset)
	for spark in run["particles"]:
		var tip: Vector2 = spark["pos"] + offset
		if not small_fx_view.has_point(tip):
			continue
		var bright: bool = spark["bright"]
		var long_spark := bright and not fx_art.has("impact")
		var alpha := minf(1.0, spark["life"] / (IMPACT_TIME if bright else 0.15))
		draw_line(tip - spark["vel"] * (0.095 if long_spark else 0.035), tip,
			Color(spark["color"], alpha), 2.0 if long_spark else 1.7, true)
	for f in run["floaters"]:
		var at: Vector2 = f["pos"] + offset
		var kind: String = f["kind"]
		var color := Color.WHITE
		var size := 19
		match kind:
			"levelup", "heal":
				color = Color("8effb9")
				size = 22
			"crit":
				color = Color("ffdc63")
				size = 26
			"hurt":
				color = Color("ff6b6b")
			"dodge":
				color = Color("8bc4ff")
		if not f.has("half_width"):
			f["half_width"] = font.get_string_size(f["txt"], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0 + 6.0
		var label_inset := Vector2(f["half_width"], 15.0)
		at = at.clamp(Data.ARENA_RECT.position + label_inset, Data.ARENA_RECT.end - label_inset)
		if not world_draw_rect.grow_individual(label_inset.x + 4.0, size + 4.0, label_inset.x + 4.0, size + 4.0).has_point(at):
			continue
		if kind == "levelup":
			draw_rect(Rect2(at - label_inset, label_inset * 2.0), Color(0.04, 0.1, 0.08, 0.9))
		txt(at, f["txt"], size, color, HORIZONTAL_ALIGNMENT_CENTER, 4, label_inset.x * 2.0)

	if not warning_label.is_empty():
		var half_width := font.get_string_size(warning_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x / 2.0 + 12.0
		var label_size := Vector2(half_width, 13.0)
		draw_rect(Rect2(warning_pos - label_size, label_size * 2.0), Color("401a22"))
		txt(warning_pos, warning_label, 18, Color("ffe1d4"), HORIZONTAL_ALIGNMENT_CENTER, 0, label_size.x * 2.0)
	draw_set_transform_matrix(hud_transform())
	draw_hud()
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if show_manual_crosshair():
		var at := get_local_mouse_position()
		for axis in [Vector2.RIGHT, Vector2.DOWN]:
			for side in [-1.0, 1.0]:
				var tip: Vector2 = axis * side
				draw_line(at + tip * 3.0, at + tip * 11.0, Color("241c16"), 4.0, true)
				draw_line(at + tip * 4.0, at + tip * 10.0, Color("fff2cc"), 2.0, true)

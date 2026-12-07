extends SceneTree
const Data = preload("res://scripts/data.gd")
const OverflowFixtures = preload("res://tests/smoke.gd")
var failures := 0
# Windowed: godot --path . --script res://tests/shot.gd
# --results captures defeat and victory at 720p, 1080p and 2240×1260; checks badge and ribbon ink.
# --selector audits character ribbons at 720p, 1080p and 1260p, and the menu hero at 720p/1080p.
# Add --before to save the 1080p comparison under separate baseline filenames.
# --overflow captures stress layouts for menu, weapon selection, shop, upgrades and pause.
# --picante captures only the difficulty screen at both sizes, plus a Picante 3 HUD.
# --frontend captures and audits the nine T29 screens at 720p and 1080p.
# --controls captures and audits only Options > Controles at 720p and 1080p (1260p audited, plus a forced-scroll shot).
# --t29-polish refreshes the pause, shared shop stats and kill detail captures.
# --ui captures menu, options, help, pause and the three selection screens at both sizes.
# --ornate-actions captures the menu, mode selection and pause at 720p, 1080p and 1260p.
# BROCHACHO_OPTIONS_CAPTURES_ONLY=1 limits --ui to Options and its open FPS dropdown.
# --props-telegraph captures the green warnings alongside one revealed prop.
# --levelup-cards captures cards, shop and pause stats at both sizes.
# --shop captures the full shop on the secondary tab at both sizes.
# BROCHACHO_SHOP_CAPTURES_ONLY=1 refreshes only shop images in the legacy modes.
# --arena skips UI screens and close-ups; --density prints follow-view counts.
# --density --arena measures without overwriting captures; --new-enemies captures T26 and acid attacks at 1080p.
# --gameplay-options captures and audits Jugabilidad at 720p and 1080p.
# --full-map captures the legacy view; --coin-reserve takes only the reserve HUD shot.
# --hud captures the two game shots plus boss and low-health HUDs at 1080p and 720p.
# --hud-options captures Sonido at both sizes and verifies HUD placement via the windowed selector.
# --props captures the destructible scenery, hit feedback and loot.
# --loot-orbs captures all three token sizes on each ground at follow-camera scale.
# BROCHACHO_SHOT_T24=1 captures only the harvest/dodge shop and its stats tab.
# --weapon-classes captures and audits the class shop and pause at 720p, 1080p and 1260p, plus weapon detail at 1080p.
# --playtest-ui captures and audits shop, inventory detail and Video at three sizes and kill details at two.
# --weapon-anim saves six weapons x six frames; --before names the baseline sheet.
func snap(name: String, expected := Vector2i.ZERO) -> void:
	await process_frame
	await process_frame
	if OS.get_environment("BROCHACHO_SHOP_CAPTURES_ONLY") == "1" and not (name.begins_with("shop") or name.begins_with("stat_icons_shop")):
		return
	var path := "res://captures/%s.png" % name
	var image := root.get_viewport().get_texture().get_image()
	if expected != Vector2i.ZERO and image.get_size() != expected:
		failures += 1
		push_error("Expected %s for %s, got %s" % [expected, name, image.get_size()])
		return
	await write_capture(image, path)


func write_capture(image: Image, path: String) -> void:
	# A screenshot viewer or Windows scanner can briefly hold an existing PNG open.
	# Retry the same framebuffer, not a later frame with different UI state.
	var result := image.save_png(path)
	for attempt in 8:
		if result != ERR_CANT_OPEN and result != ERR_FILE_CANT_OPEN:
			break
		await create_timer(0.25).timeout
		result = image.save_png(path)
	if result != OK:
		failures += 1
		push_error("Could not save %s: %s" % [path, error_string(result)])

func _initialize() -> void:
	seed(712)
	var args := OS.get_cmdline_user_args()
	var m = load("res://main.tscn").instantiate()
	m.save_best = false
	if "--frontend" in args or "--ornate-actions" in args or "--t29-polish" in args or "--hud-options" in args \
			or "--weapon-classes" in args or "--playtest-ui" in args or "--density" in args \
			or "--gameplay-options" in args or "--new-enemies" in args or "--selector" in args or "--controls" in args:
		m.stats.path = ""
		m.bindings.path = ""
		m.settings_path = ""
	root.add_child(m)
	await process_frame
	m.settings["view"] = "full" if "--full-map" in args else "follow"
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(Data.W, Data.H)
	await process_frame
	if "--frontend" in args:
		await snap_frontend(m)
	elif "--controls" in args:
		await snap_controls(m)
	elif "--ornate-actions" in args:
		await snap_ornate_actions(m)
	elif "--t29-polish" in args:
		await snap_frontend(m, true)
		await snap_t29_pause_and_shop(m)
	elif "--results" in args:
		await snap_results(m)
		await check_result_badges(m)
		await check_ribbon_sharpness(m)
	elif "--selector" in args:
		m.set_process(false)
		for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
			root.size = target
			m.show_character_select()
			if target.y == 1080 and "--before" not in args:
				var grid: Node = m.screen_ui.find_child("CharacterGrid", true, false)
				for hero in Data.CHARACTERS:
					var title := grid.get_node("%s/Face/HeroTitle/CurvedTitle" % hero.id)
					print("Selector name size: %s = %d px" % [hero.card_title, title.points])
			if target.y == 1080:
				await snap_audited_page(m, "selectorbefore" if "--before" in args else "selectorafter", target)
				if "--before" not in args:
					await snap("ui_character_select_1080", target)
				m.menu_card_index = 0
				m.show_menu()
				if "--before" not in args:
					var title: Node = m.screen_ui.find_child("MenuHero", true, false).get_node("HeroTitle/CurvedTitle")
					print("Menu name size: %s = %d px" % [title.caption, title.points])
				await snap_audited_page(m, "menubefore" if "--before" in args else "menuafter", target)
			elif "--before" not in args:
				await snap_frontend_page(m, "ui_character_select", target)
				if target.y == 720:
					m.menu_card_index = 0
					m.show_menu()
					await snap_audited_page(m, "menusmall", target)
	elif "--bosses" in args:
		await snap_boss_attacks(m)
	elif "--overflow" in args:
		await snap_overflow(m)
	elif "--picante" in args:
		await snap_picante(m)
	elif "--shop" in args:
		await snap_shop_cases(m)
	elif "--hud-options" in args:
		await snap_hud_options(m)
	elif "--hud" in args:
		await snap_leveling(m, false)
		await snap_coin_reserve(m)
		await snap_hud_cases(m)
	elif "--levelup-cards" in args:
		await snap_levelup_cards(m)
		await snap_stat_panels(m)
	elif "--ui" in args:
		await snap_ui(m)
	elif "--weapon-anim" in args:
		if "--before" in args:
			m.fx_art.clear()
		await snap_weapon_anim(m, "before" if "--before" in args else "after")
	elif "--loot-orbs" in args:
		await snap_loot_orbs(m)
	elif "--props-telegraph" in args:
		await snap_props_telegraph(m)
	elif "--props" in args:
		await snap_props(m)
	elif "--new-enemies" in args:
		await snap_new_enemies(m)
		await snap_spitters(m)
	elif "--gameplay-options" in args:
		await snap_gameplay_options(m)
	elif "--weapon-classes" in args:
		await snap_weapon_classes(m)
	elif "--playtest-ui" in args:
		await snap_weapon_classes(m, true)
		load_generated_portraits(m)
		await snap_frontend(m, true)
		await snap_video_playtest(m)
	elif "--density" in args and "--arena" in args:
		measure_density(m)
	elif OS.get_environment("BROCHACHO_SHOT_T24") == "1":
		await snap_harvest_shop(m)
	elif args.is_empty() and OS.get_environment("BROCHACHO_SHOP_CAPTURES_ONLY") == "1":
		await snap_shop(m)
	else:
		var full := not "--arena" in args and not "--coin-reserve" in args
		if full:
			await snap_menus(m)
		if "--density" in args:
			measure_density(m)
		if "--coin-reserve" in args:
			await snap_coin_reserve(m)
		else:
			await snap_leveling(m, full)
			await snap_grounds(m, full)
			await snap_edge(m)
			await snap_boss_intro(m, full)
			await snap_boss_attacks(m)
			if "--gameplay" in args:
				await snap_gameplay(m)
			if full:
				await snap_shop(m)
	m.music_player.stop()
	m.music_fade_player.stop()
	for player in m.sfx_pool:
		player.stop()
	await process_frame
	m.queue_free()
	await process_frame
	await process_frame
	quit.call_deferred(failures)


func snap_results(m) -> void:
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(2240, 1260)]:
		root.size = target
		for victory in [false, true]:
			m.new_run("pastor", "cuchillo", 3)
			m.run.merge({"wave": 10 if victory else 7, "kills": 640 if victory else 312,
				"coins_earned": 1620 if victory else 845, "level": 17 if victory else 9}, true)
			m.best = 12840 if victory else 8128
			m.end_run(victory)
			await snap("%s_%dp" % ["victoria" if victory else "derrota", target.y], target)


func frame_image() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func badge_ink_bounds(image: Image, center: Vector2, reach: Vector2) -> Rect2i:
	var ink := Rect2i()
	for y in range(ceili(center.y - reach.y), floori(center.y + reach.y)):
		for x in range(ceili(center.x - reach.x), floori(center.x + reach.x)):
			if image.get_pixel(x, y).r < 0.44:
				var pixel := Rect2i(x, y, 1, 1)
				ink = ink.merge(pixel) if ink.has_area() else pixel
	return ink


func check_result_badges(m) -> void:
	var passes := true
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		var zoom: float = target.y / 1080.0
		# Measure against the cream area of the 568×880 source, not the label rectangle.
		var center := (Vector2(166, 133) + Vector2(557, 864) * Vector2(79.32 / 568, 85.43 / 880)) * zoom
		for i in 15:
			var digit := i if i < 10 else i - 9
			m.new_run(Data.CHARACTERS[(digit - 1) % 5].id, "cuchillo", 3)
			m.end_run(false)
			if i < 10:
				var original: Label = m.screen_ui.find_child("HeroNumber", true, false)
				var parent := original.get_parent() as Control
				var area := original.get_rect()
				original.hide()
				m.market_number(parent, str(digit), area, 44, Color("211b15"))
			var ink := badge_ink_bounds(await frame_image(), center, Vector2(25, 28) * zoom)
			var error := (Rect2(ink).get_center() - center).abs()
			print("S39 %s badge %d, %s: dx/dy=%s" % ["fixture" if i < 10 else "defeat", digit, target, error])
			passes = passes and ink.has_area() and error.x <= 1.5 and error.y <= 1.5
	if not passes:
		failures += 1
		push_error("S39 badge ink must be within 1.5 screen pixels on both axes")


# Intermediate coverage divided by the edge length proxy (total variation). A
# wider antialiasing ramp adds intermediate pixels without adding edge length.
func edge_width(image: Image, area: Rect2i) -> float:
	var intermediate := 0.0
	var variation := 0.0
	for y in range(area.position.y, area.end.y - 1):
		for x in range(area.position.x, area.end.x - 1):
			var v := clampf((image.get_pixel(x, y).r - 0.13) / 0.80, 0, 1)
			var right := clampf((image.get_pixel(x + 1, y).r - 0.13) / 0.80, 0, 1)
			var below := clampf((image.get_pixel(x, y + 1).r - 0.13) / 0.80, 0, 1)
			intermediate += 4 * v * (1 - v)
			variation += absf(v - right) + absf(v - below)
	return intermediate / variation if variation > 0 else INF


func check_ribbon_sharpness(m) -> void:
	var passes := true
	var layer := CanvasLayer.new()
	layer.layer = 100
	root.add_child(layer)
	var board := ColorRect.new()
	board.color = Color.BLACK
	board.size = Vector2(1920, 1080)
	layer.add_child(board)
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = target
		for item in [["¡HAS CAÍDO!", Vector2(924, 232), 112], ["CRÉDITOS", Vector2(644, 226), 100],
				["CÓMO JUGAR", Vector2(756, 235), 91]]:
			var area := Rect2(Vector2(300, 200), item[1])
			var title: Label = m.screen_ribbon(board, item[0], area, item[2], true)
			var curve: Control = title.get_node("CurvedTitle")
			curve.ribbon.hide()
			var straight: Label = m.market_label(board, item[0], Rect2(area.position + Vector2(0, 300), area.size),
				curve.points, Color("edbd64"), true)
			straight.add_theme_constant_override("outline_size", curve.outline)
			straight.add_theme_color_override("font_outline_color", Color("211b15"))
			var image := await frame_image()
			var transform := root.get_stretch_transform()
			var curved_edge := edge_width(image, Rect2i(transform * area))
			var straight_edge := edge_width(image, Rect2i(transform * straight.get_rect()))
			print("S39 %s, %s: curved %.3f vs straight %.3f" % [item[0], target, curved_edge, straight_edge])
			passes = passes and is_finite(straight_edge) and curved_edge <= minf(0.8, straight_edge + 0.12)
			curve.ribbon.free()
			title.free()
			straight.free()
	layer.free()
	if not passes:
		failures += 1
		push_error("S39 curved title edges are wider than the straight-label reference")


func snap_overflow(m) -> void:
	m.set_process(false)
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		m.best = 1234567
		m.menu_card_index = 4
		m.show_menu()
		await snap("overflow_menu_%d" % target.y, target)
		m.selected_character = "burrito"
		m.selected_weapon = "ametralladora_frijoles"
		m.show_weapon_select()
		await snap("overflow_weapon_%d" % target.y, target)
		var weapons := OverflowFixtures.overflow_run(m)
		m.stats_tab = 1
		m.queue_redraw()
		m.set_run_paused(true)
		await snap("overflow_pause_%d" % target.y, target)
		m.state = "shop"
		m.paused = false
		OverflowFixtures.overflow_offers(m, weapons, 0)
		await snap("overflow_shop_%d" % target.y, target)
		OverflowFixtures.overflow_upgrades(m, 9)
		await snap("overflow_levelup_%d" % target.y, target)


func snap_weapon_anim(m, label: String) -> void:
	m.set_process(false)
	var draw_calls: Array[int] = []
	var cell := Vector2i(220, 164)
	var sheet := Image.create(cell.x * 6, cell.y * 6, false, Image.FORMAT_RGB8)
	var ids := ["cuchillo", "hacha_carnicero", "trompo_giratorio", "dardos_cilantro", "escopeta_tortillas", "bomba_salsa_roja"]
	for row in ids.size():
		seed(712 + row)
		m.new_run("pastor", ids[row])
		m.set_ground_variant(0)
		m.advance_banner(6.0)
		m.run["props"].clear()
		m.run["prop_warnings"].clear()
		m.run["spawn_t"] = 99.0
		var center: Vector2 = m.run["p"]["pos"]
		m.spawn_enemy("zombie", "", center + Vector2(72 if row < 3 else 104, -8))
		var enemy: Dictionary = m.run["enemies"][0]
		enemy["hp"] = 1000.0
		enemy["stun_left"] = 5.0
		for col in 6:
			if col == 1:
				m.run["weapons"][0]["t"] = 0.0
				m.fire_weapons(0.0)
				m.run["weapons"][0]["t"] = 9.0
			elif col > 1:
				# Fixed fine projectile steps; sample at 0, 40, 80, 160 and 260 ms.
				for tick in [0, 0, 4, 4, 8, 10][col]:
					m.step(0.01, Vector2.ZERO)
			if m.paused:
				m.set_run_paused(false)
			m.queue_redraw()
			await process_frame
			await process_frame
			draw_calls.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			var frame := root.get_viewport().get_texture().get_image()
			if label == "after" and ((row == 1 and col == 3) or (row == 5 and col == 5)):
				var full_path := "res://captures/weapon_fx_%s.png" % ("slash" if row == 1 else "explosion")
				if frame.get_size() != Vector2i(1920, 1080) or frame.save_png(full_path) != OK:
					failures += 1
					push_error("Could not capture a 1920×1080 frame at " + full_path)
			var anchor: Vector2 = m.world_transform() * center
			anchor *= Vector2(frame.get_size()) / Vector2(Data.W, Data.H)
			var crop := frame.get_region(Rect2i(Vector2i(anchor) - Vector2i(78, 82), cell))
			crop.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(crop, Rect2i(Vector2i.ZERO, cell), Vector2i(col, row) * cell)
	print("Weapon capture draw calls (%s, min–max, %d samples): %d–%d" % [label, draw_calls.size(), draw_calls.min(), draw_calls.max()])
	var path := "res://captures/weapon_anim_%s.png" % label
	if sheet.save_png(path) != OK:
		failures += 1
		push_error("Could not save " + path)


func check_badge_ink(target: Vector2i, digit: int, design_center := Vector2(245.32, 215.43),
		design_reach := Vector2(27, 31), context := "Menu") -> void:
	var factor := target.y / 1080.0
	var center := design_center * factor
	var ink := badge_ink_bounds(await frame_image(), center, design_reach * factor)
	var error := (Rect2(ink).get_center() - center).abs()
	print("%s badge %d at %dp: dx/dy=%s" % [context, digit, target.y, error])
	if not ink.has_area() or error.x > 1.5 or error.y > 1.5:
		failures += 1
		push_error("Badge %d at %dp exceeds the 1.5 px tolerance" % [digit, target.y])


func snap_frontend(m, details_only := false) -> void:
	m.set_process(false)
	m.best = 0
	var sample_kills := [6120, 2840, 1150, 780, 540, 410, 310, 260, 180, 120, 95, 35]
	var ids := Data.ENEMIES.keys() + Data.BOSSES.keys()
	for i in ids.size():
		for j in sample_kills[i]:
			m.stats.record_kill(ids[i])
	for pair in [["time_played_s", 20530.0], ["rounds_played", 183], ["rounds_won", 41],
			["rounds_lost", 142], ["damage_dealt", 4920311.0], ["distance_walked", 52000.0],
			["coins_earned", 98410], ["coins_spent", 91230], ["shop_rerolls", 322], ["upgrade_rerolls", 118]]:
		m.stats.add(pair[0], pair[1])
	m.stats.record_bests(1290.0, 0)
	m.settings.merge({"Master": 85, "Music": 70, "SFX": 90, "resolution": 2, "fps_limit": 60}, true)
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		if details_only:
			m.show_stats_details()
			await snap_frontend_page(m, "stats_details", target)
			continue
		m.show_intro()
		await snap_frontend_page(m, "intro_splash", target)
		m.show_menu()
		await snap_frontend_page(m, "main_menu_v3", target)
		m.ui.find_child("Play", true, false).pressed.emit()
		await snap_frontend_page(m, "mode_select", target)
		m.ui.find_child("Back", true, false).pressed.emit()
		m.ui.find_child("Statistics", true, false).pressed.emit()
		await snap_frontend_page(m, "stats_summary", target)
		m.ui.find_child("KillsDetails", true, false).pressed.emit()
		await snap_frontend_page(m, "stats_details", target)
		m.show_menu()
		m.ui.find_child("Options", true, false).pressed.emit()
		for tab in ["sound", "video", "controls", "gameplay"]:
			m.ui.find_child("Tab" + tab.capitalize(), true, false).pressed.emit()
			if tab == "controls":
				m.ui.find_child("Key_pause", true, false).pressed.emit()
			await snap_frontend_page(m, "options_" + tab, target)


func snap_controls(m) -> void:
	m.set_process(false)
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(2240, 1260)]:
		root.size = target
		m.show_options()
		m.ui.find_child("TabControls", true, false).pressed.emit()
		m.ui.find_child("Key_pause", true, false).pressed.emit()
		if target.y == 1260:
			await process_frame
			await process_frame
			var offenders := OverflowFixtures.text_overflows(m.screen_ui)
			if not offenders.is_empty():
				failures += 1
				push_error("Text overflow options_controls at 1260: %s" % "; ".join(offenders))
			else:
				print("PASS overflow options_controls at 1260")
			continue
		await snap_frontend_page(m, "options_controls", target)
	# Stress: twelve extra actions force the themed scroll bar.
	root.size = Vector2i(1920, 1080)
	m.show_options()
	m.ui.find_child("TabControls", true, false).pressed.emit()
	var content := m.ui.find_child("TabControlsContent", true, false) as Control
	content.get_node("BindingScroll").free()
	var captions: Dictionary = m.CONTROL_CAPTIONS.duplicate()
	for i in 12:
		captions[StringName("extra_%d" % i)] = "Acción extra %d" % (i + 1)
	m.build_binding_table(content, captions)
	m.refresh_binding_caps()
	for i in 12:
		var cap := content.find_child("Key_extra_%d" % i, true, false) as Button
		cap.text = "F%d" % (i + 1)
		m.front_button_style(cap, "keycap", 27, m.MARKET_CREAM)
		cap.position.x = 1046.0 - 72.0
		cap.size.x = 144.0
	await snap_frontend_page(m, "options_controls_scroll", Vector2i(1920, 1080))
	m.show_menu()


func snap_ornate_actions(m) -> void:
	m.set_process(false)
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = target
		m.menu_card_index = 0
		m.show_menu()
		await snap_frontend_page(m, "main_menu_v3", target)
		await snap_frontend_page(m, "ui_menu", target)
		m.menu_card_index = 2
		m.show_menu()
		await snap_frontend_page(m, "ui_menu_hero3", target)
		m.ui.find_child("Play", true, false).pressed.emit()
		await snap_frontend_page(m, "mode_select", target)
		m.new_run("burrito", "", 2)
		m.set_run_paused(true)
		m.ui.find_child("Speed1_5", true, false).pressed.emit()
		await snap_frontend_page(m, "ui_pause", target)
		m.ui.find_child("Speed1", true, false).pressed.emit()
		m.set_run_paused(false)


func snap_t29_pause_and_shop(m) -> void:
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = target
		m.new_run("burrito", "", 2)
		m.stats_tab = 0
		m.set_run_paused(true)
		m.ui.find_child("Speed1_5", true, false).pressed.emit()
		await snap_frontend_page(m, "ui_pause", target)
		m.ui.find_child("Speed1", true, false).pressed.emit()
		m.set_run_paused(false)
		if target.y != 1260:
			var weapons := OverflowFixtures.overflow_run(m)
			m.state = "shop"
			m.stats_tab = 1
			OverflowFixtures.overflow_offers(m, weapons, 0)
			await snap_frontend_page(m, "overflow_shop", target)


func snap_frontend_page(m, name: String, target: Vector2i) -> void:
	await snap_audited_page(m, "%s_%d" % [name, target.y], target)


func snap_audited_page(m, name: String, target: Vector2i) -> void:
	await snap(name, target)
	var offenders := OverflowFixtures.text_overflows(m.screen_ui)
	if not offenders.is_empty():
		failures += 1
		push_error("Text overflow %s at %d: %s" % [name, target.y, "; ".join(offenders)])
	else:
		print("PASS overflow %s at %d" % [name, target.y])


func snap_ui(m) -> void:
	m.best = 0
	m.set_process(false)
	m.settings["fullscreen"] = false
	var options_only := OS.get_environment("BROCHACHO_OPTIONS_CAPTURES_ONLY") == "1"
	for index in [2, 0]:
		var target := Vector2i(1920, 1080) if index == 2 else Vector2i(1280, 720)
		m.settings["resolution"] = index
		m.apply_window_resolution()
		# For captures, request the exact framebuffer even when the desktop work area is smaller.
		root.size = target
		m.show_menu()
		if options_only:
			m.show_options()
			var size_name := "large" if index == 2 else "small"
			await snap("options_" + size_name, target)
			m.select_options_tab("video")
			var fps := m.ui.find_child("FpsLimit", true, false) as OptionButton
			fps.show_popup()
			await snap("options_popup_" + size_name, target)
			fps.get_popup().hide()
			continue
		for digit in range(1, 6):
			await check_badge_ink(target, digit)
			if digit in [1, 3]:
				await snap("ui_menu%s_%d" % ["" if digit == 1 else "_hero3", target.y], target)
			if not m.has_method("advance_menu_card"):
				break
			m.advance_menu_card(30.0)
			m.advance_menu_card(0.4)
		m.ui.find_child("Options", true, false).pressed.emit()
		await snap("ui_options_%d" % target.y, target)
		m.ui.find_child("CloseOptions", true, false).pressed.emit()
		m.ui.find_child("HowTo", true, false).pressed.emit()
		await snap("ui_help_%d" % target.y, target)
		m.ui.find_child("CloseHelp", true, false).pressed.emit()
		m.new_run("pastor", "cuchillo", 2)
		m.end_wave()
		m.run["coins"] = 500
		for id in ["trompo_giratorio", "pinas", "escopeta_tortillas"]:
			var weapon: Dictionary = Data.WEAPONS[id]
			m.run["offers"][0] = m.make_offer("weapon", weapon, weapon["price"])
			if not m.buy(0):
				failures += 1
				push_error("Could not equip pause capture weapon %s" % id)
		m.start_wave()
		m.queue_redraw()
		m.set_run_paused(true)
		await snap("ui_pause_%d" % target.y, target)
		await snap_selection(m, target)
	if options_only:
		return
	var large := Vector2i(2240, 1260)
	root.size = large
	m.show_how_to()
	await snap("ui_help_1260", large)


func snap_selection(m, target: Vector2i) -> void:
	m.show_menu()
	m.ui.find_child("Play", true, false).pressed.emit()
	m.ui.find_child("ModeNext", true, false).pressed.emit()
	m.ui.find_child("churro", true, false).pressed.emit()
	await process_frame
	var heroes := m.ui.find_child("CharacterGrid", true, false) as GridContainer
	for i in heroes.get_child_count():
		var frame := heroes.get_child(i).find_child("Loteria", true, false) as TextureRect
		var center := frame.get_global_transform_with_canvas() * (frame.size * Vector2(79.32 / 568, 85.43 / 880))
		await check_badge_ink(target, i + 1, center, Vector2(17, 21), "Selection")
	await snap("ui_character_select_%d" % target.y, target)
	m.ui.find_child("Next", true, false).pressed.emit()
	m.ui.find_child("latigo_churro", true, false).pressed.emit()
	await snap("ui_weapon_select_%d" % target.y, target)
	# Preseed the capture choice in memory so pressing the card won't write settings.
	var previous: int = m.settings["danger"]
	m.settings["danger"] = 4
	m.ui.find_child("Next", true, false).pressed.emit()
	m.ui.find_child("Danger4", true, false).pressed.emit()
	m.settings["danger"] = previous
	await snap("ui_picante_select_%d" % target.y, target)


func snap_levelup_cards(m) -> void:
	m.set_process(false)
	m.new_run("pastor")
	m.run["wave"] = 5
	m.run["coins"] = 38
	m.gain_xp(Data.xp_to_next(1) + Data.xp_to_next(2))
	m.end_wave()
	m.advance_banner(3.0)
	var offers := []
	for i in 4:
		var offer: Dictionary = Data.UPGRADES[[6, 8, 9, 7][i]].duplicate(true)
		offer["tier"] = i + 1
		for key in offer["mods"]:
			offer["mods"][key] *= i + 1
		offers.append(offer)
	offers[1]["id"] = "shot_missing_upgrade"
	m.run["upgrade_offers"] = offers
	m.show_levelup()
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		await snap("levelup_cards_%d" % target.y, target)


func snap_stat_panels(m) -> void:
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		m.new_run("pastor")
		m.end_wave()
		m.advance_banner(3.0)
		m.stats_tab = 0
		m.show_shop()
		await snap("stat_icons_shop_%d" % target.y, target)
		m.start_wave()
		m.stats_tab = 1
		m.set_run_paused(true)
		await snap("stat_icons_pause_%d" % target.y, target)
		m.set_run_paused(false)


func snap_menus(m) -> void:
	m.best = 0
	m.show_menu()
	await snap("menu")
	m.ui.find_child("Options", true, false).pressed.emit()
	await snap("options")
	m.ui.find_child("CloseOptions", true, false).pressed.emit()
	m.ui.find_child("Play", true, false).pressed.emit()
	m.ui.find_child("ModeNext", true, false).pressed.emit()
	m.ui.find_child("burrito", true, false).pressed.emit()
	await snap("select_character")
	m.ui.find_child("quesadilla", true, false).pressed.emit()
	m.ui.find_child("Next", true, false).pressed.emit()
	m.ui.find_child("pistola_queso", true, false).pressed.emit()
	await snap("select_weapon")
	m.selected_danger = 2
	m.ui.find_child("Next", true, false).pressed.emit()
	await snap("select_danger")


func snap_picante(m) -> void:
	m.set_process(false)
	m.begin_selection()
	m.selected_character = "quesadilla"
	m.selected_weapon = "pistola_queso"
	m.selected_danger = 3
	m.show_danger_select()
	await snap("select_danger", Vector2i(1920, 1080))
	root.size = Vector2i(1280, 720)
	await snap("select_danger_720", Vector2i(1280, 720))
	m.new_run("pastor", "pinas", 3)
	m.advance_banner(3.0)
	m.queue_redraw()
	await snap("hud_picante_3", Vector2i(1280, 720))


func measure_density(m) -> void:
	var view: String = m.settings["view"]
	var sounds: Dictionary = m.sfx
	m.settings["view"] = "follow"
	# This tight replay never yields audio frames; don't queue playback for it.
	m.sfx = {}
	for danger in [0, 5]:
		var started := Time.get_ticks_usec()
		var samples := sample_density(m, danger, [1, 5, 9] if danger == 0 else [5, 9])
		var elapsed := Time.get_ticks_usec() - started
		print("DENSITY picante=%d replay_ms=%.1f mean_step_ms=%.3f" % [danger, elapsed / 1000.0, elapsed / (1000.0 * 600 * samples.size())])
		for wave in samples:
			var sample: Dictionary = samples[wave]
			print("DENSITY picante=%d wave=%d at 10/20/30s: visible=%s warnings=%s visible_elites=%s accounted=%s soft=%d hard=%d" %
				[danger, wave, sample["active"], sample["warnings"], sample["elites"], sample["accounted"], Data.TIMED_ROUND_SOFT_CAP, Data.ENEMY_HARD_CAP])
		m.new_run("pastor", "pinas", danger)
		m.set_run_boss("boss")
		m.run["wave"] = Data.WAVES - 1
		m.start_wave()
		var boss: Dictionary = m.run["spawn_warnings"][0]["enemy"]
		print("DENSITY picante=%d boss=%s max_hp=%s soft=%d hard=%d" %
			[danger, boss["t"]["name"], boss["max_hp"], Data.BOSS_ROUND_SOFT_CAP, Data.ENEMY_HARD_CAP])
	m.sfx = sounds
	m.settings["view"] = view


static func sample_density(m, danger := 0, waves := [1, 5, 9]) -> Dictionary:
	m.set_process(false)
	var samples := {}
	var screen := Rect2(Vector2.ZERO, Vector2(Data.W, Data.H))
	for wave in waves:
		seed(950 + wave)
		m.prop_rng.seed = 950 + wave
		m.new_run("pastor", "pinas", danger)
		m.run["wave"] = wave - 1
		m.start_wave()
		m.combat_rng.seed = 681
		# Fixed invulnerability keeps the replay running; these are density samples, not wins.
		m.run["p"]["inv"] = 31.0
		var active: Array[int] = []
		var warnings: Array[int] = []
		var elites: Array[int] = []
		var accounted: Array[int] = []
		for tick in range(1, 601):
			m.step(0.05, Vector2.from_angle(tick * 0.04))
			if tick % 200 == 0:
				var visible: Rect2 = m.world_transform().affine_inverse() * screen
				var on_screen: Array = m.run["enemies"].filter(func(e): return visible.has_point(e["pos"]))
				active.append(on_screen.size())
				elites.append(on_screen.filter(func(e): return e["elite"]).size())
				accounted.append(m.run["enemies"].size() + m.run["spawn_warnings"].size())
				warnings.append(m.run["spawn_warnings"].filter(func(entry): return visible.has_point(entry["enemy"]["pos"])).size())
		samples[wave] = {"active": active, "warnings": warnings, "elites": elites, "accounted": accounted}
	return samples


func snap_props_telegraph(m) -> void:
	m.set_process(false)
	m.settings["view"] = "follow"
	m.prop_rng.seed = 567
	m.new_run("pastor")
	m.run["wave"] = 2
	m.start_wave()
	var pending: Array = m.run["prop_warnings"]
	if pending.size() != 3:
		failures += 1
		push_error("Could not stage three prop warnings")
		return
	# Frame the three positions together at a real instant during their stagger.
	var center: Vector2 = m.run["p"]["pos"]
	for i in 3:
		pending[i]["pos"] = center + [Vector2(-420, -160), Vector2(0, -410), Vector2(385, 125)][i]
	m.run["spawn_clock"] = maxf(1.25, pending[2]["start"])
	m.activate_prop_warnings(m.run["spawn_clock"])
	m.advance_banner(3.0)
	for ground in 4:
		m.set_ground_variant(ground)
		await unpaused_snap(m, "props_telegraph_%d" % ground, Vector2i(Data.W, Data.H))


func snap_props(m) -> void:
	m.set_process(false)
	m.new_run("pastor")
	m.set_ground_variant(0)
	m.prop_rng.seed = 567
	var center: Vector2 = m.run["p"]["pos"]
	var props := {}
	for attempt in 20:
		m.spawn_props()
		m.activate_prop_warnings(m.run["spawn_clock"] + 2.5)
		for p in m.run["props"]:
			props[p["type"]] = p
		if props.size() == Data.PROPS.size():
			break
	if props.size() != Data.PROPS.size():
		failures += 1
		push_error("Could not stage all three loot props")
		return
	m.run["props"] = props.values()
	m.run["spawn_clock"] += 3.0
	props["crate"]["pos"] = center + Vector2(-260, 30)
	props["pinata"]["pos"] = center + Vector2(15, -245)
	props["basket"]["pos"] = center + Vector2(285, -30)
	for i in m.run["props"].size():
		m.run["props"][i]["id"] = -1 - i
	m.spawn_enemy("zombie", "", center + Vector2(-200, -170))
	m.damage_prop(props["crate"], 10.0)
	m.damage_prop(props["pinata"], 12.0)
	m.advance_combat_visuals(0.055)
	props["pinata"]["flash"] = 0.0
	m.advance_banner(3.0)
	m.advance_banner(3.0)
	await unpaused_snap(m, "game_props")
	m.damage_prop(props["crate"], props["crate"]["hp"])
	m.advance_combat_visuals(0.10)
	await unpaused_snap(m, "game_prop_loot")


func snap_new_enemies(m) -> void:
	m.settings["view"] = "follow"
	m.set_process(false)
	m.new_run("pastor")
	m.run["wave"] = 6
	m.start_wave()
	m.run["spawn_t"] = 99.0
	m.run["weapons"][0]["t"] = 99.0
	var center: Vector2 = m.run["p"]["pos"]
	m.set_ground_variant(0)
	m.spawn_enemy("summoner", "", center + Vector2(345, -120))
	m.step(6.7, Vector2.ZERO)
	m.spawn_enemy("charger", "", center + Vector2(-245, -65))
	m.spawn_enemy("looter", "", center + Vector2(-50, 180))
	m.step(0.45, Vector2.ZERO)
	m.advance_banner(3.0)
	m.advance_banner(3.0)
	await unpaused_snap(m, "game_new_enemies")


func snap_gameplay_options(m) -> void:
	m.show_menu()
	m.show_options()
	m.select_options_tab("gameplay")
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = target
		await snap_frontend_page(m, "options_gameplay", target)
		var selector := m.screen_ui.find_child("AimMode", true, false) as OptionButton
		selector.show_popup()
		await snap_frontend_page(m, "options_gameplay_aim", target)
		selector.get_popup().hide()


func snap_spitters(m) -> void:
	var target := Vector2i(1920, 1080)
	root.size = target
	m.new_run("pastor")
	m.run["wave"] = 5
	m.start_wave()
	m.run["spawn_t"] = 99.0
	m.run["horde_pending"] = false
	m.run["weapons"].clear()
	m.run["props"].clear()
	m.run["prop_warnings"].clear()
	var center: Vector2 = m.run["p"]["pos"]
	# Both stand inside the 450 px range: one glob in flight, one throat mid-telegraph.
	m.spawn_enemy("spitter", "", center + Vector2(410, -150))
	for i in 60:
		m.step(0.01, Vector2.ZERO)
	m.spawn_enemy("spitter", "", center + Vector2(-400, -120))
	for i in 60:
		m.step(0.01, Vector2.ZERO)
	# Stage a third glob at impact, then move the player clear of the decal.
	m.run["p"]["inv"] = 1.0
	m.add_enemy_bullet(center + Vector2(0, 12), Vector2.UP, 240.0, 1.0, "spit")
	m.update_enemy_bullets(0.01)
	m.run["p"]["inv"] = 0.0
	m.run["p"]["pos"] += Vector2(32, 48)
	m.advance_banner(3.0)
	m.advance_banner(3.0)
	for i in m.ground_variants.size():
		m.set_ground_variant(i)
		await unpaused_snap(m, "spitter_ground%d" % (i + 1), target)


func snap_loot_orbs(m) -> void:
	m.settings["view"] = "follow"
	m.set_process(false)
	m.new_run("pastor")
	var pos: Vector2 = m.run["p"]["pos"]
	for i in 3:
		var value: int = [1, 3, 8][i]
		var x := 115.0 + i * 65.0
		m.add_drop(pos + Vector2(x, -95), {"v": value, "xp": 2})
		m.add_drop(pos + Vector2(x, -35), {"v": value, "xp": 0})
	m.advance_banner(3.0)
	m.advance_banner(3.0)
	for i in m.ground_variants.size():
		m.set_ground_variant(i)
		await unpaused_snap(m, "loot_orbs_ground%d" % (i + 1))


func snap_hud_options(m) -> void:
	m.set_process(false)
	m.settings.merge({"Master": 85, "Music": 70, "SFX": 90, "fullscreen": false}, true)
	m.new_run("pastor")
	m.advance_banner(3.0)
	m.set_run_paused(true)
	m.ui.find_child("PauseOptions", true, false).pressed.emit()
	var resolution := m.ui.find_child("Resolution", true, false) as OptionButton
	var first_size := Vector2i.ZERO
	for index in [2, 0]:
		resolution.select(index)
		resolution.item_selected.emit(index)
		await process_frame
		await process_frame
		var target := root.size
		if index == 2:
			first_size = target
		else:
			if target == first_size:
				failures += 1
				push_error("Windowed resolution selector did not resize the window")
		if not await OverflowFixtures.hud_stays_fixed(m, 3):
			failures += 1
			push_error("HUD moved after selecting windowed preset %d at %s" % [index, target])
		else:
			print("PASS fixed HUD with windowed preset %d at %s" % [index, target])
	m.show_menu()
	m.show_options()
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		await snap_frontend_page(m, "options_sound", target)


func snap_hud_cases(m) -> void:
	for height in [1080, 720]:
		var size := Vector2i(height * 16 / 9, height)
		root.size = size
		await process_frame
		m.set_process(false)
		m.new_run("pastor")
		m.set_run_boss("boss")
		m.run["wave"] = 9
		m.start_wave()
		m.step(Data.ARENA_SPAWN_WARNING + 0.01, Vector2.ZERO)
		for enemy in m.run["enemies"]:
			if enemy.has("ai"):
				enemy["pos"] = m.run["p"]["pos"] + Vector2(304, -150)
				enemy["hp"] = enemy["max_hp"] * 0.65
				break
		m.advance_banner(3.0)
		m.advance_banner(3.0)
		await unpaused_snap(m, "hud_boss_%d" % height, size)
		m.new_run("pastor")
		m.run["p"]["pos"] = Data.ARENA_RECT.position + Vector2(100, 110)
		m.run["p"]["hp"] = 3.0
		m.spawn_enemy("zombie", "", m.run["p"]["pos"] + Vector2(88, 32))
		m.advance_banner(3.0)
		m.advance_banner(3.0)
		await unpaused_snap(m, "hud_low_health_%d" % height, size)


func snap_coin_reserve(m) -> void:
	m.settings["view"] = "follow"
	m.set_process(false)
	m.new_run("pastor")
	var pos: Vector2 = m.run["p"]["pos"]
	m.add_drop(pos + Vector2(200, 0), {"v": 20, "xp": 0})
	m.end_wave()
	m.start_wave()
	m.add_drop(pos, {"v": 1, "xp": 1})
	m.step(0.0, Vector2.ZERO)
	m.spawn_enemy("zombie", "", pos + Vector2(190, -95))
	m.spawn_enemy("runner", "", pos + Vector2(-235, 120))
	m.advance_banner(3.0)
	m.advance_banner(3.0)
	await unpaused_snap(m, "game_coin_reserve")


func snap_leveling(m, full: bool) -> void:
	seed(712)
	m.new_run("pastor")
	m.set_process(false)
	m.run["wave"] = 4
	m.start_wave()
	m.upgrade_rng.seed = 172
	for i in 190:
		m.step(0.05, Vector2.ZERO)
	m.run["floaters"].clear()
	var next: int = Data.xp_to_next(1) + Data.xp_to_next(2) + 18
	m.gain_xp(next - m.run["xp"])
	var player: Vector2 = m.run["p"]["pos"]
	m.add_drop(player + Vector2(84, 58), {"v": 1, "xp": 1})
	m.run["drops"].append({"pos": player + Vector2(-112, 53), "tamal": true})
	m.add_floater(player + Vector2(65, -40), "24!", "crit")
	m.add_floater(player + Vector2(-52, -24), "+8", "heal")
	m.show_banner("RONDA %d" % m.run["wave"])
	m.advance_banner(0.35)
	m.set_ground_variant(0)
	await unpaused_snap(m, "game")
	if full:
		m.end_wave()
		m.advance_banner(1.2)
		await snap("levelup")
	m.set_process(true)


# One identical combat scene per ground variant, plus close-ups of the Tamal pickup.
func snap_grounds(m, full: bool) -> void:
	seed(4242)
	m.new_run("pastor")
	m.set_process(false)
	m.run["wave"] = 5
	m.start_wave()
	m.combat_rng.seed = 4242
	for wid in m.run["ch"]["weapons"].slice(4, 6):
		m.run["weapons"].append(m.weapon_slot(wid, 1, 0))
	for i in 200:
		m.run["p"]["hp"] = 40.0
		m.step(0.05, Vector2.ZERO)
		if i >= 140 and not m.run["bullets"].is_empty() and not m.run["spawn_warnings"].is_empty():
			break
	m.run["floaters"].clear()
	var player: Vector2 = m.run["p"]["pos"]
	var tamal_at := player + Vector2(-96, 44)
	m.run["drops"].append({"pos": tamal_at, "tamal": true})
	m.add_drop(player + Vector2(70, 60), {"v": 1, "xp": 1})
	m.advance_banner(3.0)
	m.advance_banner(3.0)
	for i in m.ground_variants.size():
		m.set_ground_variant(i)
		await unpaused_snap(m, "game_ground%d" % (i + 1))
	if full:
		m.set_ground_variant(0)
		m.queue_redraw()
		await snap_crop(m, "pickup_tamal", Rect2(tamal_at - Vector2(60, 40), Vector2(120, 80)))
		var icon: Texture2D = m.tamal_icon
		m.tamal_icon = null
		m.queue_redraw()
		await snap_crop(m, "pickup_tamal_fallback", Rect2(tamal_at - Vector2(60, 40), Vector2(120, 80)))
		m.tamal_icon = icon
	m.set_process(true)


# A windowed run can lose focus, which opens the pause menu; retake without it.
func unpaused_snap(m, name: String, expected := Vector2i.ZERO) -> void:
	for attempt in 3:
		if m.paused:
			m.set_run_paused(false)
		m.queue_redraw()
		await snap(name, expected)
		if not m.paused:
			return
	failures += 1
	push_error("Pause covered " + name)


# Saves a 4x enlargement of part of the viewport.
func snap_crop(m, name: String, world_rect: Rect2) -> void:
	var rect: Rect2 = m.world_transform() * world_rect
	var image: Image
	for attempt in 3:
		if m.paused:
			m.set_run_paused(false)
		m.queue_redraw()
		await process_frame
		await process_frame
		image = root.get_viewport().get_texture().get_image()
		if not m.paused:
			break
	var scale := Vector2(image.get_size()) / Vector2(Data.W, Data.H)
	var region := Rect2i(Vector2i(rect.position * scale), Vector2i(rect.size * scale))
	var crop := image.get_region(region)
	crop.resize(int(rect.size.x * 4), int(rect.size.y * 4), Image.INTERPOLATE_LANCZOS)
	var path := "res://captures/%s.png" % name
	await write_capture(crop, path)


func snap_edge(m) -> void:
	m.new_run("pastor")
	m.set_process(false)
	m.run["p"]["pos"] = Data.ARENA_RECT.position + Vector2(100, 155)
	m.advance_banner(3.0)
	m.spawn_enemy("zombie", "", Vector2(100, 285))
	m.spawn_enemy("runner", "", Vector2(125, 95), true)
	await unpaused_snap(m, "game_edge")
	m.set_process(true)


func snap_boss_intro(m, full: bool) -> void:
	seed(930)
	m.new_run("pastor")
	m.set_run_boss("boss")
	m.set_process(false)
	m.run["wave"] = 9
	m.start_wave()
	m.run["p"]["pos"].y -= 140.0
	for i in 22:
		m.step(0.05, Vector2.ZERO)
	m.advance_banner(1.2)
	m.advance_banner(0.35)
	m.set_ground_variant(2)
	await unpaused_snap(m, "boss_intro")
	if full:
		m.set_run_paused(true)
		m.advance_banner(1.2)
		await snap("pause")
	m.set_process(true)


func snap_boss_attacks(m) -> void:
	seed(269)
	m.set_process(false)
	for sample in [["boss", "carnicero", "charge"], ["mariachi", "mariachi", "radial"], ["luchador", "luchador", "jump"]]:
		m.new_run("pastor")
		m.set_run_boss(sample[0])
		m.run["wave"] = 9
		m.start_wave()
		m.run["spawn_t"] = 99.0
		m.run["weapons"][0]["t"] = 99.0
		m.step(Data.ARENA_SPAWN_WARNING, Vector2.ZERO)
		var boss: Dictionary = m.run["enemies"][0]
		m.run["enemies"] = [boss]
		m.set_ground_variant(0)
		var center := Data.ARENA_RECT.get_center()
		m.run["p"]["pos"] = center + Vector2(90, 35)
		boss["pos"] = center + Vector2(-100, -30)
		m.advance_banner(3.0)
		m.advance_banner(3.0)
		var captured := false
		for i in 230:
			m.step(0.025, Vector2.ZERO)
			var ai: Dictionary = boss["ai"]
			var phase := "attack" if sample[0] == "mariachi" else "telegraph"
			if ai["move"] == sample[2] and ai["phase"] == phase and ai["elapsed"] >= 0.37:
				if sample[0] == "luchador":
					# Step outside the locked shadow so the entire rim is readable.
					for tick in 17:
						m.step(0.025, Vector2.DOWN)
				captured = true
				break
		if not captured:
			failures += 1
			push_error("Could not reach the requested boss phase: %s" % [sample])
		await unpaused_snap(m, "boss_%s" % sample[1])
	m.set_process(true)


func snap_gameplay(m) -> void:
	m.new_run("pastor")
	for wid in m.run["ch"]["weapons"].slice(1, 4):
		m.run["weapons"].append({"id": wid, "t": 0.0})
	m.run["wave"] = 4
	m.start_wave()
	for i in 90:
		m.run["p"]["hp"] = 40.0
		# Circle near the start so the orbit is in view at capture time.
		var angle := TAU * i / 90.0
		m.step(0.05, Vector2(cos(angle), sin(angle)))
	m.run["p"]["hp"] = 39.0
	# Capture the arena and HUD without transient damage numbers over the floor.
	m.set_process(false)
	m.run["floaters"].clear()
	m.queue_redraw()
	await snap("game_combat")
	m.set_run_paused(true)
	await snap("pause")
	m.set_run_paused(false)

	# Hold a deliberate sample: the griddle is mid-swing as the cheese pistol fires.
	m.new_run("quesadilla")
	m.run["spawn_t"] = 99.0
	m.run["weapons"] = [{"id": "plancha_caliente", "t": 0.0}, {"id": "pistola_queso", "t": 0.065}]
	m.spawn_enemy("bloater")
	m.run["enemies"][0]["pos"] = m.run["p"]["pos"] + Vector2(98, 4)
	for i in 5:
		m.step(0.023, Vector2.ZERO)
	m.run["floaters"].clear()
	m.queue_redraw()
	await snap("weapons")
	m.set_process(true)
	m.new_run("churro")
	m.run["wave"] = 9
	m.start_wave()
	for i in 60:
		m.run["p"]["hp"] = 40.0
		m.step(0.05, Vector2.ZERO)
	await snap("boss")


func snap_weapon_classes(m, playtest := false) -> void:
	m.set_process(false)
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = target
		var suffix := "" if target.y == 1080 else "_%d" % target.y
		m.new_run("pastor", "cuchillo")
		m.end_wave()
		m.run["coins"] = 240
		OverflowFixtures.class_fixture(m, ["cuchillo", "sarten", "pinas", "frijolera", "hacha_carnicero", "latigo_churro"])
		OverflowFixtures.force_four_class_bonuses(m)
		var offers := []
		for id in ["cuchillo", "escopeta_tortillas", "bomba_salsa_roja", "hacha_carnicero"]:
			var w: Dictionary = Data.WEAPONS[id]
			offers.append(m.make_offer("weapon", w, w["price"]))
		m.run["offers"] = offers
		m.run["msg"] = ""
		if playtest:
			m.toggle_lock(0)
			m.run["msg"] = ""
		m.show_shop()
		await snap_audited_page(m, "shop_classes" + suffix, target)
		if target.y == 1080 or playtest:
			m.ui.find_child("WeaponSlot2", true, false).pressed.emit()
			await snap_audited_page(m, "shop_class_detail" + suffix, target)
		if playtest:
			continue
		m.start_wave()
		OverflowFixtures.force_four_class_bonuses(m)
		m.set_run_paused(true)
		await snap_audited_page(m, "pause_classes" + suffix, target)


# Script-mode Godot does not reimport an edited PNG. Audit the generated files
# even when the editor's import cache still contains the preceding portraits.
func load_generated_portraits(m) -> void:
	for id in Data.ENEMIES.keys() + Data.BOSSES.keys():
		var stem := "frontend/enemy_" + String(id)
		var source := Image.load_from_file("res://assets/ui/" + stem + ".png")
		if source == null or source.is_empty():
			failures += 1
			push_error("Missing generated portrait: " + stem)
			continue
		source.generate_mipmaps()
		m.market_textures[stem] = ImageTexture.create_from_image(source)


func snap_video_playtest(m) -> void:
	for target in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2240, 1260)]:
		root.size = target
		# No saved settings in this fixture; show the enabled state and overlay at 1080p.
		m.settings["show_fps"] = target.y == 1080
		m.apply_quality()
		m.show_menu()
		m.show_options()
		m.select_options_tab("video")
		await snap_frontend_page(m, "options_video", target)
		if target.y != 1260:
			var fps := m.ui.find_child("FpsLimit", true, false) as OptionButton
			fps.show_popup()
			await snap_audited_page(m, "options_popup_" + ("large" if target.y == 1080 else "small"), target)
			fps.get_popup().hide()
		m.close_options()


func snap_harvest_shop(m) -> void:
	m.set_process(false)
	m.new_run("quesadilla")
	var ids := ["costal_maiz", "alacena", "capa_luchador", "zapatos_baile"]
	var items: Array = Data.ITEMS.filter(func(item): return item["id"] in ids)
	m.end_wave()
	m.run["coins"] = 300
	for item in items:
		m.run["offers"][0] = m.make_offer("item", item, m.price_of(Data.ITEM_PRICES[item["rarity"] - 1]))
		if not m.buy(0):
			failures += 1
			push_error("Could not buy capture item %s" % item["name"])
	m.start_wave()
	m.run["coin_reserve"] = 12
	m.end_wave()
	while m.state == "levelup":
		m.choose_upgrade(0)
	m.advance_banner(1.2)
	m.run["offers"] = items.map(func(item):
		return m.make_offer("item", item, m.price_of(Data.ITEM_PRICES[item["rarity"] - 1])))
	m.show_shop()
	await snap("shop_t24")
	m.ui.find_child("StatsTabs", true, false).current_tab = 1
	await snap("shop_t24_stats")


func snap_shop_cases(m) -> void:
	m.set_process(false)
	m.new_run("pastor", "cuchillo")
	m.run["wave"] = 3
	m.end_wave()
	m.advance_banner(3.0)
	m.run["coins"] = 5000
	for i in range(1, Data.MAX_WEAPONS):
		var w: Dictionary = Data.WEAPONS[m.run["ch"]["weapons"][i]]
		m.run["offers"][0] = m.make_offer("weapon", w, w["price"], i % 4 + 1)
		if not m.buy(0):
			failures += 1
			push_error("Could not equip shop capture weapon %s" % w["id"])
	for i in [0, 2, 6, 8, 10, 16, 24]:
		var item: Dictionary = Data.ITEMS[i]
		m.run["offers"][0] = m.make_offer("item", item, Data.ITEM_PRICES[item["rarity"] - 1])
		if not m.buy(0):
			failures += 1
			push_error("Could not buy shop capture item %s" % item["id"])
	m.run["offers"] = [m.make_offer("weapon", Data.WEAPONS["cuchillo"], 20),
		m.make_offer("weapon", Data.WEAPONS["escopeta_tortillas"], 29, 2),
		m.make_offer("item", Data.ITEMS[18], 44),
		m.make_offer("weapon", Data.WEAPONS["bomba_salsa_roja"], 44, 4)]
	m.toggle_lock(0)
	m.run["coins"] = 141
	m.run["harvest_paid"] = 22
	m.run["coin_reserve"] = 12
	m.run["msg"] = ""
	m.stats_tab = 1
	m.show_shop()
	for target in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = target
		await snap("shop_showcase_%d" % target.y, target)


func snap_shop(m) -> void:
	m.new_run("quesadilla")
	m.run["wave"] = 4
	m.run["coins"] = 2000
	m.end_wave()
	m.advance_banner(1.2)
	for i in [0, 0, 8, 8, 10, 13, 16, 17, 19, 20, 23]:
		var item: Dictionary = Data.ITEMS[i]
		m.run["offers"][0] = m.make_offer("item", item, Data.ITEM_PRICES[item["rarity"] - 1])
		if not m.buy(0):
			failures += 1
			push_error("Could not buy capture item %s" % item["name"])
	for sample in [["pistola_queso", 2], ["plancha_caliente", 3], ["pistola_queso", 2], ["frascos_salsa", 4]]:
		var w: Dictionary = Data.WEAPONS[sample[0]]
		m.run["offers"][0] = m.make_offer("weapon", w, w["price"], sample[1])
		if not m.buy(0):
			failures += 1
			push_error("Could not buy capture weapon %s" % w["name"])
	m.run["offers"] = [
		m.make_offer("item", Data.ITEMS[18], Data.ITEM_PRICES[2]),
		m.make_offer("weapon", Data.WEAPONS["plancha_caliente"], 35, 4),
		m.make_offer("item", Data.ITEMS[24], Data.ITEM_PRICES[3]),
		m.make_offer("weapon", Data.WEAPONS["pistola_queso"], 34, 2),
	]
	m.toggle_lock(0)
	m.run["coins"] = 184
	m.run["msg"] = ""
	m.show_shop()
	await snap("shop")
	m.ui.find_child("StatsTabs", true, false).current_tab = 1
	await snap("shop_secondary")
	m.ui.find_child("StatsTabs", true, false).current_tab = 0
	m.ui.find_child("WeaponSlot1", true, false).pressed.emit()
	var combine := m.ui.find_child("CombineWeapon", true, false) as Button
	if combine == null or combine.disabled:
		failures += 1
		push_error("Capture requires an enabled Combinar button")
	else:
		await snap("shop_combine")

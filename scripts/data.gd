extends RefCounted
# Brochacho - game data (characters, weapons, enemies, items).
# Edit the numbers here to rebalance the game.

const W := 1920
const H := 1080
# Night-market texture margins in source pixels (left, top, right, bottom).
const UI_PANEL_MARGINS := Vector4i(66, 66, 66, 66)
const UI_BUTTON_MARGINS := Vector4i(44, 19, 44, 19)
# liston_ronda.png (248×80), shared by blue titles and their red recolor.
# Gold trim midpoint: y=22.5 at x=124, y≈32.5 at x=48/200. Keep 5 px inside those folds.
const SCREEN_RIBBON_CENTER := 22.5
const SCREEN_RIBBON_INK_HEIGHT := 31.0  # 39 px between the gold trim centers, less 4 px per edge.
const SCREEN_RIBBON_SAG := 10.0
const SCREEN_RIBBON_SAG_RADIUS := 76.0
const SCREEN_RIBBON_SAFE_RADIUS := 71.0
# Straight inner opening, normalized to the trimmed lotería frame.
const UI_CARD_OPENING := Rect2(0.087, 0.056, 0.826, 0.824)
# Baked badge and ribbon bounds (including their trim and folded ends).
const UI_CARD_BADGE := Rect2(0.04, 0.025, 0.20, 0.14)
# Centroid of the opaque cream pixels in the badge on lottery_frame.png (568×880).
const UI_CARD_BADGE_CENTER := Vector2(79.32 / 568.0, 85.43 / 880.0)
const UI_CARD_RIBBON := Rect2(0.10, 0.81, 0.80, 0.16)
# Cream scroll centerline: y=811 at x=284, y≈796 at x=144 and 424. Source pixels.
const UI_CARD_SCROLL_CENTER := 811.0
const UI_CARD_SCROLL_SAG := -15.0
const UI_CARD_SCROLL_RADIUS := 140.0
const UI_CARD_SCROLL_INK_HEIGHT := 40.0
const UI_CARD_ART_GAP := 0.002
# Enlarged selector/menu scroll layout in lottery_frame.png source pixels.
const UI_HERO_NAME_RIBBON := Rect2(50, 667, 468, 181)
const UI_HERO_NAME_FACE := Rect2(80, 753, 408, 69)
const UI_HERO_NAME_SCALE := 1.30
const UI_HERO_NAME_SHORT_POINTS := 30.0 * 568.0 / 308.0
const UI_HERO_NAME_LINE_GAP := 2.0

# Soft merge by proximity; the hard cap folds new loot into the nearest token.
const DROP_MERGE_START := 40
const DROP_HARD_CAP := 80
const DROP_MERGE_RADIUS := 56.0
const DROP_VALUE_STEPS := [2, 5, 15, 40]
const DROP_VISUAL_RADII := [11.5, 13.5, 16.0, 20.0, 25.0]
# Arena pixels. Keep the catch radius well inside the visible magnet radius.
const PICKUP_MAGNET_RADIUS := 96.0
const PICKUP_CATCH_RADIUS := 18.0
const PICKUP_PULL_SPEED := 480.0
const TAMAL_MAGNET_RADIUS := 90.0
const TAMAL_PULL_SPEED := 320.0

# Share the former first-shop cost and +1 step across both screens.
const REROLL_BASE := 3
const REROLL_STEP := 1
# Measured on the trimmed HUD exports (source pixels, left/top/right/bottom).
const HUD_MARGINS := {"health_panel": Vector4i(27, 29, 27, 29),
	"round_panel": Vector4i(45, 50, 45, 50), "chain_panel": Vector4i(19, 29, 19, 29),
	"bar_frame": Vector4i(26, 19, 26, 19)}
const HUD_AREAS := {"bar_frame": Rect2(20, 18, 600, 29), # Straight fill inside the curved ends.
	"level_badge": Rect2(9, 10, 26, 28), # Baked-in star; keep the label clear of it.
	"round_ribbon": Rect2(51, 13, 146, 28), "round_panel": Rect2(39, 58, 222, 102)}
# Inner text widths of the flat HUD fallback, in its own design coordinates.
const LEGACY_HUD_TEXT_WIDTHS := {"health": 126.0, "xp": 126.0, "wallet": 100.0, "score": 125.0, "round": 124.0}
# Measured after trimming and resizing, in texture pixels (left/top/right/bottom).
const SHOP_MARGINS := {"header": Vector4i(47, 43, 47, 43),
	"gold_button": Vector4i(76, 18, 76, 18), "bronze_button": Vector4i(26, 13, 26, 13),
	"lock_button": Vector4i(20, 6, 20, 6), "price": Vector4i(20, 12, 20, 12),
	"stats_panel": Vector4i(44, 44, 44, 44), "active_tab": Vector4i(36, 10, 36, 7),
	"inactive_tab": Vector4i(28, 10, 28, 7), "inventory_panel": Vector4i(25, 18, 25, 18),
	"class_strip": Vector4i(20, 17, 20, 17), "class_chip": Vector4i(18, 6, 18, 6)}
# Safe interiors of the aligned 330×500 frames and centers of the lock and price.
const SHOP_CARD_AREAS := {"tab": Rect2(0.32, 0.008, 0.36, 0.080),
	"icon": Rect2(0.10, 0.095, 0.80, 0.370), "parchment": Rect2(0.075, 0.473, 0.85, 0.370),
	"lock": Vector2(0.5, 0.91), "price": Vector2(0.5, 1.00)}
const ARENA_RECT := Rect2(0, 0, 2000, 1500)
const ARENA_PLAYER_MARGIN := 48.0
const ARENA_PROJECTILE_MARGIN := 48.0
const ARENA_SPAWN_INSET := 60.0
const ARENA_SPAWN_MIN := 450.0
const ARENA_SPAWN_MAX := 1000.0
const ARENA_SPAWN_WARNING := 0.6
const ARENA_SPAWN_BOOST := 2.75
const CAMERA_ZOOM := 1.0
const ENTITY_VISUAL_SCALE := 1.2
# Soft caps trigger same-type elites; reservations (live + warnings) share a hard ceiling.
const BOSS_ROUND_SOFT_CAP := 70
const BOSS_TRICKLE_MULT := 0.4
const SPIT_WINDUP := 0.45
# Seconds from first entering range to the first glob (windup included).
const SPIT_FIRST_SHOT := 0.9
const SPIT_DANGER_PERIOD_STEP := 0.10
# Wall-aware flee steering shared by the looter and the fleeing spitter.
const FLEE_SAMPLES := 16
const FLEE_WALL_MARGIN := 140.0
const FLEE_PROBE := 140.0
const FLEE_TURN_RATE := 6.0
const FLEE_PANIC_RADIUS := 120.0
const FLEE_PANIC_BOOST := 1.12
const SPIT_RADIUS := 17.6
const SPIT_COLOR := Color("adff47")
const SPIT_INK := Color("172611")
const TIMED_ROUND_SOFT_CAP := 120
const ENEMY_HARD_CAP := 300
const PRESSURE_ELITE_HP := 1.8
const PRESSURE_ELITE_DAMAGE := 1.35
# At full capacity reinforce an existing foe once, then restore a bounded amount.
const SATURATION_HP := 1.25
const SATURATION_DAMAGE := 1.2
const SATURATION_RESTORE := 0.15
const MODES := {"short": 10, "standard": 20}
const WAVES := MODES["short"] # Legacy alias used by short-mode callers.
const BASE_HP := 50
const BASE_SPEED := 210.0
const MAX_WEAPONS := 6
const START_COINS := 10
const TAMAL_CHANCE := 0.065
const TAMAL_HEAL := 0.15
const TAMAL_CAP := 3

const DANGER := [
	{"name": "Suave", "hp": 1.0, "damage": 1.0, "count": 1.0, "elites": false, "prop_mult": 1.0, "heal_mult": 1.0,
		"desc": "Reglas base: los zombis no reciben bonificación de Picante.\nObjetos del mapa: ×1\nCuración: tamales ×1"},
	{"name": "Jalapeño", "hp": 1.25, "damage": 1.25, "count": 1.2, "elites": false, "prop_mult": 0.85, "heal_mult": 1.0,
		"desc": "+25 % de vida y daño de enemigos.\n+20 % en la cantidad de enemigos.\nObjetos del mapa: ×0,85\nCuración: tamales ×1"},
	{"name": "Serrano", "hp": 1.5, "damage": 1.5, "count": 1.4, "elites": true, "prop_mult": 0.7, "heal_mult": 1.0,
		"desc": "+50 % de vida y daño de enemigos.\n+40 % en la cantidad de enemigos.\nZombis élite desde la ronda 3.\nObjetos del mapa: ×0,7\nCuración: tamales ×1"},
	{"name": "De árbol", "hp": 1.75, "damage": 1.75, "count": 1.6, "elites": true, "elite_every": 8, "prop_mult": 0.5, "heal_mult": 1.0,
		"desc": "+75 % de vida y daño de enemigos.\n+60 % en la cantidad de enemigos.\nZombis élite desde la ronda 3, cada 8 apariciones.\nObjetos del mapa: ×0,5\nCuración: tamales ×1"},
	{"name": "Habanero", "hp": 2.0, "damage": 2.0, "count": 1.8, "elites": true, "elite_every": 6, "mid_boss_escorts": 3, "prop_mult": 0.0, "heal_mult": 0.5,
		"desc": "+100 % de vida y daño de enemigos.\n+80 % en la cantidad de enemigos.\nZombis élite desde la ronda 3, cada 6 apariciones.\nJefe intermedio: 3 escoltas extra.\nObjetos del mapa: ×0\nCuración: tamales ×0,5"},
	{"name": "Reaper", "hp": 2.5, "damage": 2.25, "count": 2.0, "elites": true, "elite_every": 4, "elite_first_wave": 2, "mid_boss_escorts": 5, "prop_mult": 0.0, "heal_mult": 0.0,
		"desc": "+150 % de vida y +125 % de daño.\n+100 % en la cantidad de enemigos.\nZombis élite desde la ronda 2, cada 4 apariciones.\nJefe intermedio: 5 escoltas extra.\nSin tamales ni objetos del mapa."},
]
const ELITE := {"first_wave": 3, "every": 10, "hp": 2.5, "damage": 1.5,
	"size": 1.35, "coins": 2, "xp": 2, "tint": Color("e99bfd")}

# Picks one of `count` variants from a roll in [0, 1) without repeating `previous`.
# Returns -1 when there is nothing to pick and 0 when there is a single variant.
static func pick_variant(count: int, previous: int, roll: float) -> int:
	if count <= 0:
		return -1
	if count == 1:
		return 0
	roll = clampf(roll, 0.0, 0.999999)
	if previous < 0 or previous >= count:
		return int(roll * count)
	var index := int(roll * (count - 1))
	return index + 1 if index >= previous else index

const WAVE_TIME := 60.0
const SPAWN_PACE := 1.4   # Preserves the early dispatch rhythm.
const SPAWN_START := 0.5
const HORDE_AT := 1.5
const HORDE_PAUSE := 1.9
const LATE_BALANCE_START := 3 # Rounds 1–3 retain the previous rate and stats.
const LATE_SPAWN_GAIN := 0.28
const LATE_HP_GAIN := 2.2
const LATE_DAMAGE_GAIN := 0.45
const LATE_SPEED_GAIN := 0.28
# Spend boss pressure on fewer, tougher escorts, not full timed-wave density.
const BOSS_TRICKLE_SHARE := 0.4
const BOSS_TRICKLE_HP := 1.0 / BOSS_TRICKLE_SHARE
# Cumulative extra picks by Picante, after round 3. The last two can appear
# one equivalent round earlier; the normal pool and per-type live limits remain.
const DANGER_MIX := [
	{"type": "runner", "first_curve": 2},
	{"type": "spitter", "first_curve": 4},
	{"type": "armored", "first_curve": 5},
	{"type": "charger", "first_curve": 4},
	{"type": "summoner", "first_curve": 6},
]

# Every round lasts one minute, except the boss round, which ends only when the boss dies.
static func wave_time(_n: int) -> float:
	return WAVE_TIME

static func wave_untimed(n: int, total: int = WAVES) -> bool:
	return n >= total or (total == MODES["standard"] and n == MODES["short"])


static func round_progress(n: int, total: int) -> float:
	return float(clampi(n, 1, total) - 1) / (total - 1)


static func curve_round(n: int, total: int) -> float:
	return float(clampi(n, 1, WAVES)) if total == WAVES else 1.0 + (WAVES - 1) * round_progress(n, total)


static func late_balance_progress(n: int, total: int) -> float:
	return clampf((n - LATE_BALANCE_START) / float(total - LATE_BALANCE_START), 0.0, 1.0)


static func wave_health_scale(n: int, total: int) -> float:
	# Stretch the original curve; retain the quadratic standard-mode bonus.
	var standard_hp := 0.0 if total == WAVES else 0.25 * pow(round_progress(n, total), 2)
	return (1.0 + (curve_round(n, total) - 1) * 0.18 + standard_hp) * (1.0 + LATE_HP_GAIN * late_balance_progress(n, total))


static func enemy_round_health(enemy: Dictionary, wave_hp: float, late: float) -> float:
	# Role adjustments grow linearly from zero after onboarding, before Picante or elite modifiers.
	return maxf(1.0, enemy["hp"] * wave_hp + enemy.get("late_hp_delta", 0.0) * late)


# Slots per combat second, dispatched in packets; hordes add a one-time burst.
static func spawn_params(n: int, total: int = WAVES, danger: int = 0) -> Dictionary:
	var curve := curve_round(n, total)
	var round_index := roundi(curve)
	var horde_rounds := [3, 6, 9] if total == WAVES else [5, 12, 18]
	var mix := ["zombie"] if round_index == 1 else (
		["zombie", "zombie", "runner"] if round_index == 2 else (
		["zombie", "runner", "runner"] if round_index == 3 else ["zombie", "zombie", "runner", "runner", "bloater"]))
	if round_index >= 3:
		mix.append("swarm")
	if round_index >= 4:
		mix.append("spitter")
	if round_index >= 5:
		mix.append("armored")
	for type in ENEMIES:
		if round_index >= ENEMIES[type].get("first_wave", INF):
			mix.append(type)
	if n > LATE_BALANCE_START:
		for index in danger:
			var extra: Dictionary = DANGER_MIX[index]
			if round_index >= extra["first_curve"]:
				mix.append(extra["type"])
	var late := late_balance_progress(n, total)
	var rules: Dictionary = DANGER[danger]
	var interval: float = (0.84 - (curve - 1) * 0.038) * SPAWN_PACE / rules["count"]
	var batch := 2 if round_index >= 5 else 1
	var rate := batch * ARENA_SPAWN_BOOST / interval * (1.0 + LATE_SPAWN_GAIN * late)
	var boss := wave_untimed(n, total)
	if boss:
		rate *= BOSS_TRICKLE_SHARE
		interval = 1.0 / rate
	return {
		"interval": interval,
		"rate": rate,
		"escort_hp": BOSS_TRICKLE_HP if boss else 1.0,
		"horde": roundi((round_index + 3) * rules["count"]) if n in horde_rounds else 0,
		"hp": wave_health_scale(n, total),
		"late": late,
		"damage": (1.0 + (curve - 1) * 0.04 + LATE_DAMAGE_GAIN * late) * rules["damage"],
		"boss_damage": (1.0 + (curve - 1) * 0.04) * rules["damage"],
		"speed": 1.0 + LATE_SPEED_GAIN * late,
		"mix": mix,
	}


# Boss HP = max(expected sustained DPS × target seconds, heavy-enemy HP floor)
# × Picante × boss identity. The floor anchors the boss to a non-elite Suave
# Hinchado at the same round; 102× lies between the model's advanced and heavy
# enemy ratios (~65× and ~128×), without stacking a second danger multiplier.
const BOSS_HEAVY_HP_RATIO := 102.0

# Interpolate the expected build from 35% at the start to ~1295 (six tier IVs)
# at round 10, then +12% by round 20 for extra items/upgrades.
const BOSS_REFERENCE_DPS := 1295.0
const BOSS_START_DPS_SHARE := 0.35
const BOSS_STANDARD_DPS_GAIN := 0.12
const BOSS_TARGET_SECONDS := {"short": 30.0, "mid": 26.0, "standard": 44.0}
const BOSS_DANGER_HP := [1.0, 1.02, 1.04, 1.06, 1.08, 1.10]
const BOSS_IDENTITY_HP := {"boss": 1.0, "mariachi": 0.96, "luchador": 1.04}


static func boss_health(id: String, wave: int, total: int, danger: int) -> float:
	var short_final: int = MODES["short"]
	var share := lerpf(BOSS_START_DPS_SHARE, 1.0, round_progress(mini(wave, short_final), short_final))
	if wave > short_final:
		share += BOSS_STANDARD_DPS_GAIN * (wave - short_final) / float(MODES["standard"] - short_final)
	var stage := "short" if total == short_final else ("mid" if wave < total else "standard")
	var heavy_hp := enemy_round_health(ENEMIES["bloater"], wave_health_scale(wave, total), late_balance_progress(wave, total))
	var base_hp := maxf(BOSS_REFERENCE_DPS * share * BOSS_TARGET_SECONDS[stage], heavy_hp * BOSS_HEAVY_HP_RATIO)
	return base_hp * BOSS_DANGER_HP[danger] * BOSS_IDENTITY_HP[id]


const MENU_CARD_PERIOD := 30.0

const CHARACTERS := [
	{"id": "pastor", "card_title": "El Taco", "name": "Taco al Pastor", "emoji": "🌮", "desc": "Versátil: sin ventajas ni penalizaciones.", "weapon": "cuchillo", "weapons": ["cuchillo", "machete_adobo", "trompo_giratorio", "hacha_carnicero", "pinas", "bomba_salsa_roja", "dardos_cilantro", "escopeta_tortillas"], "stats": {}},
	{"id": "burrito", "card_title": "El Burrito", "name": "Burrito Tanque", "emoji": "🌯", "desc": "Aguanta más golpes, pero necesita espacio para esquivar.", "weapon": "sarten", "weapons": ["sarten", "martillo_molcajete", "rodillo", "escudo_picos", "frijolera", "canon_arroz", "lanzaollas", "ametralladora_frijoles"], "stats": {"hp": 30, "speed": -0.15, "regen": 1.0}},
	{"id": "churro", "card_title": "El Churro", "name": "Churro Veloz", "emoji": "🥖", "desc": "Se mueve y ataca rápido; no le conviene recibir golpes.", "weapon": "cuchillas_gemelas", "weapons": ["cuchillas_gemelas", "latigo_churro", "katana_caramelo", "garras_canela", "shuriken_azucar", "dardos_canela", "boomerang_churro", "ballesta_ligera"], "stats": {"hp": -20, "speed": 0.25, "atk_speed": 0.1}},
	{"id": "elote", "card_title": "El Elote", "name": "Elote Francotirador", "emoji": "🌽", "desc": "Su especialidad es el daño con armas a distancia.", "weapon": "dagas_mazorca", "weapons": ["maza_espinosa", "dagas_mazorca", "hoz_maiz", "garrote_mazorca", "rifle_elote", "ametralladora_granos", "lanzagranadas_palomitas", "pistola_mazorca"], "stats": {"ranged_dmg": 0.25}},
	{"id": "quesadilla", "card_title": "La Quesadilla", "name": "Quesadilla Curativa", "emoji": "🧀", "desc": "Recupera PS con el tiempo a cambio de algo de daño.", "weapon": "espatula", "weapons": ["espatula", "cucharon", "tenedor_parrilla", "plancha_caliente", "pistola_queso", "frascos_salsa", "ballesta_nopales", "lanzaquesos"], "stats": {"dmg": -0.1, "regen": 3.0}},
]

const WEAPON_CLASSES := {
	"utensilios": {"id": "utensilios", "name": "Utensilios", "color": Color("ffd17d"), "desc": "Herramientas de cocina.",
		"stat": "melee_dmg", "bonuses": {2: 0.06, 4: 0.12, 6: 0.20}},
	"picantes": {"id": "picantes", "name": "Picantes", "color": Color("ff9a83"), "desc": "Especias, llamas y explosiones.",
		"stat": "crit", "bonuses": {2: 0.04, 4: 0.08, 6: 0.12}},
	"callejeras": {"id": "callejeras", "name": "Callejeras", "color": Color("8adcf3"), "desc": "Proyectiles de comida callejera.",
		"stat": "ranged_dmg", "bonuses": {2: 0.06, 4: 0.12, 6: 0.20}},
	"pesadas": {"id": "pesadas", "name": "Pesadas", "color": Color("e2b7ff"), "desc": "Armas de gran impacto.",
		"stat": "armor", "bonuses": {2: 2.0, 4: 4.0, 6: 7.0}},
	"curativas": {"id": "curativas", "name": "Curativas", "color": Color("9be5ae"), "desc": "Queso y armas de apoyo.",
		"stat": "regen", "bonuses": {2: 1.0, 4: 2.0, 6: 3.0}},
	"veloces": {"id": "veloces", "name": "Veloces", "color": Color("f9e677"), "desc": "Filos ágiles y fuego rápido.",
		"stat": "atk_speed", "bonuses": {2: 0.05, 4: 0.10, 6: 0.16}},
}


static func class_icon_path(id: String) -> String:
	return "res://assets/icons/classes/%s.png" % id


# melee: range (px), arc (degrees), kb = knockback
# ranged: speed (px/s), pellets, spread (deg), pierce, explode (radius), range (px)
const WEAPONS := {
	# pastor: melee, then ranged.
	"cuchillo": {"id": "cuchillo", "sfx": "C", "name": "Cuchillo de Trompo", "emoji": "🔪", "owner": "pastor", "class": "utensilios", "type": "melee", "anim": "thrust", "dmg": 8.0, "cd": 0.45, "range": 75.0, "arc": 40.0, "kb": 60.0, "price": 20},
	"machete_adobo": {"id": "machete_adobo", "sfx": "B", "name": "Machete de Adobo", "emoji": "🗡️", "owner": "pastor", "class": "picantes", "type": "melee", "anim": "swing", "dmg": 14.0, "cd": 0.65, "range": 92.0, "arc": 55.0, "kb": 90.0, "price": 32},
	"trompo_giratorio": {"id": "trompo_giratorio", "sfx": "B", "name": "Trompo Giratorio", "emoji": "🌮", "owner": "pastor", "class": "utensilios", "type": "melee", "anim": "spin", "dmg": 10.0, "cd": 0.85, "range": 85.0, "arc": 360.0, "kb": 90.0, "price": 36},
	"hacha_carnicero": {"id": "hacha_carnicero", "sfx": "G", "name": "Hacha de Carnicero", "emoji": "🪓", "owner": "pastor", "class": "pesadas", "type": "melee", "anim": "swing", "dmg": 24.0, "cd": 1.12, "range": 80.0, "arc": 75.0, "kb": 150.0, "price": 38},
	"pinas": {"id": "pinas", "sfx": "H", "name": "Lanzapiñas", "emoji": "🍍", "owner": "pastor", "class": "callejeras", "type": "ranged", "dmg": 20.0, "cd": 1.2, "speed": 340.0, "pellets": 1, "spread": 0.0, "pierce": 0, "explode": 60.0, "range": 500.0, "price": 38},
	"bomba_salsa_roja": {"id": "bomba_salsa_roja", "sfx": "H", "name": "Bomba de Salsa Roja", "emoji": "🌶️", "owner": "pastor", "class": "picantes", "type": "ranged", "dmg": 14.0, "cd": 1.25, "speed": 390.0, "pellets": 1, "spread": 0.0, "pierce": 0, "explode": 68.0, "range": 450.0, "price": 38},
	"dardos_cilantro": {"id": "dardos_cilantro", "sfx": "L", "name": "Dardos de Cilantro", "emoji": "🥢", "owner": "pastor", "class": "callejeras", "type": "ranged", "dmg": 4.0, "cd": 0.18, "speed": 560.0, "pellets": 1, "spread": 4.0, "pierce": 0, "explode": 0.0, "range": 350.0, "price": 29},
	"escopeta_tortillas": {"id": "escopeta_tortillas", "sfx": "H", "name": "Escopeta de Tortillas", "emoji": "🫓", "owner": "pastor", "class": "callejeras", "type": "ranged", "dmg": 5.0, "cd": 0.85, "speed": 490.0, "pellets": 5, "spread": 20.0, "pierce": 0, "explode": 0.0, "range": 330.0, "price": 33},

	# burrito: melee, then ranged.
	"sarten": {"id": "sarten", "sfx": "G", "name": "Sartén de Hierro", "emoji": "🍲", "owner": "burrito", "class": "utensilios", "type": "melee", "anim": "swing", "dmg": 12.0, "cd": 0.8, "range": 78.0, "arc": 130.0, "kb": 200.0, "price": 32},
	"martillo_molcajete": {"id": "martillo_molcajete", "sfx": "G", "name": "Martillo de Molcajete", "emoji": "🔨", "owner": "burrito", "class": "pesadas", "type": "melee", "anim": "swing", "dmg": 24.0, "cd": 1.3, "range": 86.0, "arc": 80.0, "kb": 200.0, "price": 40},
	"rodillo": {"id": "rodillo", "sfx": "G", "name": "Rodillo de Acero", "emoji": "🥢", "owner": "burrito", "class": "utensilios", "type": "melee", "anim": "thrust", "dmg": 16.0, "cd": 0.8, "range": 105.0, "arc": 60.0, "kb": 130.0, "price": 34},
	"escudo_picos": {"id": "escudo_picos", "sfx": "G", "name": "Escudo con Picos", "emoji": "🛡️", "owner": "burrito", "class": "pesadas", "type": "melee", "anim": "swing", "dmg": 10.0, "cd": 0.95, "range": 72.0, "arc": 90.0, "kb": 100.0, "price": 34, "stun": 0.8},
	"frijolera": {"id": "frijolera", "sfx": "H", "name": "Escopeta de Frijoles", "emoji": "🫘", "owner": "burrito", "class": "callejeras", "type": "ranged", "dmg": 4.0, "cd": 0.9, "speed": 480.0, "pellets": 5, "spread": 30.0, "pierce": 0, "explode": 0.0, "range": 300.0, "price": 30},
	"canon_arroz": {"id": "canon_arroz", "sfx": "H", "name": "Cañón de Arroz", "emoji": "🍚", "owner": "burrito", "class": "pesadas", "type": "ranged", "dmg": 24.0, "cd": 1.3, "speed": 340.0, "pellets": 1, "spread": 0.0, "pierce": 0, "explode": 100.0, "range": 480.0, "price": 40},
	"lanzaollas": {"id": "lanzaollas", "sfx": "H", "name": "Lanzaollas", "emoji": "🍲", "owner": "burrito", "class": "picantes", "type": "ranged", "dmg": 12.0, "cd": 0.85, "speed": 430.0, "pellets": 1, "spread": 0.0, "pierce": 0, "explode": 52.0, "range": 420.0, "price": 36},
	"ametralladora_frijoles": {"id": "ametralladora_frijoles", "sfx": "D", "name": "Ametralladora de Frijoles", "emoji": "🫘", "owner": "burrito", "class": "veloces", "type": "ranged", "dmg": 3.0, "cd": 0.14, "speed": 550.0, "pellets": 1, "spread": 6.0, "pierce": 0, "explode": 0.0, "range": 390.0, "price": 33},

	# churro: melee, then ranged.
	"cuchillas_gemelas": {"id": "cuchillas_gemelas", "sfx": "C", "name": "Cuchillas Gemelas", "emoji": "🔪", "owner": "churro", "class": "veloces", "type": "melee", "anim": "thrust", "dmg": 7.0, "cd": 0.33, "range": 77.0, "arc": 80.0, "kb": 70.0, "price": 22},
	"latigo_churro": {"id": "latigo_churro", "sfx": "C", "name": "Látigo de Churro", "emoji": "🥖", "owner": "churro", "class": "veloces", "type": "melee", "anim": "thrust", "dmg": 13.0, "cd": 0.7, "range": 112.0, "arc": 30.0, "kb": 90.0, "price": 34},
	"katana_caramelo": {"id": "katana_caramelo", "sfx": "C", "name": "Katana de Caramelo", "emoji": "🗡️", "owner": "churro", "class": "veloces", "type": "melee", "anim": "thrust", "dmg": 12.0, "cd": 0.52, "range": 91.0, "arc": 66.0, "kb": 85.0, "price": 32},
	"garras_canela": {"id": "garras_canela", "sfx": "C", "name": "Garras de Canela", "emoji": "🐾", "owner": "churro", "class": "veloces", "type": "melee", "anim": "thrust", "dmg": 4.0, "cd": 0.22, "range": 68.0, "arc": 50.0, "kb": 60.0, "price": 27},
	"shuriken_azucar": {"id": "shuriken_azucar", "sfx": "L", "name": "Shuriken de Azúcar", "emoji": "⭐", "owner": "churro", "class": "callejeras", "type": "ranged", "dmg": 5.0, "cd": 0.48, "speed": 520.0, "pellets": 3, "spread": 15.0, "pierce": 0, "explode": 0.0, "range": 360.0, "price": 33},
	"dardos_canela": {"id": "dardos_canela", "sfx": "L", "name": "Dardos de Canela", "emoji": "🥢", "owner": "churro", "class": "picantes", "type": "ranged", "dmg": 3.0, "cd": 0.12, "speed": 570.0, "pellets": 1, "spread": 6.0, "pierce": 0, "explode": 0.0, "range": 345.0, "price": 34},
	"boomerang_churro": {"id": "boomerang_churro", "sfx": "L", "name": "Boomerang de Churro", "emoji": "🥖", "owner": "churro", "class": "veloces", "type": "ranged", "dmg": 9.0, "cd": 0.8, "speed": 430.0, "pellets": 1, "spread": 0.0, "pierce": 0, "explode": 0.0, "range": 320.0, "price": 37, "returns": true},
	"ballesta_ligera": {"id": "ballesta_ligera", "sfx": "L", "name": "Ballesta Ligera", "emoji": "🏹", "owner": "churro", "class": "callejeras", "type": "ranged", "dmg": 10.0, "cd": 0.55, "speed": 600.0, "pellets": 1, "spread": 0.0, "pierce": 2, "explode": 0.0, "range": 470.0, "price": 35},

	# elote: melee, then ranged.
	"maza_espinosa": {"id": "maza_espinosa", "sfx": "G", "name": "Maza Espinosa", "emoji": "🔨", "owner": "elote", "class": "pesadas", "type": "melee", "anim": "swing", "dmg": 24.0, "cd": 1.12, "range": 85.0, "arc": 90.0, "kb": 200.0, "price": 38},
	"dagas_mazorca": {"id": "dagas_mazorca", "sfx": "C", "name": "Dagas de Mazorca", "emoji": "🔪", "owner": "elote", "class": "veloces", "type": "melee", "anim": "thrust", "dmg": 7.0, "cd": 0.32, "range": 72.0, "arc": 42.0, "kb": 60.0, "price": 26},
	"hoz_maiz": {"id": "hoz_maiz", "sfx": "B", "name": "Hoz de Maíz", "emoji": "🌽", "owner": "elote", "class": "utensilios", "type": "melee", "anim": "swing", "dmg": 13.0, "cd": 0.73, "range": 88.0, "arc": 125.0, "kb": 105.0, "price": 32},
	"garrote_mazorca": {"id": "garrote_mazorca", "sfx": "G", "name": "Garrote de Mazorca", "emoji": "🔨", "owner": "elote", "class": "pesadas", "type": "melee", "anim": "swing", "dmg": 15.0, "cd": 0.8, "range": 70.0, "arc": 75.0, "kb": 200.0, "price": 31},
	"rifle_elote": {"id": "rifle_elote", "sfx": "H", "name": "Rifle de Elote", "emoji": "🌽", "owner": "elote", "class": "callejeras", "type": "ranged", "dmg": 13.0, "cd": 0.78, "speed": 600.0, "pellets": 1, "spread": 0.0, "pierce": 3, "explode": 0.0, "range": 520.0, "price": 39},
	"ametralladora_granos": {"id": "ametralladora_granos", "sfx": "D", "name": "Ametralladora de Granos", "emoji": "🌽", "owner": "elote", "class": "veloces", "type": "ranged", "dmg": 4.0, "cd": 0.19, "speed": 550.0, "pellets": 1, "spread": 5.0, "pierce": 0, "explode": 0.0, "range": 395.0, "price": 33},
	"lanzagranadas_palomitas": {"id": "lanzagranadas_palomitas", "sfx": "H", "name": "Lanzagranadas de Palomitas", "emoji": "🍿", "owner": "elote", "class": "picantes", "type": "ranged", "dmg": 14.0, "cd": 1.15, "speed": 380.0, "pellets": 1, "spread": 0.0, "pierce": 0, "explode": 70.0, "range": 455.0, "price": 39},
	"pistola_mazorca": {"id": "pistola_mazorca", "sfx": "D", "name": "Pistola de Mazorca", "emoji": "🌽", "owner": "elote", "class": "callejeras", "type": "ranged", "dmg": 6.0, "cd": 0.5, "speed": 560.0, "pellets": 2, "spread": 3.0, "pierce": 0, "explode": 0.0, "range": 435.0, "price": 31},

	# quesadilla: melee, then ranged.
	"espatula": {"id": "espatula", "sfx": "G", "name": "Espátula", "emoji": "🍳", "owner": "quesadilla", "class": "utensilios", "type": "melee", "anim": "swing", "dmg": 7.0, "cd": 0.55, "range": 80.0, "arc": 100.0, "kb": 80.0, "price": 22},
	"cucharon": {"id": "cucharon", "sfx": "G", "name": "Cucharón Hirviente", "emoji": "🥄", "owner": "quesadilla", "class": "curativas", "type": "melee", "anim": "swing", "dmg": 12.0, "cd": 0.6, "range": 105.0, "arc": 45.0, "kb": 75.0, "price": 29},
	"tenedor_parrilla": {"id": "tenedor_parrilla", "sfx": "C", "name": "Tenedor de Parrilla", "emoji": "🍴", "owner": "quesadilla", "class": "utensilios", "type": "melee", "anim": "thrust", "dmg": 15.0, "cd": 0.68, "range": 102.0, "arc": 35.0, "kb": 95.0, "price": 33},
	"plancha_caliente": {"id": "plancha_caliente", "sfx": "G", "name": "Plancha Caliente", "emoji": "🍳", "owner": "quesadilla", "class": "picantes", "type": "melee", "anim": "swing", "dmg": 8.0, "cd": 0.85, "range": 83.0, "arc": 120.0, "kb": 90.0, "price": 35, "burn": 3.0, "burn_dps": 4.0},
	"pistola_queso": {"id": "pistola_queso", "sfx": "D", "name": "Pistola de Queso Fundido", "emoji": "🧀", "owner": "quesadilla", "class": "curativas", "type": "ranged", "dmg": 7.0, "cd": 0.55, "speed": 470.0, "pellets": 1, "spread": 0.0, "pierce": 0, "explode": 0.0, "range": 410.0, "price": 34, "slow": 2.0},
	"frascos_salsa": {"id": "frascos_salsa", "sfx": "H", "name": "Frascos de Salsa", "emoji": "🫙", "owner": "quesadilla", "class": "curativas", "type": "ranged", "dmg": 12.0, "cd": 0.95, "speed": 400.0, "pellets": 1, "spread": 0.0, "pierce": 0, "explode": 62.0, "range": 420.0, "price": 36, "heal_on_hit": 2.0},
	"ballesta_nopales": {"id": "ballesta_nopales", "sfx": "L", "name": "Ballesta de Nopales", "emoji": "🌵", "owner": "quesadilla", "class": "curativas", "type": "ranged", "dmg": 5.0, "cd": 0.62, "speed": 550.0, "pellets": 4, "spread": 18.0, "pierce": 0, "explode": 0.0, "range": 390.0, "price": 32},
	"lanzaquesos": {"id": "lanzaquesos", "sfx": "H", "name": "Lanzaquesos", "emoji": "🧀", "owner": "quesadilla", "class": "curativas", "type": "ranged", "dmg": 18.0, "cd": 1.05, "speed": 350.0, "pellets": 1, "spread": 0.0, "pierce": 4, "explode": 0.0, "range": 475.0, "price": 38},
}

# Warm food palettes with overrides for projectile ingredients.
const WEAPON_FAMILY_COLORS := {
	"pastor": Color("ffad69"), "burrito": Color("e6b791"), "churro": Color("eec79d"),
	"elote": Color("ffe47c"), "quesadilla": Color("ffdb64"),
}
const PROJECTILE_COLORS := {
	"machete_adobo": Color("ff8350"), "bomba_salsa_roja": Color("ff643e"),
	"frascos_salsa": Color("ff524a"), "pinas": Color("ffe989"),
	"dardos_cilantro": Color("acdf81"), "ballesta_nopales": Color("a1df8a"),
	"canon_arroz": Color("fff0d0"), "frijolera": Color("dca88e"),
	"ametralladora_frijoles": Color("dca88e"), "shuriken_azucar": Color("fff3e8"),
	"dardos_canela": Color("edab72"), "boomerang_churro": Color("eeb87b"),
}

const PROPS := {
	"crate": {"name": "Caja", "hp": 30.0, "coins": 3, "coin": 2, "gems": 1, "xp": 1, "tamal": 0.0, "weight": 5, "size": 58.0},
	"basket": {"name": "Canasta", "hp": 20.0, "coins": 2, "coin": 1, "gems": 1, "xp": 1, "tamal": 0.60, "weight": 3, "size": 55.0},
	"pinata": {"name": "Piñata", "hp": 45.0, "coins": 5, "coin": 2, "gems": 2, "xp": 2, "tamal": 0.25, "weight": 2, "size": 55.0},
}

const ENEMIES := {
	"zombie": {"name": "Zombi", "hp": 12.0, "speed": 70.0, "dmg": 5, "size": 16.0, "coin": 1, "xp": 1},
	"runner": {"name": "Corredor", "hp": 7.0, "late_hp_delta": -12.0, "speed": 115.0, "dmg": 4, "size": 14.0, "coin": 1, "xp": 1},
	"bloater": {"name": "Hinchado", "hp": 45.0, "late_hp_delta": 9.0, "speed": 50.0, "dmg": 9, "size": 22.0, "coin": 3, "xp": 3},
	"armored": {"name": "Zombi Acorazado", "hp": 40.0, "late_hp_delta": 28.0, "speed": 45.0, "dmg": 8, "size": 19.0, "coin": 2, "xp": 2, "kb_scale": 0.25},
	# Engages well inside the 960x540 camera half-extent so every glob starts on screen.
	"spitter": {"name": "Zombi Escupidor", "hp": 14.0, "speed": 100.0, "dmg": 4, "size": 15.0, "coin": 1, "xp": 1,
		"shot_near": 380.0, "shot_range": 450.0, "shot_period": 2.4, "shot_speed": 240.0, "shot_damage": 1.5,
		# Flees a chasing player below flee_near and resumes kiting beyond flee_release.
		"flee_near": 260.0, "flee_release": 330.0},
	"swarm": {"name": "Zombi Enjambre", "hp": 4.0, "speed": 90.0, "dmg": 3, "size": 10.0, "coin": 1, "xp": 1,
		"group_size": 3, "group_offset": 20.0},
	"looter": {"name": "Zombi Costalero", "hp": 18.0, "speed": 120.0, "dmg": 0, "size": 15.0, "coin": 8, "xp": 3,
		"max_alive": 1, "first_wave": 3, "flee_range": 700.0, "escape_time": 14.0, "wander_speed": 35.0, "walk_fps": 10.0},
	"charger": {"name": "Zombi Embestidor", "hp": 32.0, "late_hp_delta": 20.0, "speed": 62.0, "dmg": 11, "size": 20.0, "coin": 2, "xp": 2,
		"max_alive": 3, "first_wave": 5, "charge_range": 520.0, "telegraph": 0.8, "dash_speed": 560.0,
		"dash_time": 0.55, "recover": 0.7, "cooldown": 4.0},
	"summoner": {"name": "Zombi Invocador", "hp": 26.0, "speed": 52.0, "dmg": 4, "size": 17.0, "coin": 3, "xp": 3,
		"max_alive": 2, "first_wave": 7, "near": 260.0, "far": 380.0, "summon_period": 7.0,
		"summon_count": 2, "summon_radius": 120.0, "summon_limit": 6, "walk_fps": 4.0},
}

# Durable stationary-fixture spawn remains available to the weapon tests.
const LEGACY_BOSS := {"name": "Zombi Carnicero", "hp": 900.0, "speed": 60.0, "dmg": 15, "size": 44.0, "coin": 40, "xp": 25}

const ENEMY_BULLET_CAP := 96
const EFFECTS_QUALITY := [
	{"label": "Bajo", "particles": 60, "trails": 16, "confetti": 12, "explosion_details": false, "damage_life": 0.5},
	{"label": "Medio", "particles": 120, "trails": 32, "confetti": 24, "explosion_details": true, "damage_life": 1.0},
	{"label": "Alto", "particles": 200, "trails": 48, "confetti": 32, "explosion_details": true, "damage_life": 1.0},
]

const BOSSES := {
	"boss": {"name": "Zombi Carnicero", "music": "music_boss_carnicero", "speed": 94.0, "dmg": 13, "size": 44.0, "coin": 40, "xp": 25,
		"moves": ["charge", "cleaver"], "recover": 1.05, "summon_period": 8.0},
	"mariachi": {"name": "Mariachi Zombi", "music": "music_boss_mariachi", "speed": 110.0, "dmg": 10, "size": 40.0, "coin": 40, "xp": 25,
		"moves": ["radial", "spiral", "triple"], "recover": 0.9, "kite": 168.0},
	"luchador": {"name": "Luchador Zombi", "music": "music_boss_luchador", "speed": 85.0, "dmg": 12, "size": 43.0, "coin": 40, "xp": 25,
		"moves": ["jump", "rush"], "recover": 1.20},
}

const BOSS_MOVES := {
	"charge": {"label": "EMBESTIDA", "warn": 0.8, "duration": 0.36, "reach": 310.0},
	"cleaver": {"label": "GOLPE DE TAJO", "warn": 1.0, "duration": 0.26, "radius": 77.0},
	"summon": {"label": "REFUERZOS", "warn": 0.7, "duration": 0.22, "radius": 63.0},
	"radial": {"label": "ACORDE RADIAL", "warn": 0.75, "duration": 0.5, "radius": 67.0},
	"spiral": {"label": "ESPIRAL", "warn": 0.75, "duration": 3.0, "radius": 67.0},
	"triple": {"label": "TRES NOTAS", "warn": 0.7, "duration": 0.25},
	"jump": {"label": "SALTO DE LUCHA", "warn": 1.0, "duration": 0.54, "radius": 73.0},
	"rush": {"label": "CARRERA", "warn": 0.65, "duration": 0.23, "reach": 154.0},
}

const PROJECTILE_SPRITE_IDS := ["proj_note", "proj_star"]


static func sprite_folder(id: String) -> String:
	if CHARACTERS.any(func(hero): return hero["id"] == id):
		return "heroes"
	if ENEMIES.has(id):
		return "enemies"
	if BOSSES.has(id):
		return "bosses"
	if id.begins_with("prop_") and PROPS.has(id.trim_prefix("prop_")):
		return "props"
	if id in PROJECTILE_SPRITE_IDS:
		return "projectiles"
	return ""


static func boss_enraged(hp: float, max_hp: float) -> bool:
	return hp < max_hp * 0.4

static func boss_recovery(base: float, enraged: bool) -> float:
	return base * (0.46 if enraged else 1.0)

static func aimed_endpoint(origin: Vector2, target: Vector2, reach: float, bounds: Rect2) -> Vector2:
	var dir := origin.direction_to(target)
	if dir.is_zero_approx():
		dir = Vector2.RIGHT
	# Clip the segment without bending the telegraphed direction at a wall.
	var length := reach
	for axis in 2:
		if not is_zero_approx(dir[axis]):
			var edge := bounds.end[axis] if dir[axis] > 0.0 else bounds.position[axis]
			length = minf(length, (edge - origin[axis]) / dir[axis])
	return origin + dir * maxf(0.0, length)


# Base bonuses for Mejorar I. Higher tiers multiply them by their tier number.
const UPGRADES := [
	{"id": "guantes", "name": "Guantes de Cocina", "emoji": "🥊", "mods": {"dmg": 0.05}},
	{"id": "pulmones", "name": "Pulmones de Fuego", "emoji": "🔥", "mods": {"regen": 1.0}},
	{"id": "mirilla", "name": "Mirilla de Chile", "emoji": "🌶️", "mods": {"crit": 0.03}},
	{"id": "delantal", "name": "Delantal Reforzado", "emoji": "🛡️", "mods": {"armor": 1}},
	{"id": "botas", "name": "Botas del Tianguis", "emoji": "👢", "mods": {"speed": 0.04}},
	{"id": "canasto", "name": "Canasto Imantado", "emoji": "🧲", "mods": {"pickup": 0.10}},
	{"id": "caldo", "name": "Caldo de Guardia", "emoji": "🍲", "mods": {"hp": 6}},
	{"id": "batidor", "name": "Batidor Relámpago", "emoji": "⚡", "mods": {"atk_speed": 0.05}},
	{"id": "salsa", "name": "Salsa Colmillo", "emoji": "🦷", "mods": {"lifesteal": 0.03}},
	{"id": "monedero", "name": "Mandil con Bolsillo", "emoji": "🪙", "mods": {"coin_gain": 0.05}},
	{"id": "paso_ligero", "name": "Paso Ligero", "emoji": "💨", "mods": {"dodge": 0.03}},
]
# Boss deaths are the only source of hitstop; this duration never stacks.
const HITSTOP_BOSS_DEATH := 0.04
# Seconds of active simulation between hitstops, shared across waves in a run.
const HITSTOP_COOLDOWN := 1.5
const UPGRADE_TIERS := ["I", "II", "III", "IV"]
# Measured on the shared tier frame canvas; radius is a fraction of its width.
const CARD_ICON_CENTER := Vector2(0.5, 0.279)
const CARD_ICON_RADIUS := 0.235
const CARD_NAME_RECT := Rect2(0.175, 0.466, 0.65, 0.054)
const CARD_TEXT_RECT := Rect2(0.16, 0.597, 0.68, 0.268)

static func xp_to_next(level: int, total: int = WAVES) -> int:
	var target := 12 + maxi(1, level) * 10
	return target if total == WAVES else roundi(target * (1.0 + 0.25 * (float(total) / WAVES - 1.0)))

# Común, Raro, Épico, Legendario. Fortune modestly boosts non-common weights.
const UPGRADE_RARITY_BASE := Vector3(0.045, 0.005, 0.0)
const UPGRADE_RARITY_PER_ROUND := Vector3(0.013, 0.006, 0.004)
const UPGRADE_LEGENDARY_START := 7
const UPGRADE_RARITY_LUCK := 0.20

static func upgrade_tier_odds(wave: int, luck: float) -> Array[float]:
	var round_index := clampi(wave, 1, MODES["standard"])
	var progress := Vector3(round_index - 1, round_index - 1, maxi(0, round_index - UPGRADE_LEGENDARY_START))
	var fortune := 1.0 + UPGRADE_RARITY_LUCK * clampf(luck, -0.25, 1.0)
	var odds := (UPGRADE_RARITY_BASE + UPGRADE_RARITY_PER_ROUND * progress) * fortune
	return [1.0 - odds.x - odds.y - odds.z, odds.x, odds.y, odds.z]

# Inject a uniform [0, 1] sample so the tier selection itself is pure.
static func upgrade_tier(wave: int, luck: float, draw: float) -> int:
	var odds := upgrade_tier_odds(wave, luck)
	for i in range(odds.size() - 1):
		draw -= odds[i]
		if draw < 0.0:
			return i + 1
	return odds.size()

# Stat items bought in the shop (stack without limit).
const RARITY_NAMES := ["Común", "Raro", "Épico", "Legendario"]
const RARITY_COLORS := [Color("dee4e1"), Color("8bc4ff"), Color("d2a9ff"), Color("ffad66")]
const ITEM_PRICES := [15, 30, 50, 80]
# Label and whether the stored value is a percentage expressed as a fraction.
const STATS := {
	"hp": ["PS máximos", false], "regen": ["Recuperación de PS", false],
	"dmg": ["Daño", true], "melee_dmg": ["Daño cuerpo a cuerpo", true],
	"ranged_dmg": ["Daño a distancia", true], "atk_speed": ["Vel. de ataque", true],
	"crit": ["Crítico", true], "lifesteal": ["Robo de vida", true],
	"armor": ["Armadura", false], "speed": ["Velocidad", true],
	"pickup": ["Alcance de recolección", true], "coin_gain": ["Cosecha (monedas)", true],
	"xp_gain": ["Experiencia", true], "luck": ["Suerte", true],
	"harvest": ["Recolección", false], "dodge": ["Esquiva", true],
}
const SPECIAL_TEXT := {
	"heal": "Cura toda la vida",
	"rebate": "+8 monedas al comprar",
	"extra_coin": "20 % de soltar 1 moneda extra por baja",
}

const ITEMS := [
	{"id": "aguacate", "name": "Aguacate", "rarity": 1, "emoji": "🥑", "mods": {"hp": 15}},
	{"id": "salsa_picosa", "name": "Salsa Picosa", "rarity": 1, "emoji": "🌶️", "mods": {"dmg": 0.15, "armor": -2}},
	{"id": "taco_cafe", "name": "Taco de Café", "rarity": 1, "emoji": "☕", "mods": {"speed": 0.1, "hp": -4}},
	{"id": "refresco", "name": "Refresco", "rarity": 1, "emoji": "🥤", "mods": {"atk_speed": 0.15, "pickup": -0.08}},
	{"id": "horchata", "name": "Horchata", "rarity": 1, "emoji": "🥛", "mods": {"regen": 2, "luck": -0.05}},
	{"id": "agua_jamaica", "name": "Agua de Jamaica", "rarity": 1, "emoji": "🍹", "mods": {}, "special": "heal"},
	{"id": "cilantro", "name": "Cilantro", "rarity": 1, "emoji": "🌿", "mods": {"ranged_dmg": 0.1, "melee_dmg": -0.05}},
	{"id": "nopal", "name": "Nopal", "rarity": 1, "emoji": "🌵", "mods": {"pickup": 0.18, "speed": -0.05}},
	{"id": "chile_habanero", "name": "Chile Habanero", "rarity": 2, "emoji": "🌶️", "mods": {"crit": 0.1, "hp": -6}},
	{"id": "tortilla_blindada", "name": "Tortilla Blindada", "rarity": 2, "emoji": "🫓", "mods": {"armor": 7, "atk_speed": -0.08}},
	{"id": "mascara_luchador", "name": "Máscara de Luchador", "rarity": 2, "emoji": "🤼", "mods": {"armor": 9, "speed": -0.08}},
	{"id": "salsa_verde", "name": "Salsa Verde", "rarity": 2, "emoji": "🫙", "mods": {"lifesteal": 0.09, "ranged_dmg": -0.07}},
	{"id": "piloncillo", "name": "Piloncillo", "rarity": 2, "emoji": "🍯", "mods": {"xp_gain": 0.16, "armor": -3}},
	{"id": "tejolote", "name": "Tejolote", "rarity": 2, "emoji": "🪨", "mods": {"melee_dmg": 0.22, "crit": -0.05}},
	{"id": "bolsa_mandado", "name": "Bolsa del Mandado", "rarity": 2, "emoji": "🛍️", "mods": {"pickup": 0.25, "coin_gain": 0.1, "speed": -0.07}},
	{"id": "tajin", "name": "Sal de Chile", "rarity": 2, "emoji": "🧂", "mods": {"ranged_dmg": 0.2, "regen": -0.5}},
	{"id": "tamal_suerte", "name": "Tamal de la Suerte", "rarity": 3, "emoji": "🫔", "mods": {"luck": 0.2}, "special": "rebate", "max": 3},
	{"id": "pinata", "name": "Piñata", "rarity": 3, "emoji": "🪅", "mods": {"pickup": 0.12}, "special": "extra_coin", "max": 1},
	{"id": "molcajete", "name": "Molcajete", "rarity": 3, "emoji": "🥣", "mods": {"melee_dmg": 0.35, "atk_speed": -0.12}, "max": 3},
	{"id": "comal", "name": "Comal de Barro", "rarity": 3, "emoji": "🍳", "mods": {"armor": 12, "hp": 8, "speed": -0.12}, "max": 3},
	{"id": "chocolate_mesa", "name": "Chocolate de Mesa", "rarity": 3, "emoji": "🍫", "mods": {"lifesteal": 0.17, "crit": -0.08}, "max": 3},
	{"id": "mole_negro", "name": "Mole Negro", "rarity": 3, "emoji": "🍲", "mods": {"dmg": 0.26, "ranged_dmg": -0.12}},
	{"id": "canasta_tianguis", "name": "Canasta del Tianguis", "rarity": 3, "emoji": "🧺", "mods": {"coin_gain": 0.32, "pickup": 0.22, "atk_speed": -0.1}, "max": 3},
	{"id": "cafe_olla", "name": "Café de Olla", "rarity": 3, "emoji": "🏺", "mods": {"atk_speed": 0.26, "regen": -1}},
	{"id": "cinturon_campeon", "name": "Cinturón de Campeón", "rarity": 4, "emoji": "🏆", "mods": {"crit": 0.24, "hp": 18, "speed": -0.15}, "max": 2},
	{"id": "metate", "name": "Metate Ancestral", "rarity": 4, "emoji": "🪨", "mods": {"armor": 20, "dmg": 0.25, "pickup": -0.25}, "max": 2},
	{"id": "alebrije", "name": "Alebrije de Mercado", "rarity": 4, "emoji": "🦎", "mods": {"luck": 0.42, "xp_gain": 0.32, "regen": -1.5}, "max": 2},
	{"id": "caja_propinas", "name": "Caja de Propinas", "rarity": 4, "emoji": "💰", "mods": {"coin_gain": 0.55, "armor": -6}, "max": 2},
	{"id": "costal_maiz", "name": "Costal de Maíz", "rarity": 2, "emoji": "🌽", "mods": {"harvest": 8, "speed": -0.04}},
	{"id": "alacena", "name": "Alacena", "rarity": 3, "emoji": "🗄️", "mods": {"harvest": 14, "atk_speed": -0.08}, "max": 2},
	{"id": "capa_luchador", "name": "Capa de Luchador", "rarity": 2, "emoji": "🦸", "mods": {"dodge": 0.08, "armor": -2}},
	{"id": "zapatos_baile", "name": "Zapatos de Baile", "rarity": 3, "emoji": "👞", "mods": {"dodge": 0.14, "dmg": -0.1}, "max": 2},
]


const WEAPON_TIERS := ["I", "II", "III", "IV"]
const WEAPON_DAMAGE_MULTIPLIERS := [1.0, 1.6, 2.4, 3.6]
const WEAPON_COOLDOWN_MULTIPLIERS := [1.0, 0.92, 0.85, 0.78]
const WEAPON_PRICE_MULTIPLIERS := [1.0, 1.9, 3.0, 4.6]


# III and IV gain 10% reach, with no change to pellets or pierce.
static func tier_stats(weapon: Dictionary, tier: int) -> Dictionary:
	var index := clampi(tier, 1, WEAPON_TIERS.size()) - 1
	var stats := weapon.duplicate()
	stats["dmg"] *= WEAPON_DAMAGE_MULTIPLIERS[index]
	stats["cd"] *= WEAPON_COOLDOWN_MULTIPLIERS[index]
	if index >= 2:
		stats["range"] *= 1.1
	for effect in ["stun", "burn", "slow", "heal_on_hit"]:
		if stats.has(effect):
			stats[effect] *= 1.0 + 0.25 * index
	return stats


static func weapon_tier_price(base: int, tier: int) -> int:
	return roundi(base * WEAPON_PRICE_MULTIPLIERS[clampi(tier, 1, WEAPON_TIERS.size()) - 1])


const WEAPON_RARITY_BASE_II := 0.035
const WEAPON_RARITY_GROWTH := Vector3(0.175, 0.075, 0.018)
const WEAPON_RARITY_LUCK := 0.20

static func weapon_tier_odds(wave: int, luck: float, total: int = WAVES) -> Array[float]:
	var progress := clampf((curve_round(wave, total) - 3) / float(WAVES - 3), 0.0, 1.0)
	var fortune := 1.0 + WEAPON_RARITY_LUCK * clampf(luck, -0.25, 1.0)
	var ii := (WEAPON_RARITY_BASE_II + WEAPON_RARITY_GROWTH.x * progress) * fortune
	var iii := WEAPON_RARITY_GROWTH.y * progress * fortune
	var late := clampf((curve_round(wave, total) - 5) / float(WAVES - 5), 0.0, 1.0)
	var iv := WEAPON_RARITY_GROWTH.z * late * late * fortune
	return [1.0 - ii - iii - iv, ii, iii, iv]


# The caller supplies a seeded uniform sample; odds and selection are pure.
static func weapon_tier(wave: int, luck: float, draw: float, total: int = WAVES) -> int:
	var odds := weapon_tier_odds(wave, luck, total)
	for i in odds.size():
		draw -= odds[i]
		if draw < 0.0:
			return i + 1
	return odds.size()


static func stat_value(key: String, value: float) -> String:
	var percent: bool = STATS[key][1]
	var amount := snappedf(value * (100.0 if percent else 1.0), 0.01)
	return ("%s%s" % ["+" if amount > 0.0 else "", str(amount)]) + (" %" if percent else ("/s" if key == "regen" else ""))


static func mod_text(key: String, value: float) -> String:
	return "%s %s" % [stat_value(key, value), STATS[key][0]]


static func item_description(item: Dictionary) -> String:
	var lines: PackedStringArray = []
	for key in item["mods"]:
		lines.append(mod_text(key, item["mods"][key]))
	if item.has("special"):
		lines.append(SPECIAL_TEXT[item["special"]])
	return "\n".join(lines)

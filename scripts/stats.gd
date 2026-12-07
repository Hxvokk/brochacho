extends RefCounted
# Lifetime counters owned by the game; snapshots cannot mutate the stored data.

const Data = preload("res://scripts/data.gd")
const COUNTERS := {"kills_total": 0, "time_played_s": 0.0, "longest_survived_s": 0.0,
	"rounds_played": 0, "rounds_won": 0, "rounds_lost": 0, "damage_dealt": 0.0,
	"distance_walked": 0.0, "coins_earned": 0, "coins_spent": 0, "shop_rerolls": 0,
	"upgrade_rerolls": 0, "best_score": 0}

var path := "user://stats.json"
var _data := _defaults()
var _dirty := false


func _defaults() -> Dictionary:
	var result := COUNTERS.duplicate()
	var kills := {}
	for id in Data.ENEMIES.keys() + Data.BOSSES.keys():
		kills[id] = 0
	result["kills_by_enemy"] = kills
	var faced := {}
	for id in Data.BOSSES:
		faced[id] = 0
	result["bosses_faced"] = faced
	return result


func snapshot() -> Dictionary:
	return _data.duplicate(true)


func load_file() -> void:
	_data = _defaults()
	_dirty = false
	if path.is_empty() or not FileAccess.file_exists(path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return
	var parsed: Variant = json.data
	if not parsed is Dictionary or not parsed.get("kills_by_enemy") is Dictionary:
		return
	var normalized := _defaults()
	for key in COUNTERS:
		var value: Variant = parsed.get(key, COUNTERS[key])
		if not _valid_number(value, COUNTERS[key] is int):
			return
		normalized[key] = int(value) if COUNTERS[key] is int else float(value)
	for id in normalized["kills_by_enemy"]:
		var value: Variant = parsed["kills_by_enemy"].get(id, 0)
		if not _valid_number(value, true):
			return
		normalized["kills_by_enemy"][id] = int(value)
	var faced: Variant = parsed.get("bosses_faced", {})
	if not faced is Dictionary:
		return
	for id in normalized["bosses_faced"]:
		var value: Variant = faced.get(id, 0)
		if not _valid_number(value, true):
			return
		normalized["bosses_faced"][id] = int(value)
	_data = normalized


func _valid_number(value: Variant, whole: bool) -> bool:
	if not (value is int or value is float):
		return false
	return is_finite(value) and value >= 0 and (not whole or (value < 9.223372036854776e18 and value == floor(value)))


func save_file() -> void:
	if path.is_empty() or not _dirty:
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(_data, "", true, true))
		_dirty = file.get_error() != OK


func add(key: String, amount: Variant = 1) -> void:
	if amount > 0:
		_data[key] += amount
		_dirty = true


func record_kill(id: String) -> void:
	add("kills_total")
	if _data["kills_by_enemy"].has(id):
		_data["kills_by_enemy"][id] += 1


func record_boss_faced(id: String) -> void:
	if _data["bosses_faced"].has(id):
		_data["bosses_faced"][id] += 1
		_dirty = true


func record_bests(survived: float, score: int) -> void:
	add("longest_survived_s", survived - _data["longest_survived_s"])
	add("best_score", score - _data["best_score"])

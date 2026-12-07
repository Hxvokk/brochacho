extends RefCounted
# Single-player keyboard bindings. Slot zero is the editable primary key.

const DEFAULTS := {
	&"move_up": [KEY_W, KEY_UP],
	&"move_down": [KEY_S, KEY_DOWN],
	&"move_left": [KEY_A, KEY_LEFT],
	&"move_right": [KEY_D, KEY_RIGHT],
	&"pause": [KEY_ESCAPE, KEY_P],
	&"reroll": [KEY_R],
}

var path := "user://bindings.json"
var _keys := DEFAULTS.duplicate(true)


func load_file() -> void:
	_keys = DEFAULTS.duplicate(true)
	if not path.is_empty() and FileAccess.file_exists(path):
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(path)) == OK and json.data is Dictionary:
			var parsed: Dictionary = json.data
			var loaded := {}
			var seen := {}
			for action in DEFAULTS:
				var slots: Variant = parsed.get(String(action))
				# Old saves lack reroll; assign a free letter without moving existing keys.
				if action == &"reroll" and not parsed.has("reroll"):
					for candidate in range(KEY_R, KEY_Z + 1) + range(KEY_A, KEY_R):
						if not seen.has(candidate):
							slots = [candidate]
							break
				if not slots is Array or slots.size() != DEFAULTS[action].size():
					break
				var keys: Array = []
				for key in slots:
					if not (key is int or key is float) or not is_finite(key) or key <= 0 \
							or key >= KEY_UNKNOWN or key == KEY_F11 or key != floor(key) or seen.has(int(key)):
						break
					keys.append(int(key))
					seen[int(key)] = true
				if keys.size() != slots.size():
					break
				loaded[action] = keys
			if loaded.size() == DEFAULTS.size():
				_keys = loaded
	_apply()


func set_key(action: StringName, keycode: int) -> bool:
	if not _keys.has(action) or keycode <= 0 or keycode >= KEY_UNKNOWN or keycode == KEY_F11:
		return false
	if keycode in _keys[action]:
		return true
	var previous: int = _keys[action][0]
	for other in _keys:
		var slot: int = _keys[other].find(keycode)
		if slot >= 0:
			_keys[other][slot] = previous
			break
	_keys[action][0] = keycode
	_apply()
	_save()
	return true


func reset_defaults() -> void:
	_keys = DEFAULTS.duplicate(true)
	_apply()
	_save()


func _apply() -> void:
	for action in _keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		Input.action_release(action)
		InputMap.action_erase_events(action)
		for key in _keys[action]:
			var event := InputEventKey.new()
			event.keycode = key
			InputMap.action_add_event(action, event)


func _save() -> void:
	if path.is_empty():
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(_keys))

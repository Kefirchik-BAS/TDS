extends RefCounted
## Owns per-weapon loaded and reserve ammunition, independent of weapon tuning.

var current_weapon_id := "rifle"
var _loaded := {"rifle": 24, "pistol": 15, "knife": 0}
var _reserve := {"rifle": 120, "pistol": 90, "knife": 0}

func supports(weapon_id: String) -> bool:
	return _loaded.has(weapon_id)

func select_weapon(weapon_id: String) -> bool:
	if not supports(weapon_id) or weapon_id == current_weapon_id:
		return false
	current_weapon_id = weapon_id
	return true

func get_loaded() -> int:
	return int(_loaded.get(current_weapon_id, 0))

func set_loaded(value: int) -> void:
	_loaded[current_weapon_id] = maxi(0, value)

func get_reserve() -> int:
	return int(_reserve.get(current_weapon_id, 0))

func set_reserve(value: int) -> void:
	_reserve[current_weapon_id] = maxi(0, value)

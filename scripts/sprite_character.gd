extends Sprite2D
## Animated top-down operative sprite. Weapon is part of the sprite, not drawn over the torso.
const SHEET := preload("res://assets/characters/operative/operative_sheet.svg")
const CELL := 96
const ROWS := {"idle": 0, "walk": 1, "run": 2, "shoot": 3, "hit": 4}
const SPEEDS := {"idle": 5.0, "walk": 9.0, "run": 13.0, "shoot": 18.0, "hit": 10.0}
var state := "idle"
var frame_index := 0
var frame_clock := 0.0
var state_lock := 0.0
var is_enemy := false
var facing_index := -1
func _ready() -> void:
	texture = SHEET
	region_enabled = true
	centered = true
	z_index = 4
	region_rect = Rect2(0, 0, CELL, CELL)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
func _process(delta: float) -> void:
	if state_lock > 0.0:
		state_lock = maxf(0.0, state_lock - delta)
		if state_lock == 0.0:
			state = "idle"
	frame_clock += delta
	var interval := 1.0 / float(SPEEDS.get(state, 8.0))
	if frame_clock >= interval:
		frame_clock = fmod(frame_clock, interval)
		frame_index = (frame_index + 1) % 4
		_update_region()
func set_state(next_state: String, lock_seconds: float = 0.0) -> void:
	if not ROWS.has(next_state):
		return
	if state != next_state:
		state = next_state
		frame_index = 0
		frame_clock = 0.0
	_update_region()
	state_lock = maxf(0.0, lock_seconds)
func is_locked() -> bool:
	return state_lock > 0.0
func set_facing(direction: Vector2) -> void:
	if direction.length_squared() <= 0.001:
		return
	# Keep the sprite aligned to the same 32-step direction grid as aiming.
	# Quantizing avoids tiny continuous-angle changes that look like weapon jitter.
	var next_facing := int(round(fposmod(direction.angle(), TAU) / TAU * 32.0)) % 32
	if next_facing == facing_index:
		return
	facing_index = next_facing
	rotation = float(facing_index) * TAU / 32.0 + PI * 0.5
func _update_region() -> void:
	region_rect = Rect2(frame_index * CELL, int(ROWS.get(state, 0)) * CELL, CELL, CELL)

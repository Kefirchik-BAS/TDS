extends Resource
class_name WeaponProfile
## Data-only weapon configuration. Coordinates are local to the character pivot
## and are authored for each of the 32 clockwise-facing directions.
@export var weapon_id: String = "rifle"
@export var display_name: String = "Assault Rifle"
@export var fire_interval: float = 0.105
@export var magazine_size: int = 24
@export var reload_seconds: float = 1.25
@export var bullet_speed: float = 1850.0
@export var bullet_damage: int = 12
@export var muzzle_offsets: Array[Vector2] = []
@export var casing_offsets: Array[Vector2] = []
@export var muzzle_directions: Array[Vector2] = []

# Offsets are measured in pixels from the centered source texture pivot.
# Rifle source frame: 313x207; handgun source frame: 253x216.
# Muzzle points are at the visible barrel ends; casing points sit on the
# receiver/slide ejection-port area, not at an arbitrary offset from the body.
const SOURCE_RIG_SCALE := 0.42
const RIFLE_MUZZLE_SOURCE := Vector2(132.0, 49.0)
const RIFLE_CASING_SOURCE := Vector2(43.0, 47.0)
const PISTOL_MUZZLE_SOURCE := Vector2(110.0, 54.0)
const PISTOL_CASING_SOURCE := Vector2(80.0, 54.0)

func get_muzzle_offset(direction_index: int) -> Vector2:
	var fallback := RIFLE_MUZZLE_SOURCE
	if weapon_id == "pistol":
		fallback = PISTOL_MUZZLE_SOURCE
	return _get_vector(muzzle_offsets, direction_index, fallback * SOURCE_RIG_SCALE)

func get_casing_offset(direction_index: int) -> Vector2:
	var fallback := RIFLE_CASING_SOURCE
	if weapon_id == "pistol":
		fallback = PISTOL_CASING_SOURCE
	return _get_vector(casing_offsets, direction_index, fallback * SOURCE_RIG_SCALE)

func get_muzzle_offset_for_direction(direction: Vector2) -> Vector2:
	var index := int(round(fposmod(direction.angle(), TAU) / TAU * 32.0)) % 32
	if muzzle_offsets.size() == 32:
		return muzzle_offsets[index]
	var fallback := RIFLE_MUZZLE_SOURCE
	if weapon_id == "pistol":
		fallback = PISTOL_MUZZLE_SOURCE
	return fallback.rotated(direction.angle()) * SOURCE_RIG_SCALE

func get_casing_offset_for_direction(direction: Vector2) -> Vector2:
	var index := int(round(fposmod(direction.angle(), TAU) / TAU * 32.0)) % 32
	if casing_offsets.size() == 32:
		return casing_offsets[index]
	var fallback := RIFLE_CASING_SOURCE
	if weapon_id == "pistol":
		fallback = PISTOL_CASING_SOURCE
	return fallback.rotated(direction.angle()) * SOURCE_RIG_SCALE

func get_muzzle_direction(direction_index: int) -> Vector2:
	return _get_vector(muzzle_directions, direction_index, Vector2.RIGHT).normalized()

func _get_vector(values: Array[Vector2], direction_index: int, fallback: Vector2) -> Vector2:
	if values.size() == 32:
		return values[posmod(direction_index, 32)]
	return fallback.rotated(float(posmod(direction_index, 32)) * TAU / 32.0)

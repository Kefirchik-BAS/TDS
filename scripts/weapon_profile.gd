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

# The source rifle art points right. These offsets are measured from the
# 253x207 upper-body frame center and converted by SpriteCharacter's 0.42 scale.
# Muzzle: barrel tip. Casing: receiver/ejection-port area, on the near side.
const SOURCE_RIG_SCALE := 0.42
const RIFLE_MUZZLE_SOURCE := Vector2(130.0, 46.0)
const RIFLE_CASING_SOURCE := Vector2(62.0, -5.0)

func get_muzzle_offset(direction_index: int) -> Vector2:
	var fallback := RIFLE_MUZZLE_SOURCE
	if weapon_id == "pistol":
		fallback = Vector2(102.0, 33.0)
	return _get_vector(muzzle_offsets, direction_index, fallback * SOURCE_RIG_SCALE)

func get_casing_offset(direction_index: int) -> Vector2:
	var fallback := RIFLE_CASING_SOURCE
	if weapon_id == "pistol":
		fallback = Vector2(42.0, -3.0)
	return _get_vector(casing_offsets, direction_index, fallback * SOURCE_RIG_SCALE)

func get_muzzle_offset_for_direction(direction: Vector2) -> Vector2:
	var index := int(round(fposmod(direction.angle(), TAU) / TAU * 32.0)) % 32
	if muzzle_offsets.size() == 32:
		return muzzle_offsets[index]
	var fallback := RIFLE_MUZZLE_SOURCE
	if weapon_id == "pistol":
		fallback = Vector2(102.0, 33.0)
	return fallback.rotated(direction.angle()) * SOURCE_RIG_SCALE

func get_casing_offset_for_direction(direction: Vector2) -> Vector2:
	var index := int(round(fposmod(direction.angle(), TAU) / TAU * 32.0)) % 32
	if casing_offsets.size() == 32:
		return casing_offsets[index]
	var fallback := RIFLE_CASING_SOURCE
	if weapon_id == "pistol":
		fallback = Vector2(42.0, -3.0)
	return fallback.rotated(direction.angle()) * SOURCE_RIG_SCALE

func get_muzzle_direction(direction_index: int) -> Vector2:
	return _get_vector(muzzle_directions, direction_index, Vector2.RIGHT).normalized()

func _get_vector(values: Array[Vector2], direction_index: int, fallback: Vector2) -> Vector2:
	if values.size() == 32:
		return values[posmod(direction_index, 32)]
	return fallback.rotated(float(posmod(direction_index, 32)) * TAU / 32.0)

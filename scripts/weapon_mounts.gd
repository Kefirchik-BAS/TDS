extends RefCounted
class_name WeaponMounts
## Converts weapon metadata into world-space effect positions.
static func muzzle_world_position(origin: Vector2, facing_index: int, profile: WeaponProfile) -> Vector2:
	return origin + profile.get_muzzle_offset(facing_index)

static func casing_world_position(origin: Vector2, facing_index: int, profile: WeaponProfile) -> Vector2:
	return origin + profile.get_casing_offset(facing_index)

static func muzzle_world_position_for_direction(origin: Vector2, direction: Vector2, profile: WeaponProfile) -> Vector2:
	return origin + profile.get_muzzle_offset_for_direction(direction)

static func casing_world_position_for_direction(origin: Vector2, direction: Vector2, profile: WeaponProfile) -> Vector2:
	return origin + profile.get_casing_offset_for_direction(direction)

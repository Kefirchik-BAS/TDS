extends Node2D
## Owns permanent shell casings and combat marks for the current level.

const MarkScript = preload("res://scripts/persistent_mark.gd")

func _ready() -> void:
	add_to_group("persistent_effects")

func add_mark(kind: int, at: Vector2, normal: Vector2 = Vector2.UP, size: float = 1.0) -> Node2D:
	var mark := MarkScript.new()
	mark.kind = kind
	mark.surface_normal = normal.normalized() if normal.length_squared() > 0.001 else Vector2.UP
	mark.scale_factor = size
	mark.seed_value = int(absf(at.x * 17.0 + at.y * 31.0)) + get_child_count() * 7919
	mark.top_level = true
	mark.z_as_relative = false
	mark.z_index = 45
	add_child(mark)
	mark.global_position = at
	return mark

## Explosion entry point for grenades and explosive weapons.
## Applies radial damage and leaves a permanent scorch mark.
func create_explosion(at: Vector2, radius: float = 150.0, damage: int = 100) -> void:
	add_mark(MarkScript.MarkKind.EXPLOSION, at, Vector2.UP, clampf(radius / 150.0, 0.65, 1.8))
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("take_damage"):
			continue
		var distance: float = enemy.global_position.distance_to(at)
		if distance <= radius:
			var falloff: float = 1.0 - 0.65 * (distance / maxf(radius, 1.0))
			enemy.take_damage(maxi(1, int(float(damage) * falloff)))

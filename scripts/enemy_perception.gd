extends RefCounted
## Stateless line-of-sight and field-of-view query for guard AI.

static func can_see(observer: CharacterBody2D, target: Node2D, facing: Vector2, vision_range: float, vision_fov: float) -> bool:
	if not is_instance_valid(target):
		return false
	var offset := target.global_position - observer.global_position
	if offset.length() > vision_range:
		return false
	var direction := offset.normalized()
	if facing.length_squared() > 0.01 and absf(facing.angle_to(direction)) > vision_fov * 0.5:
		return false
	var query := PhysicsRayQueryParameters2D.create(observer.global_position, target.global_position)
	query.collision_mask = 1
	query.exclude = [observer.get_rid()]
	var hit := observer.get_world_2d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.get("collider") == target

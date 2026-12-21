extends Area2D
## Projectile with swept ray collision and a visible terminal impact on the aimed ground point.

const ImpactScript = preload("res://scripts/impact_effect.gd")
const MarkScript = preload("res://scripts/persistent_mark.gd")
const EffectsManagerScript = preload("res://scripts/persistent_effects.gd")

var direction := Vector2.RIGHT
var speed := 1850.0
var damage := 25
var max_distance := 1800.0
var shooter: CollisionObject2D
var collision_mask_override := -1
var is_enemy_projectile := false
var _spent := false
var _distance_travelled := 0.0

func _ready() -> void:
	if direction.length_squared() > 0.001:
		rotation = direction.angle()
	collision_layer = 4
	collision_mask = 3 if collision_mask_override < 0 else collision_mask_override
	monitoring = false
	monitorable = false

func _physics_process(delta: float) -> void:
	if _spent:
		return
	var remaining_distance := maxf(0.0, max_distance - _distance_travelled)
	if remaining_distance <= 0.01:
		_handle_ground_impact()
		return
	var travel_distance := minf(speed * delta, remaining_distance)
	var travel := direction.normalized() * travel_distance
	if travel.length_squared() > 0.0001:
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + travel)
		query.collision_mask = 3 if collision_mask_override < 0 else collision_mask_override
		query.collide_with_bodies = true
		query.collide_with_areas = true
		var excluded: Array[RID] = [get_rid()]
		if is_instance_valid(shooter):
			excluded.append(shooter.get_rid())
		query.exclude = excluded
		var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			global_position = hit.get("position", global_position + travel)
			_handle_impact(hit)
			return
		global_position += travel
		_distance_travelled += travel.length()
		if _distance_travelled >= max_distance - 0.01:
			_handle_ground_impact()

func _handle_impact(hit: Dictionary) -> void:
	if _spent:
		return
	_spent = true
	var collider: Object = hit.get("collider")
	var target: Node = collider as Node
	if target is Area2D and not target.has_method("take_damage"):
		var parent := target.get_parent()
		if parent != null and parent.has_method("take_damage"):
			target = parent

	var hit_position: Vector2 = hit.get("position", global_position)
	var hit_normal: Vector2 = hit.get("normal", -direction)
	hit_position -= hit_normal.normalized() * 0.5
	var damageable := target != null and target.has_method("take_damage")
	var organic := damageable and (target.is_in_group("enemies") or target is CharacterBody2D)
	if damageable:
		target.call("take_damage", damage)
	if organic:
		_add_mark(MarkScript.MarkKind.BLOOD, hit_position, hit_normal, 0.55)
		_spawn_impact(hit_position, true)
	else:
		_add_mark(MarkScript.MarkKind.BULLET, hit_position, hit_normal, 0.62)
		_spawn_impact(hit_position, false)
	var surface := "flesh" if organic else "concrete"
	if collider is Object and collider.has_meta("surface_material"):
		surface = str(collider.get_meta("surface_material"))
	_play_impact_sound(hit_position, surface)
	queue_free()

## The arena floor is intentionally non-solid. When a shot reaches its cursor
## destination without hitting a collider, create the same visible ground impact.
func _handle_ground_impact() -> void:
	if _spent:
		return
	_spent = true
	_add_mark(MarkScript.MarkKind.BULLET, global_position, Vector2.UP, 0.62)
	_spawn_impact(global_position, false)
	var scene := get_tree().current_scene
	var surface := str(scene.call("get_surface_material_at", global_position)) if scene != null and scene.has_method("get_surface_material_at") else "concrete"
	_play_impact_sound(global_position, surface)
	queue_free()

func _add_mark(kind: int, at: Vector2, normal: Vector2, size: float) -> void:
	var manager := get_tree().get_first_node_in_group("persistent_effects")
	if manager == null:
		manager = Node2D.new()
		manager.name = "PersistentEffects"
		manager.set_script(EffectsManagerScript)
		get_tree().current_scene.add_child(manager)
	if manager.has_method("add_mark"):
		manager.call("add_mark", kind, at, normal, size)

func _spawn_impact(at: Vector2, organic: bool) -> void:
	var impact := ImpactScript.new()
	impact.organic = organic
	impact.dust = not organic
	get_tree().current_scene.add_child(impact)
	impact.global_position = at

func _draw() -> void:
	if is_enemy_projectile:
		draw_line(Vector2(-19, 0), Vector2(4, 0), Color(1.0, 0.30, 0.16, 0.95), 2.2)
		draw_circle(Vector2.ZERO, 1.8, Color("#ffb078"))
	else:
		draw_line(Vector2(-13, 0), Vector2(2, 0), Color(1.0, 0.76, 0.42, 0.70), 1.5)
		draw_circle(Vector2.ZERO, 1.4, Color("#ffe4a3"))

func _play_impact_sound(at: Vector2, surface: String) -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.call("play_surface_impact", surface, at, -7.0)

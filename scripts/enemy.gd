extends CharacterBody2D
## Guard AI: patrol route, directional vision cone, wall occlusion and pursuit.

const SpriteCharacterScript = preload("res://scripts/sprite_character.gd")
const CorpseScript = preload("res://scripts/enemy_corpse.gd")
const MarkScript = preload("res://scripts/persistent_mark.gd")
const BulletScript = preload("res://scripts/bullet.gd")
const WeaponEffectScript = preload("res://scripts/weapon_effect.gd")
signal defeated

var sprite_visual: Node2D
var target: Node2D
var health := 75
var max_health := 75
var move_speed := 68.0
var attack_distance := 230.0
var attack_cooldown := 0.0
var hit_flash := 0.0
var patrol_points: Array[Vector2] = []
var patrol_index := 0
var vision_range := 430.0
var vision_fov := deg_to_rad(112.0)
var facing := Vector2.LEFT
var alerted := false
var last_known_position := Vector2.ZERO
var search_timer := 0.0
var patrol_wait := 0.0
var guard_name := "SECURITY"

func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 2
	collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 13.0
	collision.shape = shape
	add_child(collision)
	sprite_visual = SpriteCharacterScript.new()
	sprite_visual.name = "EnemySprite"
	sprite_visual.set("is_enemy", true)
	add_child(sprite_visual)
	if patrol_points.is_empty():
		patrol_points = [global_position + Vector2(-90, 0), global_position + Vector2(90, 0)]
	last_known_position = global_position
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or (target.has_method("is_alive") and not target.is_alive()):
		velocity = Vector2.ZERO
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	patrol_wait = maxf(0.0, patrol_wait - delta)
	var can_see := _can_see_target()
	if can_see and not alerted:
		_play_sound("alert", -8.0)
	if can_see:
		alerted = true
		last_known_position = target.global_position
		search_timer = 4.5
	elif alerted:
		search_timer -= delta
		if search_timer <= 0.0 and global_position.distance_to(last_known_position) < 30.0:
			alerted = false

	velocity = Vector2.ZERO
	var destination := global_position
	if alerted:
		destination = target.global_position if can_see else last_known_position
		if global_position.distance_to(destination) > attack_distance:
			velocity = global_position.direction_to(destination) * move_speed * 1.18
		else:
			velocity = Vector2.ZERO
		if can_see and global_position.distance_to(target.global_position) <= attack_distance and attack_cooldown <= 0.0:
			_fire_at_target()
			attack_cooldown = randf_range(1.05, 1.45)
	else:
		if patrol_wait <= 0.0 and patrol_points.size() > 0:
			destination = patrol_points[patrol_index]
			if global_position.distance_to(destination) < 12.0:
				patrol_index = (patrol_index + 1) % patrol_points.size()
				patrol_wait = 0.65
			else:
				velocity = global_position.direction_to(destination) * move_speed * 0.62
		else:
			velocity = Vector2.ZERO

	if velocity.length_squared() > 4.0:
		facing = velocity.normalized()
	elif can_see:
		facing = global_position.direction_to(target.global_position)
	move_and_slide()
	sprite_visual.call("set_facing", facing)
	if not bool(sprite_visual.call("is_locked")):
		sprite_visual.call("set_state", "run" if velocity.length_squared() > 4.0 else "idle")
	queue_redraw()

func _fire_at_target() -> void:
	if not is_instance_valid(target):
		return
	var direction := global_position.direction_to(target.global_position)
	facing = direction
	var bullet := BulletScript.new()
	bullet.global_position = global_position + direction * 15.0
	bullet.direction = direction
	bullet.speed = 1080.0
	bullet.max_distance = minf(950.0, global_position.distance_to(target.global_position) + 80.0)
	bullet.damage = 7
	bullet.shooter = self
	bullet.collision_mask_override = 1
	bullet.is_enemy_projectile = true
	get_tree().current_scene.add_child(bullet)
	var flash := WeaponEffectScript.new()
	flash.kind = WeaponEffectScript.EffectKind.MUZZLE
	flash.travel_direction = direction
	get_tree().current_scene.add_child(flash)
	flash.global_position = bullet.global_position
	_play_sound("enemy_shot", -5.0)

func _can_see_target() -> bool:
	var offset := target.global_position - global_position
	if offset.length() > vision_range:
		return false
	var direction := offset.normalized()
	if facing.length_squared() > 0.01 and absf(facing.angle_to(direction)) > vision_fov * 0.5:
		return false
	var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position)
	query.collision_mask = 1
	query.exclude = [get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.get("collider") == target

func take_damage(amount: int) -> void:
	if amount <= 0 or health <= 0:
		return
	health = maxi(0, health - amount)
	_play_sound("hit", -9.0)
	hit_flash = 0.12
	sprite_visual.call("set_state", "hit", 0.28)
	alerted = true
	if is_instance_valid(target):
		last_known_position = target.global_position
		search_timer = 5.0
	if health == 0:
		defeated.emit()
		_create_corpse()
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var range_color := Color(0.95, 0.68, 0.22, 0.10) if not alerted else Color(0.95, 0.18, 0.12, 0.14)
	var points := PackedVector2Array([Vector2.ZERO])
	for i in range(25):
		var angle := -vision_fov * 0.5 + vision_fov * float(i) / 24.0
		points.append(facing.rotated(angle) * vision_range)
	draw_colored_polygon(points, range_color)
	draw_arc(Vector2.ZERO, vision_range, facing.angle() - vision_fov * 0.5, facing.angle() + vision_fov * 0.5, 28, Color(0.96, 0.68, 0.25, 0.22) if not alerted else Color(1.0, 0.25, 0.16, 0.34), 1.2)
	var bar_width := 38.0
	draw_rect(Rect2(Vector2(-bar_width * 0.5 - 1, -32), Vector2(bar_width + 2, 6)), Color("#171c19"))
	draw_rect(Rect2(Vector2(-bar_width * 0.5, -31), Vector2(bar_width, 4)), Color("#49332e"))
	draw_rect(Rect2(Vector2(-bar_width * 0.5, -31), Vector2(bar_width * float(health) / float(max_health), 4)), Color("#d16b57"))
	if alerted:
		draw_circle(Vector2(0, -42), 4.0, Color("#f25b43"))

func _play_sound(sound_name: String, volume_db: float = 0.0) -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.play(sound_name, global_position, volume_db)

func _create_corpse() -> void:
	var corpse := CorpseScript.new()
	corpse.rotation = facing.angle()
	if sprite_visual != null:
		var upper := sprite_visual.get_node_or_null("UpperBody") as AnimatedSprite2D
		var feet := sprite_visual.get_node_or_null("Feet") as AnimatedSprite2D
		if upper != null and upper.sprite_frames != null:
			corpse.upper_texture = upper.sprite_frames.get_frame_texture(upper.animation, upper.frame)
		if feet != null and feet.sprite_frames != null:
			corpse.feet_texture = feet.sprite_frames.get_frame_texture(feet.animation, feet.frame)
	get_tree().current_scene.add_child(corpse)
	corpse.global_position = global_position
	var effects := get_tree().get_first_node_in_group("persistent_effects")
	if effects != null:
		effects.add_mark(MarkScript.MarkKind.PUDDLE, global_position, Vector2.UP, 1.0)
	else:
		var manager := Node2D.new()
		manager.name = "PersistentEffects"
		manager.set_script(preload("res://scripts/persistent_effects.gd"))
		get_tree().current_scene.add_child(manager)
		manager.call_deferred("add_mark", MarkScript.MarkKind.PUDDLE, global_position, Vector2.UP, 1.0)

extends CharacterBody2D
## Player movement, aiming, shooting, health and magazine management.

signal died

const BulletScript = preload("res://scripts/bullet.gd")
const VisualScript = preload("res://scripts/character_visual.gd")
const AssetLoader = preload("res://scripts/character_asset_loader.gd")
const WeaponProfileScript = preload("res://scripts/weapon_profile.gd")
const WeaponMountsScript = preload("res://scripts/weapon_mounts.gd")
const WeaponEffectScript = preload("res://scripts/weapon_effect.gd")
const PersistentMarkScript = preload("res://scripts/persistent_mark.gd")
const SpriteCharacterScript = preload("res://scripts/sprite_character.gd")
const CHARACTER_MANIFEST := "res://assets/characters/operative/manifest.json"
const WALK_SPEED := 160.0
const RUN_SPEED := 255.0
const MAGAZINE_SIZE := 24
const RELOAD_SECONDS := 1.25
const MAX_HEALTH := 100
const DAMAGE_INVULNERABILITY := 0.55
const AIM_MIN_DISTANCE := 28.0

var health := MAX_HEALTH
var ammo := MAGAZINE_SIZE
var reserve_ammo := 120
var fire_cooldown := 0.0
var reload_timer := 0.0
var invulnerability_timer := 0.0
var is_reloading := false
var is_dead := false
var infinite_ammo := false
var damage_multiplier := 1.0
var character_visual: CharacterVisual
var sprite_visual: Node2D
var weapon_profile: WeaponProfile
var footstep_timer := 0.0
var current_weapon_id := "rifle"
var _weapon_ammo := {"rifle": 24, "pistol": 15, "knife": 0}
var _weapon_reserve := {"rifle": 120, "pistol": 90, "knife": 0}
var _melee_cooldown := 0.0
var _last_aim_direction := Vector2.RIGHT

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 18.0
	collision.shape = shape
	add_child(collision)
	sprite_visual = SpriteCharacterScript.new()
	sprite_visual.name = "PlayerSprite"
	add_child(sprite_visual)
	character_visual = VisualScript.new()
	character_visual.name = "CharacterVisual"
	character_visual.top_level = true
	character_visual.global_position = global_position
	add_child(character_visual)
	weapon_profile = WeaponProfileScript.new()
	weapon_profile.weapon_id = "rifle"
	weapon_profile.display_name = "Assault Rifle"
	weapon_profile.magazine_size = MAGAZINE_SIZE
	weapon_profile.reload_seconds = RELOAD_SECONDS
	weapon_profile.fire_interval = 0.105
	ammo = _magazine_capacity()
	if FileAccess.file_exists(CHARACTER_MANIFEST):
		var loaded: bool = AssetLoader.apply_manifest(character_visual, CHARACTER_MANIFEST)
		if not loaded:
			push_warning("Player: manifest could not be fully loaded; retaining debug placeholder.")
	queue_redraw()

func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return
	invulnerability_timer = maxf(0.0, invulnerability_timer - delta)
	_melee_cooldown = maxf(0.0, _melee_cooldown - delta)
	var aim_direction := _get_aim_direction()
	var forward_input := float(Input.is_action_pressed("move_up")) - float(Input.is_action_pressed("move_down"))
	var strafe_input := float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left"))
	# Movement is locked to map/world axes, never rotated with the character's aim.
	var input_vector := Vector2(strafe_input, -forward_input).normalized() if absf(forward_input) + absf(strafe_input) > 0.0 else Vector2.ZERO
	var is_running := Input.is_key_pressed(KEY_SHIFT)
	velocity = input_vector * (RUN_SPEED if is_running else WALK_SPEED)
	move_and_slide()
	if input_vector.length_squared() > 0.01:
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			_play_footstep(_surface_material_at(global_position), -13.0)
			footstep_timer = 0.29 if is_running else 0.42
	else:
		footstep_timer = 0.08
	character_visual.global_position = global_position
	character_visual.rotation = 0.0
	character_visual.set_facing_from_vector(aim_direction)
	sprite_visual.call("set_facing", aim_direction)
	if not bool(sprite_visual.call("is_locked")):
		var visual_state := "run" if input_vector.length_squared() > 0.01 and is_running else ("walk" if input_vector.length_squared() > 0.01 else "idle")
		sprite_visual.call("set_state", visual_state)

	# One-shot actions keep control of the pose until their lock expires.
	if is_reloading:
		if character_visual.current_state != "hit" and not character_visual.is_action_locked():
			if character_visual.current_state != "reload":
				character_visual.play_state("reload")
	elif not character_visual.is_action_locked():
		if input_vector.length_squared() > 0.01:
			var locomotion := "run" if is_running else "walk"
			if character_visual.current_state != locomotion:
				character_visual.play_state(locomotion)
		elif character_visual.current_state != "idle":
			character_visual.play_state("idle")

	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	if is_reloading:
		reload_timer -= delta
		if reload_timer <= 0.0:
			_finish_reload()
			character_visual.play_state("idle", true)
	if Input.is_action_just_pressed("reload"):
		start_reload()
	if Input.is_action_pressed("shoot") and fire_cooldown <= 0.0 and not is_reloading:
		shoot()


func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: switch_weapon("rifle")
			KEY_2: switch_weapon("pistol")
			KEY_3: switch_weapon("knife")
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cycle_weapon(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cycle_weapon(1)

func _cycle_weapon(step: int) -> void:
	var order := ["rifle", "pistol", "knife"]
	var index := order.find(current_weapon_id)
	switch_weapon(order[posmod(index + step, order.size())])

func switch_weapon(next_weapon: String) -> void:
	if next_weapon not in ["rifle", "pistol", "knife"] or next_weapon == current_weapon_id:
		return
	if is_reloading:
		is_reloading = false
		reload_timer = 0.0
	_weapon_ammo[current_weapon_id] = ammo
	_weapon_reserve[current_weapon_id] = reserve_ammo
	current_weapon_id = next_weapon
	match next_weapon:
		"rifle":
			weapon_profile.weapon_id = "rifle"
			weapon_profile.display_name = "Assault Rifle"
			weapon_profile.magazine_size = 24
			weapon_profile.reload_seconds = 1.25
			weapon_profile.fire_interval = 0.105
			weapon_profile.bullet_speed = 1850.0
			weapon_profile.bullet_damage = 12
		"pistol":
			weapon_profile.weapon_id = "pistol"
			weapon_profile.display_name = "9mm Pistol"
			weapon_profile.magazine_size = 15
			weapon_profile.reload_seconds = 1.10
			weapon_profile.fire_interval = 0.24
			weapon_profile.bullet_speed = 1650.0
			weapon_profile.bullet_damage = 22
		"knife":
			weapon_profile.weapon_id = "knife"
			weapon_profile.display_name = "Combat Knife"
			weapon_profile.magazine_size = 0
			weapon_profile.reload_seconds = 0.0
			weapon_profile.fire_interval = 0.48
			weapon_profile.bullet_speed = 0.0
			weapon_profile.bullet_damage = 48
	ammo = int(_weapon_ammo[next_weapon])
	reserve_ammo = int(_weapon_reserve[next_weapon])
	sprite_visual.call("set_weapon_type", "handgun" if next_weapon == "pistol" else next_weapon)
	fire_cooldown = 0.0
	if character_visual != null:
		character_visual.play_state("idle", true)
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null and audio.has_method("play_weapon_swap"):
		audio.call("play_weapon_swap", next_weapon, global_position, -13.0)
	else:
		_play_sound("weapon_swap", -13.0)

func _perform_knife_attack() -> void:
	if _melee_cooldown > 0.0:
		return
	var direction := _get_aim_direction()
	_melee_cooldown = weapon_profile.fire_interval
	fire_cooldown = weapon_profile.fire_interval
	sprite_visual.call("set_state", "melee", 0.42)
	_play_sound("melee", -4.0)
	var query := PhysicsRayQueryParameters2D.create(global_position + direction * 10.0, global_position + direction * 82.0)
	query.collision_mask = 3
	query.exclude = [get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var target: Object = hit.get("collider")
		if target != null and target.has_method("take_damage"):
			target.call("take_damage", weapon_profile.bullet_damage)

func _play_weapon_sound(volume_db: float) -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null and audio.has_method("play_weapon"):
		audio.call("play_weapon", current_weapon_id, global_position, volume_db)
	else:
		_play_sound("gunshot", volume_db)

func is_alive() -> bool:
	return not is_dead

## Returns a stable aim heading measured from the character pivot.
## Cursor positions inside the body radius do not reverse the weapon toward the player.
func _get_aim_direction() -> Vector2:
	var aim_delta := get_global_mouse_position() - global_position
	if aim_delta.length() >= AIM_MIN_DISTANCE:
		_last_aim_direction = aim_delta.normalized()
	return _last_aim_direction

## Fires the selected firearm or performs a short-range knife strike.
func shoot() -> void:
	if is_dead:
		return
	if current_weapon_id == "knife":
		_perform_knife_attack()
		return
	if ammo <= 0 and not infinite_ammo:
		start_reload()
		return
	var bullet := BulletScript.new()
	var aim_point := get_global_mouse_position()
	var aim_delta := aim_point - global_position
	var aim_direction := _get_aim_direction()
	# If the cursor overlaps the character, keep the last valid heading and fire outward.
	# This prevents short shots into the player's own feet/body.
	if aim_delta.length() < AIM_MIN_DISTANCE:
		aim_point = global_position + aim_direction * 1000.0
	var muzzle_position := WeaponMountsScript.muzzle_world_position_for_direction(global_position, aim_direction, weapon_profile)
	# Prevent the muzzle offset from placing a projectile beyond a nearby wall.
	var muzzle_query := PhysicsRayQueryParameters2D.create(global_position, muzzle_position)
	muzzle_query.collision_mask = 1
	muzzle_query.exclude = [get_rid()]
	var muzzle_block := get_world_2d().direct_space_state.intersect_ray(muzzle_query)
	if not muzzle_block.is_empty():
		var blocked_at: Vector2 = muzzle_block.get("position", global_position)
		_spawn_weapon_effect(WeaponEffectScript.EffectKind.MUZZLE, blocked_at, (blocked_at - global_position).normalized())
		_play_surface_impact(blocked_at, "concrete", -8.0)
		_play_weapon_sound(-3.0)
		if not infinite_ammo:
			ammo -= 1
		fire_cooldown = weapon_profile.fire_interval
		return
	_play_weapon_sound(-3.0)
	# Scatter grows with range: tighter up close, wider at long distance.
	const MIN_IMPACT_SCATTER_RADIUS := 12.0
	const MAX_IMPACT_SCATTER_RADIUS := 48.0
	const FULL_SCATTER_DISTANCE := 1800.0
	var shot_distance := muzzle_position.distance_to(aim_point)
	var impact_scatter_radius := lerpf(MIN_IMPACT_SCATTER_RADIUS, MAX_IMPACT_SCATTER_RADIUS, clampf(shot_distance / FULL_SCATTER_DISTANCE, 0.0, 1.0))
	var scatter_angle := randf() * TAU
	var scatter_distance := sqrt(randf()) * impact_scatter_radius
	var impact_point := aim_point + Vector2.RIGHT.rotated(scatter_angle) * scatter_distance
	var aim_vector := impact_point - muzzle_position
	if aim_vector.length_squared() <= 0.001:
		aim_vector = impact_point - global_position
	bullet.global_position = muzzle_position
	bullet.direction = aim_vector.normalized()
	bullet.max_distance = muzzle_position.distance_to(impact_point)
	bullet.shooter = self
	bullet.speed = weapon_profile.bullet_speed
	bullet.damage = int(float(weapon_profile.bullet_damage) * damage_multiplier)
	get_tree().current_scene.add_child(bullet)
	_spawn_weapon_effect(WeaponEffectScript.EffectKind.MUZZLE, bullet.global_position, bullet.direction)
	if current_weapon_id in ["rifle", "pistol"]:
		# Keep the ejection point explicitly on the receiver's right side in weapon-local space.
		# The previous profile offset was rotated from the character pivot and landed behind the receiver.
		var casing_position := global_position + aim_direction * 34.0 + aim_direction.rotated(-PI * 0.5) * 9.0
		# Ejection port is on the right-hand side of the receiver; brass exits sideways,
		# while its long axis initially remains parallel to the bolt/barrel.
		var ejection_side := aim_direction.rotated(PI * 0.5)
		# A broad, randomized ejection fan prevents brass from landing in one neat pile.
		var ejection_direction := ejection_side.rotated(randf_range(-0.78, 0.78))
		var casing_velocity := ejection_direction * randf_range(155.0, 345.0)
		casing_velocity += aim_direction * randf_range(-35.0, 65.0)
		_spawn_weapon_effect(WeaponEffectScript.EffectKind.CASING, casing_position, aim_direction, casing_velocity)
	character_visual.play_one_shot("shoot", 0.18)
	sprite_visual.call("set_state", "shoot", 0.18)
	if not infinite_ammo:
		ammo -= 1
	fire_cooldown = weapon_profile.fire_interval

## Starts a magazine reload if reserve ammunition is available.
func start_reload() -> void:
	if is_dead or is_reloading or ammo >= _magazine_capacity() or reserve_ammo <= 0:
		return
	is_reloading = true
	_play_sound("reload", -5.0)
	reload_timer = _reload_duration()
	character_visual.play_state("reload", true)
	sprite_visual.call("set_state", "reload", _reload_duration())

## Transfers ammunition when the reload timer finishes.
func _finish_reload() -> void:
	var needed := _magazine_capacity() - ammo
	var loaded := mini(needed, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	is_reloading = false

func _magazine_capacity() -> int:
	if weapon_profile == null:
		return MAGAZINE_SIZE
	return maxi(1, weapon_profile.magazine_size)

func _reload_duration() -> float:
	if weapon_profile == null:
		return RELOAD_SECONDS
	return maxf(0.05, weapon_profile.reload_seconds)

## Restores health for debug testing.
func heal(amount: int = 100) -> void:
	if not is_dead:
		health = mini(MAX_HEALTH, health + amount)

## Applies damage with a short grace period to prevent contact damage every frame.
func take_damage(amount: int) -> void:
	if is_dead or amount <= 0 or invulnerability_timer > 0.0:
		return
	health = maxi(0, health - amount)
	invulnerability_timer = DAMAGE_INVULNERABILITY
	_play_sound("hit", -4.0)
	var effects := get_tree().get_first_node_in_group("persistent_effects")
	if effects != null:
		effects.add_mark(PersistentMarkScript.MarkKind.BLOOD, global_position, Vector2.UP, 0.65)
	character_visual.play_hit()
	sprite_visual.call("set_state", "hit", 0.32)
	if health == 0:
		is_dead = true
		velocity = Vector2.ZERO
		died.emit()

func _draw() -> void:
	pass

## Adds a permanent spent casing to the current level.
func _add_permanent_mark(kind: int, at: Vector2, direction: Vector2) -> void:
	var managers := get_tree().get_nodes_in_group("persistent_effects")
	if not managers.is_empty():
		managers[0].add_mark(kind, at, direction, 0.72)

## Spawns temporary muzzle flash geometry until final VFX sprite sheets are supplied.
func _spawn_weapon_effect(kind: int, at: Vector2, direction: Vector2, initial_velocity: Vector2 = Vector2.ZERO) -> void:
	var effect := WeaponEffectScript.new()
	effect.kind = kind
	effect.travel_direction = direction
	if kind == WeaponEffectScript.EffectKind.CASING:
		effect.velocity = initial_velocity
		effect.initial_spin = randf_range(-11.0, 11.0)
		effect.shooter = self
	get_tree().current_scene.add_child(effect)
	effect.global_position = at

func _surface_material_at(at: Vector2) -> String:
	var scene := get_tree().current_scene
	if scene != null and scene.has_method("get_surface_material_at"):
		return str(scene.call("get_surface_material_at", at))
	return "concrete"

func _play_footstep(surface: String, volume_db: float) -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.call("play_footstep", surface, global_position, volume_db, Input.is_key_pressed(KEY_SHIFT))

func _play_surface_impact(at: Vector2, surface: String, volume_db: float) -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.call("play_surface_impact", surface, at, volume_db)

## Plays a positional recorded sound through the level audio manager.
func _play_sound(sound_name: String, volume_db: float = 0.0) -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.play(sound_name, global_position, volume_db)

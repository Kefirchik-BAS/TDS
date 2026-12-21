extends RefCounted
## Creates a guard projectile and its muzzle effect. AI decides when to fire.

const BulletScript = preload("res://scripts/bullet.gd")
const WeaponEffectScript = preload("res://scripts/weapon_effect.gd")

static func fire(shooter: CharacterBody2D, target: Node2D) -> void:
	if not is_instance_valid(target):
		return
	var direction := shooter.global_position.direction_to(target.global_position)
	shooter.set("facing", direction)
	var bullet := BulletScript.new()
	bullet.global_position = shooter.global_position + direction * 15.0
	bullet.direction = direction
	bullet.speed = 1080.0
	bullet.max_distance = minf(950.0, shooter.global_position.distance_to(target.global_position) + 80.0)
	bullet.damage = 7
	bullet.shooter = shooter
	bullet.collision_mask_override = 1
	bullet.is_enemy_projectile = true
	shooter.get_tree().current_scene.add_child(bullet)
	var flash := WeaponEffectScript.new()
	flash.kind = WeaponEffectScript.EffectKind.MUZZLE
	flash.travel_direction = direction
	shooter.get_tree().current_scene.add_child(flash)
	flash.global_position = bullet.global_position
	shooter.call("_play_sound", "enemy_shot", -5.0)

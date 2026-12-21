extends RefCounted
class_name WeaponCatalog
## Single source of truth for weapon tuning.
## Runtime state (ammo, cooldowns and reload progress) remains owned by the actor.

static func configure(profile: WeaponProfile, weapon_id: String) -> bool:
	if profile == null:
		return false
	match weapon_id:
		"rifle":
			profile.weapon_id = "rifle"
			profile.display_name = "Assault Rifle"
			profile.magazine_size = 24
			profile.reload_seconds = 1.25
			profile.fire_interval = 0.105
			profile.bullet_speed = 1850.0
			profile.bullet_damage = 12
		"pistol":
			profile.weapon_id = "pistol"
			profile.display_name = "9mm Pistol"
			profile.magazine_size = 15
			profile.reload_seconds = 1.10
			profile.fire_interval = 0.24
			profile.bullet_speed = 1650.0
			profile.bullet_damage = 22
		"knife":
			profile.weapon_id = "knife"
			profile.display_name = "Combat Knife"
			profile.magazine_size = 0
			profile.reload_seconds = 0.0
			profile.fire_interval = 0.48
			profile.bullet_speed = 0.0
			profile.bullet_damage = 48
		_:
			return false
	return true

static func supported_weapon_ids() -> Array[String]:
	return ["rifle", "pistol", "knife"]

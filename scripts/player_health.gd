extends RefCounted
## Owns player health, death state and damage-invulnerability timing.

var current_health := 100
var invulnerability_remaining := 0.0
var dead := false

func tick(delta: float) -> void:
	invulnerability_remaining = maxf(0.0, invulnerability_remaining - delta)

func heal(amount: int, maximum: int) -> void:
	if not dead and amount > 0:
		current_health = mini(maximum, current_health + amount)

## Returns true only when damage was accepted.
func apply_damage(amount: int, invulnerability_seconds: float) -> bool:
	if dead or amount <= 0 or invulnerability_remaining > 0.0:
		return false
	current_health = maxi(0, current_health - amount)
	invulnerability_remaining = invulnerability_seconds
	if current_health == 0:
		dead = true
	return true

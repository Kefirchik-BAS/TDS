extends Node2D
class_name WeaponEffect
## Lightweight placeholder VFX used until final sprite effects are available.

enum EffectKind { MUZZLE, CASING, TRACER }
var kind: EffectKind = EffectKind.MUZZLE
var travel_direction := Vector2.RIGHT
var lifetime := 0.12
var elapsed := 0.0
var velocity := Vector2.ZERO

func _ready() -> void:
	z_index = 20 if kind == EffectKind.MUZZLE else 8
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	if kind == EffectKind.CASING:
		position += velocity * delta
		velocity = velocity.lerp(Vector2(0.0, 100.0), delta * 2.0)
		rotation += delta * 18.0
	if elapsed >= lifetime:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	match kind:
		EffectKind.MUZZLE:
			var alpha := 1.0 - elapsed / lifetime
			draw_colored_polygon(PackedVector2Array([
				Vector2(0, 0), Vector2(18, -6), Vector2(11, 0),
				Vector2(18, 6)
			]), Color(1.0, 0.72, 0.25, alpha))
			draw_circle(Vector2(4, 0), 4.0, Color(1.0, 0.92, 0.62, alpha))
		EffectKind.CASING:
			draw_circle(Vector2.ZERO, 2.2, Color("#d5a94e"))
			draw_circle(Vector2.ZERO, 1.0, Color("#f0d18a"))
		EffectKind.TRACER:
			draw_line(Vector2.ZERO, travel_direction.normalized() * 18.0, Color("#f4d28a"), 2.0)

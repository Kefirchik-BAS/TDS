extends Node2D
## Unified overhead fallen-soldier silhouette; limbs overlap into one readable body.
func _ready() -> void:
	z_index = 2
	z_as_relative = false
	queue_redraw()
func _draw() -> void:
	draw_set_transform(Vector2(1.5, 3.0), 0.0, Vector2(1.0, 0.72))
	draw_circle(Vector2.ZERO, 31.0, Color(0.008, 0.012, 0.009, 0.36))
	draw_set_transform(Vector2.ZERO)
	# Connected legs and boots.
	draw_colored_polygon(PackedVector2Array([Vector2(-27,-10),Vector2(-14,-13),Vector2(2,-8),Vector2(9,-4),Vector2(7,4),Vector2(-10,5),Vector2(-25,1),Vector2(-34,-2)]), Color("#343d35"))
	draw_colored_polygon(PackedVector2Array([Vector2(-27,8),Vector2(-13,5),Vector2(3,5),Vector2(10,10),Vector2(6,17),Vector2(-11,18),Vector2(-27,15),Vector2(-35,12)]), Color("#30392f"))
	draw_colored_polygon(PackedVector2Array([Vector2(-36,-4),Vector2(-29,-7),Vector2(-24,-2),Vector2(-28,3),Vector2(-38,2)]), Color("#171d19"))
	draw_colored_polygon(PackedVector2Array([Vector2(-37,10),Vector2(-29,7),Vector2(-24,12),Vector2(-29,17),Vector2(-39,16)]), Color("#171d19"))
	# Arms flow from shoulders toward the front of the body.
	draw_colored_polygon(PackedVector2Array([Vector2(7,-13),Vector2(16,-18),Vector2(27,-16),Vector2(32,-10),Vector2(27,-4),Vector2(17,-6),Vector2(9,-5),Vector2(2,-7)]), Color("#4b5848"))
	draw_colored_polygon(PackedVector2Array([Vector2(7,13),Vector2(16,18),Vector2(27,16),Vector2(32,10),Vector2(27,4),Vector2(17,6),Vector2(9,5),Vector2(2,7)]), Color("#4b5848"))
	# Torso and head complete a single continuous prone silhouette.
	draw_colored_polygon(PackedVector2Array([Vector2(-13,-13),Vector2(-4,-19),Vector2(13,-17),Vector2(23,-10),Vector2(23,10),Vector2(13,17),Vector2(-4,19),Vector2(-13,13),Vector2(-19,0)]), Color("#59644f"))
	draw_colored_polygon(PackedVector2Array([Vector2(-10,-8),Vector2(8,-11),Vector2(17,-6),Vector2(17,6),Vector2(8,11),Vector2(-10,8)]), Color("#354538"))
	draw_circle(Vector2(27,0), 9.0, Color("#303b34"))
	draw_arc(Vector2(27,0), 8.0, PI*0.08, PI*0.92, 18, Color("#78836d"), 2.0)

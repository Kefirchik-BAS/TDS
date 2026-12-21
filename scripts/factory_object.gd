extends StaticBody2D

const ImpactScript = preload("res://scripts/impact_effect.gd")
## Industrial prop with collision and a compact painted top-down illustration.

var kind := "crate"
var dimensions := Vector2(56, 48)
var health := 45
var max_health := 45

func _ready() -> void:
	var surface := "wood" if kind in ["crate", "pallet"] else ("glass" if kind == "glass" else "metal")
	set_meta("surface_material", surface)
	health = 1 if kind == "glass" else (60 if kind == "barrel" else (100 if kind == "machine" or kind == "tank" else 45))
	max_health = health
	collision_layer = 1
	collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions * (0.78 if kind == "barrel" else 0.88)
	collision.shape = shape
	add_child(collision)
	var occluder := LightOccluder2D.new()
	var polygon := OccluderPolygon2D.new()
	var half := dimensions * 0.5
	polygon.polygon = PackedVector2Array([Vector2(-half.x,-half.y), Vector2(half.x,-half.y), Vector2(half.x,half.y), Vector2(-half.x,half.y)])
	occluder.occluder = polygon
	add_child(occluder)
	z_index = 1
	queue_redraw()

func take_damage(amount: int) -> void:
	if amount <= 0 or health <= 0:
		return
	health = maxi(0, health - amount)
	if health == 0:
		var debris := ImpactScript.new()
		debris.glass = kind == "glass"
		debris.dust = kind != "glass"
		get_tree().current_scene.add_child(debris)
		debris.global_position = global_position
		var audio := get_tree().get_first_node_in_group("audio_manager")
		if audio != null:
			audio.call("play", "glass_break" if kind == "glass" else "wood_break" if kind in ["crate", "pallet"] else "metal_break", global_position, -3.0)
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var half := dimensions * 0.5
	draw_rect(Rect2(Vector2(-half.x+3,-half.y+5), dimensions), Color(0.01,0.015,0.012,0.38))
	match kind:
		"glass":
			draw_rect(Rect2(-half, dimensions), Color(0.36, 0.62, 0.67, 0.28))
			draw_rect(Rect2(-half + Vector2(3,3), dimensions - Vector2(6,6)), Color(0.62, 0.83, 0.84, 0.22), false, 2.0)
			draw_line(Vector2(-half.x+5,-half.y+5), Vector2(half.x-5,half.y-5), Color(0.82,0.94,0.92,0.72), 1.5)
			draw_line(Vector2(half.x-5,-half.y+5), Vector2(-half.x+5,half.y-5), Color(0.82,0.94,0.92,0.72), 1.5)
		"barrel":
			draw_circle(Vector2.ZERO, minf(half.x,half.y), Color("#27302d"))
			draw_circle(Vector2.ZERO, minf(half.x,half.y)-3, Color("#68736b"))
			draw_arc(Vector2.ZERO, minf(half.x,half.y)-4, 0, TAU, 28, Color("#a1a18b"), 2.0)
			draw_line(Vector2(-half.x+5,-3),Vector2(half.x-5,-3),Color("#343c38"),3)
			draw_line(Vector2(-half.x+5,4),Vector2(half.x-5,4),Color("#343c38"),3)
			draw_circle(Vector2(-4,-6),2,Color("#c1b18a"))
		"crate":
			draw_rect(Rect2(-half,dimensions),Color("#4c5144"))
			draw_rect(Rect2(Vector2(-half.x+4,-half.y+4),dimensions-Vector2(8,8)),Color("#73715a"))
			draw_line(Vector2(-half.x+5,-half.y+5),Vector2(half.x-5,half.y-5),Color("#353d35"),4)
			draw_line(Vector2(half.x-5,-half.y+5),Vector2(-half.x+5,half.y-5),Color("#353d35"),4)
			draw_rect(Rect2(Vector2(-half.x+5,-3),Vector2(dimensions.x-10,6)),Color("#9a895f"))
		"machine":
			draw_rect(Rect2(-half,dimensions),Color("#252e2b"))
			draw_rect(Rect2(Vector2(-half.x+5,-half.y+5),dimensions-Vector2(10,10)),Color("#58665d"))
			draw_rect(Rect2(Vector2(-half.x+12,-half.y+12),dimensions-Vector2(24,24)),Color("#313b36"))
			for i in range(3):
				draw_circle(Vector2(-half.x+17+i*11,half.y-12),3,Color("#c19a4d"))
			draw_line(Vector2(-half.x+7,-half.y+8),Vector2(half.x-7,-half.y+8),Color("#a3a18a"),2)
		"container":
			draw_rect(Rect2(-half,dimensions),Color("#354b4a"))
			draw_rect(Rect2(Vector2(-half.x+5,-half.y+5),dimensions-Vector2(10,10)),Color("#526967"))
			for i in range(1,7):
				var x := -half.x + i*dimensions.x/7.0
				draw_line(Vector2(x,-half.y+5),Vector2(x,half.y-5),Color("#263b39"),2)
			draw_line(Vector2(-half.x+6,-half.y+9),Vector2(half.x-6,-half.y+9),Color("#9a9b80"),2)
		"tank":
			draw_circle(Vector2.ZERO,minf(half.x,half.y),Color("#313b38"))
			draw_circle(Vector2.ZERO,minf(half.x,half.y)-5,Color("#68766d"))
			draw_arc(Vector2.ZERO,minf(half.x,half.y)-8,0,TAU,32,Color("#a6aa96"),2)
			draw_circle(Vector2.ZERO,9,Color("#394640"))
			draw_line(Vector2(-8,-half.y+4),Vector2(8,-half.y+4),Color("#b2a77d"),2)
		"pipe":
			draw_rect(Rect2(-half,dimensions),Color("#252e2d"))
			draw_rect(Rect2(Vector2(-half.x+3,-half.y+4),Vector2(dimensions.x-6,dimensions.y-8)),Color("#758079"))
			draw_line(Vector2(-half.x+5,-half.y+7),Vector2(half.x-5,-half.y+7),Color("#c1bba0"),2)
			draw_line(Vector2(-half.x+5,half.y-7),Vector2(half.x-5,half.y-7),Color("#303a36"),2)
		"pallet":
			draw_rect(Rect2(-half,dimensions),Color("#4b4030"))
			for i in range(4):
				var x := -half.x+8+i*(dimensions.x-16)/3.0
				draw_rect(Rect2(Vector2(x,-half.y+4),Vector2(7,dimensions.y-8)),Color("#9b8157"))
			draw_line(Vector2(-half.x+4,0),Vector2(half.x-4,0),Color("#302c24"),4)

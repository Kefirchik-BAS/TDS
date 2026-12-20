extends StaticBody2D
## Industrial prop with collision and a compact painted top-down illustration.

var kind := "crate"
var dimensions := Vector2(56, 48)

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions * (0.78 if kind == "barrel" else 0.88)
	collision.shape = shape
	add_child(collision)
	z_index = 1
	queue_redraw()

func _draw() -> void:
	var half := dimensions * 0.5
	draw_rect(Rect2(Vector2(-half.x+3,-half.y+5), dimensions), Color(0.01,0.015,0.012,0.38))
	match kind:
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
		"pallet":
			draw_rect(Rect2(-half,dimensions),Color("#4b4030"))
			for i in range(4):
				var x := -half.x+8+i*(dimensions.x-16)/3.0
				draw_rect(Rect2(Vector2(x,-half.y+4),Vector2(7,dimensions.y-8)),Color("#9b8157"))
			draw_line(Vector2(-half.x+4,0),Vector2(half.x-4,0),Color("#302c24"),4)

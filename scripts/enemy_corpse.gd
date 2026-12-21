extends Node2D
## Static enemy body drawn from a direct overhead view.
func _ready() -> void:
	z_index = 2
	z_as_relative = false
	queue_redraw()
func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 1.0))
	draw_circle(Vector2(1, 4), 17.0, Color(0.015, 0.02, 0.017, 0.38))
	draw_line(Vector2(-5, 10), Vector2(-7, 26), Color("#343d35"), 8.0)
	draw_line(Vector2(5, 10), Vector2(7, 26), Color("#343d35"), 8.0)
	draw_line(Vector2(-7, 25), Vector2(-7, 31), Color("#171d19"), 7.0)
	draw_line(Vector2(7, 25), Vector2(7, 31), Color("#171d19"), 7.0)
	draw_line(Vector2(-7, -12), Vector2(-23, 1), Color("#303a32"), 7.0)
	draw_line(Vector2(7, -12), Vector2(23, 1), Color("#303a32"), 7.0)
	draw_circle(Vector2(-23, 1), 3.5, Color("#b58c70"))
	draw_circle(Vector2(23, 1), 3.5, Color("#b58c70"))
	draw_round_rect(Rect2(-10, -18, 20, 34), 5.0, Color("#202820"))
	draw_round_rect(Rect2(-8, -16, 16, 27), 4.0, Color("#65705b"))
	draw_line(Vector2(-7, -7), Vector2(7, -7), Color("#879078"), 1.2)
	draw_circle(Vector2(0, -25), 7.0, Color("#b58c70"))
	draw_arc(Vector2(0, -25), 7.0, PI, TAU, 16, Color("#30382f"), 3.0)

extends Node2D
## Draws a restrained floor grid to make movement and distance easier to read.

func _draw() -> void:
	for x in range(-600, 601, 40):
		draw_line(Vector2(x, -340), Vector2(x, 340), Color(0.42, 0.48, 0.44, 0.12), 1.0)
	for y in range(-320, 321, 40):
		draw_line(Vector2(-620, y), Vector2(620, y), Color(0.42, 0.48, 0.44, 0.12), 1.0)

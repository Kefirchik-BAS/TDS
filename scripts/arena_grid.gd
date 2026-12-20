extends Node2D
## Subtle industrial concrete floor grid, scaled to the current map bounds.
var map_half_size := Vector2(1600, 1100)

func _draw() -> void:
	for x in range(-int(map_half_size.x), int(map_half_size.x)+1, 80):
		draw_line(Vector2(x,-map_half_size.y),Vector2(x,map_half_size.y),Color(0.58,0.63,0.57,0.055),1.0)
	for y in range(-int(map_half_size.y), int(map_half_size.y)+1, 80):
		draw_line(Vector2(-map_half_size.x,y),Vector2(map_half_size.x,y),Color(0.58,0.63,0.57,0.055),1.0)

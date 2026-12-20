extends Node2D
## Brief radial impact sparks, drawn without textures or particle assets.
var organic := false
var elapsed := 0.0
var lifetime := 0.24
var seed_value := 1

func _ready() -> void:
	z_index = 18
	seed_value = int(absf(global_position.x*13.0+global_position.y*29.0))
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= lifetime:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var fade := 1.0-elapsed/lifetime
	var color := Color(0.65,0.08,0.045,fade) if organic else Color(1.0,0.68,0.25,fade)
	for i in range(8):
		var angle := TAU*float(i)/8.0+rng.randf_range(-0.2,0.2)
		var length := rng.randf_range(7.0,17.0)*(0.5+fade)
		var start := Vector2.RIGHT.rotated(angle)*2.0
		var finish := Vector2.RIGHT.rotated(angle)*length
		draw_line(start,finish,color,2.2*fade)
	if not organic:
		draw_circle(Vector2.ZERO,3.0*fade,Color(1.0,0.9,0.56,fade))

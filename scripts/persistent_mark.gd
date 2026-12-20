extends Node2D
## Permanent combat decal. Removed only when the current level is reloaded.
enum MarkKind { BULLET, BLOOD, EXPLOSION, CASING }
var kind: MarkKind = MarkKind.BULLET
var surface_normal := Vector2.UP
var scale_factor := 1.0
var seed_value := 1

func _ready() -> void:
	z_index = 5 if kind == MarkKind.CASING else 2
	rotation = surface_normal.angle() if kind == MarkKind.BULLET or kind == MarkKind.CASING else 0.0
	queue_redraw()

func _draw() -> void:
	match kind:
		MarkKind.BULLET: _draw_bullet_mark()
		MarkKind.BLOOD: _draw_blood()
		MarkKind.EXPLOSION: _draw_explosion()
		MarkKind.CASING: _draw_casing()

func _draw_bullet_mark() -> void:
	var r := 3.4*scale_factor
	draw_circle(Vector2.ZERO,r+2.0,Color(0.12,0.11,0.09,0.8))
	draw_circle(Vector2.ZERO,r,Color(0.025,0.025,0.023,0.98))
	draw_arc(Vector2.ZERO,r+3.0,0,TAU,24,Color(0.55,0.48,0.34,0.48),1.0)

func _draw_blood() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	draw_circle(Vector2.ZERO,5.0*scale_factor,Color(0.32,0.025,0.02,0.55))
	for i in range(12):
		var angle := rng.randf_range(0,TAU)
		var dist := rng.randf_range(3,14)*scale_factor
		var radius := rng.randf_range(1.3,4.0)*scale_factor
		var p := Vector2.RIGHT.rotated(angle)*dist
		draw_set_transform(p,angle,Vector2(1,rng.randf_range(0.4,0.8)))
		draw_circle(Vector2.ZERO,radius,Color(0.43,0.035,0.025,0.76))
		draw_set_transform(Vector2.ZERO)

func _draw_explosion() -> void:
	var r := 28.0*scale_factor
	draw_circle(Vector2.ZERO,r,Color(0.035,0.03,0.025,0.5))
	draw_arc(Vector2.ZERO,r*0.68,0,TAU,40,Color(0.13,0.11,0.085,0.8),6.0*scale_factor)
	draw_arc(Vector2.ZERO,r,0.2,TAU-0.2,40,Color(0.025,0.023,0.02,0.7),2.0)
	for i in range(11):
		var a := TAU*float(i)/11.0
		draw_line(Vector2.RIGHT.rotated(a)*r*0.7,Vector2.RIGHT.rotated(a+0.07)*r*1.35,Color(0.08,0.065,0.05,0.7),2.0)

func _draw_casing() -> void:
	draw_set_transform(Vector2.ZERO,surface_normal.angle(),Vector2.ONE)
	draw_rect(Rect2(-Vector2(4,1.5),Vector2(8,3)),Color("#9b7739"))
	draw_line(Vector2(-2,-0.5),Vector2(2,-0.5),Color("#e0c47c"),0.8)
	draw_set_transform(Vector2.ZERO)

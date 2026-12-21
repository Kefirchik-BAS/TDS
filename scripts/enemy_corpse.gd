extends Node2D
## Persistent fallen enemy assembled from the actual character sprite layers.
var upper_texture: Texture2D
var feet_texture: Texture2D
const RIG_SCALE := Vector2(0.42, 0.42)
const FEET_OFFSET := Vector2(-28.0, 45.0)

func _ready() -> void:
	z_index = 8
	z_as_relative = false
	var upper := Sprite2D.new()
	upper.name = "UpperBody"
	upper.centered = true
	upper.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	upper.texture = upper_texture
	upper.scale = RIG_SCALE
	upper.z_index = 2
	add_child(upper)
	var feet := Sprite2D.new()
	feet.name = "Feet"
	feet.centered = true
	feet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	feet.texture = feet_texture
	feet.position = FEET_OFFSET * RIG_SCALE
	feet.scale = RIG_SCALE
	feet.z_index = 1
	add_child(feet)
	# Brief collapse, then retain the authentic sprite pose as a persistent corpse.
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 0.78), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(1.0, 0.84), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

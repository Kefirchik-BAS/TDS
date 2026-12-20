extends Area2D
## Projectile with directional tracer, bullet-hole decals, blood spray and impact dust.

const ImpactScript = preload("res://scripts/impact_effect.gd")
const MarkScript = preload("res://scripts/persistent_mark.gd")
var direction := Vector2.RIGHT
var speed := 900.0
var damage := 25
var lifetime := 1.15
var previous_position := Vector2.ZERO

func _ready() -> void:
    if direction.length_squared() > 0.001:
        rotation = direction.angle()
    collision_layer = 4
    collision_mask = 3
    previous_position = global_position
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 3.0
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)
    area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
    previous_position = global_position
    global_position += direction.normalized() * speed * delta
    lifetime -= delta
    if lifetime <= 0.0:
        queue_free()

func _on_body_entered(body: Node2D) -> void:
    if body.has_method("take_damage"):
        body.take_damage(damage)
        _add_mark(MarkScript.MarkKind.BLOOD, global_position, -direction, 0.9)
        _spawn_impact(global_position, true)
    else:
        _add_mark(MarkScript.MarkKind.BULLET, global_position, -direction, 1.0)
        _spawn_impact(global_position, false)
        _play_impact_sound(global_position)
    queue_free()

func _on_area_entered(area: Area2D) -> void:
    if area.has_method("take_damage"):
        area.take_damage(damage)
        _add_mark(MarkScript.MarkKind.BLOOD, global_position, -direction, 0.9)
        _spawn_impact(global_position, true)
        _play_impact_sound(global_position)
    queue_free()

func _add_mark(kind: int, at: Vector2, normal: Vector2, size: float) -> void:
    var manager := get_tree().get_first_node_in_group("persistent_effects")
    if manager != null:
        manager.add_mark(kind, at, normal, size)

func _spawn_impact(at: Vector2, organic: bool) -> void:
    var impact := ImpactScript.new()
    impact.global_position = at
    impact.organic = organic
    impact.dust = not organic
    get_tree().current_scene.add_child(impact)

func _draw() -> void:
    draw_line(Vector2(-12, 0), Vector2(2, 0), Color(1.0, 0.72, 0.25, 0.55), 2.0)
    draw_circle(Vector2.ZERO, 2.7, Color("#fff0b0"))

func _play_impact_sound(at: Vector2) -> void:
    var audio := get_tree().get_first_node_in_group("audio_manager")
    if audio != null:
        audio.play("impact", at, -7.0)

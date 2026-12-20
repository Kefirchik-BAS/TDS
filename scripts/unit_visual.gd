extends Node2D
## Overhead operative silhouette. Local -Y is the weapon/forward axis.

@export var is_enemy := false
var moving := false
var animation_time := 0.0
var hit_flash := 0.0

func _process(delta: float) -> void:
    animation_time += delta
    hit_flash = maxf(0.0, hit_flash - delta)
    var actor := get_parent()
    if actor is CharacterBody2D:
        moving = actor.velocity.length_squared() > 25.0
        var facing := Vector2.UP
        if is_enemy:
            var enemy_facing: Variant = actor.get("facing")
            if enemy_facing is Vector2:
                facing = enemy_facing
        else:
            facing = actor.get_global_mouse_position() - actor.global_position
        if facing.length_squared() > 0.01:
            # Do not rotate the CharacterBody itself. Rotate only the drawn soldier.
            rotation = facing.angle() + PI * 0.5
    queue_redraw()

func _draw() -> void:
    var phase := sin(animation_time * (13.0 if moving else 2.2))
    var leg_swing := phase * (4.2 if moving else 0.35)
    var arm_swing := -phase * (2.0 if moving else 0.15)
    var cloth := Color("#a65d50") if is_enemy else Color("#77836a")
    var vest := Color("#654c40") if is_enemy else Color("#43564a")
    var dark := Color("#202724")
    var outline := Color("#111714")
    if hit_flash > 0.0:
        cloth = Color("#f0c4b0")
        vest = Color("#d68a78")

    # Ground shadow and legs: alternating forward/back swing, not side-to-side crawling.
    _draw_ellipse(Vector2(1, 3), Vector2(12, 20), Color(0.01, 0.015, 0.012, 0.48))
    var left_foot := Vector2(-5.0, 15.0 + leg_swing)
    var right_foot := Vector2(5.0, 15.0 - leg_swing)
    _draw_limb(Vector2(-4, 5), left_foot, dark, 6.5)
    _draw_limb(Vector2(4, 5), right_foot, dark, 6.5)
    draw_line(left_foot, left_foot + Vector2(-1, 3), Color("#9b896d"), 4.0)
    draw_line(right_foot, right_foot + Vector2(1, 3), Color("#9b896d"), 4.0)

    # Torso.
    var torso := PackedVector2Array([
        Vector2(-7, -13), Vector2(-5, -16), Vector2(5, -16),
        Vector2(7, -13), Vector2(7, 6), Vector2(5, 9),
        Vector2(-5, 9), Vector2(-7, 6)
    ])
    draw_colored_polygon(torso, outline)
    var inner := PackedVector2Array([
        Vector2(-5.5, -12), Vector2(-4, -14), Vector2(4, -14),
        Vector2(5.5, -12), Vector2(5.5, 5), Vector2(4, 7),
        Vector2(-4, 7), Vector2(-5.5, 5)
    ])
    draw_colored_polygon(inner, cloth)
    draw_rect(Rect2(-5, -8, 10, 11), vest)
    draw_rect(Rect2(-4, -7, 3, 5), vest.lightened(0.13))
    draw_rect(Rect2(1, -7, 3, 5), vest.lightened(0.13))
    draw_line(Vector2(-5, 2), Vector2(5, 2), Color("#b29b6d"), 2.0)
    draw_line(Vector2(0, -13), Vector2(0, 7), Color(0.78, 0.74, 0.62, 0.25), 1.0)

    # Arms reach forward to the rifle grips. The rifle is drawn on top of the torso.
    var rear_hand := Vector2(-3.0, -17.0 + arm_swing)
    var fore_hand := Vector2(4.0, -27.0 + arm_swing * 0.35)
    _draw_limb(Vector2(-7, -9), rear_hand, cloth.darkened(0.18), 5.2)
    _draw_limb(Vector2(7, -9), fore_hand, cloth.darkened(0.18), 5.2)

    # Head is at the forward end of the body.
    draw_circle(Vector2(0, -21), 6.2, outline)
    draw_circle(Vector2(0, -21), 4.9, Color("#b99d7b"))
    draw_arc(Vector2(0, -22), 6.2, PI, TAU, 20, Color("#8f9982"), 2.4)
    draw_line(Vector2(-4, -19), Vector2(4, -19), Color("#665e4c"), 1.0)

    # Rifle: stock behind the hands, receiver in front of the chest, barrel clear of the head.
    draw_line(Vector2(0, -11), Vector2(0, -19), outline, 4.8)
    draw_rect(Rect2(-2.2, -22, 4.4, 10), Color("#303a34"))
    draw_rect(Rect2(-2.8, -31, 5.6, 9), Color("#465047"))
    draw_line(Vector2(0, -31), Vector2(0, -43), Color("#171d1a"), 2.8)
    draw_line(Vector2(-0.7, -31), Vector2(-0.7, -42), Color("#9ba18d"), 0.8)
    draw_rect(Rect2(-1.5, -25, 3.0, 4), Color("#202824"))
    draw_line(Vector2(-4, -18), Vector2(4, -18), outline, 2.0)
    draw_line(Vector2(1, -28), Vector2(6, -29), Color("#242d28"), 2.2)

    # Gloves are visibly wrapped around the weapon instead of hanging beside the torso.
    draw_circle(rear_hand, 3.0, Color("#b09a78"))
    draw_circle(fore_hand, 3.0, Color("#b09a78"))
    draw_line(rear_hand + Vector2(-1, -1), rear_hand + Vector2(2, 1), Color("#5c604f"), 1.0)
    draw_line(fore_hand + Vector2(-1, -1), fore_hand + Vector2(2, 1), Color("#5c604f"), 1.0)

func _draw_limb(from: Vector2, to: Vector2, color: Color, width: float) -> void:
    draw_line(from + Vector2(1, 1), to + Vector2(1, 1), Color(0.02, 0.02, 0.02, 0.42), width + 1.5)
    draw_line(from, to, color, width)
    draw_circle(to, width * 0.48, color)

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(28):
        var angle := TAU * float(i) / 28.0
        points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
    draw_colored_polygon(points, color)

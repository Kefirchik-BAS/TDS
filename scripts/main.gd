extends Node2D
## Creates the test arena, player, enemies and debug HUD.

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const HudScript = preload("res://ui/hud.gd")

var player: CharacterBody2D
var hud: CanvasLayer
var elapsed_time := 0.0
var kill_count := 0

func _ready() -> void:
	_build_arena()
	var persistent_effects := Node2D.new()
	persistent_effects.name = "PersistentEffects"
	persistent_effects.set_script(load("res://scripts/persistent_effects.gd"))
	add_child(persistent_effects)
	_spawn_player()
	_spawn_initial_enemies()
	hud = HudScript.new()
	hud.name = "HUD"
	add_child(hud)
	hud.setup(self, player)

func _process(delta: float) -> void:
	elapsed_time += delta

## Builds a bounded training arena and solid cover objects.
func _build_arena() -> void:
	var arena := Node2D.new()
	arena.name = "Arena"
	add_child(arena)
	var background := ColorRect.new()
	background.color = Color("#252d2b")
	background.position = Vector2(-640, -360)
	background.size = Vector2(1280, 720)
	arena.add_child(background)

	# Subtle floor grid for spatial orientation.
	var grid := Node2D.new()
	grid.set_script(load("res://scripts/arena_grid.gd"))
	arena.add_child(grid)

	_add_wall(Vector2(0, -350), Vector2(1280, 20))
	_add_wall(Vector2(0, 350), Vector2(1280, 20))
	_add_wall(Vector2(-630, 0), Vector2(20, 700))
	_add_wall(Vector2(630, 0), Vector2(20, 700))
	_add_wall(Vector2(-210, -95), Vector2(150, 34))
	_add_wall(Vector2(120, -150), Vector2(42, 150))
	_add_wall(Vector2(280, 125), Vector2(180, 38))
	_add_wall(Vector2(-330, 185), Vector2(44, 125))

## Creates a static body with a matching collision shape.
func _add_wall(at: Vector2, dimensions: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.position = at
	wall.collision_layer = 1
	wall.collision_mask = 0
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	shape_node.shape = shape
	wall.add_child(shape_node)
	var visual := Polygon2D.new()
	var half := dimensions * 0.5
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)])
	shadow.position = Vector2(5, 7)
	shadow.color = Color(0.015, 0.02, 0.018, 0.42)
	wall.add_child(shadow)
	visual.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	visual.color = Color("#58615b")
	wall.add_child(visual)
	var inset := Polygon2D.new()
	inset.polygon = PackedVector2Array([Vector2(-half.x + 5, -half.y + 5), Vector2(half.x - 5, -half.y + 5), Vector2(half.x - 5, half.y - 5), Vector2(-half.x + 5, half.y - 5)])
	inset.color = Color("#657066")
	wall.add_child(inset)
	var highlight := Line2D.new()
	highlight.points = PackedVector2Array([Vector2(-half.x + 4, -half.y + 3), Vector2(half.x - 4, -half.y + 3)])
	highlight.width = 2.0
	highlight.default_color = Color("#a2a795", 0.65)
	wall.add_child(highlight)
	var edge := Line2D.new()
	edge.points = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y),
		Vector2(-half.x, -half.y)
	])
	edge.width = 3.0
	edge.default_color = Color("#899087")
	wall.add_child(edge)
	add_child(wall)

## Instantiates the controllable character and a camera clamped to arena bounds.
func _spawn_player() -> void:
	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector2(0, 210)
	var camera := Camera2D.new()
	camera.name = "PlayerCamera"
	camera.enabled = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.limit_left = -640
	camera.limit_right = 640
	camera.limit_top = -360
	camera.limit_bottom = 360
	player.add_child(camera)
	player.died.connect(_on_player_died)
	add_child(player)

## Places a small group of training targets.
func _spawn_initial_enemies() -> void:
	for point in [Vector2(-390, -190), Vector2(360, -190), Vector2(390, 235)]:
		spawn_enemy(point)

## Public spawn method used by the debug menu.
func spawn_enemy(at: Vector2) -> void:
	var enemy := EnemyScript.new()
	enemy.position = at
	enemy.target = player
	enemy.defeated.connect(_on_enemy_defeated)
	add_child(enemy)

func _on_enemy_defeated() -> void:
	kill_count += 1

func _on_player_died() -> void:
	if is_instance_valid(hud):
		hud.show_game_over()

## Restarts the training session without changing project files.
func reset_session() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

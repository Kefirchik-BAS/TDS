extends Node2D
## Industrial training compound with fixed guard posts and patrol routes.

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const HudScript = preload("res://ui/hud.gd")

const MAP_HALF := Vector2(1600, 1100)
var player: CharacterBody2D
var hud: CanvasLayer
var elapsed_time := 0.0
var kill_count := 0
var audio_manager: Node
var arena_builder: ArenaBuilder

func get_surface_material_at(at: Vector2) -> String:
	for zone in _surface_regions:
		var region: Rect2 = zone["rect"]
		if region.has_point(at):
			return str(zone["material"])
	return "concrete"

func _ready() -> void:
	var lighting := CanvasModulate.new()
	lighting.color = Color(0.78, 0.82, 0.86, 1.0)
	lighting.name = "AmbientLighting"
	add_child(lighting)
	arena_builder = ArenaBuilder.new()
	arena_builder.name = "Arena"
	add_child(arena_builder)
	arena_builder.build()
	audio_manager = Node.new()
	audio_manager.name = "AudioManager"
	audio_manager.set_script(load("res://scripts/audio_manager.gd"))
	audio_manager.add_to_group("audio_manager")
	add_child(audio_manager)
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
	if audio_manager != null:
		var combat_active := false
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and bool(enemy.get("alerted")):
				combat_active = true
				break
		audio_manager.call("set_combat_ambience", combat_active)

func get_surface_material_at(at: Vector2) -> String:
	if is_instance_valid(arena_builder):
		return arena_builder.get_surface_material_at(at)
	return "concrete"

func _spawn_player() -> void:
	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector2(0, 0)
	var camera := Camera2D.new()
	camera.name = "PlayerCamera"
	camera.enabled = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.limit_left = int(-MAP_HALF.x)
	camera.limit_right = int(MAP_HALF.x)
	camera.limit_top = int(-MAP_HALF.y)
	camera.limit_bottom = int(MAP_HALF.y)
	camera.limit_smoothed = true
	player.add_child(camera)
	player.died.connect(_on_player_died)
	add_child(player)

func _spawn_initial_enemies() -> void:
	_spawn_guard(Vector2(-1200, -500), [Vector2(-1250,-500),Vector2(-1050,-500),Vector2(-1050,-390),Vector2(-1250,-390)])
	_spawn_guard(Vector2(-700, -650), [Vector2(-700,-700),Vector2(-500,-700),Vector2(-500,-450),Vector2(-700,-450)])
	_spawn_guard(Vector2(650, -700), [Vector2(550,-700),Vector2(1000,-700),Vector2(1000,-540),Vector2(550,-540)])
	_spawn_guard(Vector2(1250, -300), [Vector2(1280,-350),Vector2(1280,-150),Vector2(900,-150),Vector2(900,-350)])
	_spawn_guard(Vector2(1200, 520), [Vector2(1250,250),Vector2(1350,500),Vector2(1150,600),Vector2(900,500)])
	_spawn_guard(Vector2(-1200, 650), [Vector2(-1350,500),Vector2(-1000,500),Vector2(-1000,850),Vector2(-1350,850)])
	_spawn_guard(Vector2(250, 750), [Vector2(100,700),Vector2(450,700),Vector2(450,900),Vector2(100,900)])
	_spawn_guard(Vector2(0, -1000), [Vector2(-250,-980),Vector2(250,-980),Vector2(250,-900),Vector2(-250,-900)])

func _spawn_guard(at: Vector2, route: Array) -> void:
	var enemy := EnemyScript.new()
	enemy.position = at
	enemy.target = player
	enemy.patrol_points.assign(route)
	enemy.defeated.connect(_on_enemy_defeated)
	add_child(enemy)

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

func reset_session() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

## F7 playback check, deliberately independent of gameplay position.
func play_audio_test() -> void:
	if is_instance_valid(audio_manager):
		audio_manager.play("gunshot", Vector2.ZERO, 0.0)

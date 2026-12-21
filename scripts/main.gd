extends Node2D
## Industrial training compound with fixed guard posts and patrol routes.

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const HudScript = preload("res://ui/hud.gd")
const FactoryObjectScript = preload("res://scripts/factory_object.gd")

const MAP_HALF := Vector2(1600, 1100)
var player: CharacterBody2D
var hud: CanvasLayer
var elapsed_time := 0.0
var kill_count := 0
var _solid_rects: Array[Rect2] = []
var _prop_rects: Array[Rect2] = []
var audio_manager: Node
var _surface_regions: Array[Dictionary] = [
	{"rect": Rect2(470.0, -810.0, 760.0, 320.0), "material": "metal"},
	{"rect": Rect2(-1540.0, 250.0, 450.0, 700.0), "material": "gravel"},
	{"rect": Rect2(-1540.0, -250.0, 450.0, 450.0), "material": "grass"}
]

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
	_build_arena()
	_add_industrial_lights()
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

func _build_arena() -> void:
	var arena := Node2D.new()
	arena.name = "IndustrialPlant"
	add_child(arena)
	var floor := ColorRect.new()
	floor.color = Color("#303a36")
	floor.position = -MAP_HALF
	floor.size = MAP_HALF * 2.0
	arena.add_child(floor)
	var grid := Node2D.new()
	grid.set_script(load("res://scripts/arena_grid.gd"))
	grid.set("map_half_size", MAP_HALF)
	arena.add_child(grid)
	_add_floor_details(arena)

	# Outer perimeter and industrial compound boundaries.
	_add_wall(Vector2(0, -1080), Vector2(3200, 40))
	_add_wall(Vector2(0, 1080), Vector2(3200, 40))
	_add_wall(Vector2(-1580, 0), Vector2(40, 2160))
	_add_wall(Vector2(1580, 0), Vector2(40, 2160))

	# Main production hall — deliberately leave a wide loading entrance.
	_add_building(Vector2(-900, -570), Vector2(900, 500), "ASSEMBLY HALL")
	_add_wall(Vector2(-900, -320), Vector2(900, 28))
	_add_wall(Vector2(-1350, -570), Vector2(28, 500))
	_add_wall(Vector2(-450, -570), Vector2(28, 500))
	_add_wall(Vector2(-1190, -820), Vector2(320, 28))
	_add_wall(Vector2(-610, -820), Vector2(320, 28))
	_add_wall(Vector2(-1160, -320), Vector2(380, 28))
	_add_wall(Vector2(-640, -320), Vector2(380, 28))

	# Workshop and warehouse in the east.
	_add_building(Vector2(850, -650), Vector2(780, 360), "MAINTENANCE")
	_add_wall(Vector2(850, -830), Vector2(780, 24))
	_add_wall(Vector2(560, -470), Vector2(300, 24))
	_add_wall(Vector2(1140, -470), Vector2(300, 24))
	_add_wall(Vector2(460, -650), Vector2(24, 360))
	_add_wall(Vector2(1240, -650), Vector2(24, 360))
	_add_building(Vector2(1050, 380), Vector2(760, 500), "WAREHOUSE")
	_add_wall(Vector2(1050, 130), Vector2(760, 24))
	_add_wall(Vector2(800, 630), Vector2(260, 24))
	_add_wall(Vector2(1300, 630), Vector2(260, 24))
	_add_wall(Vector2(670, 380), Vector2(24, 500))
	_add_wall(Vector2(1430, 380), Vector2(24, 500))

	# Internal partitions, corridors and machinery bays.
	for data in [
		[Vector2(-250, -650), Vector2(28, 360)],
		[Vector2(-80, -450), Vector2(330, 26)],
		[Vector2(-80, -180), Vector2(330, 26)],
		[Vector2(300, -650), Vector2(28, 360)],
		[Vector2(-1100, 120), Vector2(520, 28)],
		[Vector2(-1350, 420), Vector2(28, 600)],
		[Vector2(-800, 720), Vector2(28, 500)],
		[Vector2(0, 820), Vector2(700, 28)],
		[Vector2(320, 400), Vector2(28, 480)],
		[Vector2(450, 80), Vector2(420, 28)]
	]:
		_add_wall(data[0], data[1])

	# Industrial props: barrels, pallets, crates, cable drums and machinery.
	for p in [Vector2(-1450,-100), Vector2(-1420,-50), Vector2(-1380,-100), Vector2(-1180,-700), Vector2(-1120,-700), Vector2(-1060,-700), Vector2(520,-720), Vector2(580,-720), Vector2(640,-720), Vector2(1380,-700), Vector2(1450,-650), Vector2(1350,780), Vector2(1420,780), Vector2(-600,900), Vector2(-540,900), Vector2(80,950), Vector2(150,950)]:
		_add_object(p, "barrel", Vector2(25, 25))
	for p in [Vector2(-550,-500), Vector2(-450,-500), Vector2(-350,-500), Vector2(650,-250), Vector2(760,-250), Vector2(870,-250), Vector2(900,300), Vector2(1010,300), Vector2(1120,300), Vector2(-1200,350), Vector2(-1080,350), Vector2(-960,350), Vector2(-250,500), Vector2(-130,500), Vector2(-10,500), Vector2(500,950), Vector2(620,950)]:
		_add_object(p, "crate", Vector2(58, 52))
	for p in [Vector2(400,650), Vector2(520,650), Vector2(-520,200), Vector2(-400,200), Vector2(250,250), Vector2(250,350)]:
		_add_object(p, "machine", Vector2(100, 70))
	for p in [Vector2(700,-50), Vector2(820,-50), Vector2(940,-50), Vector2(-1450,800), Vector2(-1330,800), Vector2(-1210,800)]:
		_add_object(p, "pallet", Vector2(86, 46))
	for p in [Vector2(-150, -950), Vector2(50, -950), Vector2(250, -950), Vector2(-150, 1000), Vector2(50, 1000)]:
		_add_object(p, "container", Vector2(170, 72))
	for p in [Vector2(1450, -100), Vector2(1480, 0), Vector2(1450, 100), Vector2(-700, 980)]:
		_add_object(p, "tank", Vector2(72, 72))
	for p in [Vector2(500, 800), Vector2(650, 800), Vector2(800, 800), Vector2(-300, -100)]:
		_add_object(p, "pipe", Vector2(120, 24))
	# Breakable panes and interior glass partitions.
	for p in [Vector2(-300, -500), Vector2(360, -300), Vector2(520, 250), Vector2(-650, 250), Vector2(250, 560)]:
		_add_object(p, "glass", Vector2(64, 12))

	_add_zone_label(Vector2(-900, -570), "A-01  /  PRODUCTION")
	_add_zone_label(Vector2(850, -650), "B-02  /  MAINTENANCE")
	_add_zone_label(Vector2(1050, 380), "C-03  /  STORAGE")
	_add_zone_label(Vector2(0, 0), "LOADING YARD")

func _add_floor_details(parent: Node2D) -> void:
	for x in range(-1400, 1401, 280):
		var stripe := Line2D.new()
		stripe.points = PackedVector2Array([Vector2(x, -1030), Vector2(x, 1030)])
		stripe.width = 1.0
		stripe.default_color = Color(0.72, 0.76, 0.67, 0.045)
		parent.add_child(stripe)
	for y in range(-900, 901, 300):
		var stripe := Line2D.new()
		stripe.points = PackedVector2Array([Vector2(-1540, y), Vector2(1540, y)])
		stripe.width = 1.0
		stripe.default_color = Color(0.72, 0.76, 0.67, 0.045)
		parent.add_child(stripe)
	# Painted safety lanes and worn loading-bay markings.
	for center in [Vector2(-50, 0), Vector2(500, 300), Vector2(-500, 700)]:
		for i in range(7):
			var dash := Line2D.new()
			dash.points = PackedVector2Array([center + Vector2(-80 + i * 25, -5), center + Vector2(-68 + i * 25, -5)])
			dash.width = 5.0
			dash.default_color = Color("#c39b4e", 0.45)
			parent.add_child(dash)

func _add_building(center: Vector2, dimensions: Vector2, label: String) -> void:
	var slab := Polygon2D.new()
	var half := dimensions * 0.5
	slab.polygon = PackedVector2Array([center + Vector2(-half.x,-half.y), center + Vector2(half.x,-half.y), center + Vector2(half.x,half.y), center + Vector2(-half.x,half.y)])
	slab.color = Color("#39423d")
	add_child(slab)
	var outline := Line2D.new()
	outline.points = PackedVector2Array([center + Vector2(-half.x,-half.y), center + Vector2(half.x,-half.y), center + Vector2(half.x,half.y), center + Vector2(-half.x,half.y), center + Vector2(-half.x,-half.y)])
	outline.width = 5.0
	outline.default_color = Color("#899084")
	add_child(outline)
	var roof := Polygon2D.new()
	roof.polygon = PackedVector2Array([Vector2(-half.x+12,-half.y+12), Vector2(half.x-12,-half.y+12), Vector2(half.x-12,half.y-12), Vector2(-half.x+12,half.y-12)])
	roof.position = center
	roof.color = Color(0.18,0.22,0.20,0.55)
	add_child(roof)
	_add_zone_label(center, label)

func _add_zone_label(at: Vector2, label_text: String) -> void:
	var label := Label.new()
	label.text = label_text
	label.position = at + Vector2(-110, -18)
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(0.82, 0.78, 0.62, 0.52))
	label.z_index = -1
	add_child(label)

func _add_wall(at: Vector2, dimensions: Vector2) -> void:
	_solid_rects.append(Rect2(at - dimensions * 0.5, dimensions))
	var wall := StaticBody2D.new()
	wall.position = at
	wall.collision_layer = 1
	wall.collision_mask = 0
	wall.set_meta("surface_material", "concrete")
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	shape_node.shape = shape
	wall.add_child(shape_node)
	var half := dimensions * 0.5
	# Flat, edge-to-edge wall faces: adjoining segments share one continuous color,
	# so their corners do not show doubled outlines, inset gaps, or stacked shadows.
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([Vector2(-half.x,-half.y),Vector2(half.x,-half.y),Vector2(half.x,half.y),Vector2(-half.x,half.y)])
	body.color = Color("#657067")
	wall.add_child(body)
	var occluder := LightOccluder2D.new()
	var polygon := OccluderPolygon2D.new()
	polygon.polygon = PackedVector2Array([Vector2(-half.x,-half.y), Vector2(half.x,-half.y), Vector2(half.x,half.y), Vector2(-half.x,half.y)])
	occluder.occluder = polygon
	wall.add_child(occluder)
	add_child(wall)

func _add_industrial_lights() -> void:
	for at in [Vector2(-900,-570), Vector2(-300,-600), Vector2(850,-650), Vector2(1050,380), Vector2(0,0), Vector2(-900,650), Vector2(600,700)]:
		var light := PointLight2D.new()
		light.position = at
		light.energy = 0.72
		light.texture_scale = 2.8
		light.shadow_enabled = true
		light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
		var gradient := Gradient.new()
		gradient.set_color(0, Color(1.0, 0.88, 0.68, 0.72))
		gradient.add_point(0.35, Color(1.0, 0.76, 0.48, 0.26))
		gradient.set_color(1, Color(1.0, 0.65, 0.35, 0.0))
		var texture := GradientTexture2D.new()
		texture.width = 128
		texture.height = 128
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		texture.gradient = gradient
		light.texture = texture
		add_child(light)

func _add_object(at: Vector2, kind: String, dimensions: Vector2) -> void:
	# Reject intersecting placements so props never stack or clip into solid walls.
	var candidate := Rect2(at - dimensions * 0.5, dimensions).grow(5.0)
	for solid in _solid_rects:
		if solid.intersects(candidate):
			return
	for placed in _prop_rects:
		if placed.intersects(candidate):
			return
	_prop_rects.append(candidate)
	var prop := FactoryObjectScript.new()
	prop.position = at
	prop.kind = kind
	prop.dimensions = dimensions
	add_child(prop)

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

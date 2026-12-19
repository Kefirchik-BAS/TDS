extends CanvasLayer
## Displays performance and player state, plus a small F1 testing panel.

var game: Node
var player: CharacterBody2D
var status_label: Label
var cheat_panel: PanelContainer
var cheat_label: Label
var fps_samples: Array[float] = []

func setup(game_node: Node, player_node: CharacterBody2D) -> void:
	game = game_node
	player = player_node
	_build_ui()

func _process(delta: float) -> void:
	if not is_instance_valid(player) or status_label == null:
		return
	var fps := Engine.get_frames_per_second()
	var frame_ms := delta * 1000.0
	fps_samples.append(frame_ms)
	if fps_samples.size() > 30:
		fps_samples.pop_front()
	var average_ms := 0.0
	for sample in fps_samples:
		average_ms += sample
	average_ms /= maxf(1.0, float(fps_samples.size()))
	var elapsed: float = game.elapsed_time if is_instance_valid(game) else 0.0
	status_label.text = "FPS %d  |  Frame %.2f ms (avg %.2f)  |  HP %d  |  Ammo %d/%d  |  %02d:%02d" % [
		fps, frame_ms, average_ms, player.health, player.ammo, player.reserve_ammo,
		int(elapsed) / 60, int(elapsed) % 60
	]
	if cheat_label:
		cheat_label.text = "F1 — DEBUG MENU\nF2 — Heal\nF3 — Infinite ammo: %s\nF4 — Spawn target" % ("ON" if player.infinite_ammo else "OFF")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F1:
				cheat_panel.visible = not cheat_panel.visible
				get_viewport().set_input_as_handled()
			KEY_F2:
				player.heal()
			KEY_F3:
				player.infinite_ammo = not player.infinite_ammo
			KEY_F4:
				game.spawn_enemy(Vector2(randf_range(-480, 480), randf_range(-260, 260)))

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	status_label = Label.new()
	status_label.position = Vector2(16, 14)
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color("#e6e5d8"))
	status_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	status_label.add_theme_constant_override("shadow_offset_x", 1)
	status_label.add_theme_constant_override("shadow_offset_y", 1)
	root.add_child(status_label)

	cheat_panel = PanelContainer.new()
	cheat_panel.position = Vector2(16, 48)
	cheat_panel.custom_minimum_size = Vector2(245, 120)
	cheat_panel.visible = false
	root.add_child(cheat_panel)
	cheat_label = Label.new()
	cheat_label.text = "F1 — DEBUG MENU"
	cheat_label.add_theme_font_size_override("font_size", 14)
	cheat_label.add_theme_color_override("font_color", Color("#e6e5d8"))
	cheat_panel.add_child(cheat_label)

	var hint := Label.new()
	hint.text = "WASD — move   |   Mouse — aim\nLMB — fire   |   R — reload"
	hint.position = Vector2(16, 680)
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color("#d0d2c8"))
	root.add_child(hint)

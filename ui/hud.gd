extends CanvasLayer
## Displays performance and player state, plus pause and testing controls.

var game: Node
var player: CharacterBody2D
var status_label: Label
var cheat_panel: PanelContainer
var cheat_label: Label
var pause_panel: PanelContainer
var game_over_panel: PanelContainer
var fps_samples: Array[float] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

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
	var ammo_text := "MELEE" if player.current_weapon_id == "knife" else "%d/%d" % [player.ammo, player.reserve_ammo]
	status_label.text = "BUILD TDS  |  FPS %d  |  Frame %.2f ms (avg %.2f)  |  HP %d  |  %s  |  %s  |  Kills %d  |  %02d:%02d" % [
		fps, frame_ms, average_ms, player.health, player.weapon_profile.display_name, ammo_text,
		game.kill_count, int(elapsed) / 60, int(elapsed) % 60
	]
	if cheat_label:
		cheat_label.text = "F1 — DEBUG MENU\nF2 — Heal\nF3 — Infinite ammo: %s\nF4 — Spawn target\nF5 — Restart\nF6 — Test explosion\nF7 — Test sound\nF11 — Fullscreen" % ("ON" if player.infinite_ammo else "OFF")

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_ESCAPE:
			if is_instance_valid(player) and not player.is_dead:
				_toggle_pause()
			get_viewport().set_input_as_handled()
		KEY_F1:
			cheat_panel.visible = not cheat_panel.visible
			get_viewport().set_input_as_handled()
		KEY_F2:
			player.heal()
		KEY_F3:
			player.infinite_ammo = not player.infinite_ammo
		KEY_F4:
			game.spawn_enemy(Vector2(randf_range(-480, 480), randf_range(-260, 260)))
		KEY_F5:
			_restart_game()
		KEY_F11:
			_toggle_fullscreen()
		KEY_F6:
			var effects := get_tree().get_first_node_in_group("persistent_effects")
			if effects != null:
				var camera := get_viewport().get_camera_2d()
				if camera != null:
					effects.create_explosion(camera.get_global_mouse_position(), 150.0, 100)
		KEY_F7:
			if is_instance_valid(game) and game.has_method("play_audio_test"):
				game.play_audio_test()

func _toggle_fullscreen() -> void:
	var window := get_window()
	window.mode = Window.MODE_WINDOWED if window.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

func _toggle_pause() -> void:
	var should_pause := not get_tree().paused
	get_tree().paused = should_pause
	pause_panel.visible = should_pause

func _resume_game() -> void:
	get_tree().paused = false
	pause_panel.visible = false

func _restart_game() -> void:
	get_tree().paused = false
	if is_instance_valid(game):
		game.reset_session()

func show_game_over() -> void:
	get_tree().paused = true
	game_over_panel.visible = true

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	status_label = Label.new()
	status_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	status_label.offset_left = 18
	status_label.offset_top = 14
	status_label.offset_right = -18
	status_label.offset_bottom = 38
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color("#e6e5d8"))
	status_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	status_label.add_theme_constant_override("shadow_offset_x", 1)
	status_label.add_theme_constant_override("shadow_offset_y", 1)
	root.add_child(status_label)

	cheat_panel = PanelContainer.new()
	cheat_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	cheat_panel.offset_left = 18
	cheat_panel.offset_top = 48
	cheat_panel.custom_minimum_size = Vector2(245, 145)
	cheat_panel.visible = false
	root.add_child(cheat_panel)
	cheat_label = Label.new()
	cheat_label.text = "F1 — DEBUG MENU"
	cheat_label.add_theme_font_size_override("font_size", 14)
	cheat_label.add_theme_color_override("font_color", Color("#e6e5d8"))
	cheat_panel.add_child(cheat_label)

	var hint := Label.new()
	hint.text = "WASD — move   |   Shift — run   |   Mouse — aim\nLMB — fire/attack   |   1 Rifle  2 Pistol  3 Knife  |  Wheel — switch\nR — reload   |   Esc — pause   |   F11 — fullscreen"
	hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint.offset_left = 18
	hint.offset_top = -43
	hint.offset_bottom = -12
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color("#d0d2c8"))
	root.add_child(hint)

	pause_panel = _make_overlay_panel("PAUSED", "Session paused", true)
	root.add_child(pause_panel)
	pause_panel.visible = false
	game_over_panel = _make_overlay_panel("MISSION FAILED", "You were eliminated", false)
	root.add_child(game_over_panel)
	game_over_panel.visible = false

func _make_overlay_panel(title_text: String, subtitle_text: String, can_resume: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-170, -105)
	panel.custom_minimum_size = Vector2(340, 210)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	column.add_child(title)
	var subtitle := Label.new()
	subtitle.text = subtitle_text
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)
	if can_resume:
		var resume_button := Button.new()
		resume_button.text = "Resume"
		resume_button.pressed.connect(_resume_game)
		column.add_child(resume_button)
	var restart_button := Button.new()
	restart_button.text = "Restart (F5)"
	restart_button.pressed.connect(_restart_game)
	column.add_child(restart_button)
	return panel

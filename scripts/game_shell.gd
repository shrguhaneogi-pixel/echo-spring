extends Node

const Campaign = preload("res://scripts/campaign.gd")
const CampaignScene = preload("res://scenes/campaign.tscn")
const Facility = preload("res://scripts/facility_visuals.gd")
const STEEL = preload("res://assets/kenney/industrial/tile_0085.png")
const DOOR = preload("res://assets/kenney/industrial/tile_0028.png")
const PISTON = preload("res://assets/kenney/industrial/tile_0078.png")
const VISOR = preload("res://assets/kenney/pixel-platformer/tile_0002.png")
const INK := Color("#f1f5f4")
const MUTED_INK := Color("#a7b7c7")
const VOID := Color("#10141c")
const PANEL := Color("#18222e")
const EDGE := Color("#415568")
const LIME := Color("#c9fa62")
const AMBER := Color("#ffc857")

enum Screen {TITLE, HELP, SETTINGS, CREDITS, PLAY, PAUSE, COMPLETE}

var screen := Screen.TITLE
var campaign: Campaign
var master_volume := 0.8
var music_volume := 0.35
var sfx_volume := 0.75
var muted := false
var reduced_motion := false
var _motion_default := false
var _settings_return := Screen.TITLE
var _view: Control
var _column: VBoxContainer
var _first_control: Control
var _theme: Theme

@onready var audio: Node = $Audio
@onready var menu: CanvasLayer = $Menu


func _ready() -> void:
	_motion_default = Facility.reduced_motion()
	_theme = _make_theme()
	restore_defaults()
	show_screen(Screen.TITLE)


func _exit_tree() -> void:
	get_tree().paused = false
	get_tree().root.remove_meta(&"echo_reduce_motion")


func restore_defaults() -> void:
	master_volume = 0.8
	music_volume = 0.35
	sfx_volume = 0.75
	muted = false
	set_reduced_motion(_motion_default)
	apply_mix()


func set_reduced_motion(enabled: bool) -> void:
	reduced_motion = enabled
	get_tree().root.set_meta(&"echo_reduce_motion", enabled)


func apply_mix() -> void:
	audio.apply_mix(master_volume, music_volume, sfx_volume, muted)


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if screen == Screen.COMPLETE and key.is_action_pressed(&"restart"):
		get_viewport().set_input_as_handled()
		restart_room()
		return
	if key.keycode != KEY_ESCAPE:
		return
	get_viewport().set_input_as_handled()
	match screen:
		Screen.PLAY:
			show_screen(Screen.PAUSE)
		Screen.PAUSE:
			resume_game()
		Screen.SETTINGS:
			show_screen(_settings_return)
		Screen.HELP, Screen.CREDITS:
			show_screen(Screen.TITLE)


func start_game() -> void:
	_drop_campaign()
	campaign = CampaignScene.instantiate() as Campaign
	campaign.process_mode = Node.PROCESS_MODE_PAUSABLE
	campaign.cue_requested.connect(audio.play_cue)
	campaign.campaign_finished.connect(_queue_completion)
	add_child(campaign)
	audio.start_music()
	resume_game()


func resume_game() -> void:
	for action in [&"move_left", &"move_right", &"jump", &"restart"]:
		Input.action_release(action)
	show_screen(Screen.PLAY)


func restart_room() -> void:
	campaign.room.restart()
	resume_game()


func return_to_title() -> void:
	_drop_campaign()
	audio.end_session()
	show_screen(Screen.TITLE)


func _drop_campaign() -> void:
	if campaign != null:
		remove_child(campaign)
		campaign.queue_free()
		campaign = null


func _queue_completion(_deaths: int) -> void:
	_show_completion.call_deferred()


func _show_completion() -> void:
	if is_instance_valid(campaign) and campaign.completed:
		campaign.overlay.hide()
		show_screen(Screen.COMPLETE)


func show_screen(next: Screen) -> void:
	screen = next
	get_tree().paused = campaign != null and screen != Screen.PLAY
	if _view != null:
		menu.remove_child(_view)
		_view.queue_free()
		_view = null
	if screen == Screen.PLAY:
		return

	_view = Control.new()
	menu.add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.theme = _theme
	_first_control = null
	var shade := ColorRect.new()
	shade.color = VOID if campaign == null else Color(0.04, 0.06, 0.08, 0.85)
	_view.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if screen == Screen.TITLE:
		_build_title()
	else:
		_build_panel()
	if _first_control != null:
		_first_control.grab_focus()


func _build_title() -> void:
	_column = VBoxContainer.new()
	_column.position = Vector2(96, 116)
	_column.custom_minimum_size.x = 435
	_column.add_theme_constant_override("separation", 12)
	_view.add_child(_column)
	_label("ECHOSPRING", 64, LIME)
	_label("A puzzle-platformer in three chambers", 20, MUTED_INK)
	_button("Start Game", start_game, true)
	_button("How to Play", show_screen.bind(Screen.HELP))
	_button("Settings", _open_settings)
	_button("Credits", show_screen.bind(Screen.CREDITS))
	_title_tile(STEEL, Rect2(646, 449, 294, 36), true)
	_title_tile(STEEL, Rect2(843, 297, 211, 36), true)
	_title_tile(VISOR, Rect2(690, 377, 72, 72))
	_title_tile(PISTON, Rect2(839, 413, 36, 36))
	_title_tile(DOOR, Rect2(940, 225, 72, 72))


func _title_tile(texture: Texture2D, bounds: Rect2, repeat := false) -> void:
	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture = texture
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.stretch_mode = TextureRect.STRETCH_TILE if repeat else TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = bounds.position
	art.size = bounds.size
	_view.add_child(art)


func _build_panel() -> void:
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 620
	center.add_child(panel)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 10)
	panel.add_child(_column)
	match screen:
		Screen.HELP:
			_label("How to Play", 34, LIME)
			_label("A/D or arrows to move. Space, W or Up to jump.\n\n"
				+ "Marked ground records your last eligible position.\n"
				+ "Fall to leave a spring there. Land on it to launch higher.\n"
				+ "Up to three echoes survive falls. A fourth replaces the oldest.\n\n"
				+ "R resets the room and clears its echoes.\n"
				+ "Enter continues after a goal. Esc pauses or resumes.", 19, INK)
			_button("Back", show_screen.bind(Screen.TITLE))
		Screen.SETTINGS:
			_label("Settings", 34, LIME)
			_slider("Master volume", master_volume, &"master_volume")
			_slider("Music volume", music_volume, &"music_volume")
			_slider("Sound effects", sfx_volume, &"sfx_volume")
			_toggle("Mute all audio", muted, _set_muted)
			_toggle("Reduce motion", reduced_motion, set_reduced_motion)
			_button("Restore Defaults", _reset_settings_panel)
			_button("Back", show_screen.bind(_settings_return))
		Screen.CREDITS:
			_label("Credits", 34, LIME)
			_label("Original platformer starter · Creata Academy (MIT)\n"
				+ "Visuals and sound effects · Kenney (CC0)\n"
				+ "Project Utopia · congusbongus (CC0)\n\n"
				+ "Built with Godot Engine (MIT).\n"
				+ "Source credits include the full attribution records.", 19, INK)
			var notices := LinkButton.new()
			notices.text = "Godot engine and third-party notices"
			notices.uri = "https://godotengine.org/license/"
			_column.add_child(notices)
			_button("Back", show_screen.bind(Screen.TITLE))
		Screen.PAUSE:
			_label("Paused", 34, LIME)
			_button("Resume", resume_game, true)
			_button("Restart Room", restart_room)
			_button("Settings", _open_settings)
			_button("Return to Title", return_to_title)
		Screen.COMPLETE:
			_label("Campaign complete", 42, AMBER)
			_label("All 3 chambers cleared", 24, LIME)
			_label("%d total deaths\nR replays the final room" %
				campaign.total_deaths, 21, INK)
			_button("Play Again", start_game, true)
			_button("Return to Title", return_to_title)


func _label(caption: String, size: int, ink: Color) -> void:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", ink)
	_column.add_child(label)


func _button(caption: String, action: Callable, primary := false) -> void:
	var button := Button.new()
	button.text = caption
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 45.0
	if primary:
		button.add_theme_stylebox_override("normal", _box(LIME, LIME))
		button.add_theme_stylebox_override("hover", _box(LIME.lightened(0.2), LIME))
		button.add_theme_stylebox_override("pressed", _box(LIME.darkened(0.1), LIME))
		for color in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color"]:
			button.add_theme_color_override(color, VOID)
	button.pressed.connect(func() -> void:
		audio.play_cue(&"menu")
		action.call()
	)
	_column.add_child(button)
	_record_focus(button)


func _slider(caption: String, level: float, field: StringName) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_column.add_child(row)
	var label := Label.new()
	label.custom_minimum_size.x = 155.0
	label.text = caption
	row.add_child(label)
	var slider := HSlider.new()
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = level * 100.0
	slider.custom_minimum_size = Vector2(260, 28)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	var value := Label.new()
	value.custom_minimum_size.x = 48.0
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.text = "%d%%" % slider.value
	row.add_child(value)
	slider.value_changed.connect(func(percent: float) -> void:
		value.text = "%d%%" % percent
		set(field, percent / 100.0)
		apply_mix()
	)
	_record_focus(slider)


func _toggle(caption: String, enabled: bool, action: Callable) -> void:
	var control := CheckButton.new()
	control.text = caption + ("  ·  On" if enabled else "  ·  Off")
	control.button_pressed = enabled
	control.custom_minimum_size.y = 36.0
	control.toggled.connect(func(active: bool) -> void:
		control.text = caption + ("  ·  On" if active else "  ·  Off")
		action.call(active)
	)
	_column.add_child(control)


func _record_focus(control: Control) -> void:
	if _first_control == null:
		_first_control = control


func _set_muted(enabled: bool) -> void:
	muted = enabled
	apply_mix()


func _open_settings() -> void:
	_settings_return = screen
	show_screen(Screen.SETTINGS)


func _reset_settings_panel() -> void:
	restore_defaults()
	show_screen(Screen.SETTINGS)


func _box(fill: Color, stroke: Color, padding := 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = stroke
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = padding
	style.content_margin_bottom = padding
	return style


func _make_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 20
	theme.set_stylebox("panel", "PanelContainer", _box(PANEL, EDGE, 24))
	theme.set_stylebox("normal", "Button", _box(PANEL, EDGE))
	theme.set_stylebox("hover", "Button", _box(Color("#223344"), EDGE))
	theme.set_stylebox("pressed", "Button", _box(VOID, LIME))
	for control_type in ["Button", "CheckButton", "HSlider", "LinkButton"]:
		var focus := _box(Color.TRANSPARENT, AMBER, 0)
		focus.draw_center = false
		theme.set_stylebox("focus", control_type, focus)
	theme.set_color("font_color", "Label", INK)
	return theme

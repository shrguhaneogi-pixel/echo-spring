extends SceneTree

const Shell = preload("res://scripts/game_shell.gd")
const Facility = preload("res://scripts/facility_visuals.gd")

var _checks := 0
var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, caption: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print("PASS " if condition else "FAIL ", caption)


func _press(shell: Shell, caption: String) -> void:
	for button: Button in shell.menu.find_children("*", "Button", true, false):
		if button.text == caption:
			button.pressed.emit()
			return
	_check(false, "button available: " + caption)


func _escape() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ESCAPE
		event.physical_keycode = KEY_ESCAPE
		event.pressed = pressed
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	await process_frame
	await process_frame


func _run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await process_frame
	await process_frame
	var shell := current_scene as Shell
	_check(shell != null and shell.screen == Shell.Screen.TITLE and shell.campaign == null,
		"title is the default entry point")
	_check(not shell.audio.music.playing and shell.audio._players.size() == 9,
		"nine licensed effect streams loaded and music waits for Start")
	_press(shell, "How to Play")
	_check(shell.screen == Shell.Screen.HELP, "How to Play opens")
	_press(shell, "Back")
	_press(shell, "Credits")
	_check(shell.screen == Shell.Screen.CREDITS, "credits open")
	_press(shell, "Back")
	_press(shell, "Settings")
	var sliders := shell.menu.find_children("*", "HSlider", true, false)
	sliders[0].value = 50.0
	sliders[1].value = 0.0
	sliders[2].value = 25.0
	var music_bus := AudioServer.get_bus_index(&"Music")
	var sfx_bus := AudioServer.get_bus_index(&"SFX")
	_check(is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(0.5))
		and AudioServer.is_bus_mute(music_bus)
		and is_equal_approx(AudioServer.get_bus_volume_db(sfx_bus), linear_to_db(0.25)),
		"sliders control the mix and zero volume mutes the music bus")
	var toggles := shell.menu.find_children("*", "CheckButton", true, false)
	toggles[0].button_pressed = true
	toggles[1].button_pressed = true
	_check(AudioServer.is_bus_mute(0) and Facility.reduced_motion(),
		"mute reaches the Master bus and reduced motion reaches the visual layer")
	_press(shell, "Restore Defaults")
	_check(not AudioServer.is_bus_mute(0) and not AudioServer.is_bus_mute(music_bus)
		and is_equal_approx(shell.music_volume, 0.35), "restore defaults reapplies the mix")
	_press(shell, "Back")
	_press(shell, "Start Game")
	var campaign := shell.campaign
	_check(shell.screen == Shell.Screen.PLAY and campaign.level_index == 0
		and campaign.total_deaths == 0 and shell.audio.music.playing,
		"Start opens First Fall and starts the looping player")
	await physics_frame
	await _escape()
	var position := campaign.room.player.position
	Input.action_press(&"move_right")
	await physics_frame
	await physics_frame
	_check(paused and shell.screen == Shell.Screen.PAUSE
		and campaign.room.player.position == position and campaign.total_deaths == 0,
		"Escape freezes play without movement or death")
	_press(shell, "Settings")
	_check(paused and shell.screen == Shell.Screen.SETTINGS, "settings remain usable while paused")
	_press(shell, "Back")
	_press(shell, "Resume")
	_check(not paused and shell.screen == Shell.Screen.PLAY and not Input.is_action_pressed(&"move_right"),
		"resume releases gameplay input pressed in the menu")
	campaign.room.deaths = 2
	campaign.total_deaths = 4
	await _escape()
	_press(shell, "Restart Room")
	_check(not paused and campaign.room.deaths == 0 and campaign.total_deaths == 4,
		"pause restart clears room deaths without clearing campaign total")
	for index in 3:
		campaign.room._on_goal_body_entered(campaign.room.player)
		if index < 2:
			var next := InputEventKey.new()
			next.keycode = KEY_ENTER
			next.pressed = true
			Input.parse_input_event(next)
			Input.flush_buffered_events()
			await process_frame
	await process_frame
	await process_frame
	_check(shell.screen == Shell.Screen.COMPLETE and campaign.completed and paused and not campaign.overlay.visible
		and campaign.total_deaths == 4, "final goal presents complete statistics")
	var restart := InputEventKey.new()
	restart.physical_keycode = KEY_R
	restart.keycode = KEY_R
	restart.pressed = true
	Input.parse_input_event(restart)
	Input.flush_buffered_events()
	_check(shell.screen == Shell.Screen.PLAY and campaign.level_index == 2
		and campaign.total_deaths == 4 and not campaign.completed,
		"R from completion replays only the final room")
	campaign.room._on_goal_body_entered(campaign.room.player)
	await process_frame
	await process_frame
	_press(shell, "Play Again")
	_check(shell.campaign != campaign and shell.campaign.level_index == 0
		and shell.campaign.total_deaths == 0 and shell.campaign.room.echo_container.get_child_count() == 0
		and not shell.campaign.completed, "Play Again creates a clean campaign")
	await _escape()
	_press(shell, "Return to Title")
	_check(shell.screen == Shell.Screen.TITLE and shell.campaign == null
		and not paused and not shell.audio.music.playing, "returning to title unloads play and stops music")
	await create_timer(0.25).timeout
	shell.queue_free()
	await process_frame
	await process_frame
	await create_timer(0.25).timeout
	print("Experience: %d/%d passed" % [_checks - _failures, _checks])
	quit(1 if _failures else 0)

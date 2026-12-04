extends SceneTree

const Campaign = preload("res://scripts/campaign.gd")

var _checks := 0
var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print("PASS " if condition else "FAIL ", label)


func _frames(count: int) -> void:
	for index in count:
		await physics_frame


func _key(code: Key, repeat := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	event.echo = repeat
	Input.parse_input_event(event)
	event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	Input.parse_input_event(event)


func _walk(player: CharacterBody2D, target_x: float) -> void:
	var right := target_x > player.position.x
	var action := "move_right" if right else "move_left"
	Input.action_press(action)
	for index in 150:
		var remaining := target_x - player.position.x
		if absf(remaining) <= 3.0 or (remaining > 0.0) != right or not player.controls_enabled:
			break
		await physics_frame
	Input.action_release(action)


func _jump_to(player: CharacterBody2D, target_x: float) -> void:
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	await _walk(player, target_x)
	for index in 60:
		if player.is_on_floor():
			break
		await physics_frame


func _fail_right(room: Node2D, jump: bool) -> void:
	var before: int = room.deaths
	Input.action_press("move_right")
	if jump:
		Input.action_press("jump")
		await _frames(2)
		Input.action_release("jump")
	for index in 130:
		if room.deaths > before or room.won:
			break
		await physics_frame
	Input.action_release("move_right")
	await _frames(22)


func _bounce_to(player: CharacterBody2D, echo_x: float, target_x: float) -> void:
	await _jump_to(player, echo_x)
	_check(player._pending_spring_velocity < 0.0, "jump lands on echo near x=%.0f" % echo_x)
	await _walk(player, target_x)
	await _frames(25)

func _test_stacked_supports() -> void:
	change_scene_to_file("res://scenes/right_place.tscn")
	await process_frame
	await process_frame
	var room := current_scene as Campaign.Level
	var island := room.get_node("Island") as StaticBody2D
	island.position.x = 205.0
	var upper := island.get_node("CollisionShape2D") as CollisionShape2D
	var lower := room.get_node("Start/CollisionShape2D") as CollisionShape2D
	await _frames(22)
	for placement: Array in [[lower, Vector2(205, 580)], [upper, Vector2(205, 510)],
		[upper, Vector2(209, 510)], [upper, Vector2(320, 510)]]:
		room._candidate_support = placement[0]
		room._echo_candidate = placement[1]
		room.player.position.y = 830.0
		await _frames(22)
	var echoes := room.echo_container
	_check(echoes.get_child_count() == 2
		and echoes.get_child(0).position == Vector2(205, 573)
		and echoes.get_child(1).position == Vector2(205, 503),
		"aligned echoes on distinct heights coexist; upper duplicates and unsupported edges are rejected")


func _run() -> void:
	change_scene_to_file("res://scenes/campaign.tscn")
	await process_frame
	await process_frame
	var game := current_scene as Campaign
	_check(game != null and game.level_index == 0 and game.total_deaths == 0,
		"campaign scene starts First Fall with zero deaths")
	await _frames(22)
	var room := game.room
	_key(KEY_ENTER)
	_check(game.room == room, "Enter before goal does not advance")
	await _walk(room.player, 475)
	await _fail_right(room, true)
	_check(not room.won and room.echo_container.get_child_count() == 1
		and room.deaths == 1 and game.total_deaths == 1, "First Fall defeats ordinary jump and saves one echo")
	await _walk(room.player, 285)
	await _bounce_to(room.player, 475, 830)
	_check(room.won and game.result.visible and not game.completed, "First Fall goal offers continue")
	_key(KEY_ENTER, true)
	_check(game.room == room, "key-repeat does not trigger continue")
	_key(KEY_ENTER)
	_key(KEY_ENTER)
	await _frames(22)
	_check(game.level_index == 1 and not is_instance_valid(room),
		"one continue loads The Right Place and frees the previous room")
	room = game.room
	_check(room.deaths == 0 and room.echo_container.get_child_count() == 0
		and game.total_deaths == 1, "advance preserves campaign deaths and clears local state")

	# Place a decoy on the low support, then record a second surface through the input route.
	await _walk(room.player, 190)
	await _frames(4)
	room.player.position.y = 830
	await _frames(22)
	_check(room.echo_container.get_child_count() == 1
		and is_equal_approx(room.echo_container.get_child(0).position.y, 573.0),
		"first marked support makes a lower echo")
	await _jump_to(room.player, 260)
	await _jump_to(room.player, 420)
	_check(room.player.position.y < 500.0, "ordinary jump reaches the middle island")
	await _walk(room.player, 585)
	await _fail_right(room, true)
	_check(not room.won and room.echo_container.get_child_count() == 2
		and is_equal_approx(room.echo_container.get_child(1).position.y, 503.0)
		and room.deaths == 2 and game.total_deaths == 3,
		"island failure rejects ordinary bypass and leaves a second echo on its own support")
	await _jump_to(room.player, 265)
	await _jump_to(room.player, 420)
	await _bounce_to(room.player, 590, 925)
	_check(room.won, "The Right Place exit reached via the island echo")
	_key(KEY_ENTER)
	await _frames(22)
	room = game.room
	_check(game.level_index == 2 and room.deaths == 0
		and room.echo_container.get_child_count() == 0 and game.total_deaths == 3,
		"Echo Chamber starts with independent state")

	await _fail_right(room, false)
	_check(room.echo_container.get_child_count() == 1, "first Echo Chamber failure makes a low echo")
	await _walk(room.player, 190)
	await _bounce_to(room.player, 380, 610)
	_check(room.player.position.y < 380.0 and not room.won, "first echo reaches only the intermediate ledge")
	await _walk(room.player, 685)
	await _fail_right(room, true)
	_check(room.echo_container.get_child_count() == 2 and not room.won and room.deaths == 2
		and game.total_deaths == 5, "second failure retains first echo and saves the upper ledge echo")
	await _walk(room.player, 190)
	await _bounce_to(room.player, 380, 590)
	await _bounce_to(room.player, 695, 1010)
	_check(room.won and game.completed and game.result.visible and game.total_deaths == 5,
		"two echoes lead to campaign completion")
	_key(KEY_ENTER)
	_check(game.room == room and game.completed, "final continue cannot duplicate or wrap completion")
	_key(KEY_R)
	Input.flush_buffered_events()
	await process_frame
	await process_frame
	_check(game.level_index == 2 and game.room == room and room.deaths == 0
		and room.echo_container.get_child_count() == 0 and not game.completed
		and game.total_deaths == 5, "R replays the final room and preserves the campaign death total")
	await _test_stacked_supports()
	print("Campaign: %d/%d passed" % [_checks - _failures, _checks])
	quit(1 if _failures else 0)

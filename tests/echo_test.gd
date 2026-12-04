extends SceneTree

const PLAYER = preload("res://scenes/player.tscn")
const SPRING = preload("res://scenes/spring.tscn")

var _failures := 0
var _checks := 0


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


func _run() -> void:
	await _test_spring()
	await _test_echoes()
	await _test_route()
	print("EchoSpring: %d/%d passed" % [_checks - _failures, _checks])
	quit(1 if _failures else 0)


func _test_spring() -> void:
	var stage := Node2D.new()
	root.add_child(stage)
	var spring := SPRING.instantiate() as StaticBody2D
	stage.add_child(spring)
	spring.position = Vector2(230, 573)
	var player := PLAYER.instantiate() as CharacterBody2D
	stage.add_child(player)

	player.reset_to(Vector2(180, 573))
	Input.action_press("move_right")
	await _frames(5)
	Input.action_release("move_right")
	_check(player.is_on_wall() and player.velocity.y > 0.0
		and player._pending_spring_velocity == 0.0, "descending side contact does not launch")

	player.reset_to(Vector2(230, 622))
	player.velocity.y = -600.0
	await _frames(3)
	_check(player.is_on_ceiling() and player.velocity.y >= 0.0
		and player._pending_spring_velocity == 0.0, "underside contact does not launch")

	player.reset_to(Vector2(230, 505))
	player.velocity.y = 180.0
	await _frames(5)
	Input.action_press("jump")
	for index in 5:
		if player._pending_spring_velocity < 0.0:
			break
		await physics_frame
	Input.action_release("jump")
	_check(player._pending_spring_velocity == -960.0, "descending floor contact queues one launch")
	_check(player._buffer_left > 0.0, "normal jump was buffered while descending")
	var landing_y := player.position.y
	await physics_frame
	_check(is_equal_approx(player.velocity.y, -960.0) and player._buffer_left == 0.0
		and player._coyote_left == 0.0, "spring takes priority over buffered jump")
	var highest_y := player.position.y
	var launches := 1
	for index in 84:
		await physics_frame
		if is_equal_approx(player.velocity.y, -960.0):
			launches += 1
		if launches == 1:
			highest_y = minf(highest_y, player.position.y)
	print("Measured spring rise: %.1f px" % (landing_y - highest_y))
	_check(landing_y - highest_y > 280.0, "spring exceeds 280 px rise")
	_check(launches == 2, "separation permits one new launch on the next landing")

	player.reset_to(Vector2(230, 530))
	player.velocity.y = 300.0
	for index in 6:
		if player._pending_spring_velocity < 0.0:
			break
		await physics_frame
	_check(player._pending_spring_velocity < 0.0, "reset test has a queued impulse")
	player.controls_enabled = false
	await physics_frame
	_check(player._pending_spring_velocity == 0.0 and player.velocity.y >= 0.0,
		"disabled controls discard a queued impulse")

	player.reset_to(Vector2(230, 530))
	player.velocity.y = 300.0
	for index in 6:
		if player._pending_spring_velocity < 0.0:
			break
		await physics_frame
	player.reset_to(Vector2(100, 540))
	_check(player._pending_spring_velocity == 0.0 and not player._on_spring
		and player.velocity == Vector2.ZERO, "reset clears the queued impulse and contact latch")
	stage.queue_free()
	await process_frame


func _load_room() -> Node2D:
	change_scene_to_file("res://scenes/echo_prototype.tscn")
	await process_frame
	await process_frame
	var room := current_scene as Node2D
	await _frames(25)
	return room


func _fall(room: Node2D) -> void:
	room.player.global_position.y = room.fall_limit_y + 30.0
	await _frames(5)


func _sample(room: Node2D, x: float) -> void:
	room.player.reset_to(Vector2(x, 525))
	await _frames(24)


func _test_echoes() -> void:
	var room := await _load_room()
	var echoes := room.get_node("Echoes")
	var player: CharacterBody2D = room.player
	await _fall(room)
	_check(echoes.get_child_count() == 0 and room.restart_count == 1,
		"death before sampling respawns once without an echo")
	await _sample(room, 330.0)
	await _fall(room)
	_check(echoes.get_child_count() == 1 and room.restart_count == 2
		and player.position.x == 100.0 and player.global_position.y < room.fall_limit_y,
		"grounded sample creates an echo and respawns at the entrance")
	var first: Node = echoes.get_child(0) if echoes.get_child_count() > 0 else null
	room._echo_candidate = Vector2(332.0, 580.0)
	await _fall(room)
	_check(echoes.get_child_count() == 1 and echoes.get_child(0) == first,
		"near-duplicate death placement retains the original echo")
	for x in [378.0, 426.0]:
		await _sample(room, x)
		await _fall(room)
	_check(echoes.get_child_count() == 3 and echoes.get_child(0) == first,
		"earlier echoes survive multiple deaths until capacity")
	for invalid: Vector2 in [Vector2(100, 580), Vector2(499, 580), Vector2(475, 588)]:
		room._echo_candidate = invalid
		await _fall(room)
	_check(echoes.get_child_count() == 3 and echoes.get_child(0) == first,
		"spawn, unsupported edge and solid terrain placements do not evict")
	await _sample(room, 474.0)
	await _fall(room)
	_check(echoes.get_child_count() == 3 and is_instance_valid(echoes.get_child(2))
		and (echoes.get_child(0) as Node2D).position.x == 378.0
		and (echoes.get_child(2) as Node2D).position.x == 474.0,
		"fourth valid echo evicts the oldest")
	await _sample(room, 474.0)
	_check(not room._echo_candidate.is_finite(), "landing on an echo cannot record a placement")
	Input.action_press("restart")
	await _frames(3)
	Input.action_release("restart")
	_check(echoes.get_child_count() == 0 and not room._echo_candidate.is_finite()
		and player.position.x == 100.0, "R clears echoes and placement state")
	var restart_count: int = room.restart_count
	await _fall(room)
	_check(echoes.get_child_count() == 0 and room.restart_count == restart_count + 1,
		"death after full reset has no stale placement")


func _test_route() -> void:
	var room := await _load_room()
	var player: CharacterBody2D = room.player
	var echoes := room.get_node("Echoes")
	Input.action_press("move_right")
	await _frames(75)
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	for index in 115:
		await physics_frame
		if room.restart_count > 0:
			break
	Input.action_release("move_right")
	await _frames(24)
	_check(not room.won and room.restart_count == 1 and echoes.get_child_count() == 1,
		"ordinary jump from the lip fails and leaves an echo")
	Input.action_press("move_right")
	await _frames(37)
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	await _frames(35)
	Input.action_release("move_right")
	for index in 20:
		await physics_frame
		if player._pending_spring_velocity < 0.0:
			break
	_check(player._pending_spring_velocity < 0.0, "normal jump lands on the death-generated echo")
	Input.action_press("move_right")
	for index in 85:
		await physics_frame
		if room.won:
			break
	Input.action_release("move_right")
	_check(room.won and room.restart_count == 1 and room.win_label.visible,
		"echo route reaches the goal after exactly one failure")
	Input.action_press("restart")
	await _frames(3)
	Input.action_release("restart")
	_check(not room.won and not room.win_label.visible and echoes.get_child_count() == 0,
		"restart after victory restores the room")

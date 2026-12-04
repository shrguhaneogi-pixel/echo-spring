extends Node2D
## Правила уровня: падение за край, финиш, рестарт по R.

signal died
signal status_changed
signal cue_requested(cue: StringName)

const SPRING = preload("res://scenes/spring.tscn")
const MAX_ECHOES := 3
const ECHO_CLEARANCE := 4.0

## Если игрок упал ниже этой линии (координата Y), уровень начинается заново.
@export var fall_limit_y: float = 800.0
@export var echo_support: CollisionShape2D
@export var echo_strip := Vector2(328.0, 476.0)

## Поднялся в true, когда игрок дотронулся до посылки.
var won := false
## Сколько раз уровень перезапускался (нужно тестам).
var restart_count := 0
var deaths := 0

var _spawn_point: Vector2
var _echo_candidate := Vector2.INF
var _candidate_support: CollisionShape2D
var _echoes: Array[StaticBody2D] = []
var _floor_probe := KinematicCollision2D.new()

@onready var player: CharacterBody2D = $Player
@onready var goal: Area2D = $Goal
@onready var win_label: Label = $UI/WinLabel
@onready var echo_container := get_node_or_null("Echoes")


func _ready() -> void:
	_spawn_point = player.global_position
	goal.body_entered.connect(_on_goal_body_entered)


func _physics_process(_delta: float) -> void:
	if player.global_position.y > fall_limit_y:
		var candidate := _echo_candidate
		var support := _candidate_support if _candidate_support != null else echo_support
		_echo_candidate = Vector2.INF
		_candidate_support = null
		if not won and candidate.is_finite() and is_instance_valid(support):
			_place_echo(candidate, support)
		_respawn()
		deaths += 1
		died.emit()
		cue_requested.emit(&"death")
		status_changed.emit()
	elif echo_container != null and not won:
		_record_echo_candidate()


func _record_echo_candidate() -> void:
	var player_x := player.global_position.x
	if not player.is_on_floor():
		return
	if not player.test_move(player.global_transform, Vector2(0.0, 2.0), _floor_probe):
		return
	var ground := _floor_probe.get_collider() as StaticBody2D
	if ground == null:
		return
	var support: CollisionShape2D
	var strip := echo_strip
	if echo_support != null and ground == echo_support.get_parent():
		support = echo_support
	elif ground.is_in_group(&"echo_ground"):
		support = ground.get_node("CollisionShape2D")
		var marker: ColorRect = ground.get_node("PlacementStrip")
		strip = Vector2(marker.global_position.x, marker.global_position.x + marker.size.x)
	if support != null and player_x >= strip.x and player_x <= strip.y:
		_candidate_support = support
		_echo_candidate = Vector2(player_x, support.global_position.y
			- (support.shape as RectangleShape2D).size.y * 0.5)


func _place_echo(candidate: Vector2, support: CollisionShape2D) -> void:
	var echo := SPRING.instantiate() as StaticBody2D
	var shape := echo.get_node("CollisionShape2D").shape as RectangleShape2D
	var position_on_support := candidate - Vector2(0.0, shape.size.y * 0.5 + 1.0)
	if not _can_place_echo(position_on_support, shape, support):
		echo.free()
		return
	if _echoes.size() == MAX_ECHOES:
		_remove_echo(_echoes.pop_front())
		cue_requested.emit(&"evict")
	echo_container.add_child(echo)
	echo.global_position = position_on_support
	_echoes.append(echo)
	cue_requested.emit(&"echo")


func _can_place_echo(center: Vector2, shape: RectangleShape2D, support: CollisionShape2D) -> bool:
	var footprint := Rect2(center - shape.size * 0.5, shape.size)
	var support_half_width := (support.shape as RectangleShape2D).size.x * 0.5
	if footprint.position.x < support.global_position.x - support_half_width \
		or footprint.end.x > support.global_position.x + support_half_width:
		return false
	if not Rect2(0.0, 0.0, get_viewport_rect().size.x, fall_limit_y).encloses(footprint):
		return false
	var player_size := (player.get_node("CollisionShape2D").shape as RectangleShape2D).size
	var spawn_rect := Rect2(_spawn_point - player_size * 0.5, player_size)
	var spawn_area := Rect2(spawn_rect.position, spawn_rect.size + Vector2(0, player_size.y))
	var current_rect := Rect2(player.global_position - player_size * 0.5, player_size)
	if spawn_area.intersects(footprint, true) \
		or current_rect.intersects(footprint, true):
		return false
	for echo in _echoes:
		var echo_rect := Rect2(echo.global_position - shape.size * 0.5, shape.size)
		if echo_rect.grow(ECHO_CLEARANCE).intersects(footprint):
			return false
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, center)
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _remove_echo(echo: StaticBody2D) -> void:
	echo_container.remove_child(echo)
	echo.queue_free()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		restart()


func _on_goal_body_entered(body: Node) -> void:
	if body == player and not won:
		won = true
		player.controls_enabled = false
		win_label.visible = true
		status_changed.emit()


func restart() -> void:
	_echo_candidate = Vector2.INF
	_candidate_support = null
	deaths = 0
	while not _echoes.is_empty():
		_remove_echo(_echoes.pop_back())
	_respawn()
	status_changed.emit()


func _respawn() -> void:
	restart_count += 1
	won = false
	win_label.visible = false
	player.reset_to(_spawn_point)

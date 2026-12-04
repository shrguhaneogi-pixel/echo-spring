extends CharacterBody2D

signal cue_requested(cue: StringName)

@export var speed: float = 300.0

@export var jump_velocity: float = -600.0

@export var gravity: float = 1600.0

@export var max_fall_speed: float = 1200.0

@export var coyote_time: float = 0.1

@export var jump_buffer_time: float = 0.1

var controls_enabled := true

var _coyote_left := 0.0
var _buffer_left := 0.0
var _pending_spring_velocity := 0.0
var _on_spring := false


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y = min(velocity.y + gravity * delta, max_fall_speed)

	if is_on_floor():
		_coyote_left = coyote_time
	else:
		_coyote_left = max(_coyote_left - delta, 0.0)
	if controls_enabled and Input.is_action_just_pressed("jump"):
		_buffer_left = jump_buffer_time
	else:
		_buffer_left = max(_buffer_left - delta, 0.0)

	var wants_jump := controls_enabled and (_buffer_left > 0.0 or Input.is_action_just_pressed("jump"))
	var can_jump := is_on_floor() or _coyote_left > 0.0
	if wants_jump and can_jump:
		velocity.y = jump_velocity
		_coyote_left = 0.0
		_buffer_left = 0.0

	if _pending_spring_velocity < 0.0 and controls_enabled:
		velocity.y = _pending_spring_velocity
		_coyote_left = 0.0
		_buffer_left = 0.0
		cue_requested.emit(&"spring")
	elif wants_jump and can_jump:
		cue_requested.emit(&"jump")
	_pending_spring_velocity = 0.0

	var direction := Input.get_axis("move_left", "move_right") if controls_enabled else 0.0
	velocity.x = direction * speed

	var descending := velocity.y > 0.0
	move_and_slide()
	var was_on_spring := _on_spring
	_on_spring = false
	for index in get_slide_collision_count():
		var contact := get_slide_collision(index)
		var body := contact.get_collider() as StaticBody2D
		if body == null or not body.is_in_group(&"spring"):
			continue
		if contact.get_normal().dot(up_direction) < cos(floor_max_angle):
			continue
		_on_spring = true
		if controls_enabled and descending and not was_on_spring:
			_pending_spring_velocity = body.launch_velocity
			body.play_contact_feedback()
		break


func reset_to(point: Vector2) -> void:
	global_position = point
	velocity = Vector2.ZERO
	_coyote_left = 0.0
	_buffer_left = 0.0
	_pending_spring_velocity = 0.0
	_on_spring = false
	controls_enabled = true

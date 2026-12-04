extends Sprite2D

const Facility = preload("res://scripts/facility_visuals.gd")
const STAND = preload("res://assets/kenney/pixel-platformer/tile_0002.png")
const STRIDE = preload("res://assets/kenney/pixel-platformer/tile_0003.png")

var _stride_time := 0.0
var _respawn_tween: Tween
var _reduce_motion := false
@onready var _body := get_parent() as CharacterBody2D


func _ready() -> void:
	_reduce_motion = Facility.reduced_motion()


func _process(delta: float) -> void:
	var running := _body.is_on_floor() and absf(_body.get_real_velocity().x) > 10.0
	if absf(_body.velocity.x) > 10.0:
		flip_h = _body.velocity.x < 0.0
	_stride_time = _stride_time + delta if running else 0.0
	var use_stride := running and fmod(_stride_time, 0.22) >= 0.11
	if not _body.is_on_floor():
		use_stride = _body.velocity.y < 0.0
	texture = STRIDE if use_stride else STAND
	offset.y = 1.0 if use_stride else 0.0


func play_respawn() -> void:
	if _reduce_motion:
		return
	if _respawn_tween != null:
		_respawn_tween.kill()
	modulate.a = 0.4
	_respawn_tween = create_tween()
	_respawn_tween.tween_property(self, "modulate:a", 1.0, 0.18)

extends StaticBody2D

const Facility = preload("res://scripts/facility_visuals.gd")

@export var launch_velocity : float = -960.0

var _feedback: Tween
@onready var _look: ColorRect = $Look


func _ready() -> void:
	if not Facility.reduced_motion():
		_look.modulate.a = 0.45
		_feedback = create_tween()
		_feedback.tween_property(_look, "modulate:a", 1.0, 0.14)


func play_contact_feedback() -> void:
	if Facility.reduced_motion():
		return
	if _feedback != null:
		_feedback.kill()
	_look.modulate.a = 1.0
	_look.scale.y = 0.75
	_feedback = create_tween()
	_feedback.tween_property(_look, "scale:y", 1.0, 0.13)

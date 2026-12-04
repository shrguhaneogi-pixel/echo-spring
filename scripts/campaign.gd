extends Node2D

signal cue_requested(cue: StringName)
signal campaign_finished(deaths: int)

const Level = preload("res://scripts/game.gd")
const Facility = preload("res://scripts/facility_visuals.gd")
const LEVELS: Array[PackedScene] = [
	preload("res://scenes/echo_prototype.tscn"),
	preload("res://scenes/right_place.tscn"),
	preload("res://scenes/echo_chamber.tscn"),
]
const TITLES := ["First Fall", "The Right Place", "Echo Chamber"]
const HINTS := [
	"Cross the marked strip before falling. Land on the echo, then steer toward the exit.",
	"Jump to the island. Leave an echo on its marked edge, where it can reach the exit.",
	"Leave an echo on each ledge. Bounce from the first to the second, then aim for the exit.",
]

var level_index := 0
var total_deaths := 0
var completed := false
var room: Level

@onready var hud: Label = $HUD/Status
@onready var hint: Label = $HUD/Hint
@onready var room_name: Label = $HUD/RoomName
@onready var deaths: Label = $HUD/Deaths
@onready var echo_label: Label = $HUD/EchoLabel
@onready var echo_slots: HBoxContainer = $HUD/EchoSlots
@onready var overlay: Panel = $HUD/Result
@onready var result: Label = $HUD/Result/Title
@onready var result_action: Label = $HUD/Result/Action


func _ready() -> void:
	_load_room()


func _load_room() -> void:
	if room != null:
		remove_child(room)
		room.queue_free()
	room = LEVELS[level_index].instantiate() as Level
	add_child(room)
	room.get_node("UI").hide()
	Facility.dress(room, level_index)
	room.died.connect(_count_death)
	room.status_changed.connect(_refresh_hud)
	room.cue_requested.connect(cue_requested.emit)
	room.player.cue_requested.connect(cue_requested.emit)
	_refresh_hud()


func _count_death() -> void:
	total_deaths += 1
	room.player.get_node("Look").play_respawn()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or not room.won:
		return
	if key.keycode != KEY_ENTER and key.keycode != KEY_KP_ENTER:
		return
	get_viewport().set_input_as_handled()
	if level_index + 1 < LEVELS.size():
		level_index += 1
		_load_room()


func _refresh_hud() -> void:
	completed = room.won and level_index == LEVELS.size() - 1
	hud.text = "SECTOR  %02d / %02d" % [level_index + 1, LEVELS.size()]
	room_name.text = TITLES[level_index]
	deaths.text = "DEATHS  %02d     TOTAL  %02d" % [room.deaths, total_deaths]
	hint.text = HINTS[level_index]
	var echo_count := room.echo_container.get_child_count()
	echo_label.text = "ECHOES  %d / 3" % echo_count
	for index in echo_slots.get_child_count():
		echo_slots.get_child(index).color = Color("#c9fa62") if index < echo_count else Color("#354457")
	var show_result := room.won and not overlay.visible
	overlay.visible = room.won
	result.visible = room.won
	result.text = "Campaign complete" if completed else "Level complete"
	result_action.text = "%d total deaths  ·  R to replay final room" % total_deaths \
		if completed else "Enter to continue"
	if show_result and not Facility.reduced_motion():
		overlay.modulate.a = 0.6
		overlay.create_tween().tween_property(overlay, "modulate:a", 1.0, 0.16)
	if show_result:
		cue_requested.emit(&"campaign_complete" if completed else &"level_complete")
		if completed:
			campaign_finished.emit(total_deaths)

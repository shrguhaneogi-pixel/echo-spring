extends Node2D

const Level = preload("res://scripts/game.gd")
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
@onready var result: Label = $HUD/Result


func _ready() -> void:
	_load_room()


func _load_room() -> void:
	if room != null:
		remove_child(room)
		room.queue_free()
	room = LEVELS[level_index].instantiate() as Level
	add_child(room)
	room.get_node("UI").hide()
	room.died.connect(_count_death)
	room.status_changed.connect(_refresh_hud)
	_refresh_hud()


func _count_death() -> void:
	total_deaths += 1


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
	hud.text = "%02d/%02d  %s     Echoes %d/3     Deaths %d · Total %d" % [
		level_index + 1, LEVELS.size(), TITLES[level_index],
		room.echo_container.get_child_count(), room.deaths, total_deaths,
	]
	hint.text = "A/D or arrows: move   Space: jump   R: restart room\n" + HINTS[level_index]
	result.visible = room.won
	result.text = "Campaign complete\n%d total deaths   ·   R to replay final room" % total_deaths \
		if completed else "Level complete\nEnter to continue"

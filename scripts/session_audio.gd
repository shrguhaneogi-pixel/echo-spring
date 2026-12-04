extends Node

const MUSIC = preload("res://assets/audio/utopia.ogg")
const CUES := {
	&"jump": [preload("res://assets/audio/digital-audio-phaseJump2.ogg"), -23.0],
	&"spring": [preload("res://assets/audio/impact-sounds-impactMetal_medium_003.ogg"), -11.0],
	&"echo": [preload("res://assets/audio/digital-audio-powerUp5.ogg"), -11.0],
	&"death": [preload("res://assets/audio/digital-audio-lowDown.ogg"), -20.0],
	&"respawn": [preload("res://assets/audio/digital-audio-highUp.ogg"), -21.0],
	&"evict": [preload("res://assets/audio/digital-audio-lowThreeTone.ogg"), -25.0],
	&"menu": [preload("res://assets/audio/interface-sounds-click_001.ogg"), -12.0],
	&"level_complete": [preload("res://assets/audio/music-jingles-jingles_NES04.ogg"), -13.0],
	&"campaign_complete": [preload("res://assets/audio/music-jingles-jingles_NES00.ogg"), -11.0],
}

var music: AudioStreamPlayer
var _players: Dictionary[StringName, AudioStreamPlayer] = {}
var _respawn_delay: Timer


func _ready() -> void:
	var loop_stream := MUSIC.duplicate() as AudioStreamOggVorbis
	loop_stream.loop = true
	music = _make_player(loop_stream, &"Music", -7.0)
	for cue: StringName in CUES:
		_players[cue] = _make_player(CUES[cue][0], &"SFX", CUES[cue][1])
	_respawn_delay = Timer.new()
	_respawn_delay.one_shot = true
	_respawn_delay.wait_time = 0.24
	_respawn_delay.timeout.connect(play_cue.bind(&"respawn"))
	add_child(_respawn_delay)


func _make_player(stream: AudioStream, bus: StringName, gain: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = bus
	player.volume_db = gain
	add_child(player)
	return player


func start_music() -> void:
	if not music.playing:
		music.play()


func end_session() -> void:
	music.stop()
	_respawn_delay.stop()
	for cue: StringName in _players:
		if cue != &"menu":
			_players[cue].stop()


func play_cue(cue: StringName) -> void:
	var player := _players.get(cue) as AudioStreamPlayer
	if player == null:
		return
	if cue == &"death":
		if player.playing:
			return
		_respawn_delay.start()
	player.play()


func apply_mix(master: float, music_level: float, sfx: float, muted: bool) -> void:
	_set_bus(&"Master", master, muted)
	_set_bus(&"Music", music_level, false)
	_set_bus(&"SFX", sfx, false)


func _set_bus(bus_name: StringName, value: float, muted: bool) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value, 0.0001)))
	AudioServer.set_bus_mute(bus, muted or value <= 0.0)

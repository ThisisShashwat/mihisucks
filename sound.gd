extends Node
# play("name") plays sfx/name.wav. Swap a sound by replacing the file.

var players: Array[AudioStreamPlayer] = []
var music := AudioStreamPlayer.new()
var next := 0


func _ready() -> void:
	var limiter := AudioEffectHardLimiter.new()  # Many loud sounds at once would crackle.
	limiter.pre_gain_db = -4.0
	limiter.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, limiter)
	for i in 14:
		players.append(AudioStreamPlayer.new())
		add_child(players[i])
	add_child(music)
	music.stream = load("res://sfx/music.wav")
	music.volume_db = -9.0
	music.finished.connect(music.play)


func play(name_: String, pitch := 1.0, volume := 0.0) -> void:
	next = (next + 1) % players.size()
	players[next].stream = load("res://sfx/%s.wav" % name_)
	players[next].pitch_scale = pitch * randf_range(0.96, 1.04)
	players[next].volume_db = volume
	players[next].play()


func duck(on: bool) -> void:
	create_tween().set_ignore_time_scale(true).tween_property(music, "volume_db", -26.0 if on else -9.0, 0.15)

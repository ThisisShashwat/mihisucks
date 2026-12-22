extends Node
# Every now and then something stupid happens to both players. Each event is a word on the screen and one change.

const Build := preload("res://build.gd")
const LIST := [["CHOCOLATE RAIN", "rain"], ["BIG HEADS", "heads"], ["MOON GRAVITY", "moon"], ["TURBO", "turbo"], ["GIANT MIHI", "giant_mihi"], ["GIANT MEGHANA", "giant_meghana"], ["METEOR!", "meteor"]]

var main: Node
var wait_left := 9.0
var lasts := 0.0
var running := ""
var bag: Array = []


func reset() -> void:
	stop()
	wait_left = 8.0


func tick(delta: float) -> void:
	if running:
		lasts -= delta
		if lasts <= 0.0:
			stop()
		return
	wait_left -= delta
	if wait_left <= 0.0:
		if bag.is_empty():
			bag = LIST.duplicate()
			bag.shuffle()
		start(bag.pop_back())


func start(event: Array) -> void:
	running = event[1]
	lasts = 7.0
	var words: String = event[0]
	for who in main.both:
		if who.dummy:
			words = words.replace(who.who.to_upper(), "DUMMY")
	main.ui.slam(words, Vector2(960, 330), 190, Color("ffcf3a"), 0.9, 5)
	main.sound.play("gong", 1.3)
	match running:
		"rain":
			for i in 7:
				main.drop_chocolate(randf_range(-6.5, 6.5), 9.0 + i * 1.6)
		"heads": scale_heads(1.8)
		"moon": set_gravity(9.0)
		"turbo": main.director.pace = 1.35
		"giant_mihi": grow(main.mihi)
		"giant_meghana": grow(main.meghana)
		"meteor": meteor()


func stop() -> void:
	running = ""
	wait_left = randf_range(8.0, 12.0)
	scale_heads(1.0)
	set_gravity(main.mihi.GRAVITY)
	main.director.pace = 1.0
	for who in [main.mihi, main.meghana]:
		if who.scale.x > 1.1:
			who.create_tween().tween_property(who, "scale", Vector3.ONE, 0.3)


func scale_heads(size: float) -> void:
	for who in [main.mihi, main.meghana]:
		who.body.joints.head.create_tween().tween_property(who.body.joints.head, "scale", Vector3.ONE * size, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func set_gravity(value: float) -> void:
	main.mihi.gravity = value
	main.meghana.gravity = value


func grow(who: Node3D) -> void:
	main.sound.play("power", 0.7)
	who.create_tween().tween_property(who, "scale", Vector3.ONE * 1.6, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# A chocolate as big as a car. The shadow shows where it lands.
func meteor() -> void:
	var x: float = clampf((main.mihi.position.x + main.meghana.position.x) / 2.0, -5.0, 5.0)
	var shadow: MeshInstance3D = main.fx.floor_mark(Vector3(x, 0, 0), 1.0, Color(0.5, 0, 0, 0.6), 0.0)
	var brown := Color("7a4526")
	var parts := [Build.box(Vector3.ZERO, Vector3(3.0, 1.0, 2.0), brown)]
	for i in 6:
		parts.append(Build.box(Vector3(-1.0 + (i % 3), 0.1, -0.5 + (i / 3)), Vector3(0.85, 1.15, 0.85), brown.lightened(0.15)))
	var rock := Build.model(parts, main.fx.toon)
	rock.position = Vector3(x + 5.0, 22.0, -3.0)
	main.fx.add_child(rock)
	main.sound.play("fly", 0.7)
	shadow.create_tween().tween_property(shadow, "scale", Vector3.ONE * 5.0, 1.3)
	var tween := rock.create_tween().set_parallel()
	tween.tween_property(rock, "position", Vector3(x, 0.4, 0), 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(rock, "rotation", Vector3(5, 3, 4), 1.3)
	await tween.finished
	shadow.queue_free()
	rock.queue_free()
	main.meteor_landed(x)

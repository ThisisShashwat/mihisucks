extends SceneTree
# Plays with real key events: both get ready, walk, jump, hit, use an ultimate, rematch. Prints what failed.
var main: Node
var bad := 0

func check(what: String, ok: bool) -> void:
	print(("ok    " if ok else "WRONG ") + what)
	bad += int(not ok)

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)

func hold(codes: Array, frames: int) -> void:
	for c in codes: key(c, true)
	for i in frames: await process_frame
	for c in codes: key(c, false)
	await process_frame

func until(what: Callable, frames: int) -> bool:
	for i in frames:
		if what.call(): return true
		await process_frame
	return false

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 20: await process_frame
	await hold([KEY_W], 3)
	check("one player alone does not start", main.state == "title" and main.ready_up.mihi)
	await hold([KEY_UP], 3)
	check("both ready starts the tutorial", await until(func(): return main.state == "lesson", 300))
	for k in 14:
		if main.tutorial.done.mihi and main.tutorial.done.meghana: break
		await hold([KEY_S, KEY_DOWN], 2)
		for i in 5: await process_frame
	check("three hits each finish lesson 1", await until(func(): return main.tutorial.number == 1, 90))
	for i in 10: await process_frame
	await hold([KEY_W, KEY_UP], 8)
	await hold([KEY_S, KEY_DOWN], 3)
	check("jump and hit finish lesson 2", await until(func(): return main.tutorial.number == 2, 120))
	for i in 10: await process_frame
	key(KEY_RIGHT, true)
	await hold([KEY_S], 3)
	check("Meghana's block finishes lesson 3", await until(func(): return main.tutorial.number == 3, 120))
	key(KEY_RIGHT, false)
	for i in 10: await process_frame
	key(KEY_A, true)
	await hold([KEY_DOWN], 3)
	check("mihi's block finishes the tutorial, the match starts", await until(func(): return main.state == "fight", 1200))
	key(KEY_A, false)
	check("the match starts with full life and empty meters", main.mihi.hp == 100.0 and main.meghana.hp == 100.0 and main.mihi.meter == 0.0)
	main.events.wait_left = 99.0
	main.chocolate_in = 99.0
	var x: float = main.mihi.position.x
	await hold([KEY_D], 15)
	check("mihi walks right", main.mihi.position.x > x + 1.0)
	x = main.meghana.position.x
	await hold([KEY_RIGHT], 15)
	check("Meghana walks right", main.meghana.position.x > x + 1.0)
	await hold([KEY_W, KEY_UP], 4)
	check("both jump at the same time", main.mihi.position.y > 0.2 and main.meghana.position.y > 0.2)
	await until(func(): return main.mihi.on_floor() and main.meghana.on_floor(), 120)
	main.mihi.position.x = 0.0
	main.meghana.position.x = 1.3
	for i in 5: await process_frame
	await hold([KEY_S], 2)
	await until(func(): return main.meghana.hp < 100.0, 60)
	check("S hits (hp %d)" % main.meghana.hp, main.meghana.hp < 100.0)
	for k in 12:
		await hold([KEY_S], 2)
		for i in 5: await process_frame
	check("tapping S does the whole combo (hp %d)" % main.meghana.hp, main.meghana.hp <= 73.0)
	await until(func(): return main.mihi.state == "free" and main.meghana.state == "free", 300)
	main.meghana.meter = 100.0
	main.mihi.meter = 0.0
	var before: float = main.mihi.hp
	await hold([KEY_DOWN], 2)
	check("full meter + DOWN is the ultimate", main.state == "busy")
	check("mash bar shows", await until(func(): return main.ui.mash_bar.visible, 600))
	for k in 12: await hold([KEY_DOWN], 2)
	check("mashing counts (%d)" % main.director.presses.meghana, main.director.presses.meghana >= 12)
	check("fight goes on after the ultimate", await until(func(): return main.state == "fight", 900))
	check("mihi lost 42 (from %d to %d), meter empty" % [before, main.mihi.hp], main.mihi.hp < before - 40 and main.meghana.meter == 0.0)
	main.mihi.meter = 100.0
	await until(func(): return main.mihi.state == "free" and main.mihi.on_floor(), 300)
	await hold([KEY_S], 2)
	await until(func(): return main.ui.mash_bar.visible, 600)
	for k in 12: await hold([KEY_S], 2)
	await until(func(): return main.state == "fight", 900)
	check("after the fart she gets up again", await until(func(): return main.meghana.state == "free" and main.meghana.position.y == 0.0, 240))
	main.ui.wins = [0, 1]
	main.mihi.hp = 0
	check("two wins end the match", await until(func(): return main.state == "over", 900))
	await hold([KEY_SPACE], 3)
	check("SPACE plays again", await until(func(): return main.state == "fight" and main.ui.wins == [0, 0], 900))
	await hold([KEY_ESCAPE], 3)
	check("ESC goes to the title", main.state == "title" and Engine.time_scale == 1.0)
	for i in 30: await process_frame
	await hold([KEY_W, KEY_UP], 3)
	await until(func(): return main.state == "lesson", 300)
	await hold([KEY_ESCAPE], 3)
	for i in 60: await process_frame
	check("ESC leaves the tutorial", main.state == "title" and not main.tutorial.visible)
	await hold([KEY_W, KEY_UP], 3)
	await until(func(): return main.state == "lesson", 300)
	await hold([KEY_SPACE], 3)
	check("SPACE skips the tutorial", await until(func(): return main.state == "fight", 900) and not main.tutorial.visible)
	print("wrong: %d" % bad)
	quit()

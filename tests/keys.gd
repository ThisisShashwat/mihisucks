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
	check("starts with the menu", main.state == "menu" and main.menu.visible)
	await hold([KEY_RIGHT], 2)
	await hold([KEY_SPACE], 2)
	check("RIGHT and SPACE pick the dummy mode", main.state == "title" and main.mode == "pve")
	await hold([KEY_UP], 3)
	check("jump picks Meghana, mihi becomes the dummy", await until(func(): return main.mihi.dummy and not main.meghana.dummy, 120))
	check("dummy mode starts the tutorial", await until(func(): return main.state == "lesson", 300))
	await hold([KEY_SPACE], 2)
	check("the dummy fights: Meghana loses life", await until(func(): return main.meghana.hp < 100.0, 1500) and main.mihi.dummy)
	await until(func(): return main.state == "fight", 900)
	await hold([KEY_ESCAPE], 3)
	check("ESC in a match only asks", main.state != "menu" and main.host.question.visible)
	await hold([KEY_ESCAPE], 3)
	check("ESC again = NO, the match goes on", main.state != "menu" and not main.host.question.visible)
	await hold([KEY_F8], 3)
	await hold([KEY_ENTER], 3)
	check("F8 and ENTER end the match", await until(func(): return main.state == "menu", 900) and not main.host.question.visible)
	await hold([KEY_A], 2)
	await hold([KEY_ENTER], 2)
	check("A and ENTER pick two players, no dummy left", main.state == "title" and main.mode == "pvp" and not main.mihi.dummy)
	for i in 20: await process_frame
	await hold([KEY_W], 3)
	check("one player alone does not start", main.state == "title" and main.ready_up.mihi)
	await hold([KEY_UP], 3)
	check("both ready starts the tutorial", await until(func(): return main.state == "lesson", 300))
	check("two dummies show it", main.mihi.dummy and main.meghana.dummy)
	check("the tutorial ends by itself, the match starts", await until(func(): return main.state == "fight", 1500))
	check("the real ones are back", not main.mihi.dummy and not main.meghana.dummy)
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
	await hold([KEY_ENTER], 3)
	await until(func(): return main.state == "menu", 900)
	check("ESC and ENTER go to the menu again", main.state == "menu" and Engine.time_scale == 1.0)
	for i in 30: await process_frame
	await hold([KEY_SPACE], 2)
	await hold([KEY_W, KEY_UP], 3)
	await until(func(): return main.state == "lesson", 300)
	await hold([KEY_ESCAPE], 3)
	for i in 60: await process_frame
	check("ESC leaves the tutorial", main.state == "menu" and not main.tutorial.visible)
	await hold([KEY_SPACE], 2)
	await hold([KEY_W, KEY_UP], 3)
	await until(func(): return main.state == "lesson", 300)
	await hold([KEY_SPACE], 3)
	check("SPACE skips the tutorial", await until(func(): return main.state == "fight", 900) and not main.tutorial.visible)
	print("wrong: %d" % bad)
	quit()

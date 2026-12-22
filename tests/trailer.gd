extends SceneTree
# Plays every scene, event and ultimate in a row. Record it with: --write-movie trailer.avi --fixed-fps 30 -s res://tests/trailer.gd
var main: Node

func seconds(t: float) -> void:
	while t > 0.0:
		await process_frame
		t -= main.get_process_delta_time() / Engine.time_scale

func line_up(gap: float) -> void:
	main.mihi.reset(-gap)
	main.meghana.reset(gap)
	main.mihi.go_free()
	main.meghana.go_free()

func scene(what: Callable, masher: String) -> void:
	main.play_scene(what)
	while main.state != "fight":
		await process_frame
		if main.ui.mash_bar.visible and randf() < 0.35:
			main.director.presses[masher] += 1

# Bots fight while one random event runs.
func event(entry: Array, long: float) -> void:
	while main.state != "fight":
		await process_frame
	main.ui.clear_words()
	line_up(1.6)
	main.clash_in = 99.0
	main.mihi.meter = 0.0
	main.meghana.meter = 0.0
	main.events.start(entry)
	await seconds(long)
	main.events.stop()

func _initialize() -> void:
	seed(11)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.menu.visible = false
	await process_frame
	main.tutorial.off = true
	await seconds(1.6)
	main.get_ready(main.mihi)
	await seconds(0.4)
	main.get_ready(main.meghana)
	while main.state != "fight":
		await process_frame
	main.events.wait_left = 99.0
	main.bot = load("res://tests/bots.gd").press
	await seconds(4.0)
	for entry in main.events.LIST:
		await event(entry, 3.0 if entry[1] in ["meteor", "rain"] else 2.3)
	main.ui.clear_words()
	main.events.wait_left = 99.0
	main.bot = func(_who): return {way = 0.0, up = false, down = false, away = false}
	line_up(1.0)
	await seconds(0.3)
	await scene(main.director.clash, "mihi")
	await seconds(1.0)
	main.mihi.meter = 100.0
	await scene(main.director.final_fart, "mihi")
	await seconds(1.0)
	main.meghana.meter = 100.0
	await scene(main.director.domain_expansion, "meghana")
	await seconds(1.0)
	line_up(0.8)
	main.ui.wins = [0, 1]
	main.meghana.start_hit(2)
	await seconds(0.25)
	main.mihi.hp = 0.0
	await seconds(5.5)
	quit()

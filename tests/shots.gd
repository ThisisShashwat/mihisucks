extends SceneTree
# Pictures of one scene. Arguments: <folder> <scene> <seconds,seconds,...>  scene: title, lesson0 to lesson3, intro, round, fight, clash, final_fart, domain_expansion, ko
# Add "lose" as 4th argument to let the defender win the mash.
var main: Node

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	seed(4)
	root.size = Vector2i(960, 540)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var start := Time.get_ticks_msec()
	match a[1]:
		"title": pass
		"lesson0", "lesson1", "lesson2", "lesson3":
			main.state = "lesson"
			main.title.visible = false
			main.cam.release()
			main.tutorial.visible = true
			main.tutorial.number = int(a[1][-1])
			main.tutorial.teach(main.tutorial.LESSONS[int(a[1][-1])])
		"intro": main.start_match()
		_:
			main.title.visible = false
			main.ui.bars.visible = true
			main.mihi.reset(-2.0)
			main.meghana.reset(2.0)
			main.mihi.go_free()
			main.meghana.go_free()
			main.mihi.meter = 70
			main.meghana.meter = 100
			main.cam.release()
			main.state = "fight"
			if a[1] == "round": main.start_round()
			if a[1] in ["clash", "final_fart", "domain_expansion"]: main.play_scene(main.director.get(a[1]))
			if a[1] == "ko": main.meghana.hp = 0
			if a[1].begins_with("win"):
				main.state = "busy"
				main.ui.letterbox(true)
				main.get(a[1].trim_prefix("win_")).foe.visible = false
				main.finish(main.get(a[1].trim_prefix("win_")))
			if a[1] == "fight":
				main.events.wait_left = 1.5
				main.bot = load("res://tests/bots.gd").press
	var time := 0.0
	var number := 0
	for moment in a[2].split(","):
		while time < float(moment):
			await process_frame
			time += main.get_process_delta_time() / Engine.time_scale
			if main.ui.mash_bar.visible and randf() < 0.2:
				var attacker: String = "meghana" if a[1] == "domain_expansion" else "mihi"
				main.director.presses[attacker if a.size() < 4 else ("mihi" if attacker == "meghana" else "meghana")] += 1
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%02d.png" % [a[0], a[1], number])
		number += 1
	print("%s: %.1f s of play took %.1f s" % [a[1], time, (Time.get_ticks_msec() - start) / 1000.0])
	quit()

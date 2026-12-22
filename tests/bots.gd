extends SceneTree
# Two bots play whole matches as fast as possible. Prints length, winner and what happened. Arguments: number of matches, "dummy" lets the training dummy play Meghana.
var main: Node
var counts := {}

static func press(who: Node3D) -> Dictionary:
	var toward := signf(who.foe.position.x - who.position.x)
	var pad := {way = 0.0, up = false, down = false, away = false}
	var r := randf()
	if who.gap() > 2.2:
		pad.way = toward if r < 0.9 else 0.0
		pad.up = randf() < 0.015
		pad.down = not who.on_floor() and randf() < 0.1
	else:
		pad.down = randf() < 0.11
		pad.way = -toward if who.foe.state == "hit" and randf() < 0.35 else 0.0
		pad.up = randf() < 0.02
	return pad

func _initialize() -> void:
	seed(int(Time.get_ticks_usec()))
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.bot = press
	main.menu.visible = false
	main.meghana.dress(OS.get_cmdline_user_args().has("dummy"))
	for scene in ["clash", "final_fart", "domain_expansion"]:
		counts[scene] = 0
	var games := int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args() else 3
	for game in games:
		var time := 0.0
		main.start_match()
		var last := ""
		var story := ""
		var busy := 0.0
		var round_ := 0
		var quiet := 0.0  # Seconds without any change in health.
		var health := 0.0
		while main.state != "over":
			await process_frame
			time += main.get_process_delta_time() / Engine.time_scale
			busy += main.get_process_delta_time() / Engine.time_scale if main.state == "busy" else 0.0
			if main.state == "fight" and main.round_ != round_:
				round_ = main.round_
				story += " | round %d at %.0f:" % [round_, time]
			quiet += main.get_process_delta_time() / Engine.time_scale
			if main.mihi.hp + main.meghana.hp * 1000.0 != health:
				health = main.mihi.hp + main.meghana.hp * 1000.0
				quiet = 0.0
			if quiet > 15.0:
				quiet = 0.0
				print("   QUIET at %.0f: %s speed %.2f, %s %s x %.1f y %.1f safe %.1f, %s %s x %.1f y %.1f safe %.1f, %s" % [time, main.state, Engine.time_scale, main.mihi.state, main.mihi.showing, main.mihi.position.x, main.mihi.position.y, main.mihi.safe, main.meghana.state, main.meghana.showing, main.meghana.position.x, main.meghana.position.y, main.meghana.safe, main.events.running])
			if main.ui.mash_bar.visible:
				for who in main.both:
					main.director.presses[who.who] += int(randf() < 0.13)
			var scene: String = main.ui.words.get_child(-1).text if main.ui.words.get_child_count() else ""
			if scene != last:
				last = scene
				counts[scene] = counts.get(scene, 0) + 1
				if scene in ["CLASH!", "FINAL FART!!", "MEGHACLUB", "K.O.!"]:
					story += " %s %.0f (%d/%d)" % [scene, time, main.mihi.hp, main.meghana.hp]
			if time > 400:
				print("STUCK ", main.state, " ", main.mihi.state, " ", main.meghana.state)
				break
		print("match %d: %.0f s, %s, hp %d/%d" % [game, time, main.ui.wins, main.mihi.hp, main.meghana.hp])
		print("   scenes took %.0f s%s" % [busy, story])
	print(counts)
	quit()

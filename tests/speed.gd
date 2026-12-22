extends SceneTree
# How many frames per second this computer manages. Run with --disable-vsync. Prints per scene.
func _initialize() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.menu.visible = false
	await create_timer(1.5).timeout  # The game loads its effects behind the title.
	main.title.visible = false
	main.ui.bars.visible = true
	main.bot = load("res://tests/bots.gd").press
	for scene in ["fight", "final_fart", "domain_expansion"]:
		main.mihi.reset(-2)
		main.meghana.reset(2)
		main.cam.release()
		main.mihi.go_free()
		main.meghana.go_free()
		main.mihi.meter = 0
		main.meghana.meter = 0
		main.state = "fight"
		if scene != "fight":
			main.play_scene(main.director.get(scene))
		var frames := 0
		var slow := []  # [milliseconds, when]
		var start := Time.get_ticks_usec()
		var last := start
		while Time.get_ticks_usec() - start < 5000000:
			await process_frame
			var now := Time.get_ticks_usec()
			if frames > 5:
				slow.append([(now - last) / 1000, snappedf((now - start) / 1000000.0, 0.01)])
			last = now
			frames += 1
		slow.sort()
		slow.reverse()
		print("%s: %.0f fps, slowest frames [ms, second] %s, %d draw calls, window %s" % [scene, frames / 5.0, slow.slice(0, 6), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), root.size])
		while main.state != "fight":
			await process_frame
	quit()

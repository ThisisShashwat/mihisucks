extends SceneTree
# Contact sheet of animations. Arguments: <folder> <picture name> <who:clip,who:clip,...>  Six moments of each clip, one row per clip.
# who:clip:super shows the glowing hair, who:clip:pic turns the figure to the camera.
const Body := preload("res://body.gd")

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var rows := a[2].split(",")
	var view := SubViewport.new()
	view.size = Vector2i(1680, 280 * rows.size())
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.own_world_3d = true
	root.add_child(view)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("9fd3ee")
	view.add_child(env)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.0 * rows.size()
	cam.position = Vector3(7.5, 1.3 - 1.5 * (rows.size() - 1), 12)
	view.add_child(cam)
	await process_frame
	for r in rows.size():
		var spec := rows[r].split(":")
		for i in 6:
			var b = Body.new(spec[0])
			view.add_child(b)
			b.position = Vector3(i * 3.0, -r * 3.0, 0)
			b.rotation_degrees.y = 20 if spec.has("pic") else 65
			b.go_super(spec.has("super"))
			b.play(spec[1])
			b.set_process(false)
			b.show_at(b.clip[-1][0] * (i + 0.6) / 6.0)
	for k in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(a[0] + "/" + a[1] + ".png")
	quit()

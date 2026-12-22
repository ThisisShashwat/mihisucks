extends Node3D
# The chocolate arena and all the light. mood() turns the whole world into another colour.

const Build := preload("res://build.gd")
const LIGHTS := ["sun_dir", "sun_color", "shade_color", "rim_color", "flare_pos", "flare_color", "line_color"]
const MOODS := {
	sunset = {sun_color = Vector3(1.05, 1.0, 0.92), shade_color = Vector3(0.52, 0.42, 0.66), rim_color = Vector3(0.45, 0.34, 0.2), sky = [Color("2a5bd0"), Color("ff8f6b"), Color("ffdc80")], rays = 0.0, clouds = 1.0, ray = Color.WHITE},
	tense = {sun_color = Vector3(0.95, 0.92, 1.05), shade_color = Vector3(0.3, 0.26, 0.55), rim_color = Vector3(0.7, 0.4, 0.3), sky = [Color("1a1240"), Color("6a2a6a"), Color("ff7a4a")], rays = 0.0, clouds = 0.6, ray = Color.WHITE},
	gas = {sun_color = Vector3(0.82, 1.0, 0.62), shade_color = Vector3(0.12, 0.2, 0.22), rim_color = Vector3(0.5, 1.1, 0.2), sky = [Color("04140c"), Color("0c3a1c"), Color("5fae1c")], rays = 0.55, clouds = 0.0, ray = Color("1d6b22")},
	domain = {sun_color = Vector3(0.95, 0.62, 0.95), shade_color = Vector3(0.24, 0.1, 0.36), rim_color = Vector3(1.0, 0.15, 0.6), sky = [Color("07000f"), Color("2a0838"), Color("8a1458")], rays = 0.5, clouds = 0.0, ray = Color("4a0a4a")},
	clash = {sun_color = Vector3(1.0, 0.95, 0.85), shade_color = Vector3(0.2, 0.16, 0.42), rim_color = Vector3(1.0, 0.7, 0.2), sky = [Color("0a0a30"), Color("27148a"), Color("ff5a1f")], rays = 0.7, clouds = 0.0, ray = Color("ffb52e")},
	victory = {sun_color = Vector3(1.1, 1.05, 0.95), shade_color = Vector3(0.62, 0.48, 0.6), rim_color = Vector3(0.6, 0.5, 0.2), sky = [Color("ff4f8b"), Color("ff9a3d"), Color("ffe14d")], rays = 0.8, clouds = 0.0, ray = Color("fff2a8")},
	white = {sun_color = Vector3(2.0, 2.0, 2.0), shade_color = Vector3(1.0, 1.0, 1.1), rim_color = Vector3.ZERO, sky = [Color.WHITE, Color.WHITE, Color.WHITE], rays = 0.0, clouds = 0.0, ray = Color.WHITE},
}

var sky := ShaderMaterial.new()
var now := {}
var tween: Tween
var props := Node3D.new()


func _init() -> void:
	var dome := MeshInstance3D.new()
	dome.mesh = SphereMesh.new()
	dome.mesh.radius = 60.0
	dome.mesh.height = 120.0
	sky.shader = preload("res://shaders/sky.gdshader")
	dome.material_override = sky
	add_child(dome)
	var ground := MeshInstance3D.new()
	ground.mesh = CylinderMesh.new()
	ground.mesh.top_radius = 16.0
	ground.mesh.bottom_radius = 13.0
	ground.mesh.height = 3.0
	ground.mesh.radial_segments = 48
	ground.position.y = -1.5
	ground.material_override = ShaderMaterial.new()
	ground.material_override.shader = preload("res://shaders/floor.gdshader")
	add_child(ground)
	add_child(props)
	build_props()
	now = MOODS.sunset.duplicate(true)
	paint()


# Giant sweets around the arena, one mesh, so one draw call.
func build_props() -> void:
	var brown := Color("6b3a20")
	var parts := []
	for spot in [[-13.0, -9.0, 14.0, 5.0], [-6.5, -14.0, -9.0, 7.0], [6.0, -14.5, 12.0, 6.0], [13.5, -8.0, -16.0, 5.5]]:
		var turn := Basis(Vector3.BACK, deg_to_rad(spot[2]))
		var at := Vector3(spot[0], spot[3] * 0.38, spot[1])
		parts.append(Build.box(at, Vector3(3.2, spot[3], 0.8), brown, turn))
		for y in 4:
			for x in 2:
				parts.append(Build.box(at + turn * Vector3(-0.75 + x * 1.5, (y - 1.5) * spot[3] * 0.23, 0.42), Vector3(1.25, spot[3] * 0.19, 0.3), brown.lightened(0.14), turn))
	for spot in [[-10.0, -12.0, 4.6, Color("ff4f79")], [10.5, -12.0, 5.4, Color("3fc6ff")], [-15.0, -4.0, 3.8, Color("ffd23f")], [15.2, -3.0, 4.2, Color("7fe04a")], [0.5, -16.0, 6.2, Color("c86bff")]]:
		var top := Vector3(spot[0], spot[2], spot[1])
		parts.append(Build.limb(Vector3(spot[0], 0, spot[1]), top, 0.16, Color.WHITE))
		for ring in 4:
			parts.append(Build.ball(top + Vector3(0, 0, ring * 0.14), 1.5 - ring * 0.36, spot[3] if ring % 2 == 0 else Color.WHITE, Vector3(1, 1, 0.3), 20))
	for i in 9:
		var a := lerpf(-1.25, 1.25, i / 8.0)
		parts.append(Build.ball(Vector3(sin(a) * 15.0, 0.1, -cos(a) * 15.0), 1.1 + 0.4 * (i % 3), Color("fff1f4") if i % 2 else Color("ffc2d6"), Vector3(1.2, 0.8, 1), 16))
	props.add_child(Build.model(parts, Build.toon(0.0, 0.05)))


func light(name_: String, value: Variant) -> void:
	RenderingServer.global_shader_parameter_set(name_, value)


func paint() -> void:
	for name_ in ["sun_color", "shade_color", "rim_color"]:
		light(name_, now[name_])
	for i in 3:
		sky.set_shader_parameter(["high", "low", "glow"][i], now.sky[i])
	sky.set_shader_parameter("ray_color", now.ray)
	sky.set_shader_parameter("rays", now.rays)
	sky.set_shader_parameter("clouds", now.clouds)


func mood(name_: String, seconds := 0.3) -> void:
	var from := now.duplicate(true)
	var to: Dictionary = MOODS[name_]
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_method(func(k: float):
		for key in to:
			now[key] = range(3).map(func(i): return from.sky[i].lerp(to.sky[i], k)) if key == "sky" else lerp(from[key], to[key], k)
		paint(), 0.0, 1.0, maxf(seconds, 0.01))


# One coloured light in the world, for energy.
func flare(at: Vector3, color: Color, power: float) -> void:
	light("flare_pos", at)
	light("flare_color", Vector3(color.r, color.g, color.b) * power)


func flare_off() -> void:
	light("flare_color", Vector3.ZERO)

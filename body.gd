extends Node3D
# One jointed cartoon body, facing +z. Its left side is +x. Poses are sets of joint angles, see poses.gd.

const Build := preload("res://build.gd")
const Poses := preload("res://poses.gd")
const FACE_SHADER := preload("res://shaders/face.gdshader")

const RAINBOW := [Color("ff3b3b"), Color("ff8c1a"), Color("ffd91a"), Color("38c94b"), Color("1aa7ff"), Color("6a4cff"), Color("e04cd0")]
const LOOKS := {
	mihi = {skin = Color("d39a6a"), top = Color("33334c"), legs = Color("262638"), shorts = false, shoe = Color("1c1c28"), sole = Color("f2f2f2")},
	dummy = {skin = Color("d8b076"), top = Color("c79a5c"), legs = Color("b98a4e"), shorts = false, shoe = Color("8a5a2e"), sole = Color("5e3a1c")},
	meghana = {skin = Color("cf9363"), top = Color("f8e6b4"), legs = Color("a9adb8"), shorts = true, shoe = Color("f4f4f0"), sole = Color("c9ccd4")},
}
const STRAW := [Color("f2cf63"), Color("d9a93a"), Color("fbe9a0")]
const WOOD := Color("9a6233")
const ROPE := Color("efe0b4")
const MOODS := ["idle", "fight", "yell", "strain", "glint", "grin", "shock", "hurt", "ko", "full", "happy"]
const HEAD := 0.42
const HEAD_AT := Vector3(0, 0.45, 0.02)
const HIP := Vector3(0.14, -0.04, 0)
const THIGH := 0.33
const SHIN := 0.33
const SOLE := 0.12
const SHOULDER := Vector3(0.27, 0.5, 0)
const UPPER := 0.27
const FORE := 0.25
const FPS := 20.0  # Poses change this often, like drawn frames. Movement through space stays smooth.

static var pictures := {}  # Keeps the faces in memory.

var who := ""
var dummy := false
var clip: Array = []
var looping := false
var speed := 1.0
var clock := 0.0
var from := {}
var now := {}
var face_name := ""
var hold_face := ""  # Wins over the face of the pose.
var side := 1.0  # 1 looks right, -1 left.
var fat := 0.0  # 0 normal, 1 huge belly.
var shiver := 0.0
var lag := Vector3.ZERO  # Hair swings behind the head.
var lag_speed := Vector3.ZERO
var last_head := Vector3.ZERO

var spin := Node3D.new()  # Turns the whole body around its middle.
var hips := Node3D.new()
var joints := {}
var hair := Node3D.new()
var hair_normal: MeshInstance3D
var hair_super: MeshInstance3D
var belly: MeshInstance3D
var face := MeshInstance3D.new()
var meshes: Array[MeshInstance3D] = []


func _init(name_: String, dummy_ := false) -> void:
	who = name_
	dummy = dummy_
	spin.position.y = 0.95
	add_child(spin)
	spin.add_child(hips)
	var look: Dictionary = LOOKS.dummy if dummy else LOOKS[who]
	joint("torso", hips, Vector3.ZERO)
	joint("head", joints.torso, Vector3(0, 0.62, 0))
	for side in [["l", 1.0], ["r", -1.0]]:
		joint("arm_" + side[0], joints.torso, SHOULDER * Vector3(side[1], 1, 1))
		joint("fore_" + side[0], joints["arm_" + side[0]], Vector3(0, -UPPER, 0))
		joint("leg_" + side[0], hips, HIP * Vector3(side[1], 1, 1))
		joint("shin_" + side[0], joints["leg_" + side[0]], Vector3(0, -THIGH, 0))
	build_torso(look)
	build_head(look)
	for side in ["l", "r"]:
		build_arm(look, side)
		build_leg(look, side)
	now = Poses.full(Poses.CLIPS[who[0].replace("m" if who == "meghana" else "_", "g") + "_stand"][-1][1])
	from = now
	set_face("idle")


func joint(name_: String, parent: Node3D, at: Vector3) -> void:
	var j := Node3D.new()
	j.position = at
	parent.add_child(j)
	joints[name_] = j


func part(parent: Node3D, parts: Array, material: Material = null) -> MeshInstance3D:
	var m := Build.model(parts, material if material else Build.toon())
	parent.add_child(m)
	meshes.append(m)
	return m


func build_torso(look: Dictionary) -> void:
	var top: Color = look.top
	var parts := [Build.limb(Vector3(0, 0.18, 0), Vector3(0, 0.4, 0), 0.23, top), Build.limb(Vector3(-0.17, 0.47, 0), Vector3(0.17, 0.47, 0), 0.12, top),
		Build.limb(Vector3(0, 0.5, 0), Vector3(0, 0.7, 0), 0.09, look.skin)]
	if dummy:
		parts += post()
	elif who == "meghana":
		parts.append(Build.ball(Vector3(0.1, 0.42, 0.2), 0.06, Color("f59a23"), Vector3(1, 1, 0.4), 8))
	part(joints.torso, parts)
	part(hips, [Build.limb(Vector3(-0.08, 0.0, 0), Vector3(0.08, 0.0, 0), 0.21, look.legs)])
	belly = part(joints.torso, [Build.ball(Vector3(0, 0, 0), 0.25, top, Vector3(1, 0.95, 1))] + (target() if dummy else []))
	belly.position = Vector3(0, 0.17, 0.07 if who == "mihi" else 0.02)


func build_head(look: Dictionary) -> void:
	var skin: Color = look.skin
	part(joints.head, [Build.ball(HEAD_AT, HEAD, skin, Vector3(1, 1.02, 0.97), 24), Build.ball(HEAD_AT + Vector3(0, -0.06, 0.41), 0.045, skin.darkened(0.06), Vector3.ONE, 8),
		Build.ball(HEAD_AT + Vector3(0.41, -0.04, 0), 0.075, skin, Vector3.ONE, 8), Build.ball(HEAD_AT + Vector3(-0.41, -0.04, 0), 0.075, skin, Vector3.ONE, 8)])
	face.mesh = face_patch()
	face.position = HEAD_AT
	face.material_override = ShaderMaterial.new()
	face.material_override.shader = FACE_SHADER
	face.material_override.render_priority = 1
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	joints.head.add_child(face)
	hair.position = HEAD_AT
	joints.head.add_child(hair)
	if dummy:
		hair_normal = part(hair, straw_hair())
		hair_super = part(hair, spikes(STRAW), Build.toon(0.75))
	else:
		hair_normal = part(hair, wig() if who == "mihi" else curls())
		hair_super = part(hair, spikes(RAINBOW) if who == "mihi" else snakes(), Build.toon(0.75))
	hair_super.visible = false


# The front of the head as a curved sheet for the drawn face.
func face_patch() -> ArrayMesh:
	const STEPS := 20
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iy in STEPS + 1:
		for ix in STEPS + 1:
			var u := ix / float(STEPS) * 2.0 - 1.0
			var v := iy / float(STEPS) * 2.0 - 1.0
			var flat := Vector2(u, v) * 0.93
			flat = flat.limit_length(0.98)
			tool.set_uv(Vector2(flat.x * 0.5 + 0.5, 0.5 - flat.y * 0.5))
			tool.add_vertex(Vector3(flat.x, flat.y * 1.02, sqrt(1.0 - flat.length_squared()) * 0.97) * (HEAD + 0.012))
	for iy in STEPS:
		for ix in STEPS:
			var a := iy * (STEPS + 1) + ix
			for i in [a, a + STEPS + 1, a + 1, a + 1, a + STEPS + 1, a + STEPS + 2]:
				tool.add_index(i)
	return tool.commit()


# Evenly spread directions over a ball.
func directions(count: int) -> Array:
	return range(count).map(func(i):
		var y: float = 1.0 - 2.0 * (i + 0.5) / count
		var a: float = i * 2.39996
		return Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)))


# Leaves the face free: true where hair grows.
func hairy(d: Vector3, low: float) -> bool:
	return d.y > low and (d.z < 0.35 or d.y > 0.62)


func wig() -> Array:
	var parts := []
	for d in directions(74):
		if hairy(d, -0.35):
			var stripe := int(floorf((atan2(d.y + 0.35, d.x) / PI + 0.02) * 6.99))
			parts.append(Build.ball(d * Vector3(0.47, 0.45, 0.45) + Vector3(0, 0.05, -0.02), 0.15 + 0.03 * sin(parts.size() * 7.0), RAINBOW[clampi(stripe, 0, 6)], Vector3.ONE, 9))
	return parts


func curls() -> Array:
	var parts := []
	for d in directions(84):
		if hairy(d, -0.95):
			var wide := 0.46 + maxf(-d.y, 0.0) * 0.22
			var tone := Color("33202c") if parts.size() % 3 else Color("4c2c40")
			parts.append(Build.ball(d * Vector3(wide, 0.5, 0.42) + Vector3(0, 0.03, -0.07), 0.13 + 0.03 * sin(parts.size() * 5.0), tone, Vector3.ONE, 9))
	return parts


# Super mihi: the wig stands up in rainbow spikes.
func spikes(colors: Array) -> Array:
	var parts := []
	for d in directions(64):
		if hairy(d, -0.25):
			var stripe := int(floorf((atan2(d.y + 0.35, d.x) / PI + 0.02) * 6.99))
			var up: Vector3 = (d * Vector3(1.0, 0.8, 0.8) + Vector3(0, 0.75, -0.25)).normalized()
			parts.append(Build.cone(d * 0.36, d * 0.36 + up * (0.62 + 0.3 * maxf(d.y, 0.0) + 0.1 * sin(parts.size() * 9.0)), 0.16, colors[clampi(stripe, 0, 6) % colors.size()]))
	return parts


# Super Meghana: her curls rise like snakes.
func snakes() -> Array:
	var parts := []
	for d in directions(84):
		if hairy(d, -0.6) and parts.size() < 400:
			parts.append(Build.ball(d * 0.42 + Vector3(0, 0.02, -0.05), 0.14, Color("4a1466"), Vector3.ONE, 8))
	for i in 11:
		var a := i / 10.0 * PI
		var root_ := Vector3(cos(a) * 0.36, 0.22 + sin(a) * 0.16, -0.12 - 0.1 * (i % 2))
		for k in 8:
			var s := k / 7.0
			var at := root_ + Vector3(cos(a) * s * 0.75 + sin(s * 6.0 + i * 1.7) * 0.11, s * (0.55 + 0.35 * sin(a)), cos(s * 5.0 + i) * 0.06)
			parts.append(Build.ball(at, lerpf(0.12, 0.035, s), Color("7a1fb0").lerp(Color("ff5ad8"), s), Vector3.ONE, 8))
	return parts


# ---------- the training dummy ----------
# A bundle of straw sticking out around a point.
func tuft(at: Vector3, way: Vector3, count: int, long: float, wide := 0.7) -> Array:
	var turn := Build.aim(way)
	return range(count).map(func(i):
		var a: float = i * 2.39996
		var out: Vector3 = turn * Vector3(cos(a) * wide, 1.0, sin(a) * wide).normalized()
		return Build.cone(at, at + out * long * (0.75 + 0.25 * sin(i * 5.0)), 0.035, STRAW[i % 3]))


# A rope tied around a limb that points along y.
func rope(at: Vector3, r: float) -> Array:
	return [Build.ball(at, r, ROPE, Vector3(1, 0.22, 1), 12), Build.ball(at + Vector3(0, 0.035, 0), r, ROPE.lightened(0.2), Vector3(1, 0.2, 1), 12)]


# The wooden cross on its back, ropes, a patch, and straw at the neck.
func post() -> Array:
	var parts := [Build.limb(Vector3(-0.46, 0.5, -0.13), Vector3(0.46, 0.5, -0.13), 0.055, WOOD), Build.limb(Vector3(0, -0.05, -0.24), Vector3(0, 0.62, -0.17), 0.06, WOOD),
		Build.box(Vector3(0.13, 0.42, 0.2), Vector3(0.13, 0.13, 0.05), Color("4f7fae"), Basis(Vector3.BACK, 0.2))]
	return parts + rope(Vector3(0, 0.37, 0), 0.25) + rope(Vector3(0, 0.63, 0), 0.13) + tuft(Vector3(0, 0.6, 0), Vector3.UP, 13, 0.24, 1.6)


func target() -> Array:
	var parts := []
	for ring in [[0.2, 0.15, 0.55, Color.WHITE], [0.15, 0.18, 0.62, Color("e8333f")], [0.095, 0.215, 0.75, Color.WHITE], [0.045, 0.255, 1.0, Color("e8333f")]]:
		parts.append(Build.ball(Vector3(0, 0.02, ring[1]), ring[0], ring[3], Vector3(1, 1, ring[2]), 16))
	return parts


# A red headband with two loose ends, straw out of the open sack, and a seam.
func straw_hair() -> Array:
	var red := Color("e8333f")
	var parts := [Build.ball(Vector3(0, 0.23, 0), 0.378, red, Vector3(1, 0.17, 0.99), 20), Build.ball(Vector3(0, 0.23, -0.38), 0.075, red, Vector3.ONE, 8),
		Build.cone(Vector3(0.24, 0.02, -0.72), Vector3(0, 0.23, -0.38), 0.075, red, 0.03), Build.cone(Vector3(0.05, -0.12, -0.7), Vector3(0, 0.23, -0.38), 0.075, red, 0.03)]
	parts += rope(Vector3(0, 0.39, 0), 0.17) + tuft(Vector3(0, 0.36, 0), Vector3.UP, 17, 0.42, 0.75)
	for i in 5:
		parts.append(Build.box(Vector3(0.405, 0.1 - i * 0.075, -0.06 - 0.012 * i), Vector3(0.03, 0.02, 0.1), Color("4a2d16")))
	return parts


func build_dummy_arm(side: String) -> void:
	part(joints["arm_" + side], [Build.limb(Vector3.ZERO, Vector3(0, -UPPER, 0), 0.07, WOOD), Build.ball(Vector3.ZERO, 0.125, LOOKS.dummy.top, Vector3.ONE, 10)] + rope(Vector3(0, -0.1, 0), 0.095))
	var hand := Vector3(0, -FORE - 0.06, 0)
	part(joints["fore_" + side], [Build.limb(Vector3.ZERO, Vector3(0, -FORE, 0), 0.066, WOOD), Build.ball(Vector3.ZERO, 0.085, WOOD.darkened(0.25), Vector3.ONE, 10), Build.ball(hand, 0.15, LOOKS.dummy.skin, Vector3(0.95, 1, 1), 12)]
		+ rope(hand + Vector3(0, 0.12, 0), 0.1) + tuft(hand + Vector3(0, 0.1, 0), Vector3.UP, 9, 0.17, 1.3))
	if side == "r" and who == "meghana":
		build_stick(hand)


func build_arm(look: Dictionary, side: String) -> void:
	if dummy:
		return build_dummy_arm(side)
	part(joints["arm_" + side], [Build.limb(Vector3.ZERO, Vector3(0, -UPPER, 0), 0.075, look.skin), Build.cone(Vector3(0, -0.2, 0), Vector3(0, 0.03, 0), 0.135, look.top, 0.11), Build.ball(Vector3.ZERO, 0.115, look.top, Vector3.ONE, 10)])
	var hand := Vector3(0, -FORE - 0.06, 0)
	var parts := [Build.limb(Vector3.ZERO, Vector3(0, -FORE, 0), 0.07, look.skin), Build.ball(hand, 0.125, look.skin, Vector3(0.95, 1, 1), 12),
		Build.limb(hand + Vector3(0, 0.02, 0.1), hand + Vector3(0, -0.06, 0.12), 0.04, look.skin)]
	if who == "meghana" and side == "l":
		parts.append(Build.limb(Vector3(0, -0.2, 0), Vector3(0, -0.22, 0), 0.083, Color("ff3f8e")))
	part(joints["fore_" + side], parts)
	if who == "meghana" and side == "r":
		build_stick(hand)


# At angle 0 it stands across the forearm, at 90 it makes the arm longer.
func build_stick(hand: Vector3) -> void:
	var parts := [Build.limb(Vector3(0, 0, -0.35), Vector3(0, 0, 1.3), 0.05, Color("b5753c"))]
	for z in [0.25, 0.65, 1.05]:
		parts.append(Build.ball(Vector3(0, 0, z), 0.066, Color("7e4a22"), Vector3(1, 1, 0.6), 8))
	joint("stick", joints.fore_r, hand)
	part(joints.stick, parts)


func build_leg(look: Dictionary, side: String) -> void:
	var thigh := [Build.limb(Vector3.ZERO, Vector3(0, -THIGH, 0), 0.115, look.legs)]
	var lower: Color = look.legs
	if look.shorts:
		thigh = [Build.limb(Vector3.ZERO, Vector3(0, -THIGH, 0), 0.09, look.skin), Build.cone(Vector3(0, -0.24, 0), Vector3(0, 0.05, 0), 0.155, look.legs, 0.14)]
		lower = look.skin
	part(joints["leg_" + side], thigh)
	if dummy:
		lower = WOOD
	part(joints["shin_" + side], (rope(Vector3(0, -SHIN + 0.09, 0), 0.115) + tuft(Vector3(0, -SHIN + 0.07, 0), Vector3.UP, 9, 0.18, 1.3) if dummy else []) + [Build.limb(Vector3.ZERO, Vector3(0, -SHIN + 0.04, 0), 0.085 if look.shorts or dummy else 0.105, lower),
		Build.limb(Vector3(0, -SHIN - 0.01, -0.03), Vector3(0, -SHIN - 0.02, 0.14), 0.095, look.shoe), Build.box(Vector3(0, -SHIN - 0.095, 0.06), Vector3(0.18, 0.05, 0.36), look.sole)])


static func load_faces() -> void:
	for who_ in LOOKS:
		for mood in MOODS:
			var path := "res://faces/%s_%s.png" % [who_, mood]
			if ResourceLoader.exists(path):
				pictures[path] = load(path)


func set_face(mood: String) -> void:
	if mood != face_name:
		face_name = mood
		face.material_override.set_shader_parameter("picture", load("res://faces/%s_%s.png" % ["dummy" if dummy else who, mood]))


func go_super(on: bool) -> void:
	hair_super.visible = on
	hair_normal.visible = not on


func set_flash(amount: float) -> void:
	for m in meshes + [face]:
		m.set_instance_shader_parameter("flash", amount)


# clip = list of [seconds, pose, ease]. It always starts from the pose he is in, so everything blends.
func play(name_: String, loop := false, speed_ := 1.0) -> void:
	clip = Poses.CLIPS[name_]
	looping = loop
	speed = speed_
	clock = 0.0
	from = now


func length() -> float:
	return clip[-1][0] / speed


func _process(delta: float) -> void:
	clock += delta * speed
	if clip:
		show_at(floorf(clock * FPS + 0.5) / FPS)
	swing_hair(delta)


func show_at(t: float) -> void:
	var end: float = clip[-1][0]
	if looping and t > end:
		from = Poses.full(clip[-1][1])
		clock = fmod(clock, end)
		t = fmod(t, end)
	var start := 0.0
	var before := from
	for key in clip:
		if t <= key[0]:
			return apply(Poses.mix(before, Poses.full(key[1]), Poses.eased((t - start) / maxf(key[0] - start, 0.001), key[2])))
		start = key[0]
		before = Poses.full(key[1])
	apply(before)


func apply(pose: Dictionary) -> void:
	now = pose
	for name_ in joints:
		var a: Vector3 = pose[name_]
		var mirrored: bool = name_.ends_with("_r")
		joints[name_].rotation_degrees = Vector3(a.x, -a.y, -a.z) if mirrored else a
	hips.rotation_degrees = pose.hips
	spin.rotation_degrees = pose.spin * Vector3(1, side, side)
	spin.scale = pose.size
	belly.scale = Vector3.ONE * (1.0 + fat * 0.85) * pose.belly
	hips.position = pose.shift - Vector3(0, spin.position.y, 0)
	hips.position.y += lerpf(-lowest_foot(), 0.8, pose.air)
	hips.position += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shiver * 0.03
	set_face(hold_face if hold_face else pose.face)


# So the feet always stand on the floor, whatever the pose.
func lowest_foot() -> float:
	var low := 9.0
	for side in ["l", "r"]:
		var thigh: Node3D = joints["leg_" + side]
		var knee := thigh.position + thigh.basis * Vector3(0, -THIGH, 0)
		var foot: Vector3 = knee + thigh.basis * joints["shin_" + side].basis * Vector3(0, -SHIN - SOLE, 0.04)
		low = minf(low, (hips.basis * foot).y)
	return low


func swing_hair(delta: float) -> void:
	if delta <= 0.0 or not is_inside_tree():
		return
	var at: Vector3 = joints.head.global_position
	var move := (at - last_head) / delta
	last_head = at
	var push: Vector3 = (joints.head.global_basis.orthonormalized().inverse() * move).limit_length(9.0)
	lag_speed += (Vector3(push.z, 0, -push.x) * -3.2 - lag * 190.0 - lag_speed * 11.0) * minf(delta, 0.03) * Vector3(1, 1, 1)
	lag = (lag + lag_speed * minf(delta, 0.03) * 10.0).limit_length(0.45)
	hair.rotation = lag
	hair.scale = Vector3.ONE * (1.0 + lag.length() * 0.15)

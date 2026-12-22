extends Node3D
# Everything that pops, puffs and flies. Each call cleans up after itself.

const Build := preload("res://build.gd")
const SPARK := preload("res://shaders/spark.gdshader")
const BEAM := preload("res://shaders/beam.gdshader")
enum {STAR, RING, GLINT, SLASH, AURA, FLOOR}

const STRAW := [Color("f2cf63"), Color("d9a93a"), Color("fbe9a0")]
const CHOCOLATE := [Color("7a4526"), Color("5a2f1a"), Color("f6dcb0")]

var spark_material := ShaderMaterial.new()
var toon := Build.toon()
var balls := {}  # One puff mesh per colour.
var chips: Array = []  # [node, speed, spin, seconds left]


func _init() -> void:
	spark_material.shader = SPARK
	spark_material.render_priority = 2


func quad(kind: int, at: Vector3, size: float, tint: Color, roll := 0.0, mirror := 1.0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = QuadMesh.new()
	node.material_override = spark_material
	node.position = at
	node.scale = Vector3.ONE * size
	add_child(node)
	node.set_instance_shader_parameter("kind", kind)
	node.set_instance_shader_parameter("tint", tint)
	node.set_instance_shader_parameter("roll", roll)
	node.set_instance_shader_parameter("mirror", mirror)
	return node


func spark(kind: int, at: Vector3, size: float, tint: Color, seconds := 0.25, roll := 0.0, mirror := 1.0) -> void:
	var node := quad(kind, at, size, tint, roll, mirror)
	var tween := node.create_tween()
	tween.tween_method(func(v): node.set_instance_shader_parameter("t", v), 0.0, 1.0, seconds)
	tween.tween_callback(node.queue_free)


func puff(at: Vector3, color: Color, size := 0.4, count := 5, spread := 1.0, rise := 0.6) -> void:
	if not balls.has(color):
		balls[color] = Build.merge([Build.ball(Vector3.ZERO, 1.0, color, Vector3.ONE, 10)])
	for i in count:
		var node := MeshInstance3D.new()
		node.mesh = balls[color]
		node.material_override = toon
		node.position = at
		node.scale = Vector3.ONE * 0.01
		add_child(node)
		var way := Vector3(randf_range(-1, 1), randf_range(-0.2, 1) * rise, randf_range(-0.6, 0.6)) * spread
		var big := size * randf_range(0.6, 1.2)
		var tween := node.create_tween().set_parallel()
		tween.tween_property(node, "position", at + way, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(node, "scale", Vector3.ONE * big, 0.09).set_ease(Tween.EASE_OUT)
		tween.tween_property(node, "scale", Vector3.ONE * 0.01, 0.3).set_delay(0.12 + randf() * 0.15)
		tween.chain().tween_callback(node.queue_free)


func chunks(at: Vector3, count := 8, power := 6.0, colors: Array = CHOCOLATE) -> void:
	for i in count:
		var s := randf_range(0.08, 0.24)
		var node := Build.model([Build.box(Vector3.ZERO, Vector3(s, s * 0.7, s * 1.2), colors.pick_random())], toon)
		node.position = at
		add_child(node)
		chips.append([node, Vector3(randf_range(-1, 1), randf_range(0.5, 1.4), randf_range(-0.6, 0.8)) * power, Vector3(randf_range(-9, 9), randf_range(-9, 9), 0), 0.9])


func crater(at: Vector3, size := 2.6) -> void:
	var node := floor_mark(at, size, Color(0.13, 0.05, 0.04, 0.95), 1.0)
	var tween := node.create_tween()
	tween.tween_interval(2.5)
	tween.tween_property(node, "scale", Vector3.ONE * 0.01, 0.4)
	tween.tween_callback(node.queue_free)


# t 0 = round shadow, 1 = cracks.
func floor_mark(at: Vector3, size: float, tint: Color, t: float) -> MeshInstance3D:
	var node := quad(FLOOR, Vector3(at.x, 0.02 + randf() * 0.01, at.z), size, tint)
	node.rotation_degrees.x = -90
	node.set_instance_shader_parameter("t", t)
	return node


# The full hit effect: star, ring, dust, crumbs.
func impact(at: Vector3, tint: Color, big: bool) -> void:
	spark(STAR, at, 3.4 if big else 2.0, tint, 0.24, randf() * 6.0)
	spark(RING, at, 6.0 if big else 3.0, Color.WHITE, 0.3)
	if big:
		spark(RING, at, 9.0, tint, 0.45)
		chunks(at, 10, 8.0)
	puff(at, Color("fff3df"), 0.34 if big else 0.2, 6 if big else 3, 1.4 if big else 0.8)


func tube(from: Vector3, to: Vector3, width: float, core: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 0.72
	mesh.height = 1.0
	mesh.rings = 24
	mesh.radial_segments = 14
	node.mesh = mesh
	node.material_override = ShaderMaterial.new()
	node.material_override.shader = BEAM
	node.material_override.set_shader_parameter("core", core)
	node.material_override.render_priority = 3 if core > 0.5 else 2
	add_child(node)
	lay(node, from, to, width)
	return node


func lay(node: MeshInstance3D, from: Vector3, to: Vector3, width: float) -> void:
	var turn := Build.aim(to - from)
	node.transform = Transform3D(Basis(turn.x * width, turn.y * from.distance_to(to), turn.z * width), (from + to) / 2.0)


func _process(delta: float) -> void:
	for chip in chips.duplicate():
		var node: Node3D = chip[0]
		chip[1].y -= 24.0 * delta
		chip[3] -= delta
		node.position += chip[1] * delta
		node.rotation += chip[2] * delta
		if node.position.y < 0.05 and chip[1].y < 0.0:
			chip[1] = Vector3(chip[1].x * 0.5, -chip[1].y * 0.4, chip[1].z * 0.5)
		if chip[3] <= 0.0:
			chips.erase(chip)
			node.queue_free()

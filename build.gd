extends Object
# Turns lists of simple shapes into one mesh with vertex colours, so a whole body part is one draw call.

const TOON := preload("res://shaders/toon.gdshader")
const OUTLINE := preload("res://shaders/outline.gdshader")


static func ball(at: Vector3, r: float, color: Color, stretch := Vector3.ONE, detail := 14) -> Array:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = detail
	m.rings = detail / 2
	return [m, Transform3D(Basis.from_scale(stretch), at), color]


static func limb(from: Vector3, to: Vector3, r: float, color: Color) -> Array:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = from.distance_to(to) + r * 2.0
	m.radial_segments = 12
	m.rings = 4
	return [m, Transform3D(aim(to - from), (from + to) / 2.0), color]


static func cone(from: Vector3, to: Vector3, r: float, color: Color, top := 0.0) -> Array:
	var m := CylinderMesh.new()
	m.bottom_radius = r
	m.top_radius = top
	m.height = from.distance_to(to)
	m.radial_segments = 8
	m.rings = 1
	return [m, Transform3D(aim(to - from), (from + to) / 2.0), color]


static func box(at: Vector3, size: Vector3, color: Color, turn := Basis.IDENTITY) -> Array:
	var m := BoxMesh.new()
	m.size = size
	return [m, Transform3D(turn, at), color]


# A basis whose y axis points along the given direction.
static func aim(direction: Vector3) -> Basis:
	var y := direction.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


static func merge(parts: Array) -> ArrayMesh:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	for part in parts:
		var a: Array = part[0].get_mesh_arrays()
		var where: Transform3D = part[1]
		var turn := where.basis.inverse().transposed()
		var start := points.size()
		for p in a[Mesh.ARRAY_VERTEX]:
			points.append(where * p)
			colors.append(part[2])
		for n in a[Mesh.ARRAY_NORMAL]:
			normals.append((turn * n).normalized())
		for i in a[Mesh.ARRAY_INDEX]:
			index.append(start + i)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func toon(glow := 0.0, line := 0.021) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = TOON
	m.set_shader_parameter("glow", glow)
	if line > 0.0:
		m.next_pass = ShaderMaterial.new()
		m.next_pass.shader = OUTLINE
		m.next_pass.set_shader_parameter("width", line)
	return m


static func model(parts: Array, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = merge(parts)
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

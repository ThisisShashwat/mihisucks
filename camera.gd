extends Camera3D
# Follows the fight by itself. The director takes over with cut() and glide(), and gives it back with release().

var fighters: Array = []
var scripted := false
var eye := Vector3(0, 2, 9)
var at := Vector3(0, 1.2, 0)
var roll := 0.0
var shake := 0.0
var rumble := 0.0  # Shake that stays until it is set back to 0.
var tween: Tween
var head: Node3D  # While set, the camera stays on this head.
var offset := Vector3.ZERO  # From the head to the camera.


func _init() -> void:
	fov = 40.0
	far = 120.0


func cut(eye_: Vector3, at_: Vector3, fov_ := 40.0, roll_ := 0.0) -> void:
	scripted = true
	head = null
	if tween:
		tween.kill()
	eye = eye_
	at = at_
	fov = fov_
	roll = roll_


func glide(eye_: Vector3, at_: Vector3, seconds: float, fov_ := 40.0, roll_ := 0.0) -> void:
	scripted = true
	head = null
	if tween:
		tween.kill()
	tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for goal in [["eye", eye_], ["at", at_], ["fov", fov_], ["roll", roll_]]:
		tween.tween_property(self, goal[0], goal[1], seconds)


# Close-up of a face, whatever the body does.
func portrait(head_: Node3D, from: Vector3, to: Vector3, seconds: float, fov_: float, roll_: float) -> void:
	cut(eye, at, fov_ + 5.0, roll_)
	head = head_
	offset = from
	tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "offset", to, seconds)
	tween.tween_property(self, "fov", fov_, seconds)
	tween.tween_property(self, "roll", -roll_ * 0.4, seconds)


func release() -> void:
	head = null
	if tween:
		tween.kill()
	scripted = false
	roll = 0.0


func follow(delta: float) -> void:
	var a: Vector3 = fighters[0].position
	var b: Vector3 = fighters[1].position
	var middle := (a.x + b.x) / 2.0
	var high := maxf(a.y, b.y)
	var away := clampf(5.4 + absf(a.x - b.x) * 0.72 + high * 0.5, 6.9, 13.0)
	var k := 1.0 - exp(-7.0 * delta)
	eye = eye.lerp(Vector3(middle * 0.85, 1.75 + high * 0.3, away), k)
	at = at.lerp(Vector3(middle * 0.92, 1.2 + high * 0.42, 0), k)
	fov = lerpf(fov, 40.0, k)
	roll = lerpf(roll, 0.0, k)


func _process(delta: float) -> void:
	var real := delta / Engine.time_scale
	if not scripted and fighters:
		follow(delta)
	if head:
		at = head.global_position + Vector3(0, 0.38, 0)
		eye = at + offset
	look_at_from_position(eye, at)
	rotate_object_local(Vector3.BACK, deg_to_rad(roll))
	shake = move_toward(shake, 0.0, real * (1.2 + shake * 5.0))
	var s := shake + rumble
	h_offset = randf_range(-1, 1) * s * 0.35
	v_offset = randf_range(-1, 1) * s * 0.35

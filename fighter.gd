extends Node3D
# One player: moving, hitting, getting hit. What a hit means for the match is decided in main.gd.

const Body := preload("res://body.gd")
const Poses := preload("res://poses.gd")

signal strike(me, move)      # My attack lands now, if someone stands there.
signal bumped(me, speed)     # Flew into the wall or the floor.
signal wants_ultimate(me)
signal hopped(me, up)        # Jumped, or came down again.

const RUN := 7.6
const JUMP := 11.0
const GRAVITY := 30.0
const WALL := 7.4
const CLOSE := 1.15  # Attacks slide you this near.
const KIT := {
	mihi = {reach = 1.75, hits = [{at = 0.1, end = 0.24, hurt = 8}, {at = 0.12, end = 0.28, hurt = 8}, {at = 0.17, end = 0.62, hurt = 14}], dive = 0.1},
	meghana = {reach = 2.35, hits = [{at = 0.11, end = 0.27, hurt = 8}, {at = 0.12, end = 0.3, hurt = 8}, {at = 0.2, end = 0.62, hurt = 14}], dive = 0.16},
}
const LETTER := {mihi = "m", meghana = "g"}

var who := ""
var body: Body
var bodies := {}  # The real one (false) and the dummy (true).
var dummy := false  # The training dummy plays me: same moves, other body.
var foe: Node3D
var pace := Vector2.ZERO
var facing := 1.0
var look := 1.0  # Where the body is turned right now.
var hp := 100.0
var meter := 0.0
var fat := 0
var state := "script"
var clock := 0.0
var step := 0
var queued := false
var landed_hit := false
var stun := 0.0
var safe := 0.0
var gravity := GRAVITY
var showing := ""
var drag: Tween  # A scene is moving me. Ends as soon as the fight takes over again.


func _init(who_: String) -> void:
	who = who_
	dress(false)


func dress(dummy_: bool) -> void:
	dummy = dummy_
	for as_dummy in [dummy, not dummy]:
		if not bodies.has(as_dummy):
			bodies[as_dummy] = Body.new(who, as_dummy)
			add_child(bodies[as_dummy])
		bodies[as_dummy].visible = as_dummy == dummy
		bodies[as_dummy].set_process(as_dummy == dummy)
	body = bodies[dummy]
	body.hold_face = ""


func called() -> String:
	return "DUMMY" if dummy else who.to_upper()


func clip(name_: String) -> String:
	var own: String = LETTER[who] + "_" + name_
	return own if Poses.CLIPS.has(own) else name_


func act(name_: String, loop := false, speed := 1.0) -> void:
	showing = name_
	body.play(clip(name_), loop, speed)


func show_loop(name_: String, speed := 1.0) -> void:
	if showing != name_:
		act(name_, true, speed)


func enter(state_: String, clip_ := "", loop := false) -> void:
	state = state_
	clock = 0.0
	landed_hit = false
	if clip_:
		act(clip_, loop)


func reset(x: float) -> void:
	let_go()
	position = Vector3(x, 0, 0)
	pace = Vector2.ZERO
	hp = 100.0
	safe = 0.0
	fat = 0
	scale = Vector3.ONE
	visible = true
	body.set_flash(0.0)
	face_foe()
	look = facing


func on_floor() -> bool:
	return position.y <= 0.0


func face_foe() -> void:
	facing = 1.0 if foe.position.x >= position.x else -1.0


func gap() -> float:
	return absf(foe.position.x - position.x)


func heavy() -> float:
	return 1.0 + fat * 0.12


func ready_for_ultimate() -> bool:
	return meter >= 100.0


func chest() -> Vector3:
	return position + Vector3(0, 1.15, 0.25)



func tick(delta: float, pad: Dictionary) -> void:
	clock += delta
	safe -= delta
	body.fat = move_toward(body.fat, fat / 3.0, delta * 2.0)
	match state:
		"free": walk(pad)
		"hit": swing(delta, pad)
		"dive": dive()
		"block":
			pace.x = move_toward(pace.x, 0, delta * 40)
			if clock > stun and not pad.away:
				go_free()
		"hurt":
			pace.x = move_toward(pace.x, 0, delta * 22)
			if clock > stun:
				go_free()
		"lying":
			pace.x = move_toward(pace.x, 0, delta * 20)
			if clock > 0.5:
				enter("getup", "getup")
		"getup":
			if clock > 0.28:
				safe = 0.7
				go_free()
		"eat":
			pace.x = 0
			if clock > 0.34:
				go_free()
	travel(delta)


func go_free() -> void:
	enter("free")
	showing = ""


func walk(pad: Dictionary) -> void:
	var way: float = pad.way
	pad.away = way != 0.0 and signf(way) == -signf(foe.position.x - position.x)
	if on_floor():
		pace.x = way * RUN / heavy()
		if way == 0.0:
			face_foe()
			show_loop("stand")
		else:
			facing = way
			show_loop("run", 1.0 / heavy())
		if pad.away and foe.state in ["hit", "dive"] and gap() < 3.6:
			face_foe()
			pace.x = 0
			stun = 0.12
			return enter("block", "block")
		if pad.up:
			pace.y = JUMP
			position.y = 0.01
			act("jump")
			hopped.emit(self, true)
		elif pad.down:
			face_foe()
			if ready_for_ultimate():
				wants_ultimate.emit(self)
			else:
				start_hit(0)
	else:
		pace.x = lerpf(pace.x, way * RUN, 0.08)
		if pad.down:
			face_foe()
			enter("dive", "dive")
			pace = Vector2(facing * clampf(gap() * 3.2, 3.0, 10.0), 3.0)


func start_hit(step_: int) -> void:
	step = step_
	queued = false
	enter("hit", "hit_%d" % (step + 1))


func move_now() -> Dictionary:
	return KIT[who].hits[step]


# Shortly before the hit lands you slide towards the other one, so punches connect.
func swing(delta: float, pad: Dictionary) -> void:
	var move := move_now()
	queued = queued or pad.down
	if clock < move.at:
		pace.x = facing * clampf((gap() - CLOSE) / 0.07, 0.0, 26.0) if clock > move.at - 0.07 and gap() < 4.0 else 0.0
	else:
		pace.x = move_toward(pace.x, 0, delta * 160)
		if not landed_hit:
			landed_hit = true
			strike.emit(self, step)
	if state == "hit" and clock > move.end:
		if queued and step < 2:
			face_foe()
			start_hit(step + 1)
		else:
			go_free()


func dive() -> void:
	if clock > KIT[who].dive:
		pace.y = -17.0
		if not landed_hit and gap() < 1.7 and position.y - foe.position.y < 1.6:
			landed_hit = true
			strike.emit(self, 3)
	if state == "dive" and on_floor() and clock > 0.05:
		bumped.emit(self, 9.0)
		enter("hurt", "land")
		stun = 0.22
		pace.x = 0


# Returns what happened: "miss", "block", "hurt" or "launch".
func receive(hurt: float, way: float, launch: bool) -> String:
	if safe > 0.0 or state in ["launched", "lying", "getup", "script"]:
		return "miss"
	facing = -way
	if state == "block":
		hp -= hurt * 0.15
		pace.x = way * 7.0
		clock = 0.0
		stun = 0.2
		return "block"
	hp -= hurt
	meter = minf(meter + hurt * 0.8, 100.0)
	if launch or not on_floor():
		throw(way * 10.0 / heavy(), 10.5 / heavy())
		return "launch"
	pace.x = way * 4.5
	enter("hurt", "hurt_a" if randi() % 2 else "hurt_b")
	stun = 0.36
	return "hurt"


# Scenes move fighters only through this, so an old movement can never pull them away later.
func pull() -> Tween:
	let_go()
	drag = create_tween()
	return drag


func let_go() -> void:
	if drag:
		drag.kill()


func throw(x: float, y: float) -> void:
	let_go()
	pace = Vector2(x, y)
	position.y = maxf(position.y, 0.02)
	enter("launched", "launched", true)


func travel(delta: float) -> void:
	if state == "script":
		return
	position.x += pace.x * delta
	if absf(position.x) > WALL:
		position.x = signf(position.x) * WALL
		if state == "launched" and absf(pace.x) > 5.0:
			pace = Vector2(-pace.x * 0.45, 7.0)
			bumped.emit(self, 12.0)
		else:
			pace.x = 0.0
	if position.y != 0.0 or pace.y > 0.0:
		pace.y -= gravity * delta
		position.y += pace.y * delta
		if position.y <= 0.0:
			land()


func land() -> void:
	var fall := -pace.y
	position.y = 0.0
	pace.y = 0.0
	if state == "launched":
		bumped.emit(self, fall)
		enter("lying", "lying")
	elif state == "free":
		showing = ""
		hopped.emit(self, false)


func _process(delta: float) -> void:
	look = move_toward(look, facing, delta * 16.0)
	body.side = facing
	body.rotation_degrees.y = look * 65.0

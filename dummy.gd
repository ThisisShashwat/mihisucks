extends RefCounted
# Plays the training dummy. It decides only a few times per second, so it can be beaten, and gets better every round.

const LEVELS := [
	{think = 0.2, hit = 0.65, block = 0.25, rest = 0.8, mash = 4.5},
	{think = 0.16, hit = 0.75, block = 0.4, rest = 0.5, mash = 5.5},
	{think = 0.13, hit = 0.85, block = 0.5, rest = 0.35, mash = 6.5},
]

var think_in := 0.0
var rest := 0.0  # Stands back for a moment, so the player gets a turn.
var way := 0.0
var guard := false
var foe_was := ""
var was := ""
var mashed := 0.0


func press(me: Node3D, round_: int, delta: float) -> Dictionary:
	var level: Dictionary = LEVELS[clampi(round_ - 1, 0, 2)]
	var foe: Node3D = me.foe
	var toward := signf(foe.position.x - me.position.x)
	var pad := {way = way, up = false, down = false, away = false}
	think_in -= delta
	rest -= delta
	if foe.state != foe_was and foe.state in ["hit", "dive"]:
		guard = randf() < level.block
	if was == "hit" and me.state == "free" or was == "getup":
		rest = level.rest * randf_range(0.5, 1.2)
	foe_was = foe.state
	was = me.state
	if guard and foe.state in ["hit", "dive"]:
		pad.way = -toward
		return pad
	if think_in > 0.0:
		return pad
	think_in = level.think * randf_range(0.7, 1.3)
	var near: bool = me.gap() < 2.1
	if rest > 0.0 or foe.state in ["lying", "getup", "launched"]:
		way = -toward if near and randf() < 0.6 else 0.0
	elif near:
		way = 0.0
		pad.down = randf() < level.hit
	else:
		way = toward
		pad.up = me.gap() > 2.6 and randf() < 0.08
		pad.down = not me.on_floor() and me.gap() < 3.0
	if me.state == "hit":
		pad.down = randf() < level.hit
	pad.way = way
	return pad


# How many times it pressed since the last call, while both mash.
func mash(round_: int, delta: float) -> int:
	mashed += LEVELS[clampi(round_ - 1, 0, 2)].mash * randf_range(0.6, 1.4) * delta
	var times := int(mashed)
	mashed -= times
	return times

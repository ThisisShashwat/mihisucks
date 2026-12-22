extends Control
# Before the first match: four things to try, about 15 seconds, nobody loses life. SPACE skips it.

const PATIENCE := 8.0  # A lesson ends by itself, so nobody gets stuck.
const LESSONS := [
	{apart = 3.2, mihi = "combo", meghana = "combo"},
	{apart = 3.2, mihi = "dive", meghana = "dive"},
	{apart = 0.9, mihi = "hit", meghana = "block"},
	{apart = 0.9, mihi = "block", meghana = "hit"},
]
const WORDS := {combo = "HIT 3 TIMES", dive = "JUMP, THEN HIT", hit = "HIT!", block = "HOLD = BLOCK"}
const KEYS := {mihi = {up = "W", down = "S", away = "A"}, meghana = {up = "↑", down = "↓", away = "→"}}

var main: Node
var off := false  # Only tests set this.
var number := 0
var done := {mihi = false, meghana = false}


# True when the match can start, false when somebody went back to the title.
func run() -> bool:
	if off:
		return true
	main.state = "lesson"
	main.title.visible = false
	main.cam.release()
	visible = true
	for i in LESSONS.size():
		number = i
		if not await teach(LESSONS[i]):
			break
	visible = false
	return main.state == "lesson"


func teach(lesson: Dictionary) -> bool:
	done = {mihi = false, meghana = false}
	main.mihi.reset(-lesson.apart)
	main.meghana.reset(lesson.apart)
	main.ui.flash(0.12)
	for who in main.both:
		who.go_free()
	var left := PATIENCE
	while left > 0.0 and not (done.mihi and done.meghana):
		await get_tree().process_frame
		if main.state != "lesson" or main.fresh.has(KEY_SPACE):
			return false
		left -= get_process_delta_time()
		for who in main.both:
			who.hp = 100.0
			who.meter = 0.0
			who.safe = 1.0 if lesson.apart > 1.0 else 0.0
			if not done[who.who] and did(who, lesson[who.who]):
				praise(who)
	await main.director.wait(0.7)
	return main.state == "lesson"


func did(who: Node3D, task: String) -> bool:
	match task:
		"combo": return who.state == "hit" and who.step == 2
		"dive": return who.state == "dive"
		"block": return who.state == "block"
	return who.foe.state == "block"


func praise(who: Node3D) -> void:
	done[who.who] = true
	main.sound.play("star", 1.0 if who == main.mihi else 1.2)
	main.fx.spark(main.Fx.RING, who.chest(), 2.6, main.ui.TINT[who.who], 0.3)


# Every key of the task and if it is done already.
func steps(who: Node3D, task: String) -> Array:
	var keys: Dictionary = KEYS[who.who]
	match task:
		"combo": return range(3).map(func(k): return [keys.down, who.state == "hit" and who.step >= k])
		"dive": return [[keys.up, not who.on_floor()], [keys.down, who.state == "dive"]]
		"block": return [[keys.away, false]]
	return [[keys.down, false]]


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var ui: Node = main.ui
	for i in 2:
		var who: Node3D = main.both[i]
		var x := 420.0 + i * 1080.0
		if done[who.who]:
			ui.text(self, "NICE!", Vector2(x, 230), 150, ui.TINT[who.who])
			continue
		var task: String = LESSONS[number][who.who]
		var keys := steps(who, task)
		ui.text(self, WORDS[task], Vector2(x, 125), 90, Color.WHITE)
		for k in keys.size():
			var press: bool = keys[k][1] or fmod(ui.beat + k * 0.15, 0.7) < 0.15
			ui.key(self, Vector2(x + (k - (keys.size() - 1) / 2.0) * 135, 215), keys[k][0], ui.TINT[who.who], 1.35, press)
	ui.text(self, "SPACE = SKIP", Vector2(960, 1040), 50, Color.WHITE)

extends Control
# Before the match two dummies show how to play, about 12 seconds. SPACE skips it, or JUMP on every phone.

# time = when a button goes down. keys: up, down, away (away is held until the scene ends).
const SCENES := [
	{words = "HIT 3 TIMES = COMBO", apart = 0.9, long = 2.4, left = [["down", 0.3], ["down", 0.5], ["down", 0.75]], right = []},
	{words = "JUMP + HIT = DIVE", apart = 1.6, long = 2.3, left = [["up", 0.3], ["down", 0.7]], right = []},
	{words = "HOLD AWAY = BLOCK", apart = 0.9, long = 2.5, left = [["down", 0.6], ["down", 0.8], ["down", 1.5]], right = [["away", 0.3]]},
	{words = "EAT = LIFE + POWER", apart = 1.7, long = 1.9, left = [["toward", 0.2]], right = []},
	{words = "BAR FULL? HIT = ULTIMATE!", apart = 2.4, long = 2.1, left = [["down", 0.5]], right = []},
]
const NAMES := {up = "JUMP", down = "HIT", away = "AWAY ▶", toward = "MOVE ▶"}

var main: Node
var off := false  # Only tests set this.
var number := 0
var clock := 0.0
var pressed := {}
var skips := [false, false]


# True when the match can start, false when somebody went back to the menu.
func run() -> bool:
	if off:
		return true
	var were := [main.mihi.dummy, main.meghana.dummy]
	skips = [false, false]
	number = 0
	clock = 0.0
	main.state = "lesson"
	main.title.visible = false
	main.cam.release()
	for who in main.both:
		who.dress(true)
	visible = true
	for i in SCENES.size():
		number = i
		if not await show_scene(SCENES[i]):
			break
	visible = false
	main.clear_chocolates()
	main.mihi.body.go_super(false)
	main.stage.mood("sunset", 0.2)
	for i in 2:
		main.both[i].dress(were[i])
		main.both[i].reset(-3.2 if i == 0 else 3.2)
	main.ui.flash(0.15)
	return main.state == "lesson"


# Everybody with a phone has to want it. The first second does not count, they may still be tapping.
func skip(i: int, key: String) -> void:
	if key == "up" and (number > 0 or clock > 1.0):
		skips[i] = true


func skipped() -> bool:
	var here: Array = main.phones.here
	return main.fresh.has(KEY_SPACE) or (here[0] or here[1]) and (skips[0] or not here[0]) and (skips[1] or not here[1])


func show_scene(scene: Dictionary) -> bool:
	clock = 0.0
	pressed = {}
	main.clear_chocolates()
	main.mihi.reset(-scene.apart)
	main.meghana.reset(scene.apart)
	main.ui.flash(0.1)
	main.sound.play("pop")
	for who in main.both:
		who.meter = 0.0
		who.go_free()
	if number == 3:
		main.drop_chocolate(0.0, 0.6)
	var last := number == SCENES.size() - 1
	while clock < scene.long:
		await get_tree().process_frame
		if main.state != "lesson" or skipped():
			return false
		clock += get_process_delta_time()
		if number == 3:
			main.run_chocolates(0.0)
		if last and clock > 0.5 and not pressed.has("super"):
			pressed.super = true
			power_up()
	return main.state == "lesson"


# Only the start of an ultimate, the real one is a surprise.
func power_up() -> void:
	main.mihi.enter("script", "burst")
	main.mihi.body.go_super(true)
	main.stage.mood("gas", 0.1)
	main.ui.impact_frames(main.ui.TINT.mihi)
	main.sound.play("smash")
	main.sound.play("charge", 1.2)
	main.cam.shake = 1.2
	main.fx.impact(main.mihi.chest(), main.ui.TINT.mihi, true)
	main.fx.crater(main.mihi.position, 4.0)
	main.fx.chunks(main.mihi.chest(), 20, 9.0, main.Fx.STRAW)
	main.ui.menace("ゴ", main.ui.TINT.mihi, 6, 0.8)


# The buttons the dummies press right now.
func pad(who: Node3D) -> Dictionary:
	var now := {way = 0.0, up = false, down = false, away = false}
	var toward := signf(who.foe.position.x - who.position.x)
	var script: Array = SCENES[number].left if who == main.mihi else SCENES[number].right
	for i in script.size():
		var name_ := "%s%d" % [who.who, i]
		if clock < script[i][1]:
			continue
		match script[i][0]:
			"away": now.way = -toward if who.foe.state in ["hit", "dive"] else 0.0
			"toward": now.way = toward if main.chocolates else 0.0
			var key when not pressed.has(name_) and number < SCENES.size() - 1:
				now[key] = true
		pressed[name_] = true
	return now


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var ui: Node = main.ui
	var scene: Dictionary = SCENES[number]
	ui.text(self, scene.words, Vector2(960, 150), 130, Color.WHITE)
	var script: Array = scene.left + scene.right
	for i in script.size():
		var at := Vector2(960 + (i - (script.size() - 1) / 2.0) * 330, 250)
		var on: bool = clock > script[i][1]
		var tint: Color = ui.TINT.meghana if i >= scene.left.size() else ui.TINT.mihi
		draw_style_box(ui.plate(Color("180a24"), 20), Rect2(at - Vector2(152, 52), Vector2(304, 116)))
		draw_style_box(ui.plate(tint if on else Color.WHITE, 16), Rect2(at - Vector2(144, 44 if not on else 34), Vector2(288, 88)))
		draw_string(ui.font, at + Vector2(-144, 26 if not on else 36), NAMES[script[i][0]].replace("▶", ">" if ui.plain else "▶"), HORIZONTAL_ALIGNMENT_CENTER, 288, 68, Color("180a24"))
	if number == SCENES.size() - 1:
		draw_style_box(ui.plate(Color("180a24"), 12), Rect2(660, 330, 600, 50))
		draw_style_box(ui.plate(ui.TINT.mihi if fmod(ui.beat, 0.16) < 0.08 else Color.WHITE, 8), Rect2(668, 338, 584 * clampf(clock / 0.45, 0.02, 1.0), 34))
	for i in SCENES.size():
		draw_circle(Vector2(960 + (i - 2) * 44, 960), 12, Color("ffcf3a") if i <= number else Color("180a24"))
	ui.text(self, "SPACE = SKIP" if not ui.phone_mode else "BOTH PRESS JUMP = SKIP" if skips == [false, false] else "ONE MORE JUMP = SKIP", Vector2(960, 1040), 50, Color.WHITE)

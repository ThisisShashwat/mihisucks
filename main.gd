extends Node3D
# The match: title, intro, rounds, first to two. Reads the keys and decides what hits do.

const Build := preload("res://build.gd")
const Fighter := preload("res://fighter.gd")
const Fx := preload("res://fx.gd")
const GOAL := 2
const KEYS := {
	mihi = {left = KEY_A, right = KEY_D, up = KEY_W, down = KEY_S},
	meghana = {left = KEY_LEFT, right = KEY_RIGHT, up = KEY_UP, down = KEY_DOWN},
}

var stage := preload("res://stage.gd").new()
var fx := Fx.new()
var cam := preload("res://camera.gd").new()
var ui := preload("res://screen.gd").new()
var sound := preload("res://sound.gd").new()
var director := preload("res://director.gd").new()
var events := preload("res://events.gd").new()
var mihi := Fighter.new("mihi")
var meghana := Fighter.new("meghana")
var both := [mihi, meghana]
var shadows: Array = []
var state := "menu"  # menu, title, lesson, busy, fight, over
var mode := "pvp"  # pvp = two players, pve = one player against the training dummy
var ready_up := {mihi = false, meghana = false}
var fresh := {}  # Keys that went down since the last tick.
var bot: Callable  # Only tests set this: bot.call(fighter) returns a pad.
var chocolates: Array = []
var chocolate_in := 4.0
var clash_in := 0.0
var round_ := 1
var round_time := 0.0  # Hits get stronger the longer a round takes, so a match stays under two minutes.
var over_time := 0.0
var alone_for := 0.0  # Seconds without any phone or key, while the QR code is in use.
var title := Control.new()
var tutorial := preload("res://tutorial.gd").new()
var menu := preload("res://menu.gd").new()
var brain := preload("res://dummy.gd").new()
var phones := preload("res://phones.gd").new()
var host := preload("res://host.gd").new()


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("ffdc80"))
	for node in [stage, fx, mihi, meghana, cam, sound, director, events, ui]:
		add_child(node)
	mihi.foe = meghana
	meghana.foe = mihi
	cam.fighters = both
	ui.fighters = both
	for name_ in ["main", "mihi", "meghana", "fx", "cam", "stage", "ui", "sound"]:
		director.set(name_, self if name_ == "main" else get(name_))
	events.main = self
	for who in both:
		who.strike.connect(on_strike)
		who.bumped.connect(on_bump)
		who.hopped.connect(on_hop)
		who.wants_ultimate.connect(ultimate)
		shadows.append(fx.floor_mark(Vector3.ZERO, 1.7, Color(0.1, 0.02, 0.08, 0.45), 0.0))
	tutorial.main = self
	tutorial.visible = false
	ui.add_child(title)
	ui.add_child(tutorial)
	title.draw.connect(draw_title)
	menu.build(ui.font)
	add_child(menu)
	phones.main = self
	add_child(phones)
	host.main = self
	host.build(ui.font, menu.plate)
	add_child(host)
	menu.mode_selected.connect(on_mode_selected)
	show_menu()
	director.warm_up()


# ---------- keys ----------
func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	var code: int = event.physical_keycode
	if code == KEY_ESCAPE and state not in ["busy", "menu"]:
		show_menu()
	if code == KEY_F5 and ui.phone_mode:  # phones/server.py starts it again, the phones stay connected.
		get_tree().quit(7)
	if code == KEY_F11:
		var full := get_window().mode == Window.MODE_FULLSCREEN
		get_window().mode = Window.MODE_WINDOWED if full else Window.MODE_FULLSCREEN
	if state == "over" and code in [KEY_SPACE, KEY_ENTER]:
		start_match()
	tap(code)


func tap(code: int) -> void:
	alone_for = 0.0
	fresh[code] = true
	for who in both:
		if who.dummy:
			continue
		if code == KEYS[who.who].down:
			director.presses[who.who] += 1
		if state == "title" and code == KEYS[who.who].up and not ready_up[who.who]:
			get_ready(who)


# ---------- phones: 0 is mihi, 1 is Meghana ----------
func joined(i: int) -> void:
	sound.play("star", 1.0 + i * 0.2)
	ui.flash(0.1)
	fx.spark(Fx.RING, both[i].chest(), 5, ui.TINT[both[i].who], 0.4)
	if state == "menu" and phones.here[0] and phones.here[1]:
		on_mode_selected("pvp")


# Whoever leaves before the start is not ready any more.
func left(i: int) -> void:
	var who: Node3D = both[i]
	if state == "title" and not both[1 - i].dummy and not who.dummy:
		ready_up[who.who] = false
		who.act("stand", true)


# The phones changed sides. Nobody is ready any more, and against the dummy the choice starts again.
func switched() -> void:
	sound.play("star", 0.8)
	ui.flash(0.12)
	if state == "title" and mode == "pvp" or mode == "pve" and state in ["title", "lesson", "fight", "over"]:
		show_title()


# Everybody walked away: back to the menu with the QR code.
func watch_for_players(delta: float) -> void:
	alone_for = 0.0 if phones.here[0] or phones.here[1] or not phones.picture else alone_for + delta
	if alone_for > 20.0 and state in ["fight", "title"]:
		alone_for = 0.0
		show_menu()


func phone_step(step: int) -> void:
	if state == "menu":
		menu.move(step)


func phone_tap(i: int, key: String) -> void:
	if state == "menu":
		menu.press()
	elif state == "lesson":
		tutorial.skip(i, key)
	elif state == "over":
		if over_time > 1.5:
			if key == "down":
				start_match()
			else:
				show_menu()
	else:
		tap(KEYS[both[i].who][key])


func pad(who: Node3D) -> Dictionary:
	if state == "lesson":
		return tutorial.pad(who)
	if who.dummy:
		return brain.press(who, round_, get_process_delta_time())
	if bot:
		return bot.call(who)
	var k: Dictionary = KEYS[who.who]
	return {way = clampf(float(Input.is_physical_key_pressed(k.right)) - float(Input.is_physical_key_pressed(k.left)) + phones.way(both.find(who)), -1.0, 1.0), up = fresh.has(k.up), down = fresh.has(k.down), away = false}


# ---------- menu and title ----------
func show_menu() -> void:
	show_title()
	state = "menu"
	menu.open()


func on_mode_selected(mode_: String) -> void:
	mode = mode_
	sound.play("taiko")
	ui.flash(0.1)
	show_title()


func show_title() -> void:
	state = "title"
	menu.visible = false
	events.stop()
	ready_up = {mihi = false, meghana = false}
	clear_chocolates()
	ui.clear_words()
	ui.letterbox(false)
	ui.bars.visible = false
	title.visible = true
	stage.mood("sunset", 0.3)
	for i in 2:
		both[i].dress(false)
		both[i].reset(-1.9 if i == 0 else 1.9)
		both[i].enter("script", "stand", true)
		both[i].meter = 0.0
	cam.cut(Vector3(0, 0.75, 6.4), Vector3(0, 1.75, 0), 44, 0)


func get_ready(who: Node3D) -> void:
	ready_up[who.who] = true
	who.act("intro")
	sound.play("taiko")
	ui.flash(0.1)
	fx.spark(Fx.RING, who.chest(), 5, ui.TINT[who.who], 0.4)
	if mode == "pve":
		await director.wait(0.35)
		become_dummy(who.foe)
	if ready_up.mihi and ready_up.meghana:
		state = "busy"
		await director.wait(1.0 if mode == "pvp" else 1.7)
		if await tutorial.run():
			start_match()


# The one nobody plays turns into straw and burlap.
func become_dummy(who: Node3D) -> void:
	ready_up[who.who] = true
	who.dress(true)
	who.act("intro")
	sound.play("pop", 0.7)
	sound.play("smash")
	cam.shake = 0.8
	ui.flash(0.15)
	fx.impact(who.chest(), Color("ffcf3a"), true)
	fx.chunks(who.chest(), 26, 9.0, Fx.STRAW)
	fx.puff(who.chest(), Color("e8c56a"), 0.5, 9, 1.6)


func draw_title() -> void:
	var wob := sin(ui.beat * 3.0) * 6.0
	title.draw_set_transform(Vector2(960, 232), deg_to_rad(-4.0 + wob * 0.1), Vector2.ONE)
	title.draw_string_outline(ui.font, Vector2(-900, 70), "MIHITOWN", HORIZONTAL_ALIGNMENT_CENTER, 1800, 265, 60, Color("180a24"))
	title.draw_string_outline(ui.font, Vector2(-900, 70), "MIHITOWN", HORIZONTAL_ALIGNMENT_CENTER, 1800, 265, 26, Color("ff3b3b"))
	title.draw_string(ui.font, Vector2(-900, 70), "MIHITOWN", HORIZONTAL_ALIGNMENT_CENTER, 1800, 265, Color("ffcf3a"))
	title.draw_set_transform(Vector2.ZERO)
	draw_code()
	if state == "menu":
		return
	var alone := mode == "pve"
	if alone and not ready_up.mihi and not ready_up.meghana:
		ui.text(title, "WHO ARE YOU?", Vector2(960, 935), 90, Color("ffcf3a"))
		ui.text(title, "THE OTHER ONE IS THE DUMMY", Vector2(960, 1010), 50, Color.WHITE)
	for i in 2:
		var who: String = both[i].who
		var x := 330.0 + i * 1260.0
		var tint: Color = ui.TINT[who]
		var keys: Array = [["W", "A", "S", "D"], ["↑", "←", "↓", "→"]][i]
		if ready_up[who]:
			ui.text(title, "DUMMY!" if both[i].dummy else "READY!", Vector2(x, 900), 130, tint)
			continue
		if ui.phone_mode:
			if phones.here[i]:
				ui.phone(title, Vector2(x, 790), "jump", tint, 1.5, fmod(ui.beat, 0.6) < 0.2)
				ui.text(title, "PRESS JUMP!", Vector2(x, 1010), 100, tint)
			elif not (alone and phones.here[1 - i]):
				ui.text(title, "SCAN!", Vector2(x, 900), 130, Color.WHITE)
			continue
		ui.key(title, Vector2(x, 800), keys[0], tint, 1.1, fmod(ui.beat, 0.8) < 0.2)
		for k in 3:
			ui.key(title, Vector2(x - 110 + k * 110, 910), keys[1 + k], tint, 1.1)
		ui.text(title, "JUMP = ME!" if alone else "JUMP = READY", Vector2(x, 725), 50, Color.WHITE)
		ui.text(title, "HIT", Vector2(x, 1025), 50, tint)


func draw_code() -> void:
	if not phones.picture:
		if ui.phone_mode:
			ui.text(title, "QR CODE COMING, UP TO 30 SECONDS", Vector2(960, 620), 60, Color.WHITE)
		return
	const SIZE := 430.0
	var at := Vector2(960 - SIZE / 2.0, 395)
	title.draw_style_box(ui.plate(Color("180a24"), 26), Rect2(at - Vector2(16, 16), Vector2(SIZE + 32, SIZE + 32)))
	title.draw_style_box(ui.plate(Color("ffcf3a"), 20), Rect2(at - Vector2(8, 8), Vector2(SIZE + 16, SIZE + 16)))
	title.draw_texture_rect(phones.picture, Rect2(at, Vector2(SIZE, SIZE)), false)
	var someone: bool = phones.here[0] or phones.here[1]
	ui.text(title, "◀ ▶ = CHOOSE, HIT = START" if state == "menu" and someone else "SCAN = YOUR PHONE IS THE CONTROLLER", Vector2(960, 895), 50, Color.WHITE)


# ---------- match ----------
func start_match() -> void:
	state = "busy"
	title.visible = false
	menu.visible = false
	ui.clear_words()
	ui.wins = [0, 0]
	round_ = 1
	for who in both:
		who.meter = 0.0
	mihi.reset(-3.2)
	meghana.reset(3.2)
	if not sound.music.playing:
		sound.music.play()
	await director.intro()
	start_round()


func start_round() -> void:
	state = "busy"
	clear_chocolates()
	mihi.reset(-3.2)
	meghana.reset(3.2)
	events.reset()
	ui.shown = [100.0, 100.0]
	for who in both:
		who.enter("script")
	await director.start_round(round_)
	for who in both:
		who.go_free()
	chocolate_in = 4.0
	clash_in = 0.0
	round_time = 0.0
	fresh.clear()
	state = "fight"


func _process(delta: float) -> void:
	title.queue_redraw()
	watch_for_players(delta)
	for i in 2:
		var who: Node3D = both[i]
		shadows[i].position = Vector3(who.position.x, 0.03, who.position.z)
		shadows[i].scale = Vector3.ONE * clampf(1.9 - who.position.y * 0.25, 0.3, 1.9) * who.scale.x
		shadows[i].visible = who.visible
	if state == "over":
		over_time += delta
		if over_time > 25.0:  # Everybody left.
			show_menu()
	if ui.mash_bar.visible:
		for who in both:
			if who.dummy:
				director.presses[who.who] += brain.mash(round_, delta / Engine.time_scale)
	if state not in ["fight", "lesson"]:
		fresh.clear()
		return
	clash_in -= delta
	round_time += delta
	for who in both:
		if state in ["fight", "lesson"]:
			who.tick(delta, pad(who))
	fresh.clear()
	keep_apart()
	if state == "fight":
		run_chocolates(delta)
		events.tick(delta)
		check_end()


func keep_apart() -> void:
	var gap := meghana.position.x - mihi.position.x
	if absf(gap) < 0.85 and mihi.on_floor() and meghana.on_floor() and mihi.state != "lying" and meghana.state != "lying":
		var push := (0.85 - absf(gap)) / 2.0 * (1.0 if gap >= 0.0 else -1.0)
		mihi.position.x = clampf(mihi.position.x - push, -mihi.WALL, mihi.WALL)
		meghana.position.x = clampf(meghana.position.x + push, -mihi.WALL, mihi.WALL)


# move 0 to 2 = combo, 3 = dive.
func on_strike(me: Node3D, move: int) -> void:
	var foe: Node3D = me.foe
	var kit: Dictionary = me.KIT[me.who]
	var heavy := move >= 2
	fx.spark(Fx.SLASH, me.position + Vector3(me.facing * 0.75, [1.25, 1.3, 1.7, 0.9][move], 0.5) * me.scale.x, [2.2, 2.3, 3.4, 3.2][move], ui.TINT[me.who], 0.2, [0.0, 0.5, -0.9, 0.8][move], me.facing)
	sound.play("whoosh", 1.0 if not heavy else 0.75)
	if me.gap() > kit.reach * me.scale.x or absf(foe.position.y - me.position.y) > 1.9 * me.scale.x:
		return
	if state == "fight" and foe.state == "hit" and not foe.landed_hit and foe.clock > 0.03 and clash_in <= 0.0 and move < 3:
		clash_in = 9.0
		play_scene(director.clash)
		return
	var hurt: float = (kit.hits[move].hurt if move < 3 else 8) * me.heavy() * clampf(round_time / 15.0, 1.0, 2.5) * (1.25 if me.scale.x > 1.2 else 1.0)
	var result: String = foe.receive(hurt, me.facing, heavy)
	if result == "miss":
		return
	var at := foe.position + Vector3(-me.facing * 0.3, 1.3, 0.5)
	if result == "block":
		sound.play("block")
		fx.spark(Fx.RING, at, 1.8, Color("8fd8ff"), 0.2)
		me.pace.x = -me.facing * 5.0
		cam.shake = maxf(cam.shake, 0.15)
		return
	me.meter = minf(me.meter + hurt * 1.1, 100.0)
	var big := result == "launch"
	fx.impact(at, ui.TINT[me.who], big)
	if foe.dummy:
		fx.chunks(at, 12 if big else 5, 7.0, Fx.STRAW)
	sound.play("smash" if big else "punch")
	cam.shake = maxf(cam.shake, 0.8 if big else 0.3)
	phones.say(both.find(foe), {buzz = 160 if big else 50})
	director.slow(0.05, 0.13 if big else 0.06)
	foe.body.set_flash(1.0)
	get_tree().create_timer(0.05, true, false, true).timeout.connect(foe.body.set_flash.bind(0.0))
	if big and foe.fat > 0:
		foe.fat -= 1
		sound.play("burp")


func on_bump(who: Node3D, speed: float) -> void:
	if speed < 6.0:
		return
	sound.play("flop")
	cam.shake = maxf(cam.shake, speed * 0.04)
	fx.puff(who.position + Vector3(0, 0.2, 0.2), Color("fff3df"), 0.3, 5, 1.1)
	if who.on_floor():
		fx.crater(who.position, 2.4)
		fx.chunks(who.position, 5, 5.0)
	else:
		fx.spark(Fx.STAR, who.chest(), 2.4, Color.WHITE, 0.2)


func on_hop(who: Node3D, up: bool) -> void:
	if up:
		sound.play("jump", 1.0 if who == mihi else 1.2, -8.0)
	fx.puff(who.position + Vector3(0, 0.1, 0.1), Color("e9cfae"), 0.18, 4, 0.8, 0.3)


func ultimate(me: Node3D) -> void:
	play_scene(director.final_fart if me == mihi else director.domain_expansion)


func play_scene(scene: Callable) -> void:
	if state != "fight":
		return
	state = "busy"
	events.stop()
	ui.clear_words()
	clear_chocolates()
	await scene.call()
	fresh.clear()
	state = "fight"


func check_end() -> void:
	for i in 2:
		var loser: Node3D = both[i]
		if loser.hp <= 0.0:
			ui.wins[1 - i] += 1
			state = "busy"
			events.stop()
			clear_chocolates()
			ui.clear_words()
			await director.knock_out(loser.foe, loser)
			if ui.wins[1 - i] >= GOAL:
				finish(loser.foe)
			else:
				round_ += 1
				start_round()
			return


func finish(winner: Node3D) -> void:
	director.celebrate(winner)
	ui.slam(winner.called(), Vector2(1330, 400), 330 if winner.called() == "MIHI" else 260, ui.TINT[winner.who], 60.0, -5)
	ui.slam("WINS!", Vector2(1360, 680), 300, Color.WHITE, 60.0, -5)
	await director.wait(0.7)
	ui.slam("HIT = AGAIN" if ui.phone_mode else "SPACE = AGAIN", Vector2(1350, 890), 80, Color.WHITE, 60.0, 0)
	ui.slam("JUMP = MENU" if ui.phone_mode else "ESC = MENU", Vector2(1350, 1015), 60, Color("ffcf3a"), 60.0, 0)
	over_time = 0.0
	state = "over"


# ---------- chocolate ----------
func drop_chocolate(x: float, y := 9.0) -> void:
	var bar := Build.model([Build.box(Vector3.ZERO, Vector3(0.5, 0.7, 0.16), Color("6b3a20")), Build.box(Vector3(0, -0.2, 0), Vector3(0.56, 0.42, 0.22), Color("ff4f79")), Build.box(Vector3(0, 0.03, 0), Vector3(0.58, 0.07, 0.24), Color.WHITE)], fx.toon)
	bar.position = Vector3(x, y, 0.1)
	add_child(bar)
	chocolates.append(bar)


func clear_chocolates() -> void:
	for bar in chocolates:
		bar.queue_free()
	chocolates = []


func run_chocolates(delta: float) -> void:
	chocolate_in -= delta
	if chocolate_in <= 0.0:
		chocolate_in = randf_range(5.0, 8.0)
		drop_chocolate(randf_range(-6.0, 6.0))
	for bar in chocolates.duplicate():
		bar.position.y = maxf(bar.position.y - 6.5 * delta, 0.55)
		bar.rotation.y += delta * 4.0
		for who in both:
			if bar in chocolates and who.state in ["free", "hurt"] and absf(who.position.x - bar.position.x) < 0.75 and absf(who.position.y + 0.8 - bar.position.y) < 1.3:
				chocolates.erase(bar)
				bar.queue_free()
				eat(who)


func eat(who: Node3D) -> void:
	who.enter("eat", "eat")
	who.fat = mini(who.fat + 1, 3)
	who.hp = minf(who.hp + 7.0, 100.0)
	who.meter = minf(who.meter + 22.0, 100.0)
	sound.play("eat")
	fx.spark(Fx.RING, who.chest(), 2.6, Color("ffcf3a"), 0.3)


func meteor_landed(x: float) -> void:
	if state != "fight":
		return
	sound.play("boom")
	cam.shake = 1.6
	ui.flash(0.12)
	fx.impact(Vector3(x, 0.6, 0.3), Color("ff8a2b"), true)
	fx.chunks(Vector3(x, 0.5, 0), 26, 12.0)
	fx.crater(Vector3(x, 0, 0), 6.0)
	for who in both:
		if absf(who.position.x - x) < 2.0 and who.position.y < 2.0:
			who.receive(10.0, 1.0 if who.position.x >= x else -1.0, true)
	for i in 3:
		drop_chocolate(x + randf_range(-3, 3), 5.0 + i)

extends Node
# Every scripted moment, written like a storyboard: cut, pose, sound, wait. main.gd waits for them to finish.

const Build := preload("res://build.gd")
const Body := preload("res://body.gd")
const Fx := preload("res://fx.gd")
const GAS := Color("9cff3b")
const PINK := Color("ff3d9a")
const GOLD := Color("ffcf3a")
# Giant letters take a moment to draw the first time. Every big word and its size, so that happens on the title.
const BIG_WORDS := [["ROUND 123 LAST", 230], ["FIGHT!", 330], ["CLASH!", 300], ["HIDDEN TECHNIQUE DOMAIN EXPANSION", 130], ["FINAL FART!!", 260], ["SPLAT!", 210], ["BLOCKED!", 200], ["MEGHACLUB", 280], ["CLAP! MIHI", 330], ["K.O.!", 400], ["MIHI MEGHANA", 230], ["MEGHANA", 260], ["WINS!", 300], ["CHOCOLATE THIEF QUEEN STICK 100% STRAW, FEAR", 78], ["DUMMY", 230], ["DUMMY", 260], ["GIANT DUMMY", 190], ["CHOCOLATE RAIN BIG HEADS MOON GRAVITY TURBO MIHI METEOR!", 190]]

var main: Node
var mihi: Node3D
var meghana: Node3D
var fx: Node3D
var cam: Camera3D
var stage: Node3D
var ui: CanvasLayer
var sound: Node

var slow_left := 0.0
var pace := 1.0  # Normal game speed. The turbo event changes it.
var presses := {mihi = 0, meghana = 0}
var ghost: Node3D
var ghost_body: Node3D
var hands: Array = []
var dome: MeshInstance3D


func _process(delta: float) -> void:
	var real := delta / Engine.time_scale
	slow_left -= real
	Engine.time_scale = move_toward(Engine.time_scale, pace, real * 12.0) if slow_left <= 0.0 else Engine.time_scale


func slow(scale: float, seconds: float) -> void:
	Engine.time_scale = scale
	slow_left = seconds


func wait(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, false).timeout


# Draws every effect once, tiny, so nothing stutters the first time it is really used.
func warm_up() -> void:
	build_ghost()
	var spot: Vector3 = cam.at
	var things := [fx.quad(Fx.STAR, spot, 0.01, GOLD), fx.tube(spot, spot + Vector3.UP * 0.01, 0.01, 0.0), fx.tube(spot, spot + Vector3.UP * 0.01, 0.01, 1.0)]
	open_dome(spot, 99.0)
	ui.ink.visible = true
	ui.lines.visible = true
	Body.load_faces()
	fx.puff(spot, Color("fff3df"), 0.01, 1, 0.0)
	fx.chunks(spot - Vector3(0, 0, 30), 1, 0.0)
	await wait(0.1)
	for node in things + [dome]:
		node.queue_free()
	ui.ink.visible = false
	ui.lines.visible = false
	for word in BIG_WORDS:
		await warm_word(word[0], word[1], ui.font)
	for size in [110, 150, 200]:
		await warm_word("ゴド", size, ui.kana)


func warm_word(text: String, size: int, letters: Font) -> void:
	var node: Label = ui.label(text, size, Color.WHITE, Color("180a24"), letters)
	node.modulate.a = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(node):
		node.queue_free()


# A point next to someone: x = in front of them, y = up, z = towards the audience.
func by(who: Node3D, offset: Vector3) -> Vector3:
	return who.position + Vector3(offset.x * who.facing, offset.y, offset.z)


func face_shot(who: Node3D, seconds: float, roll := 6.0) -> void:
	var f: float = who.facing
	cam.portrait(who.body.joints.head, Vector3(f * 2.0, -0.3, 2.2), Vector3(f * 1.5, -0.1, 1.7), seconds, 30.0, roll * f)


# Both stand still at fixed places, so every shot fits.
func place(attacker: Node3D, defender: Node3D, apart: float) -> void:
	var way := 1.0 if defender.position.x >= attacker.position.x else -1.0
	for pair in [[attacker, -way], [defender, way]]:
		pair[0].enter("script")
		pair[0].position = Vector3(pair[1] * apart, 0, 0)
		pair[0].pace = Vector2.ZERO
		pair[0].scale = Vector3.ONE
	attacker.face_foe()
	defender.face_foe()
	attacker.look = attacker.facing
	defender.look = defender.facing


func calm_down() -> void:
	stage.mood("sunset", 0.5)
	stage.flare_off()
	cam.rumble = 0.0
	cam.release()
	ui.letterbox(false)
	ui.speed_lines(0.0)


# ---------- before the fight ----------
func intro() -> void:
	ui.letterbox(true)
	place(mihi, meghana, 3.2)
	for scene in [[mihi, "THE CHOCOLATE THIEF", "glint", false], [meghana, "QUEEN OF THE STICK", "whoosh", true]]:
		var who: Node3D = scene[0]
		meghana.visible = who == meghana
		mihi.visible = who == mihi
		stage.mood("gas" if who == mihi else "domain", 0.01)
		who.act("intro")
		var at := by(who, Vector3(0, 1.25, 0))
		cam.cut(at + Vector3(who.facing * 3.4, -0.75, 3.4), at + Vector3(0, 0.1, 0), 40, 7 * who.facing)
		cam.glide(at + Vector3(who.facing * 2.4, -0.95, 3.1), at + Vector3(0, 0.2, 0), 1.5, 38, -4 * who.facing)
		sound.play(scene[2])
		await wait(0.82)
		sound.play("taiko")
		cam.shake = 0.7
		ui.flash(0.15)
		ui.speed_lines(0.8, Color(1, 1, 1, 0.55))
		fx.spark(Fx.RING, who.chest(), 7, ui.TINT[who.who], 0.4)
		fx.puff(who.position - Vector3(0, 0, 0.8), Color("fff3df"), 0.3, 6, 1.5, 0.2)
		ui.name_card(who, "100% STRAW, 0% FEAR" if who.dummy else scene[1], scene[3])
		await wait(1.0)
		ui.speed_lines(0.0)
	mihi.visible = true
	meghana.visible = true


func start_round(number: int) -> void:
	calm_down()
	for who in [mihi, meghana]:
		who.act("stand", true)
	cam.cut(Vector3(0, 0.7, 6.0), Vector3(0, 1.3, 0), 60, 0)
	cam.glide(Vector3(0, 1.8, 9.5), Vector3(0, 1.2, 0), 0.9, 40)
	ui.slam("ROUND %d" % number if number < 3 else "LAST ROUND", Vector2(960, 470), 230, Color.WHITE, 0.45)
	sound.play("gong")
	await wait(0.85)
	ui.slam("FIGHT!", Vector2(960, 500), 330, GOLD, 0.3)
	ui.flash(0.12)
	sound.play("taiko")
	cam.shake = 0.5
	cam.release()


# ---------- both hit at the same moment ----------
func clash() -> void:
	place(mihi, meghana, 0.78)
	ui.impact_frames(Color("ffd23f"))
	stage.mood("clash", 0.05)
	ui.letterbox(true)
	sound.play("smash")
	slow(0.05, 0.22)
	fx.impact(Vector3(0, 1.3, 0.4), GOLD, true)
	cam.cut(Vector3(0, 1.3, 4.6), Vector3(0, 1.3, 0), 50, 8)
	ui.slam("CLASH!", Vector2(960, 260), 300, GOLD, 0.5)
	await wait(0.1)
	for who in [mihi, meghana]:
		who.act("flurry", true, 1.0 if who == mihi else 1.13)
	cam.rumble = 0.25
	ui.speed_lines(0.7, Color(1, 0.9, 0.6, 0.6))
	var seconds := 2.2
	open_mash()
	while seconds > 0.0:
		seconds -= 0.07
		await wait(0.07)
		var share := mash_share(mihi, meghana)
		var x := (share - 0.5) * 3.0
		var swing := (2.2 - seconds) * 0.55 - 0.6
		cam.cut(Vector3(x + sin(swing) * 4.4, 1.0, cos(swing) * 4.4), Vector3(x, 1.35, 0), 48, sin(seconds * 9.0) * 4.0)
		mihi.position.x = x - signf(meghana.position.x - mihi.position.x) * 0.78
		meghana.position.x = x + signf(meghana.position.x - mihi.position.x) * 0.78
		var spot := Vector3(x + randf_range(-0.35, 0.35), randf_range(0.8, 1.9), 0.45)
		fx.spark(Fx.STAR, spot, randf_range(0.9, 1.7), [GOLD, Color("ff6a2b"), Color.WHITE].pick_random(), 0.14, randf() * 6)
		stage.flare(spot, Color("ffb52e"), randf_range(0.4, 1.0))
		sound.play("punch", randf_range(0.9, 1.5), -7)
	var winner := close_mash(mihi, meghana)
	var loser: Node3D = winner.foe
	winner.act("hit_3")
	loser.act("hurt_a")
	await wait(0.17)
	finish_blow(winner, loser, 16.0)


func finish_blow(winner: Node3D, loser: Node3D, hurt: float) -> void:
	ui.impact_frames()
	sound.play("smash")
	slow(0.08, 0.2)
	fx.impact(loser.chest(), ui.TINT[winner.who], true)
	calm_down()
	winner.go_free()
	loser.go_free()
	loser.safe = 0.0
	loser.hp -= hurt
	loser.throw(winner.facing * 13.0, 11.0)


func open_mash() -> void:
	presses = {mihi = 0, meghana = 0}
	ui.mash_share = 0.5
	ui.mash_bar.visible = true


func mash_share(left: Node3D, right: Node3D) -> float:
	var share := clampf(0.5 + (presses[left.who] - presses[right.who]) * 0.035, 0.06, 0.94)
	ui.mash_share = lerpf(ui.mash_share, share if left == mihi else 1.0 - share, 0.4)
	return share


# The attacker wins a tie.
func close_mash(attacker: Node3D, defender: Node3D) -> Node3D:
	ui.mash_bar.visible = false
	return attacker if presses[attacker.who] >= presses[defender.who] else defender


# ---------- mihi: HIDDEN TECHNIQUE, FINAL FART ----------
func final_fart() -> void:
	place(mihi, meghana, 3.3)
	var f: float = mihi.facing
	ui.letterbox(true)
	sound.duck(true)
	# 1. The glasses flash.
	stage.mood("tense", 0.05)
	mihi.act("charge")
	mihi.body.hold_face = "glint"
	meghana.act("stand", true)
	face_shot(mihi, 0.9)
	sound.play("glint")
	ui.flash(0.25)
	await wait(0.18)
	lens_glint(mihi, Color.WHITE)
	await wait(0.2)
	ui.slam("HIDDEN TECHNIQUE", Vector2(960, 880), 130, Color.WHITE, 0.6, -3)
	await wait(0.65)
	# 2. Power up: hair goes super, the arena shakes.
	mihi.body.hold_face = ""
	mihi.act("burst")
	cam.cut(by(mihi, Vector3(2.0, 0.35, 3.6)), by(mihi, Vector3(0, 1.5, 0)), 50, -8 * f)
	cam.glide(by(mihi, Vector3(1.2, 0.25, 4.4)), by(mihi, Vector3(0, 1.75, 0)), 1.4, 58, 5 * f)
	sound.play("charge")
	await wait(0.13)
	stage.mood("gas", 0.12)
	mihi.body.go_super(true)
	ui.impact_frames(GAS)
	sound.play("smash")
	cam.rumble = 0.16
	var aura := make_aura(mihi, GAS)
	fx.impact(mihi.position + Vector3(0, 0.3, 0.3), GAS, true)
	fx.crater(mihi.position, 4.5)
	ui.menace("ゴ", GAS, 8, 0.9)
	var rocks := float_rocks(mihi.position)
	for i in 5:
		fx.spark(Fx.RING, mihi.position + Vector3(0, 0.6, 0), 6.0, GAS, 0.4)
		stage.flare(mihi.chest(), GAS, 0.7 + (i % 2) * 0.5)
		await wait(0.18)
	# 3. He turns round. She understands.
	mihi.act("aim")
	cam.cut(by(meghana, Vector3(-1.5, 2.1, 2.2)), by(mihi, Vector3(0, 1.0, 0)), 34, 4 * f)
	cam.glide(by(meghana, Vector3(-0.4, 1.7, 1.5)), by(mihi, Vector3(0, 1.0, 0)), 0.7, 26, -3 * f)
	sound.play("boing", 0.8)
	await wait(0.55)
	meghana.act("brace")
	face_shot(meghana, 0.5, -8)
	sound.play("squeak", 1.3)
	await wait(0.45)
	# 4. Charging.
	mihi.act("strain")
	var butt := by(mihi, Vector3(0.4, 0.85, 0.12))
	cam.cut(by(mihi, Vector3(2.6, 0.7, 2.7)), butt + Vector3(-f * 0.3, 0.25, 0), 44, 6 * f)
	cam.glide(by(mihi, Vector3(1.9, 0.6, 2.3)), butt + Vector3(-f * 0.3, 0.25, 0), 0.9, 40, -4 * f)
	mihi.body.shiver = 1.0
	sound.play("charge", 1.35)
	ui.speed_lines(0.75, Color(0.7, 1, 0.4, 0.5))
	var orb := make_orb(butt)
	for i in 9:
		orb.scale = Vector3.ONE * (0.12 + i * 0.05 + (i % 2) * 0.05)
		stage.flare(butt, GAS, 0.6 + i * 0.12)
		fx.puff(butt, GAS, 0.12, 2, 0.5)
		await wait(0.1)
	# 5. FIRE.
	mihi.body.shiver = 0.0
	mihi.act("fire", true)
	ui.impact_frames(GAS)
	ui.flash(0.2)
	sound.play("boom")
	sound.play("beam")
	ui.slam("FINAL FART!!", Vector2(960, 230), 260, GAS, 1.0, -5)
	cam.rumble = 0.3
	var front := butt
	var gas: MeshInstance3D = fx.tube(butt, butt + Vector3(f * 0.1, 0, 0), 0.5, 0.0)
	var heart: MeshInstance3D = fx.tube(butt, butt + Vector3(f * 0.1, 0, 0), 0.24, 1.0)
	open_mash()
	var start := meghana.position.x
	var seconds := 0.0
	while seconds < 2.1:
		await get_tree().process_frame
		seconds += get_process_delta_time()
		var share := mash_share(mihi, meghana)
		var wide := 0.32 + share * 0.34 + sin(seconds * 40.0) * 0.05
		meghana.position.x = start + f * (seconds * 0.7 + (share - 0.5) * 1.6)
		front = front.lerp(by(meghana, Vector3(0.95, 1.2, 0)), 0.25)
		orb.scale = Vector3.ONE * (wide * 1.15)
		fx.lay(gas, butt, front, wide)
		fx.lay(heart, butt, front, wide * 0.45)
		cam.cut(Vector3(lerpf(butt.x, front.x, 0.5) + sin(seconds * 1.2) * f, 1.5 - seconds * 0.35, 9.4 - seconds * 0.5), Vector3(lerpf(butt.x, front.x, 0.52), 1.35, 0), 44, sin(seconds * 5.0) * 4.0)
		stage.flare(front, GAS, 1.0 + randf() * 0.6)
		if randf() < 0.35:
			fx.puff(front, [GAS, Color("5fd11f"), Color("d8ff8a")].pick_random(), 0.26, 2, 1.7)
			fx.spark(Fx.STAR, front, 1.8, Color.WHITE, 0.12, randf() * 6)
	var won := close_mash(mihi, meghana) == mihi
	# 6. Boom.
	for node in [gas, heart, orb, aura, rocks]:
		node.queue_free()
	mihi.body.go_super(false)
	mihi.act("aim")
	await big_boom(meghana, GAS)
	if won:
		await splat_on_screen(meghana)
	hurt_after(mihi, meghana, 42.0 if won else 16.0, won)


# A little star on the edge of the glasses.
func lens_glint(who: Node3D, color: Color) -> void:
	var head: Node3D = who.body.joints.head
	fx.spark(Fx.GLINT, head.global_transform * Vector3(who.facing * 0.3, 0.56, 0.5), 0.55, color, 0.45, 0.3)


func make_aura(who: Node3D, tint: Color) -> MeshInstance3D:
	var aura: MeshInstance3D = fx.quad(Fx.AURA, who.position + Vector3(0, 1.75, -0.35), 1.0, Color(tint, 0.9))
	aura.scale = Vector3(3.4, 4.2, 1)
	return aura


func make_orb(at: Vector3) -> MeshInstance3D:
	var orb := MeshInstance3D.new()
	orb.mesh = SphereMesh.new()
	orb.mesh.radius = 1.0
	orb.mesh.height = 2.0
	orb.material_override = ShaderMaterial.new()
	orb.material_override.shader = preload("res://shaders/beam.gdshader")
	orb.position = at
	fx.add_child(orb)
	return orb


func float_rocks(around: Vector3) -> Node3D:
	var all := Node3D.new()
	fx.add_child(all)
	for i in 14:
		var s := randf_range(0.1, 0.32)
		var rock := Build.model([Build.box(Vector3.ZERO, Vector3(s, s * 0.8, s), Fx.CHOCOLATE.pick_random())], fx.toon)
		rock.position = around + Vector3(randf_range(-3, 3), 0, randf_range(-1.8, 1.4))
		all.add_child(rock)
		var tween := rock.create_tween().set_parallel()
		tween.tween_property(rock, "position:y", randf_range(1.2, 4.0), 1.4).set_delay(randf() * 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(rock, "rotation", Vector3(randf() * 6, randf() * 6, 0), 1.7)
	return all


func big_boom(victim: Node3D, tint: Color) -> void:
	var at: Vector3 = victim.chest()
	ui.speed_lines(0.0)
	stage.mood("white", 0.03)
	ui.impact_frames(tint, 5)
	sound.play("boom", 0.8)
	slow(0.1, 0.25)
	cam.rumble = 0.0
	cam.shake = 2.0
	cam.cut(Vector3(at.x * 0.5, 2.4, 13.0), Vector3(at.x * 0.6, 2.0, 0), 44, 0)
	victim.visible = false
	fx.impact(at, tint, true)
	for i in 3:
		fx.spark(Fx.RING, at, 9.0 + i * 5.0, [tint, Color.WHITE, GOLD][i], 0.5 + i * 0.12)
		fx.spark(Fx.STAR, at, 6.0 + i * 3.0, [Color.WHITE, tint, GOLD][i], 0.35 + i * 0.1, i)
	for color in [tint, Color("fff3df"), tint.darkened(0.3)]:
		fx.puff(at, color, 1.3, 7, 3.6, 1.0)
	fx.chunks(at, 24, 13.0)
	fx.crater(victim.position, 6.0)
	await wait(0.16)
	stage.mood("sunset", 0.6)
	await wait(0.45)


# The victim flies into the camera, sticks to it, and slides down.
func splat_on_screen(victim: Node3D) -> void:
	sound.play("fly", 1.4)
	victim.visible = true
	victim.act("launched", true)
	var middle: Vector3 = cam.eye + (cam.at - cam.eye).normalized() * 2.7
	victim.position = victim.position + Vector3(0, 1, 0)
	victim.pull().tween_property(victim, "position", middle - Vector3(0, 1.3, 0), 0.32).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await wait(0.32)
	victim.facing = 1.0
	victim.look = 1.0
	victim.act("splat")
	victim.scale = Vector3.ONE * 0.86
	victim.position = middle - Vector3(0, 1.42, 0)
	cam.shake = 1.4
	sound.play("clap")
	sound.play("flop")
	ui.flash(0.12)
	ui.slam("SPLAT!", Vector2(1430, 250), 210, Color.WHITE, 0.6, 9)
	slow(0.3, 0.25)
	await wait(0.3)
	sound.play("squeak")
	victim.pull().tween_property(victim, "position:y", victim.position.y - 2.4, 1.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	await wait(0.95)


func hurt_after(attacker: Node3D, victim: Node3D, hurt: float, won: bool) -> void:
	attacker.meter = 0.0
	sound.duck(false)
	calm_down()
	victim.visible = true
	victim.body.hold_face = ""
	attacker.body.hold_face = ""
	victim.scale = Vector3.ONE
	victim.rotation = Vector3.ZERO
	victim.let_go()
	attacker.go_free()
	victim.go_free()
	victim.hp -= hurt
	victim.position = Vector3(clampf(attacker.position.x + attacker.facing * 6.0, -6.5, 6.5), 4.0 if won else 0.5, 0)
	victim.throw(attacker.facing * 3.0, 0.0 if won else 7.0)
	if not won:
		ui.slam("BLOCKED!", Vector2(960, 330), 200, ui.TINT[victim.who], 0.5)


# ---------- Meghana: DOMAIN EXPANSION, MEGHACLUB ----------
func domain_expansion() -> void:
	place(meghana, mihi, 3.0)
	var f: float = meghana.facing
	ui.letterbox(true)
	sound.duck(true)
	# 1. The hand sign.
	stage.mood("tense", 0.05)
	meghana.act("sign")
	mihi.act("stand", true)
	face_shot(meghana, 1.0, -7)
	sound.play("glint", 0.8)
	ui.flash(0.25, PINK)
	await wait(0.18)
	lens_glint(meghana, Color("ffc2e2"))
	await wait(0.2)
	ui.slam("DOMAIN EXPANSION", Vector2(960, 880), 130, Color.WHITE, 0.65, -3)
	await wait(0.7)
	# 2. Darkness grows out of her and swallows the arena.
	meghana.act("burst")
	cam.cut(Vector3(0, 3.2, 12.5), Vector3(0, 1.8, 0), 46, 0)
	cam.glide(Vector3(0, 1.4, 9.5), Vector3(0, 2.0, 0), 1.0, 50, 3)
	sound.play("gong", 0.7)
	sound.play("charge", 0.7)
	await wait(0.12)
	meghana.body.go_super(true)
	ui.impact_frames(PINK)
	stage.mood("domain", 0.25)
	open_dome(meghana.position + Vector3(0, 1, 0))
	cam.rumble = 0.14
	ui.menace("ド", PINK, 8, 1.0)
	await wait(0.75)
	ui.slam("MEGHACLUB", Vector2(960, 250), 280, PINK, 0.7, 4)
	sound.play("taiko")
	# 3. She rises behind him, enormous.
	meghana.act("call", true)
	mihi.act("brace")
	stage.props.visible = false
	raise_ghost(mihi.position)
	cam.cut(mihi.position + Vector3(0.5, 0.45, 5.0), mihi.position + Vector3(0, 2.6, 0), 62, 5)
	cam.glide(mihi.position + Vector3(-0.4, 0.4, 6.0), mihi.position + Vector3(0, 3.0, 0), 1.3, 66, -4)
	sound.play("laugh", 0.75)
	await wait(0.6)
	face_shot(mihi, 0.6, 9)
	sound.play("squeak", 1.2)
	await wait(0.5)
	# 4. The hands close in.
	mihi.act("push")
	mihi.facing = 1.0
	mihi.look = 1.0
	sound.play("charge", 0.9)
	ui.speed_lines(0.6, Color(1, 0.4, 0.8, 0.45))
	cam.rumble = 0.2
	open_mash()
	var seconds := 0.0
	var share := 0.5
	while seconds < 2.1:
		await get_tree().process_frame
		seconds += get_process_delta_time()
		share = mash_share(meghana, mihi)
		if share > 0.62 and mihi.showing != "push_lose":
			mihi.act("push_lose")
		elif share < 0.55 and mihi.showing != "push":
			mihi.act("push")
		var open := lerpf(1.5, 0.95, share) + sin(seconds * 34.0) * 0.03 + maxf(0.35 - seconds, 0.0) * 6.0
		for i in 2:
			hands[i].position.x = mihi.position.x + (open + 0.35) * (-1 if i == 0 else 1)
		cam.cut(mihi.position + Vector3(sin(seconds * 1.4) * 0.9, 0.8, 6.0 - seconds * 0.7), mihi.position + Vector3(0, 2.3 - seconds * 0.35, 0), 58, sin(seconds * 4.0) * 3.0)
		stage.flare(mihi.position + Vector3(0, 2.0, 2.0), PINK, 0.5 + randf() * 0.4)
	var won := close_mash(meghana, mihi) == meghana
	# 5. CLAP.
	ui.speed_lines(0.0)
	cam.rumble = 0.0
	if won:
		await clap_flat()
	else:
		await throw_off()
	# 6. The domain breaks like glass.
	break_dome()
	stage.props.visible = true
	meghana.body.go_super(false)
	hurt_after(meghana, mihi, 42.0 if won else 16.0, won)
	if won:
		sound.play("pop")


func open_dome(at: Vector3, seconds := 0.7) -> void:
	dome = MeshInstance3D.new()
	dome.mesh = SphereMesh.new()
	dome.mesh.radius = 1.0
	dome.mesh.height = 2.0
	dome.material_override = ShaderMaterial.new()
	dome.material_override.shader = preload("res://shaders/domain.gdshader")
	dome.position = at
	dome.scale = Vector3.ONE * 0.1
	fx.add_child(dome)
	dome.create_tween().tween_property(dome, "scale", Vector3.ONE * 34.0, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)


func break_dome() -> void:
	dome.queue_free()
	for node in [ghost] + hands:
		node.visible = false
	sound.play("crack")
	ui.flash(0.3)
	for i in 5:
		fx.chunks(Vector3(randf_range(-5, 5), randf_range(1, 5), randf_range(-3, 1)), 6, 7.0, [Color("2a0838"), PINK, Color("7a1fb0")])


# A copy of her head, five times as big, and two hands. Built once, then only shown and hidden.
func build_ghost() -> void:
	ghost_body = Body.new("meghana")
	ghost_body.process_mode = Node.PROCESS_MODE_DISABLED
	ghost_body.visible = false
	main.add_child(ghost_body)
	ghost_body.go_super(true)
	ghost_body.set_face("glint")
	ghost = ghost_body.joints.head
	ghost.reparent(main, false)
	ghost.rotation = Vector3(0.18, 0, 0)
	ghost.scale = Vector3.ONE * 5.2
	ghost.visible = false
	for side in [-1.0, 1.0]:
		var hand := giant_hand(side)
		hand.visible = false
		main.add_child(hand)
		hands.append(hand)


func raise_ghost(at: Vector3) -> void:
	ghost.visible = true
	ghost.position = at + Vector3(0, -6, -7.5)
	main.create_tween().tween_property(ghost, "position:y", 1.6, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		hands[i].visible = true
		hands[i].position = at + Vector3(side * 7.0, 0.1, 0)
		main.create_tween().tween_property(hands[i], "position:x", at.x + side * 3.6, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


# The palm looks at mihi. side -1 is the hand on the left of the screen.
func giant_hand(side: float) -> Node3D:
	var skin := Color("c98ad8")
	var parts := [Build.ball(Vector3(side * 0.1, 1.15, 0), 0.95, skin, Vector3(0.34, 1, 0.95), 18), Build.limb(Vector3(side * 0.12, 0.6, 0.55), Vector3(-side * 0.1, 1.55, 1.15), 0.22, skin),
		Build.limb(Vector3(side * 0.12, -1.2, -0.05), Vector3(side * 0.12, 0.4, -0.05), 0.42, skin), Build.limb(Vector3(side * 0.12, 0.02, -0.05), Vector3(side * 0.12, 0.1, -0.05), 0.5, PINK)]
	for i in 4:
		var z := -0.66 + i * 0.42
		var tall: float = [0.85, 1.1, 1.15, 0.95][i]
		parts.append(Build.limb(Vector3(side * 0.1, 1.75, z), Vector3(side * 0.06, 1.9 + tall, z * 1.15), 0.21, skin))
		parts.append(Build.ball(Vector3(side * 0.06, 2.0 + tall, z * 1.15), 0.2, PINK, Vector3(1, 1.2, 1), 10))
	return Build.model(parts, Build.toon(0.25, 0.035))


func clap_flat() -> void:
	meghana.act("clap")
	for i in 2:
		main.create_tween().tween_property(hands[i], "position:x", mihi.position.x + (-0.3 if i == 0 else 0.3), 0.07)
	await wait(0.07)
	ui.impact_frames(PINK, 5)
	sound.play("clap")
	sound.play("boom", 1.2)
	cam.shake = 2.2
	mihi.body.set_face("ko")
	mihi.scale = Vector3(0.08, 1.12, 1.0)
	fx.impact(mihi.chest() + Vector3(0, 0, 0.9), PINK, true)
	slow(0.1, 0.25)
	ui.slam("CLAP!", Vector2(960, 260), 330, Color.WHITE, 0.5, 5)
	await wait(0.4)
	# He is paper now.
	for i in 2:
		main.create_tween().tween_property(hands[i], "position:x", mihi.position.x + (-6.0 if i == 0 else 6.0), 0.35).set_ease(Tween.EASE_IN)
	mihi.act("splat")
	mihi.scale = Vector3(1.25, 1.1, 0.06)
	cam.cut(mihi.position + Vector3(0, 1.6, 6.2), mihi.position + Vector3(0, 1.7, 0), 44, 0)
	sound.play("fly", 0.8)
	var ground := mihi.position
	for i in 6:
		var way := 1.0 if i % 2 else -1.0
		var tween: Tween = mihi.pull().set_parallel().set_trans(Tween.TRANS_SINE)
		tween.tween_property(mihi, "position", ground + Vector3(way * 0.9, 1.9 - i * 0.36, 0), 0.2)
		tween.tween_property(mihi, "rotation", Vector3(-0.5 - i * 0.1, 0, way * 0.5), 0.2)
		await wait(0.2)


func throw_off() -> void:
	mihi.act("burst")
	sound.play("smash")
	ui.impact_frames(GAS)
	cam.shake = 1.2
	fx.impact(mihi.chest(), GAS, true)
	for i in 2:
		main.create_tween().tween_property(hands[i], "position:x", mihi.position.x + (-9.0 if i == 0 else 9.0), 0.25).set_ease(Tween.EASE_OUT)
	await wait(0.4)


# ---------- the end of a round ----------
func knock_out(winner: Node3D, loser: Node3D) -> void:
	var f: float = signf(loser.position.x - winner.position.x)
	winner.facing = f
	winner.enter("script")
	loser.enter("script")
	ui.letterbox(true)
	ui.impact_frames(Color("ff3b3b"), 6)
	stage.mood("clash", 0.05)
	sound.duck(true)
	sound.play("smash", 0.8)
	slow(0.12, 0.7)
	cam.cut(loser.chest() + Vector3(-f * 1.6, 0.0, 2.8), loser.chest() + Vector3(0, 0.35, 0), 48, 12 * f)
	cam.glide(loser.chest() + Vector3(-f * 1.2, -0.3, 3.3), loser.chest() + Vector3(f * 0.3, 0.6, 0), 0.3, 50, -6 * f)
	loser.act("hurt_a")
	loser.body.hold_face = "hurt"
	fx.impact(loser.chest() - Vector3(0, 0.2, 1.1), Color("ff3b3b"), true)
	ui.speed_lines(0.9, Color(1, 1, 1, 0.7))
	loser.pull().tween_property(loser, "position", loser.position + Vector3(f * 0.8, 0.9, 0), 0.25)
	await wait(0.25)
	# Off into the sky, and a twinkle.
	var spot := Vector3(f * 9.0, 13.0, -34.0)
	cam.cut(Vector3(0, 1.4, 11.0), Vector3(f * 1.5, 3.2, 0), 52, -5 * f)
	sound.play("fly")
	loser.body.hold_face = ""
	loser.act("launched", true, 0.8)
	loser.position = Vector3(f * 2.0, 1.2, 1.0)
	var tween: Tween = loser.pull().set_parallel()
	tween.tween_property(loser, "position", spot, 0.95).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	tween.tween_property(loser, "scale", Vector3.ONE * 0.3, 0.95)
	ui.slam("K.O.!", Vector2(960 - f * 330, 700), 400, Color("ff3b3b"), 0.9, -7)
	sound.play("taiko")
	await wait(0.95)
	loser.visible = false
	ui.speed_lines(0.0)
	fx.spark(Fx.GLINT, spot, 9.0, Color.WHITE, 0.6, 0.4)
	sound.play("star")
	await wait(0.75)
	loser.scale = Vector3.ONE
	sound.duck(false)


func celebrate(winner: Node3D) -> void:
	winner.position = Vector3.ZERO
	winner.position.y = 0.0
	winner.facing = 1.0
	winner.act("win", true)
	winner.body.fat = 0.0
	stage.mood("victory", 0.2)
	cam.cut(Vector3(2.2, 0.8, 5.2), Vector3(0.9, 1.5, 0), 44, 4)
	cam.glide(Vector3(1.4, 1.1, 4.8), Vector3(0.9, 1.35, 0), 2.0, 44, -3)
	sound.play("win")
	sound.play("fart" if winner == mihi else "laugh")

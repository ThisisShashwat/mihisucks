extends CanvasLayer
# Everything flat on top of the 3D picture: life bars, giant words, speed lines, impact frames, mash bar.

const LETTERS := ["Impact", "Haettenschweiler", "Arial Black", "Arial"]
const KANA := ["Yu Gothic UI", "Yu Gothic", "Meiryo", "MS Gothic", "Noto Sans CJK JP"]
const TINT := {mihi = Color("9cff3b"), meghana = Color("ff4fa3")}
const KEYS := {mihi = "S", meghana = "↓"}

var fighters: Array = []
var phone_mode := OS.get_environment("CHOCO_PHONES") != ""  # Hints show the phone instead of the keyboard.
var wins := [0, 0]
var ink := ColorRect.new()
var lines := ColorRect.new()
var bars := Control.new()  # Life, meter, wins.
var words := Control.new()
var white := ColorRect.new()
var boxes := [ColorRect.new(), ColorRect.new()]
var mash_bar := Control.new()
var mash_share := 0.5
var shown := [100.0, 100.0]
var beat := 0.0
var plain := OS.has_feature("web") or OS.has_environment("PLAIN_FONT")  # Browsers have neither Impact nor Japanese letters.
var font: Font = SystemFont.new()
var kana: Font = SystemFont.new()


func _init() -> void:
	if plain:
		font = FontVariation.new()
		font.base_font = ThemeDB.fallback_font
		font.variation_embolden = 1.1
		font.variation_transform = Transform2D(Vector2(0.84, 0), Vector2(0, 1.08), Vector2.ZERO)
		kana = font
	else:
		font.font_names = LETTERS
		kana.font_names = KANA
		kana.font_weight = 900
	for rect in [ink, lines, white]:
		rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.visible = false
	ink.material = ShaderMaterial.new()
	ink.material.shader = preload("res://shaders/screen.gdshader")
	lines.material = ShaderMaterial.new()
	lines.material.shader = preload("res://shaders/lines.gdshader")
	for i in 2:
		boxes[i].color = Color.BLACK
		boxes[i].size = Vector2(1920, 130)
		boxes[i].position.y = -130 if i == 0 else 1080
	for node in [lines, bars, ink, boxes[0], boxes[1], mash_bar, words, white]:
		add_child(node)
	bars.draw.connect(draw_bars)
	mash_bar.draw.connect(draw_mash)
	mash_bar.visible = false


func _process(delta: float) -> void:
	beat += delta / Engine.time_scale
	for i in fighters.size():
		shown[i] = move_toward(shown[i], maxf(fighters[i].hp, 0), delta * 40.0)
	bars.queue_redraw()
	mash_bar.queue_redraw()


# ---------- giant words ----------
func label(text: String, size: int, color: Color, edge := Color("180a24"), letters: Font = font) -> Label:
	var node := Label.new()
	node.text = text
	node.label_settings = LabelSettings.new()
	node.label_settings.font = letters
	node.label_settings.font_size = size
	node.label_settings.font_color = color
	node.label_settings.outline_size = size / 5
	node.label_settings.outline_color = edge
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.add_child(node)
	node.reset_size()
	node.pivot_offset = node.size / 2.0
	return node


# Slams a word onto the screen, middle at `at`, and takes it away again.
func slam(text: String, at: Vector2, size: int, color: Color, hold := 0.8, tilt := -6.0) -> void:
	var node := label(text, size, color)
	var room := 2.0 * minf(at.x, 1920.0 - at.x) - 30.0
	if node.size.x > room:  # Too long for the screen.
		node.label_settings.font_size = int(size * room / node.size.x)
		node.reset_size()
		node.pivot_offset = node.size / 2.0
	node.position = at - node.size / 2.0
	node.rotation_degrees = tilt * 3.0
	node.scale = Vector2.ONE * 3.2
	node.modulate.a = 0.0
	var tween := node.create_tween().set_ignore_time_scale(true)
	tween.tween_property(node, "scale", Vector2.ONE * 0.92, 0.1).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(node, "modulate:a", 1.0, 0.05)
	tween.parallel().tween_property(node, "rotation_degrees", tilt, 0.1)
	tween.tween_property(node, "scale", Vector2.ONE, 0.07)
	tween.tween_property(node, "scale", Vector2.ONE * 1.05, hold)
	tween.tween_property(node, "scale", Vector2(1.6, 0.0), 0.08)
	tween.tween_callback(node.queue_free)


# Menacing katakana that creep up the screen.
func menace(text: String, color: Color, count := 7, seconds := 1.0) -> void:
	for i in count:
		var node := label(text if not plain else {"ゴ": "GO", "ド": "DO"}[text], [110, 150, 200][i % 3], color, Color("0a0010"), kana)
		var side := -1.0 if i % 2 else 1.0
		node.position = Vector2(960 + side * randf_range(420, 860), 160 + (i / 2) * 230 + randf_range(-40, 40)) - node.size / 2.0
		node.rotation_degrees = randf_range(-14, 14)
		node.scale = Vector2.ZERO
		var tween := node.create_tween().set_ignore_time_scale(true)
		tween.tween_interval(i * 0.07)
		tween.tween_property(node, "scale", Vector2.ONE, 0.08).set_trans(Tween.TRANS_BACK)
		for k in int(seconds / 0.08):
			tween.tween_property(node, "position", node.position + Vector2(randf_range(-9, 9), randf_range(-9, 9) - k * 5.0), 0.08)
		tween.tween_property(node, "modulate:a", 0.0, 0.1)
		tween.tween_callback(node.queue_free)


func name_card(who: Node3D, title: String, right: bool) -> void:
	var x := 1340.0 if right else 580.0
	slam(who.called(), Vector2(x, 760), 230, TINT[who.who], 0.95, -5.0)
	slam(title, Vector2(x + 30, 920), 78, Color.WHITE, 0.95, -5.0)


# Writes centred at `at` while something is being drawn.
func text(on: Control, what: String, at: Vector2, size: int, color: Color) -> void:
	on.draw_string_outline(font, at + Vector2(-940, 0), what, HORIZONTAL_ALIGNMENT_CENTER, 1880, size, size / 4, Color("180a24"))
	on.draw_string(font, at + Vector2(-940, 0), what, HORIZONTAL_ALIGNMENT_CENTER, 1880, size, color)


func clear_words() -> void:
	for node in words.get_children():
		node.queue_free()


# ---------- screen effects, all in real time ----------
func real() -> Tween:
	return create_tween().set_ignore_time_scale(true)


func flash(seconds := 0.2, color := Color.WHITE) -> void:
	white.visible = true
	white.color = color
	var tween := real()
	tween.tween_property(white, "color:a", 0.0, seconds)
	tween.tween_callback(func(): white.visible = false)


# Impact frames: ink, inverted, ink.
func impact_frames(paper := Color.WHITE, count := 3) -> void:
	ink.visible = true
	ink.material.set_shader_parameter("paper", paper)
	var tween := real()
	for i in count:
		tween.tween_callback(func(): ink.material.set_shader_parameter("ink", 1 + i % 2))
		tween.tween_interval(0.05)
	tween.tween_callback(func(): ink.visible = false)


func speed_lines(amount: float, tint := Color(1, 1, 1, 0.8), sideways := false) -> void:
	lines.visible = amount > 0.0
	lines.material.set_shader_parameter("amount", amount)
	lines.material.set_shader_parameter("tint", tint)
	lines.material.set_shader_parameter("sideways", 1.0 if sideways else 0.0)


func letterbox(on: bool) -> void:
	bars.visible = not on
	var tween := real().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(boxes[0], "position:y", 0.0 if on else -130.0, 0.15)
	tween.tween_property(boxes[1], "position:y", 950.0 if on else 1080.0, 0.15)


# ---------- drawn bars ----------
func slab(on: Control, x: float, y: float, w: float, h: float, color: Color, lean := 24.0) -> void:
	on.draw_colored_polygon(PackedVector2Array([Vector2(x + lean, y), Vector2(x + w + lean, y), Vector2(x + w, y + h), Vector2(x, y + h)]), color)


func draw_bars() -> void:
	for i in fighters.size():
		var f = fighters[i]
		var right := i == 1
		var tint: Color = TINT[f.who]
		var wide := 720.0
		var x := 1920.0 - 70 - wide if right else 50.0
		slab(bars, x - 8, 42, wide + 16, 62, Color("180a24"))
		for part in [[shown[i], Color.WHITE], [maxf(f.hp, 0), Color("ffcf3a") if f.hp > 30 or fmod(beat, 0.3) < 0.15 else Color("ff3b3b")]]:
			var w: float = wide * part[0] / 100.0
			slab(bars, x if right else x + wide - w, 50, w, 46, part[1])
		var m: float = 460.0 * f.meter / 100.0
		var full: bool = f.meter >= 100.0
		var mx := x + wide - 468 if not right else x + 24
		slab(bars, mx - 5, 113, 470, 32, Color("180a24"), 14)
		slab(bars, mx if right else mx + 460 - m, 118, m, 22, tint if not full or fmod(beat, 0.16) < 0.08 else Color.WHITE, 10)
		bars.draw_string_outline(font, Vector2(x if not right else x + wide - 300, 166), f.called(), HORIZONTAL_ALIGNMENT_LEFT if not right else HORIZONTAL_ALIGNMENT_RIGHT, 300, 50, 14, Color("180a24"))
		bars.draw_string(font, Vector2(x if not right else x + wide - 300, 166), f.called(), HORIZONTAL_ALIGNMENT_LEFT if not right else HORIZONTAL_ALIGNMENT_RIGHT, 300, 50, tint)
		for k in 2:
			var at := Vector2(x + wide + 62 + k * 0.0, 60 + k * 62) if not right else Vector2(x - 40, 60 + k * 62)
			bars.draw_circle(at, 25, Color("180a24"))
			bars.draw_circle(at, 18, Color("ffcf3a") if wins[i] > k else Color("5b4a6b"))
		if full:
			var bounce := absf(sin(beat * 7.0)) * 18.0
			hint(bars, Vector2(330 if not right else 1590, 260 - bounce), "hit", KEYS[f.who], tint, 1.3)
			var where := Vector2(400 if not right else 1020, 285 - bounce)
			bars.draw_string_outline(font, where, "ULTIMATE!", HORIZONTAL_ALIGNMENT_LEFT if not right else HORIZONTAL_ALIGNMENT_RIGHT, 500, 74, 22, Color("180a24"))
			bars.draw_string(font, where, "ULTIMATE!", HORIZONTAL_ALIGNMENT_LEFT if not right else HORIZONTAL_ALIGNMENT_RIGHT, 500, 74, Color.WHITE)


func key(on: Control, at: Vector2, text: String, tint: Color, size := 1.0, down := false) -> void:
	var half := Vector2(42, 42) * size
	var press := Vector2(0, 8.0 * size) if down else Vector2.ZERO
	on.draw_style_box(plate(Color("180a24"), 16 * size), Rect2(at - half - Vector2(6, 6) * size, half * 2 + Vector2(12, 24) * size))
	on.draw_style_box(plate(tint if down else Color.WHITE, 12 * size), Rect2(at - half + press, half * 2))
	const ARROWS := {"↑": -PI / 2.0, "↓": PI / 2.0, "←": PI, "→": 0.0}
	if ARROWS.has(text):
		var turn := Transform2D(ARROWS[text], Vector2.ONE * size, 0.0, at + press)
		on.draw_colored_polygon(turn * PackedVector2Array([Vector2(-24, -7), Vector2(2, -7), Vector2(2, -22), Vector2(26, 0), Vector2(2, 22), Vector2(2, 7), Vector2(-24, 7)]), Color("180a24"))
		return
	var px := int(56 * size)
	on.draw_string(font, at + press + Vector2(-half.x, px * 0.36), text, HORIZONTAL_ALIGNMENT_CENTER, half.x * 2, px, Color("180a24"))


# The button to press: on a little phone that looks like the real controller, or as a key.
func hint(on: Control, at: Vector2, button: String, letter: String, tint: Color, size := 1.0, down := false) -> void:
	if phone_mode:
		phone(on, at, button, tint, size, down)
	else:
		key(on, at, letter, tint, size, down)


func phone(on: Control, at: Vector2, button: String, tint: Color, size := 1.0, down := false) -> void:
	var box := func(x: float, y: float, w: float, h: float, color: Color, radius: float) -> void:
		on.draw_style_box(plate(color, radius * size), Rect2(at + Vector2(x, y) * size, Vector2(w, h) * size))
	box.call(-56, -80, 112, 166, Color("180a24"), 20)
	box.call(-50, -74, 100, 150, Color.WHITE, 16)
	box.call(-44, -66, 88, 134, Color("2b1740"), 10)
	for part in [["left", -39, -24, 18, 86], ["right", -18, -24, 18, 86], ["jump", 4, -24, 35, 34], ["hit", 4, 14, 35, 48]]:
		var lit: bool = part[0] == button
		var color := (Color.WHITE if down else tint) if lit else Color("5b4a6b")
		var grow := 5.0 if lit and not down else 0.0
		box.call(part[1] - grow, part[2] - grow, part[3] + grow * 2.0, part[4] + grow * 2.0, color, 6)
	var word := button.to_upper()
	if button in ["jump", "hit"]:
		var middle := at + Vector2(-44, -36) * size
		on.draw_string(font, middle, word, HORIZONTAL_ALIGNMENT_CENTER, 88 * size, int(30 * size), Color.WHITE)


func plate(color: Color, radius: float) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(radius))
	return box


func draw_mash() -> void:
	var y := 850.0
	slab(mash_bar, 440, y, 1040, 74, Color("180a24"))
	slab(mash_bar, 452, y + 9, 1016 * mash_share, 56, TINT.mihi, 18)
	slab(mash_bar, 452 + 1016 * mash_share, y + 9, 1016 * (1.0 - mash_share), 56, TINT.meghana, 18)
	slab(mash_bar, 446 + 1016 * mash_share, y - 16, 14, 106, Color.WHITE, 30)
	var down := fmod(beat, 0.16) < 0.08
	hint(mash_bar, Vector2(340, y + 16), "hit", KEYS.mihi, TINT.mihi, 1.5, down)
	hint(mash_bar, Vector2(1590, y + 16), "hit", KEYS.meghana, TINT.meghana, 1.5, not down)
	var text := "MASH!"
	var size := 110 if down else 122
	mash_bar.draw_string_outline(font, Vector2(660, y - 26), text, HORIZONTAL_ALIGNMENT_CENTER, 600, size, 30, Color("180a24"))
	mash_bar.draw_string(font, Vector2(660, y - 26), text, HORIZONTAL_ALIGNMENT_CENTER, 600, size, Color.WHITE)

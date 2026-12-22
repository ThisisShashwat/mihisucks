extends CanvasLayer
# The first screen, on top of the title picture. The arrow keys, WASD, the mouse or a phone choose, SPACE or ENTER starts.

signal mode_selected(mode: String)

const MODES := [["2 PLAYERS", "pvp"], ["VS DUMMY", "pve"], ["QUIT", "quit"]]

var buttons: Array[Button] = []
var chosen := 0


func build(font: Font) -> void:
	layer = 10
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 890
	var column := HBoxContainer.new()
	column.add_theme_constant_override("separation", 60)
	center.add_child(column)
	for mode in MODES:
		if mode[1] == "quit" and OS.has_feature("web"):
			continue  # In a browser there is nothing to quit to.
		var button := Button.new()
		button.text = mode[0]
		button.custom_minimum_size = Vector2(430, 0)
		button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		button.add_theme_font_override("font", font)
		button.add_theme_font_size_override("font_size", 76)
		for look in [["normal", "font_color", Color("2b1740"), Color.WHITE], ["hover", "font_hover_color", Color("2b1740"), Color.WHITE], ["pressed", "font_pressed_color", Color.WHITE, Color("180a24")], ["focus", "font_focus_color", Color("ffcf3a"), Color("180a24")]]:
			button.add_theme_stylebox_override(look[0], plate(look[2]))
			button.add_theme_color_override(look[1], look[3])
		button.add_theme_color_override("font_hover_pressed_color", Color("180a24"))
		column.add_child(button)
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(func(): chosen = buttons.find(button))
		button.pressed.connect(pick.bind(mode[1]))
		buttons.append(button)


func plate(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = Color("180a24")
	box.set_border_width_all(8)
	box.set_corner_radius_all(10)
	box.set_content_margin_all(12)
	box.skew = Vector2(0.18, 0)
	return box


func open() -> void:
	visible = true
	buttons[chosen].grab_focus()


func pick(mode: String) -> void:
	if mode == "quit":
		get_tree().quit()
	else:
		mode_selected.emit(mode)


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	var step := int(event.physical_keycode in [KEY_S, KEY_DOWN, KEY_D, KEY_RIGHT]) - int(event.physical_keycode in [KEY_W, KEY_UP, KEY_A, KEY_LEFT])
	if step:
		move(step)
		get_viewport().set_input_as_handled()


func move(step: int) -> void:
	buttons[posmod(chosen + step, buttons.size())].grab_focus()


# Phones can start a game but never quit it.
func press() -> void:
	if MODES[chosen][1] != "quit":
		pick(MODES[chosen][1])


func _process(_delta: float) -> void:
	for button in buttons:
		button.pivot_offset = button.size / 2.0
		button.scale = button.scale.lerp(Vector2.ONE * (1.1 if button.has_focus() else 1.0), 0.3)

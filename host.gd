extends CanvasLayer
# For whoever runs the laptop. Phones can't press any of this.
# With phones: SWITCH ROLES (F6) and KICK ALL PHONES (F7) between fights, END MATCH (F8) in a fight. The keys always work.
# Ending a match asks first, also with ESC. In the middle of a scene it ends as soon as the scene is over.

const BUTTONS := [
	["SWITCH\nROLES (F6)", "switch", Vector2(24, 24), Vector2(240, 0), 40],
	["KICK ALL\nPHONES (F7)", "kick", Vector2(1656, 24), Vector2(240, 0), 40],
	["END MATCH (F8)", "end", Vector2(24, 984), Vector2(270, 0), 36],
	["YES (ENTER)", "yes", Vector2(560, 560), Vector2(370, 0), 58],
	["NO (ESC)", "no", Vector2(990, 560), Vector2(370, 0), 58],
]

var main: Node
var buttons: Array[Button] = []
var question := Control.new()
var ending := false


func build(font: Font, plate: Callable) -> void:
	layer = 11
	add_child(question)
	question.set_anchors_preset(Control.PRESET_FULL_RECT)
	question.mouse_filter = Control.MOUSE_FILTER_IGNORE
	question.visible = false
	question.draw.connect(draw_question)
	for entry in BUTTONS:
		var button := Button.new()
		button.text = entry[0]
		button.focus_mode = Control.FOCUS_NONE  # SPACE and the arrow keys stay with the menu.
		button.add_theme_font_override("font", font)
		button.add_theme_font_size_override("font_size", entry[4])
		for look in [["normal", "font_color", Color("2b1740"), Color.WHITE], ["hover", "font_hover_color", Color("ffcf3a"), Color("180a24")], ["pressed", "font_pressed_color", Color.WHITE, Color("180a24")]]:
			button.add_theme_stylebox_override(look[0], plate.call(look[2]))
			button.add_theme_color_override(look[1], look[3])
		button.position = entry[2]
		button.custom_minimum_size = entry[3]
		button.pressed.connect(order.bind(entry[1]))
		(question if entry[1] in ["yes", "no"] else self).add_child(button)
		buttons.append(button)


func draw_question() -> void:
	question.draw_style_box(main.ui.plate(Color("180a24"), 40), Rect2(500, 330, 920, 390))
	question.draw_style_box(main.ui.plate(Color("ffcf3a"), 34), Rect2(510, 340, 900, 370))
	question.draw_style_box(main.ui.plate(Color("180a24"), 28), Rect2(520, 350, 880, 350))
	main.ui.text(question, "END THIS MATCH?" if not main.ui.plain else "END MATCH?", Vector2(960, 500), 110, Color.WHITE)


func _process(_delta: float) -> void:
	var between: bool = main.ui.phone_mode and main.state in ["menu", "title", "over"]
	buttons[0].visible = between
	buttons[1].visible = between
	buttons[2].visible = main.ui.phone_mode and main.state == "fight" and not question.visible
	if not in_match():
		question.visible = false
		ending = false
	elif ending and main.state == "fight":
		ending = false
		main.show_menu()


func in_match() -> bool:
	return main.state in ["fight", "busy"] and not main.title.visible


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	var keys := {KEY_F6: "switch", KEY_F7: "kick"}
	if in_match():
		keys.merge({KEY_F8: "end", KEY_ESCAPE: "end"})
	if question.visible:
		keys.merge({KEY_ENTER: "yes", KEY_KP_ENTER: "yes", KEY_ESCAPE: "no"}, true)
	if keys.has(event.physical_keycode):
		get_viewport().set_input_as_handled()
		order(keys[event.physical_keycode])


func order(what: String) -> void:
	if what in ["end", "yes", "no"]:
		question.visible = what == "end"
		ending = what == "yes"
	elif what == "kick":
		main.phones.order(what)
		if main.state not in ["busy", "menu"]:
			main.show_menu()
	elif main.mode == "pvp" or main.state != "busy":  # In a scene with the dummy there is nobody to switch with.
		main.phones.order(what)

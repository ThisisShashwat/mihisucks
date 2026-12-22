extends CanvasLayer

signal mode_selected(mode: String)

func _ready() -> void:
	layer = 10

	# Solid background
	var bg := ColorRect.new()
	bg.color = Color("#21132D")
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Center everything
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 20)
	center.add_child(buttons)

	# Game title
	var title := Label.new()
	title.text = "CHOCO BALL Z"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 80)
	title.add_theme_color_override("font_color", Color("#FFCF3A"))
	buttons.add_child(title)

	# Subtitle
	var subtitle := Label.new()
	subtitle.text = "SELECT GAME MODE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 28)
	buttons.add_child(subtitle)

	# Buttons
	add_button(buttons, "PvP", "pvp")
	add_button(buttons, "PvE", "pve")
	add_button(buttons, "Quit", "quit")


func add_button(parent: VBoxContainer, text: String, mode: String) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(400, 70)
	button.add_theme_font_size_override("font_size", 32)
	button.focus_mode = Control.FOCUS_ALL
	parent.add_child(button)

	button.pressed.connect(_on_mode_pressed.bind(mode))


func _on_mode_pressed(mode: String) -> void:
	if mode == "quit":
		get_tree().quit()
		return

	mode_selected.emit(mode)
	queue_free()

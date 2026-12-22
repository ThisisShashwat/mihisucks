extends SceneTree
# Runs the real game for phones/test.py and prints everything that changes: state, seats, moves, life.
var main: Node
var last := ""
var orders := PacketPeerUDP.new()  # The test says which laptop button to press.

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.events.wait_left = 999.0
	orders.bind(8139, "127.0.0.1")
	while true:
		await process_frame
		if orders.get_available_packet_count():
			press(orders.get_packet().get_string_from_utf8())
		var a = main.mihi
		var b = main.meghana
		var now := "STATE %s mode=%s here=%s%s dummy=%s%s mihi=%s:%d x%.0f meghana=%s:%d x%.0f wins=%s asks=%d" % [main.state, main.mode, int(main.phones.here[0]), int(main.phones.here[1]), int(a.dummy), int(b.dummy), a.state, a.hp, a.position.x, b.state, b.hp, b.position.x, main.ui.wins, int(main.host.question.visible)]
		if now != last:
			last = now
			print(now)


# "click 0" uses the mouse on that button, anything else is a key.
func press(what: String) -> void:
	for down in [true, false]:
		var event: InputEvent = InputEventMouseButton.new() if what.begins_with("click") else InputEventKey.new()
		event.pressed = down
		if what.begins_with("click"):
			event.button_index = MOUSE_BUTTON_LEFT
			event.position = main.host.buttons[int(what)].get_global_rect().get_center()
			event.global_position = event.position
			root.push_input(event, true)
		else:
			event.physical_keycode = OS.find_keycode_from_string(what)
			Input.parse_input_event(event)

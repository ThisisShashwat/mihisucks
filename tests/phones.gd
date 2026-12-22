extends SceneTree
# Runs the real game for phones/test.py and prints everything that changes: state, seats, moves, life.
var main: Node
var last := ""

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.events.wait_left = 999.0
	while true:
		await process_frame
		var a = main.mihi
		var b = main.meghana
		var now := "STATE %s mode=%s here=%s%s dummy=%s%s mihi=%s:%d x%.0f meghana=%s:%d x%.0f wins=%s" % [main.state, main.mode, int(main.phones.here[0]), int(main.phones.here[1]), int(a.dummy), int(b.dummy), a.state, a.hp, a.position.x, b.state, b.hp, b.position.x, main.ui.wins]
		if now != last:
			last = now
			print(now)

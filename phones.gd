extends Node
# Phones as controllers. phones/server.py starts the game and passes the buttons on. Without it this does nothing.

var main: Node
var socket := WebSocketPeer.new()
var address := ""
var picture: ImageTexture  # The QR code.
var here := [false, false]
var waiting := 0
var held := [{L = 0, R = 0}, {L = 0, R = 0}]
var told := [false, false]  # Which phones show ULTIMATE!
var retry := 0.0


func _ready() -> void:
	var port := OS.get_environment("CHOCO_PHONES")
	set_process(port != "")
	address = "ws://127.0.0.1:%s/game" % port


func _process(delta: float) -> void:
	socket.poll()
	match socket.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			while socket.get_available_packet_count():
				hear(JSON.parse_string(socket.get_packet().get_string_from_utf8()))
			for i in 2:
				var full: bool = main.both[i].meter >= 100.0 and main.state == "fight"
				if full != told[i]:
					told[i] = full
					say(i, {ult = full})
		WebSocketPeer.STATE_CLOSED:
			retry -= delta
			if retry <= 0.0:
				retry = 1.0
				socket = WebSocketPeer.new()
				socket.connect_to_url(address)


func hear(news: Dictionary) -> void:
	if news.has("qr"):
		picture = draw_code(news.qr) if news.qr else null
	if news.has("players"):
		var before := here
		here = news.players
		waiting = int(news.waiting)
		for i in 2:
			if here[i] and not before[i]:
				told[i] = false
				main.joined(i)
			elif before[i] and not here[i]:
				main.left(i)
	if news.has("switched"):
		told = [false, false]
		main.switched()
	if news.has("button"):
		var i := int(news.seat)
		var button: String = news.button
		if button.length() == 2:
			held[i][button[0]] = int(button[1])
			if button[1] == "1":
				main.phone_step(-1 if button[0] == "L" else 1)
		else:
			main.phone_tap(i, "up" if button == "U" else "down")


func way(i: int) -> float:
	return float(held[i].R - held[i].L)


func say(i: int, what: Dictionary) -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN and here[i]:
		socket.send_text(JSON.stringify({seat = i, say = what}))


# From the person at the laptop: "switch" or "kick".
func order(what: String) -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text(JSON.stringify({host = what}))


func draw_code(rows: Array) -> ImageTexture:
	const DOT := 12
	const EDGE := 3
	var size := (rows.size() + EDGE * 2) * DOT
	var image := Image.create(size, size, false, Image.FORMAT_RGB8)
	image.fill(Color.WHITE)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "1":
				image.fill_rect(Rect2i((x + EDGE) * DOT, (y + EDGE) * DOT, DOT, DOT), Color.BLACK)
	return ImageTexture.create_from_image(image)

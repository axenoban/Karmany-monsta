extends Node

# M5.1 · límites del servidor de partida: ritmo de mensajes, mensajes
# inválidos, sala rechazada sin reconsultar al resolutor, pausa sin jugadores
# conectados (la IA no juega sola) y descarga de salas abandonadas, que se
# recargan desde el resolutor al volver.

const ROOM: String = "sala-limites"
const CODE: String = "LIMIT1"

var _failures: Array[String] = []


class FakeResolver:
	extends RefCounted
	var configs: Dictionary = {}
	var resolve_calls: Dictionary = {}

	func resolve_room(room_id: String) -> Dictionary:
		resolve_calls[room_id] = int(resolve_calls.get(room_id, 0)) + 1
		return configs.get(room_id, {"ok": false, "error": "La sala no está en juego."})


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M5.1 SERVER LIMITS TEST")
	print("================================")
	await _run()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M5.1 SERVER LIMITS OK - inundación y basura cortadas, sala rechazada en caché, partida en pausa sin conectados y sala abandonada descargada y recargada.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _run() -> void:
	var resolver := FakeResolver.new()
	resolver.configs[ROOM] = {"ok": true, "seed": 515151, "seats": [{"seat": "player_1", "code": CODE}]}
	var server := KarmanyMatchServer.new()
	server.turn_seconds = 90.0
	server.away_seconds = 0.2
	server.room_idle_seconds = 1.5
	add_child(server)
	if not server.start_service(0, resolver, ""):
		_fail("El servidor no arrancó: %s" % server.last_error)
		return
	var url := "ws://127.0.0.1:%d" % server.get_port()

	# Inundación: más de RATE_MAX_MESSAGES en la ventana cierra la conexión.
	var flood := await _open(url)
	for _i in range(KarmanyMatchServer.RATE_MAX_MESSAGES + 20):
		flood.send_text(JSON.stringify({"t": KarmanyNetProtocol.T_PING, "v": KarmanyNetProtocol.PROTOCOL_VERSION}))
	_expect(await _closed_with(flood, 4008), "La inundación de mensajes no cerró la conexión (código %d)." % flood.get_close_code())

	# Basura repetida: MAX_BAD_MESSAGES inválidos cierran la conexión.
	var junk := await _open(url)
	for _i in range(KarmanyMatchServer.MAX_BAD_MESSAGES):
		junk.send_text("no es json")
	_expect(await _closed_with(junk, 4003), "Los mensajes inválidos no cerraron la conexión (código %d)." % junk.get_close_code())

	# Sala rechazada: el segundo intento no vuelve a consultar al resolutor.
	for _i in range(2):
		var ghost := KarmanyNetClient.new()
		ghost.auto_reconnect = false
		add_child(ghost)
		var errors: Array[String] = []
		ghost.server_error.connect(func(c: String, _m: String) -> void: errors.append(c))
		ghost.connect_to(url, &"player_1", "ZZZZZ1", "sala-que-no-existe")
		await _until(func() -> bool: return not errors.is_empty())
		_expect(errors.has("room_unavailable"), "La sala inexistente no se rechazó.")
		ghost.disconnect_from_server()
	_expect(int(resolver.resolve_calls.get("sala-que-no-existe", 0)) == 1, "La sala rechazada se consultó %d veces." % int(resolver.resolve_calls.get("sala-que-no-existe", 0)))

	# Pausa y descarga: el jugador entra y se va; sin nadie conectado la IA no
	# juega (gracia de 0,2 s) y la sala se descarga a los 1,5 s.
	var player := KarmanyNetClient.new()
	player.auto_reconnect = false
	add_child(player)
	player.connect_to(url, &"player_1", CODE, ROOM)
	_expect(await _until(func() -> bool: return player.identified), "El jugador no entró a la sala.")
	var before := server.get_room_authority(ROOM).commands.size()
	player.disconnect_from_server()
	await get_tree().create_timer(0.9).timeout
	var paused := server.get_room_authority(ROOM)
	_expect(paused != null, "La sala se descargó antes de tiempo.")
	_expect(paused != null and paused.commands.size() == before, "La IA jugó sin nadie conectado (%d → %d comandos)." % [before, paused.commands.size() if paused != null else -1])
	_expect(await _until(func() -> bool: return server.get_room_authority(ROOM) == null, 4000), "La sala abandonada no se descargó.")
	player.connect_to(url, &"player_1", CODE, ROOM)
	_expect(await _until(func() -> bool: return player.identified and server.get_room_authority(ROOM) != null), "La sala no se recargó al volver.")
	_expect(int(resolver.resolve_calls.get(ROOM, 0)) == 2, "La sala no se pidió de nuevo al resolutor (%d)." % int(resolver.resolve_calls.get(ROOM, 0)))
	# Con el jugador conectado y sin actuar, el relevo sí actúa al vencer el plazo.
	server.turn_seconds = 0.3
	_expect(await _until(func() -> bool: return server.get_room_authority(ROOM).commands.size() > before, 4000), "El relevo no actuó con el jugador conectado.")
	print("M5.1 LIMITS | consultas a la sala rechazada=%d | recargas=%d" % [int(resolver.resolve_calls.get("sala-que-no-existe", 0)), int(resolver.resolve_calls.get(ROOM, 0))])
	player.disconnect_from_server()
	server.stop()


func _open(url: String) -> WebSocketPeer:
	var ws := WebSocketPeer.new()
	ws.connect_to_url(url)
	for _i in range(300):
		ws.poll()
		if ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
			break
		await get_tree().process_frame
	return ws


func _closed_with(ws: WebSocketPeer, code: int) -> bool:
	for _i in range(600):
		ws.poll()
		while ws.get_available_packet_count() > 0:
			ws.get_packet()
		if ws.get_ready_state() == WebSocketPeer.STATE_CLOSED:
			return ws.get_close_code() == code
		await get_tree().process_frame
	return false


func _until(condition: Callable, timeout_ms: int = 10000) -> bool:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < timeout_ms:
		if condition.call():
			return true
		await get_tree().process_frame
	return condition.call()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M5.1 SERVER LIMITS TEST ERROR: %s" % message)

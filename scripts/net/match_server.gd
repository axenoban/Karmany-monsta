class_name KarmanyMatchServer
extends Node

# M2.2: servidor de una partida en red. Escucha WebSocket, autentica cada
# conexión con asiento + código secreto, pasa los comandos por la
# KarmanyMatchAuthority y envía a cada cliente solo la vista de su asiento.
# M2.4: tras cada comando aceptado guarda el estado (registro + códigos) en
# disco; al reiniciar, lo reconstruye rejugando el registro.

signal match_changed(version: int)
signal client_bound(seat: StringName)
signal client_unbound(seat: StringName)

const CODE_ALPHABET: String = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const CODE_LENGTH: int = 6
const STATE_FORMAT: String = "karmany_server_state"
const HELLO_TIMEOUT_MS: int = 10000

var authority: KarmanyMatchAuthority = null
var seat_codes: Dictionary = {}          # StringName -> String (secreto)
var state_path: String = ""
var state_version: int = 0
var last_error: String = ""

var _tcp: TCPServer = null
var _peers: Array[Dictionary] = []       # {ws, seat, since, events_sent}


# --- Arranque --------------------------------------------------------------

func start_new(port: int, seed_value: int, primary: StringName, extra: Array[StringName], p_state_path: String = "") -> bool:
	var new_authority := KarmanyMatchAuthority.new()
	if not new_authority.create(seed_value, primary, extra):
		return _fail("No se pudo crear la partida: %s" % new_authority.last_error)
	var codes: Dictionary = {}
	for seat in new_authority.get_human_seats():
		codes[seat] = _generate_code()
	return _start(port, new_authority, codes, p_state_path)


func start_from_state(port: int, p_state_path: String) -> bool:
	if not FileAccess.file_exists(p_state_path):
		return _fail("No existe el estado del servidor.")
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(p_state_path)) != OK or not (json.data is Dictionary):
		return _fail("Estado del servidor ilegible.")
	var data: Dictionary = json.data
	if String(data.get("format", "")) != STATE_FORMAT or not (data.get("codes") is Dictionary):
		return _fail("Estado del servidor no compatible.")
	var restored := KarmanyMatchAuthority.restore(data.get("record"))
	if not bool(restored.get("ok", false)):
		return _fail("No se pudo reconstruir la partida: %s" % restored.get("error", ""))
	var codes: Dictionary = {}
	for seat in data["codes"].keys():
		codes[StringName(String(seat))] = String(data["codes"][seat])
	state_version = int(data.get("version", 0))
	return _start(port, restored["authority"], codes, p_state_path)


func _start(port: int, p_authority: KarmanyMatchAuthority, codes: Dictionary, p_state_path: String) -> bool:
	var tcp := TCPServer.new()
	if tcp.listen(port) != OK:
		return _fail("No se pudo escuchar en el puerto %d." % port)
	_tcp = tcp
	authority = p_authority
	seat_codes = codes
	state_path = p_state_path
	_save_state()
	return true


func stop() -> void:
	for peer in _peers:
		(peer.ws as WebSocketPeer).close(1001, "Servidor detenido")
	_peers.clear()
	if _tcp != null:
		_tcp.stop()
		_tcp = null


func get_port() -> int:
	return _tcp.get_local_port() if _tcp != null else 0


func get_seat_code(seat: StringName) -> String:
	return String(seat_codes.get(seat, ""))


func is_seat_connected(seat: StringName) -> bool:
	for peer in _peers:
		if peer.seat == seat and (peer.ws as WebSocketPeer).get_ready_state() == WebSocketPeer.STATE_OPEN:
			return true
	return false


# --- Bucle -----------------------------------------------------------------

func _process(_delta: float) -> void:
	poll()


func poll() -> void:
	if _tcp == null:
		return
	while _tcp.is_connection_available():
		var ws := WebSocketPeer.new()
		ws.inbound_buffer_size = KarmanyNetProtocol.MAX_CLIENT_MESSAGE_BYTES * 2
		ws.outbound_buffer_size = KarmanyNetProtocol.MAX_SERVER_MESSAGE_BYTES
		if ws.accept_stream(_tcp.take_connection()) == OK:
			_peers.append({"ws": ws, "seat": &"", "since": Time.get_ticks_msec(), "events_sent": 0})
	var now := Time.get_ticks_msec()
	for peer in _peers.duplicate():
		var ws: WebSocketPeer = peer.ws
		ws.poll()
		var state := ws.get_ready_state()
		if state == WebSocketPeer.STATE_OPEN:
			while ws.get_available_packet_count() > 0:
				_handle(peer, ws.get_packet().get_string_from_utf8())
			if peer.seat == &"" and now - int(peer.since) > HELLO_TIMEOUT_MS:
				ws.close(4001, "Sin identificación")
		elif state == WebSocketPeer.STATE_CLOSED:
			_peers.erase(peer)
			if peer.seat != &"":
				client_unbound.emit(peer.seat)


func _handle(peer: Dictionary, text: String) -> void:
	var parsed := KarmanyNetProtocol.parse_client_message(text)
	if not bool(parsed.ok):
		_send(peer, KarmanyNetProtocol.T_ERROR, {"code": "bad_message", "message": parsed.error})
		return
	var msg: Dictionary = parsed.msg
	match msg.t:
		KarmanyNetProtocol.T_PING:
			_send(peer, KarmanyNetProtocol.T_PONG, {})
		KarmanyNetProtocol.T_HELLO:
			_handle_hello(peer, msg)
		KarmanyNetProtocol.T_COMMAND:
			_handle_command(peer, msg)


func _handle_hello(peer: Dictionary, msg: Dictionary) -> void:
	var seat: StringName = msg.seat
	if not seat_codes.has(seat) or String(seat_codes[seat]) != String(msg.code):
		_send(peer, KarmanyNetProtocol.T_ERROR, {"code": "bad_code", "message": "Asiento o código incorrecto."})
		return
	# Reconexión: la conexión anterior de ese asiento se cierra.
	for other in _peers:
		if other != peer and other.seat == seat:
			(other.ws as WebSocketPeer).close(4002, "Sustituida por una nueva conexión")
			other.seat = &""
	peer.seat = seat
	peer.events_sent = 0
	var seats: Array = []
	for value in seat_codes.keys():
		seats.append(String(value))
	_send(peer, KarmanyNetProtocol.T_WELCOME, {"v": KarmanyNetProtocol.PROTOCOL_VERSION, "seat": seat, "seats": seats})
	_push_to(peer)
	client_bound.emit(seat)


func _handle_command(peer: Dictionary, msg: Dictionary) -> void:
	if peer.seat == &"":
		_send(peer, KarmanyNetProtocol.T_ERROR, {"code": "not_identified", "message": "Identifícate antes de jugar."})
		return
	var ok := false
	if msg.type == "setup":
		ok = authority.submit_setup_choice(peer.seat, msg.karmany_id)
	else:
		ok = authority.submit_choice(peer.seat, msg.kind, msg.options, msg.replacement)
	_send(peer, KarmanyNetProtocol.T_RESULT, {"seq": msg.seq, "ok": ok, "error": "" if ok else authority.last_error})
	if ok:
		state_version += 1
		_save_state()
		for other in _peers:
			if other.seat != &"":
				_push_to(other)
		match_changed.emit(state_version)


# Vista del asiento + eventos públicos pendientes de enviar a esa conexión.
func _push_to(peer: Dictionary) -> void:
	var view := authority.get_seat_view(peer.seat)
	view["awaited_seat"] = authority.get_awaited_seat()
	view["finished"] = authority.is_finished()
	if authority.is_finished():
		view["final_result"] = authority.session.final_result
	_send(peer, KarmanyNetProtocol.T_VIEW, {"version": state_version, "view": view})
	var items := authority.get_events_since(int(peer.events_sent))
	if not items.is_empty():
		_send(peer, KarmanyNetProtocol.T_EVENTS, {"items": items})
		peer.events_sent = authority.events.size()


func _send(peer: Dictionary, type: String, fields: Dictionary) -> void:
	var ws: WebSocketPeer = peer.ws
	if ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		ws.send_text(KarmanyNetProtocol.server_message(type, fields))


# --- Persistencia -------------------------------------------------------------

func _save_state() -> void:
	if state_path.is_empty():
		return
	var codes: Dictionary = {}
	for seat in seat_codes.keys():
		codes[String(seat)] = seat_codes[seat]
	var payload := {"format": STATE_FORMAT, "version": state_version, "record": authority.to_record(), "codes": codes}
	var tmp := state_path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("SERVIDOR: no se pudo escribir %s" % tmp)
		return
	file.store_string(JSON.stringify(payload))
	file.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(state_path))


func _generate_code() -> String:
	var bytes := Crypto.new().generate_random_bytes(CODE_LENGTH)
	var code := ""
	for b in bytes:
		code += CODE_ALPHABET[b % CODE_ALPHABET.length()]
	return code


func _fail(message: String) -> bool:
	last_error = message
	return false

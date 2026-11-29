class_name KarmanyNetClient
extends Node

# M2.5: cliente de la partida en red. Se identifica con asiento + código,
# recibe su vista y los eventos públicos y envía comandos. Si la conexión cae,
# reintenta con el mismo código y el servidor le reenvía su vista actual.

signal welcomed(seat: StringName, seats: Array)
signal view_received(version: int, view: Dictionary)
signal events_received(items: Array)
signal command_result(seq: int, ok: bool, error: String)
signal server_error(code: String, message: String)
signal connection_changed(connected: bool)

const RETRY_MS: int = 1000

var url: String = ""
var seat: StringName = &""
var code: String = ""
var room: String = ""
var auto_reconnect: bool = true
var view: Dictionary = {}
var view_version: int = -1
var events: Array = []
var identified: bool = false

var _ws: WebSocketPeer = null
var _seq: int = 0
var _was_open: bool = false
var _next_retry_ms: int = 0
var _active: bool = false


func connect_to(p_url: String, p_seat: StringName, p_code: String, p_room: String = "") -> bool:
	url = p_url
	seat = p_seat
	code = p_code
	room = p_room
	_active = true
	return _open()


func disconnect_from_server() -> void:
	_active = false
	if _ws != null:
		_ws.close(1000, "Cliente cerrado")


# Simula una caída de red (tests y diagnóstico): cierra sin desactivar el reintento.
func drop_connection() -> void:
	if _ws != null:
		_ws.close(4000, "Caída simulada")


func is_open() -> bool:
	return _ws != null and _ws.get_ready_state() == WebSocketPeer.STATE_OPEN


func send_setup(karmany_id: StringName) -> int:
	_seq += 1
	_send(KarmanyNetProtocol.setup_command(_seq, karmany_id))
	return _seq


func send_choice(kind: int, options: Array, replacement: StringName = &"") -> int:
	_seq += 1
	_send(KarmanyNetProtocol.choice_command(_seq, kind, options, replacement))
	return _seq


# Para pruebas de seguridad: envía texto arbitrario al servidor.
func send_raw(text: String) -> void:
	_send(text)


func _open() -> bool:
	_ws = WebSocketPeer.new()
	_ws.inbound_buffer_size = KarmanyNetProtocol.MAX_SERVER_MESSAGE_BYTES
	identified = false
	_was_open = false
	return _ws.connect_to_url(url) == OK


func _process(_delta: float) -> void:
	poll()


func poll() -> void:
	if _ws == null:
		return
	_ws.poll()
	var state := _ws.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		if not _was_open:
			_was_open = true
			connection_changed.emit(true)
			_send(KarmanyNetProtocol.hello(seat, code, room))
		while _ws.get_available_packet_count() > 0:
			_handle(_ws.get_packet().get_string_from_utf8())
	elif state == WebSocketPeer.STATE_CLOSED:
		if _was_open:
			_was_open = false
			identified = false
			connection_changed.emit(false)
			_next_retry_ms = Time.get_ticks_msec() + RETRY_MS
		if _active and auto_reconnect and Time.get_ticks_msec() >= _next_retry_ms:
			_next_retry_ms = Time.get_ticks_msec() + RETRY_MS
			_open()


func _handle(text: String) -> void:
	var parsed := KarmanyNetProtocol.parse_server_message(text)
	if not bool(parsed.ok):
		return
	var msg: Dictionary = parsed.msg
	match String(msg.t):
		KarmanyNetProtocol.T_WELCOME:
			identified = true
			# Cada bienvenida abre una sesión nueva: un servidor reiniciado
			# (p. ej. restaurado desde la base) vuelve a numerar sus vistas.
			view_version = -1
			welcomed.emit(StringName(String(msg.get("seat", ""))), msg.get("seats", []))
		KarmanyNetProtocol.T_VIEW:
			var version := int(msg.get("version", -1))
			if version >= view_version:
				view_version = version
				view = msg.get("view", {})
				view_received.emit(version, view)
		KarmanyNetProtocol.T_EVENTS:
			for item in msg.get("items", []):
				if item is Dictionary and int(item.get("n", -1)) >= events.size():
					events.append(item)
			events_received.emit(msg.get("items", []))
		KarmanyNetProtocol.T_RESULT:
			command_result.emit(int(msg.get("seq", -1)), bool(msg.get("ok", false)), String(msg.get("error", "")))
		KarmanyNetProtocol.T_ERROR:
			server_error.emit(String(msg.get("code", "")), String(msg.get("message", "")))


func _send(text: String) -> void:
	if is_open():
		_ws.send_text(text)

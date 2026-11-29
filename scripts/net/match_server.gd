class_name KarmanyMatchServer
extends Node

# M2.2/M3.2: servidor de partidas en red. Escucha WebSocket y aloja varias
# salas a la vez. Cada conexión se identifica con sala + asiento + código
# secreto; los comandos pasan por la KarmanyMatchAuthority de su sala y cada
# cliente recibe solo la vista de su asiento.
#
# - Sala LAN (M2): creada al arrancar con start_new/start_from_state; el
#   cliente no envía "room".
# - Salas en línea (M3): se resuelven con un resolutor (Supabase) cuando llega
#   el primer jugador; el estado de cada sala se guarda en disco tras cada
#   comando y se reconstruye si el servidor se reinicia.

signal match_changed(version: int)
signal client_bound(seat: StringName)
signal client_unbound(seat: StringName)
signal room_finished(room_id: String)

const LAN_ROOM: String = "lan"
const CODE_ALPHABET: String = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const CODE_LENGTH: int = 6
const STATE_FORMAT: String = "karmany_server_state"
const HELLO_TIMEOUT_MS: int = 10000
const MAX_ROOMS: int = 200
# M5: límites contra abuso y para un servidor pequeño.
const MAX_PEERS: int = 400
const RATE_WINDOW_MS: int = 10000
const RATE_MAX_MESSAGES: int = 80        # por conexión y ventana
const MAX_BAD_MESSAGES: int = 10         # mensajes inválidos antes de cerrar
const MAX_RESOLVING: int = 20            # cargas de sala simultáneas desde la base
const UNAVAILABLE_CACHE_MS: int = 30000  # una sala rechazada no se vuelve a consultar en 30 s

# Compatibilidad M2: alias de la sala LAN.
var authority: KarmanyMatchAuthority:
	get: return _room_authority(LAN_ROOM)
var seat_codes: Dictionary:
	get: return (rooms[LAN_ROOM].codes if rooms.has(LAN_ROOM) else {})
var state_version: int:
	get: return int(rooms[LAN_ROOM].version) if rooms.has(LAN_ROOM) else 0

var rooms: Dictionary = {}               # room_id -> {authority, codes, version, state_path, finished_reported}
# M4.1: plazo por decisión y gracia para un asiento desconectado. Al vencer,
# la IA de relevo decide por ese asiento (comando "auto" del registro).
var turn_seconds: float = 90.0
var away_seconds: float = 20.0
# M5: una sala en línea sin nadie conectado se descarga de memoria tras este
# tiempo (su registro ya está en la base y se reconstruye al volver).
var room_idle_seconds: float = 300.0
var log_events: bool = true
var resolver: Object = null              # resolve_room(room_id) -> {"ok", "seed", "seats":[{seat, code}]}; finish_room(room_id, ranking)
var state_dir: String = ""
var last_error: String = ""

var _tcp: TCPServer = null
var _peers: Array[Dictionary] = []       # {ws, room, seat, since, events_sent}
var _resolving: Dictionary = {}          # room_id -> [peer, msg] pendientes
var _unavailable: Dictionary = {}        # room_id -> ticks hasta los que no se reconsulta


# --- Arranque --------------------------------------------------------------

func start_new(port: int, seed_value: int, primary: StringName, extra: Array[StringName], p_state_path: String = "") -> bool:
	var new_authority := KarmanyMatchAuthority.new()
	if not new_authority.create(seed_value, primary, extra):
		return _fail("No se pudo crear la partida: %s" % new_authority.last_error)
	var codes: Dictionary = {}
	for seat in new_authority.get_human_seats():
		codes[seat] = _generate_code()
	if not _listen(port):
		return false
	_add_room(LAN_ROOM, new_authority, codes, p_state_path, 0)
	return true


func start_from_state(port: int, p_state_path: String) -> bool:
	var loaded := _load_room_state(p_state_path)
	if not bool(loaded.ok):
		return _fail(loaded.error)
	if not _listen(port):
		return false
	_add_room(LAN_ROOM, loaded.authority, loaded.codes, p_state_path, loaded.version)
	return true


# Modo servicio (M3): sin sala LAN; las salas se cargan bajo demanda.
func start_service(port: int, p_resolver: Object, p_state_dir: String) -> bool:
	if p_resolver == null:
		return _fail("Falta el resolutor de salas.")
	resolver = p_resolver
	state_dir = p_state_dir
	if not state_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(state_dir))
	return _listen(port)


func _listen(port: int) -> bool:
	if _tcp != null:
		return true
	var tcp := TCPServer.new()
	if tcp.listen(port) != OK:
		return _fail("No se pudo escuchar en el puerto %d." % port)
	_tcp = tcp
	return true


func _add_room(room_id: String, p_authority: KarmanyMatchAuthority, codes: Dictionary, path: String, version: int) -> void:
	rooms[room_id] = {"authority": p_authority, "codes": codes, "version": version, "state_path": path, "finished_reported": p_authority.is_finished(), "awaited_key": "", "awaited_since": Time.get_ticks_msec(), "empty_since": Time.get_ticks_msec()}
	_save_room(room_id)


func stop() -> void:
	for peer in _peers:
		(peer.ws as WebSocketPeer).close(1001, "Servidor detenido")
	_peers.clear()
	if _tcp != null:
		_tcp.stop()
		_tcp = null


func get_port() -> int:
	return _tcp.get_local_port() if _tcp != null else 0


func get_seat_code(seat: StringName, room_id: String = LAN_ROOM) -> String:
	return String(rooms[room_id].codes.get(seat, "")) if rooms.has(room_id) else ""


func get_room_authority(room_id: String) -> KarmanyMatchAuthority:
	return _room_authority(room_id)


func is_seat_connected(seat: StringName, room_id: String = LAN_ROOM) -> bool:
	for peer in _peers:
		if peer.room == room_id and peer.seat == seat and (peer.ws as WebSocketPeer).get_ready_state() == WebSocketPeer.STATE_OPEN:
			return true
	return false


func _room_authority(room_id: String) -> KarmanyMatchAuthority:
	return rooms[room_id].authority if rooms.has(room_id) else null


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
		var connection := _tcp.take_connection()
		if _peers.size() >= MAX_PEERS:
			connection.disconnect_from_host()
			_log("peer_rejected", {"reason": "server_full"})
			continue
		if ws.accept_stream(connection) == OK:
			_peers.append({"ws": ws, "room": "", "seat": &"", "since": Time.get_ticks_msec(), "events_sent": 0, "win_start": Time.get_ticks_msec(), "win_count": 0, "bad": 0})
	var now := Time.get_ticks_msec()
	for peer in _peers.duplicate():
		var ws: WebSocketPeer = peer.ws
		ws.poll()
		var state := ws.get_ready_state()
		if state == WebSocketPeer.STATE_OPEN:
			while ws.get_available_packet_count() > 0 and ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
				if not _within_rate(peer, now):
					ws.close(4008, "Demasiados mensajes")
					_log("peer_rejected", {"reason": "rate", "room": peer.room})
					break
				_handle(peer, ws.get_packet().get_string_from_utf8())
			if peer.seat == &"" and not _is_waiting(peer) and now - int(peer.since) > HELLO_TIMEOUT_MS:
				ws.close(4001, "Sin identificación")
		elif state == WebSocketPeer.STATE_CLOSED:
			_peers.erase(peer)
			if peer.seat != &"":
				client_unbound.emit(peer.seat)
				_push_room(peer.room)   # los demás ven al asiento como ausente
	_check_timers(now)
	_evict_idle_rooms(now)


func _within_rate(peer: Dictionary, now: int) -> bool:
	if now - int(peer.win_start) >= RATE_WINDOW_MS:
		peer.win_start = now
		peer.win_count = 0
	peer.win_count = int(peer.win_count) + 1
	return int(peer.win_count) <= RATE_MAX_MESSAGES


# M5: libera las salas en línea abandonadas. El registro ya está guardado en
# la base (se espera a que no haya escritura pendiente) y la sala se vuelve a
# cargar desde ahí si alguien regresa; una sala terminada ya no se recarga.
func _evict_idle_rooms(now: int) -> void:
	for room_id in rooms.keys():
		if room_id == LAN_ROOM:
			continue
		var room: Dictionary = rooms[room_id]
		if _connected_count(room_id) > 0:
			room.empty_since = now
			continue
		if now - int(room.empty_since) < int(room_idle_seconds * 1000.0):
			continue
		if resolver != null and resolver.has_method("is_saving") and resolver.is_saving(room_id):
			continue
		var room_authority: KarmanyMatchAuthority = room.authority
		rooms.erase(room_id)
		_log("room_unloaded", {"room": room_id, "finished": room_authority.is_finished(), "commands": room_authority.commands.size()})


func _connected_count(room_id: String) -> int:
	var count := 0
	for peer in _peers:
		if peer.room == room_id and peer.seat != &"" and (peer.ws as WebSocketPeer).get_ready_state() == WebSocketPeer.STATE_OPEN:
			count += 1
	return count


# M5: registro de operación en una línea legible (lo recogen los logs del
# alojamiento). Nunca incluye códigos de asiento ni datos de cuentas.
func _log(event: String, fields: Dictionary = {}) -> void:
	if not log_events:
		return
	var parts := PackedStringArray(["KARMANY", "event=%s" % event])
	for key in fields.keys():
		parts.append("%s=%s" % [key, str(fields[key])])
	print(" ".join(parts))


func _check_timers(now: int) -> void:
	for room_id in rooms.keys():
		var room: Dictionary = rooms[room_id]
		var room_authority: KarmanyMatchAuthority = room.authority
		if room_authority.is_finished():
			continue
		var awaited := room_authority.get_awaited_seat()
		var key := "%s|%d" % [String(awaited), room_authority.commands.size()]
		if key != String(room.awaited_key):
			room.awaited_key = key
			room.awaited_since = now
			continue
		if awaited == &"":
			continue
		if room_id != LAN_ROOM and _connected_count(room_id) == 0:
			# M5: sin nadie conectado la partida se pausa (no juega la IA sola).
			room.awaited_since = now
			continue
		var elapsed := now - int(room.awaited_since)
		var connected := is_seat_connected(awaited, room_id)
		if elapsed >= int(turn_seconds * 1000.0) or (not connected and elapsed >= int(away_seconds * 1000.0)):
			if room_authority.submit_relief(awaited):
				_log("relief", {"room": room_id, "seat": awaited, "reason": "timeout" if connected else "away"})
				_after_room_change(room_id)
			else:
				push_error("SERVIDOR: el relevo de %s en %s falló: %s" % [awaited, room_id, room_authority.last_error])
				room.awaited_since = now


func _is_waiting(peer: Dictionary) -> bool:
	for list in _resolving.values():
		for item in list:
			if item[0] == peer:
				return true
	return false


func _handle(peer: Dictionary, text: String) -> void:
	var parsed := KarmanyNetProtocol.parse_client_message(text)
	if not bool(parsed.ok):
		peer.bad = int(peer.get("bad", 0)) + 1
		if int(peer.bad) >= MAX_BAD_MESSAGES:
			(peer.ws as WebSocketPeer).close(4003, "Demasiados mensajes inválidos")
			_log("peer_rejected", {"reason": "bad_messages", "room": peer.room})
			return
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
	var room_id: String = String(msg.get("room", "")) if String(msg.get("room", "")) != "" else LAN_ROOM
	if not rooms.has(room_id):
		if room_id == LAN_ROOM or resolver == null:
			_send(peer, KarmanyNetProtocol.T_ERROR, {"code": "room_unavailable", "message": "La sala no existe en este servidor."})
			return
		if room_id.length() > KarmanyNetProtocol.MAX_ID_LENGTH or Time.get_ticks_msec() < int(_unavailable.get(room_id, 0)):
			_send(peer, KarmanyNetProtocol.T_ERROR, {"code": "room_unavailable", "message": "La sala no está disponible."})
			return
		if _resolving.has(room_id):
			_resolving[room_id].append([peer, msg])
			return
		if rooms.size() >= MAX_ROOMS:
			_send(peer, KarmanyNetProtocol.T_ERROR, {"code": "server_full", "message": "Servidor lleno."})
			return
		if _resolving.size() >= MAX_RESOLVING:
			_send(peer, KarmanyNetProtocol.T_ERROR, {"code": "server_busy", "message": "Servidor ocupado; reintenta en unos segundos."})
			return
		_resolving[room_id] = [[peer, msg]]
		_resolve_room(room_id)
		return
	var room: Dictionary = rooms[room_id]
	var seat: StringName = msg.seat
	if not room.codes.has(seat) or String(room.codes[seat]) != String(msg.code):
		_send(peer, KarmanyNetProtocol.T_ERROR, {"code": "bad_code", "message": "Asiento o código incorrecto."})
		return
	for other in _peers:
		if other != peer and other.room == room_id and other.seat == seat:
			(other.ws as WebSocketPeer).close(4002, "Sustituida por una nueva conexión")
			other.seat = &""
	peer.room = room_id
	peer.seat = seat
	peer.events_sent = 0
	var seats: Array = []
	for value in room.codes.keys():
		seats.append(String(value))
	_send(peer, KarmanyNetProtocol.T_WELCOME, {"v": KarmanyNetProtocol.PROTOCOL_VERSION, "room": room_id, "seat": seat, "seats": seats})
	_push_room(room_id)   # incluye a este cliente; los demás ven que volvió
	client_bound.emit(seat)


func _resolve_room(room_id: String) -> void:
	var ok := false
	var error := "La sala no está disponible."
	var path := "" if state_dir.is_empty() else state_dir.path_join("%s.json" % room_id)
	if not path.is_empty() and FileAccess.file_exists(path):
		# Reinicio del servidor: se reconstruye la sala desde su último estado.
		var loaded := _load_room_state(path)
		if bool(loaded.ok):
			_add_room(room_id, loaded.authority, loaded.codes, path, loaded.version)
			ok = true
		else:
			error = loaded.error
	else:
		var config: Dictionary = await resolver.resolve_room(room_id)
		var built := _build_room_from_config(config)
		if bool(built.ok):
			_add_room(room_id, built.authority, built.codes, path, 0)
			ok = true
		else:
			error = built.error
	if ok:
		_log("room_loaded", {"room": room_id, "commands": (rooms[room_id].authority as KarmanyMatchAuthority).commands.size()})
	else:
		_unavailable[room_id] = Time.get_ticks_msec() + UNAVAILABLE_CACHE_MS
		_log("room_rejected", {"room": room_id})
	var waiting: Array = _resolving.get(room_id, [])
	_resolving.erase(room_id)
	for item in waiting:
		if (item[0].ws as WebSocketPeer).get_ready_state() != WebSocketPeer.STATE_OPEN:
			continue
		if ok:
			_handle_hello(item[0], item[1])
		else:
			_send(item[0], KarmanyNetProtocol.T_ERROR, {"code": "room_unavailable", "message": error})


# Configuración de sala del resolutor: {"ok":true,"seed":N,"seats":[{"seat":"player_1","code":"ABC123"}, ...]}
func _build_room_from_config(config: Dictionary) -> Dictionary:
	if not bool(config.get("ok", false)):
		return {"ok": false, "error": String(config.get("error", "La sala no está en juego."))}
	var seed_value := int(config.get("seed", 0))
	var seats_raw: Variant = config.get("seats", [])
	if seed_value <= 0 or not (seats_raw is Array) or (seats_raw as Array).is_empty() or (seats_raw as Array).size() > 4:
		return {"ok": false, "error": "Configuración de sala no válida."}
	var codes: Dictionary = {}
	var ordered: Array[StringName] = []
	var record_value: Variant = config.get("record", null)
	for row in seats_raw:
		if not (row is Dictionary) or not KarmanyNetProtocol.SEAT_IDS.has(String(row.get("seat", ""))) or String(row.get("code", "")).is_empty():
			return {"ok": false, "error": "Asiento de sala no válido."}
		var seat := StringName(String(row["seat"]))
		codes[seat] = String(row["code"])
		ordered.append(seat)
	ordered.sort()
	if record_value is Dictionary:
		# M4: la sala ya tenía partida en curso (p. ej. el servidor se reinició
		# sin disco): se reconstruye rejugando el registro guardado en la base.
		var restored := KarmanyMatchAuthority.restore(record_value)
		if not bool(restored.get("ok", false)):
			return {"ok": false, "error": "No se pudo reconstruir la partida: %s" % restored.get("error", "")}
		var restored_authority: KarmanyMatchAuthority = restored.authority
		var restored_seats: Array[StringName] = [restored_authority.primary_seat]
		restored_seats.append_array(restored_authority.extra_human_seats)
		restored_seats.sort()
		if restored_authority.match_seed != seed_value or restored_seats != ordered:
			return {"ok": false, "error": "El registro guardado no corresponde a la sala."}
		return {"ok": true, "authority": restored_authority, "codes": codes}
	var extra: Array[StringName] = ordered.slice(1)
	var new_authority := KarmanyMatchAuthority.new()
	if not new_authority.create(seed_value, ordered[0], extra):
		return {"ok": false, "error": "No se pudo crear la partida: %s" % new_authority.last_error}
	return {"ok": true, "authority": new_authority, "codes": codes}


func _handle_command(peer: Dictionary, msg: Dictionary) -> void:
	if peer.seat == &"" or not rooms.has(peer.room):
		_send(peer, KarmanyNetProtocol.T_ERROR, {"code": "not_identified", "message": "Identifícate antes de jugar."})
		return
	var room: Dictionary = rooms[peer.room]
	var room_authority: KarmanyMatchAuthority = room.authority
	var ok := false
	if msg.type == "setup":
		ok = room_authority.submit_setup_choice(peer.seat, msg.karmany_id)
	else:
		ok = room_authority.submit_choice(peer.seat, msg.kind, msg.options, msg.replacement)
	_send(peer, KarmanyNetProtocol.T_RESULT, {"seq": msg.seq, "ok": ok, "error": "" if ok else room_authority.last_error})
	if ok:
		_after_room_change(peer.room)


func _after_room_change(room_id: String) -> void:
	var room: Dictionary = rooms[room_id]
	var room_authority: KarmanyMatchAuthority = room.authority
	room.version = int(room.version) + 1
	_save_room(room_id)
	if resolver != null and room_id != LAN_ROOM and resolver.has_method("save_record") and not room_authority.is_finished():
		resolver.save_record(room_id, room_authority.to_record())
	_push_room(room_id)
	match_changed.emit(int(room.version))
	if room_authority.is_finished() and not bool(room.finished_reported):
		room.finished_reported = true
		_log("room_finished", {"room": room_id, "commands": room_authority.commands.size()})
		room_finished.emit(room_id)
		if resolver != null and room_id != LAN_ROOM and resolver.has_method("finish_room"):
			resolver.finish_room(room_id, KarmanyNetProtocol.to_wire(room_authority.session.final_result.get("ranking", [])))


func _push_room(room_id: String) -> void:
	if not rooms.has(room_id):
		return
	for other in _peers:
		if other.seat != &"" and other.room == room_id:
			_push_to(other)


func _push_to(peer: Dictionary) -> void:
	var room: Dictionary = rooms[peer.room]
	var room_authority: KarmanyMatchAuthority = room.authority
	var view := room_authority.get_seat_view(peer.seat)
	view["room"] = peer.room
	var awaited := room_authority.get_awaited_seat()
	view["awaited_seat"] = awaited
	view["finished"] = room_authority.is_finished()
	var elapsed := Time.get_ticks_msec() - int(room.awaited_since)
	view["seconds_left"] = maxi(0, int(ceil(turn_seconds - elapsed / 1000.0))) if awaited != &"" else 0
	view["turn_seconds"] = int(turn_seconds)
	var away: Array = []
	for seat in room.codes.keys():
		if not is_seat_connected(seat, peer.room):
			away.append(String(seat))
	view["away_seats"] = away
	if room_authority.is_finished():
		view["final_result"] = room_authority.session.final_result
	_send(peer, KarmanyNetProtocol.T_VIEW, {"version": room.version, "view": view})
	var items := room_authority.get_events_since(int(peer.events_sent))
	if not items.is_empty():
		_send(peer, KarmanyNetProtocol.T_EVENTS, {"items": items})
		peer.events_sent = room_authority.events.size()


func _send(peer: Dictionary, type: String, fields: Dictionary) -> void:
	var ws: WebSocketPeer = peer.ws
	if ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		ws.send_text(KarmanyNetProtocol.server_message(type, fields))


# --- Persistencia -------------------------------------------------------------

func _save_room(room_id: String) -> void:
	var room: Dictionary = rooms[room_id]
	var path: String = room.state_path
	if path.is_empty():
		return
	var codes: Dictionary = {}
	for seat in room.codes.keys():
		codes[String(seat)] = room.codes[seat]
	var payload := {"format": STATE_FORMAT, "room": room_id, "version": room.version, "record": (room.authority as KarmanyMatchAuthority).to_record(), "codes": codes}
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("SERVIDOR: no se pudo escribir %s" % tmp)
		return
	file.store_string(JSON.stringify(payload))
	file.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path))


func _load_room_state(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "No existe el estado del servidor."}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not (json.data is Dictionary):
		return {"ok": false, "error": "Estado del servidor ilegible."}
	var data: Dictionary = json.data
	if String(data.get("format", "")) != STATE_FORMAT or not (data.get("codes") is Dictionary):
		return {"ok": false, "error": "Estado del servidor no compatible."}
	var restored := KarmanyMatchAuthority.restore(data.get("record"))
	if not bool(restored.get("ok", false)):
		return {"ok": false, "error": "No se pudo reconstruir la partida: %s" % restored.get("error", "")}
	var codes: Dictionary = {}
	for seat in data["codes"].keys():
		codes[StringName(String(seat))] = String(data["codes"][seat])
	return {"ok": true, "authority": restored["authority"], "codes": codes, "version": int(data.get("version", 0))}


func _generate_code() -> String:
	var bytes := Crypto.new().generate_random_bytes(CODE_LENGTH)
	var code := ""
	for b in bytes:
		code += CODE_ALPHABET[b % CODE_ALPHABET.length()]
	return code


func _fail(message: String) -> bool:
	last_error = message
	return false

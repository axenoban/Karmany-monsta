class_name KarmanyNetProtocol
extends RefCounted

# M2.1: protocolo de la partida en red. Mensajes JSON sobre WebSocket.
#
# Cliente -> servidor
#   {"t":"hello","v":1,"seat":"player_2","code":"ABC123","room":"<id de sala>"}
#     "room" es opcional (M3): vacío = partida LAN del servidor.
#   {"t":"command","seq":4,"type":"setup","karmany_id":"K-01"}
#   {"t":"command","seq":5,"type":"choice","kind":1,"options":["..."],"replacement":""}
#   {"t":"ping"}
# Servidor -> cliente
#   {"t":"welcome","v":1,"seat":"player_2","seats":[...]}
#   {"t":"view","version":12,"view":{...}}        solo la vista de ese asiento
#   {"t":"result","seq":5,"ok":true,"error":""}
#   {"t":"events","items":[{"n":3,"seat":"player_4","text":"Explorar (0, 2)","ok":true}]}
#   {"t":"error","code":"bad_code","message":"..."}
#   {"t":"pong"}

const PROTOCOL_VERSION: int = 1
# Lo que acepta el servidor de un cliente. Las vistas del servidor son mayores.
const MAX_CLIENT_MESSAGE_BYTES: int = 8192
const MAX_SERVER_MESSAGE_BYTES: int = 1048576
const MAX_SEQ: int = 1000000000
const MAX_OPTIONS: int = 16
const MAX_ID_LENGTH: int = 96
const SEAT_IDS: Array[String] = ["player_1", "player_2", "player_3", "player_4"]
static var ROOM_ID_REGEX: RegEx = RegEx.create_from_string("^[A-Za-z0-9_-]{1,64}$")

const T_HELLO: String = "hello"
const T_COMMAND: String = "command"
const T_PING: String = "ping"
const T_WELCOME: String = "welcome"
const T_VIEW: String = "view"
const T_RESULT: String = "result"
const T_EVENTS: String = "events"
const T_ERROR: String = "error"
const T_PONG: String = "pong"


# Valida un mensaje recibido del cliente. Devuelve {"ok":true,"msg":{...}} con
# tipos normalizados, o {"ok":false,"error":"..."}. Nunca lanza.
static func parse_client_message(text: String) -> Dictionary:
	if text.length() == 0 or text.to_utf8_buffer().size() > MAX_CLIENT_MESSAGE_BYTES:
		return _bad("Mensaje vacío o demasiado grande.")
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return _bad("El mensaje no es un objeto JSON.")
	var data: Dictionary = json.data
	match String(data.get("t", "")):
		T_HELLO:
			if not _is_int(data.get("v")) or int(data["v"]) != PROTOCOL_VERSION:
				return _bad("Versión de protocolo no compatible.")
			if not _is_id(data.get("seat")) or not SEAT_IDS.has(String(data["seat"])):
				return _bad("Asiento no válido.")
			if not _is_id(data.get("code")):
				return _bad("Código no válido.")
			var room: Variant = data.get("room", "")
			if not (room is String) or String(room).length() > 64 or not ROOM_ID_REGEX.search(String(room) if String(room) != "" else "lan"):
				return _bad("Sala no válida.")
			return {"ok": true, "msg": {"t": T_HELLO, "seat": StringName(String(data["seat"])), "code": String(data["code"]), "room": String(room)}}
		T_COMMAND:
			if not _is_int(data.get("seq")) or int(data["seq"]) < 0 or int(data["seq"]) > MAX_SEQ:
				return _bad("Secuencia no válida.")
			var seq := int(data["seq"])
			match String(data.get("type", "")):
				"setup":
					if not _is_id(data.get("karmany_id")):
						return _bad("Karmany no válido.")
					return {"ok": true, "msg": {"t": T_COMMAND, "seq": seq, "type": "setup", "karmany_id": StringName(String(data["karmany_id"]))}}
				"choice":
					if not _is_int(data.get("kind")) or int(data["kind"]) < 0 or int(data["kind"]) > 32:
						return _bad("Tipo de decisión no válido.")
					if not (data.get("options") is Array) or (data["options"] as Array).is_empty() or (data["options"] as Array).size() > MAX_OPTIONS:
						return _bad("Opciones no válidas.")
					var options: Array[StringName] = []
					for value in data["options"]:
						if not _is_id(value):
							return _bad("Opción no válida.")
						options.append(StringName(String(value)))
					var replacement: Variant = data.get("replacement", "")
					if not (replacement is String) or String(replacement).length() > MAX_ID_LENGTH:
						return _bad("Reemplazo no válido.")
					return {"ok": true, "msg": {"t": T_COMMAND, "seq": seq, "type": "choice", "kind": int(data["kind"]), "options": options, "replacement": StringName(String(replacement))}}
			return _bad("Tipo de comando desconocido.")
		T_PING:
			return {"ok": true, "msg": {"t": T_PING}}
	return _bad("Tipo de mensaje desconocido.")


static func parse_server_message(text: String) -> Dictionary:
	if text.length() == 0 or text.to_utf8_buffer().size() > MAX_SERVER_MESSAGE_BYTES:
		return _bad("Mensaje del servidor vacío o demasiado grande.")
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return _bad("Mensaje del servidor no es un objeto JSON.")
	var data: Dictionary = json.data
	if not [T_WELCOME, T_VIEW, T_RESULT, T_EVENTS, T_ERROR, T_PONG].has(String(data.get("t", ""))):
		return _bad("Tipo de mensaje del servidor desconocido.")
	return {"ok": true, "msg": data}


static func hello(seat: StringName, code: String, room: String = "") -> String:
	var payload := {"t": T_HELLO, "v": PROTOCOL_VERSION, "seat": String(seat), "code": code}
	if room != "":
		payload["room"] = room
	return JSON.stringify(payload)


static func setup_command(seq: int, karmany_id: StringName) -> String:
	return JSON.stringify({"t": T_COMMAND, "seq": seq, "type": "setup", "karmany_id": String(karmany_id)})


static func choice_command(seq: int, kind: int, options: Array, replacement: StringName = &"") -> String:
	var ids: Array = []
	for option in options:
		ids.append(String(option))
	return JSON.stringify({"t": T_COMMAND, "seq": seq, "type": "choice", "kind": kind, "options": ids, "replacement": String(replacement)})


static func server_message(type: String, fields: Dictionary) -> String:
	var payload := {"t": type}
	payload.merge(to_wire(fields), true)
	return JSON.stringify(payload)


# Convierte tipos de Godot a JSON: StringName -> String, Vector2i -> [x, y],
# arrays empaquetados -> Array. Los Resources u objetos se rechazan (null).
static func to_wire(value: Variant) -> Variant:
	match typeof(value):
		TYPE_STRING_NAME:
			return String(value)
		TYPE_VECTOR2I:
			return [value.x, value.y]
		TYPE_VECTOR2:
			return [value.x, value.y]
		TYPE_PACKED_STRING_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_FLOAT32_ARRAY:
			return Array(value)
		TYPE_ARRAY:
			var out: Array = []
			for item in value:
				out.append(to_wire(item))
			return out
		TYPE_DICTIONARY:
			var out_dict: Dictionary = {}
			for key in value.keys():
				out_dict[String(key)] = to_wire(value[key])
			return out_dict
		TYPE_OBJECT:
			return null
	return value


static func _is_int(value: Variant) -> bool:
	return (value is int) or (value is float and is_equal_approx(value, roundf(value)))


static func _is_id(value: Variant) -> bool:
	return value is String and not String(value).is_empty() and String(value).length() <= MAX_ID_LENGTH


static func _bad(message: String) -> Dictionary:
	return {"ok": false, "error": message}

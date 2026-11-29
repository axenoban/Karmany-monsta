class_name KarmanySupabaseRoomResolver
extends Node

# M3.2: el servidor de partida carga cada sala desde Supabase y registra el
# resultado. Producción usa el secreto propio del servidor (mínimo privilegio:
# solo cargar salas en juego y guardar resultados) con la clave pública; el
# modo con clave de servicio queda como alternativa. Ninguno se distribuye en
# el cliente: llegan por variables de entorno del servidor.

var client: KarmanySupabaseClient = null
var server_secret: String = ""


func configure(url: String, api_key: String, rest_prefix: String = "/rest/v1", p_server_secret: String = "") -> bool:
	client = KarmanySupabaseClient.new()
	client.persist_session = false
	client.rest_prefix = rest_prefix
	add_child(client)
	server_secret = p_server_secret
	return client.configure(url, api_key)


const ROOM_ID_PATTERN: String = "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"
var _room_id_regex := RegEx.create_from_string(ROOM_ID_PATTERN)


func resolve_room(room_id: String) -> Dictionary:
	# M5: las salas de Supabase son UUID; otra cosa no llega a la base.
	if _room_id_regex.search(room_id) == null:
		return {"ok": false, "error": "La sala no está disponible."}
	var result: Dictionary
	if server_secret.is_empty():
		result = await client.call_rpc("server_get_room", {"p_room": room_id})
	else:
		result = await client.call_rpc("server_get_room_with_secret", {"p_room": room_id, "p_secret": server_secret})
	if not bool(result.ok) or not (result.data is Dictionary):
		return {"ok": false, "error": "La sala no está en juego." if bool(result.ok) else String(result.error)}
	var data: Dictionary = result.data
	if String(data.get("status", "")) != "playing":
		return {"ok": false, "error": "La sala no está en juego."}
	var config := {"ok": true, "seed": int(data.get("seed", 0)), "seats": data.get("seats", [])}
	if data.get("record") is Dictionary:
		config["record"] = data["record"]
	return config


# M4: el registro de la partida se guarda en la base tras cada jugada, porque
# el plan gratuito del alojamiento no conserva disco. Una sola escritura en
# curso por sala: si llega otra jugada, se envía después la más reciente, así
# una respuesta lenta nunca pisa un registro más nuevo.
var _latest_record: Dictionary = {}
var _saving: Dictionary = {}


func save_record(room_id: String, record: Dictionary) -> void:
	if server_secret.is_empty():
		return
	_latest_record[room_id] = record
	if bool(_saving.get(room_id, false)):
		return
	_saving[room_id] = true
	while _latest_record.has(room_id):
		var payload: Dictionary = _latest_record[room_id]
		_latest_record.erase(room_id)
		var result: Dictionary = await client.call_rpc("server_save_record_with_secret", {"p_room": room_id, "p_record": payload, "p_secret": server_secret})
		if not bool(result.ok):
			push_error("SERVIDOR: no se pudo guardar el registro de %s: %s" % [room_id, result.error])
	_saving.erase(room_id)


func is_saving(room_id: String) -> bool:
	return bool(_saving.get(room_id, false)) or _latest_record.has(room_id)


func finish_room(room_id: String, ranking: Array) -> void:
	# El registro deja de servir al terminar: se descarta el pendiente y se
	# espera al que esté en vuelo, para que no llegue con la sala ya cerrada.
	_latest_record.erase(room_id)
	while bool(_saving.get(room_id, false)):
		await get_tree().process_frame
	var result: Dictionary
	if server_secret.is_empty():
		result = await client.call_rpc("server_finish_room", {"p_room": room_id, "p_ranking": ranking})
	else:
		result = await client.call_rpc("server_finish_room_with_secret", {"p_room": room_id, "p_ranking": ranking, "p_secret": server_secret})
	if not bool(result.ok):
		push_error("SERVIDOR: no se pudo registrar el resultado de %s: %s" % [room_id, result.error])

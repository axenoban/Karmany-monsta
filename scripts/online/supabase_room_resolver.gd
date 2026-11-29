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


func resolve_room(room_id: String) -> Dictionary:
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
	return {"ok": true, "seed": int(data.get("seed", 0)), "seats": data.get("seats", [])}


func finish_room(room_id: String, ranking: Array) -> void:
	var result: Dictionary
	if server_secret.is_empty():
		result = await client.call_rpc("server_finish_room", {"p_room": room_id, "p_ranking": ranking})
	else:
		result = await client.call_rpc("server_finish_room_with_secret", {"p_room": room_id, "p_ranking": ranking, "p_secret": server_secret})
	if not bool(result.ok):
		push_error("SERVIDOR: no se pudo registrar el resultado de %s: %s" % [room_id, result.error])

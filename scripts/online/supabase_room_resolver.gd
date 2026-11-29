class_name KarmanySupabaseRoomResolver
extends Node

# M3.2: el servidor de partida carga cada sala desde Supabase con la clave de
# servicio (nunca se distribuye en el cliente) y registra el resultado.

var client: KarmanySupabaseClient = null


func configure(url: String, service_key: String, rest_prefix: String = "/rest/v1") -> bool:
	client = KarmanySupabaseClient.new()
	client.persist_session = false
	client.rest_prefix = rest_prefix
	add_child(client)
	return client.configure(url, service_key)


func resolve_room(room_id: String) -> Dictionary:
	var result: Dictionary = await client.call_rpc("server_get_room", {"p_room": room_id})
	if not bool(result.ok) or not (result.data is Dictionary):
		return {"ok": false, "error": "La sala no está en juego." if bool(result.ok) else String(result.error)}
	var data: Dictionary = result.data
	if String(data.get("status", "")) != "playing":
		return {"ok": false, "error": "La sala no está en juego."}
	return {"ok": true, "seed": int(data.get("seed", 0)), "seats": data.get("seats", [])}


func finish_room(room_id: String, ranking: Array) -> void:
	var result: Dictionary = await client.call_rpc("server_finish_room", {"p_room": room_id, "p_ranking": ranking})
	if not bool(result.ok):
		push_error("SERVIDOR: no se pudo registrar el resultado de %s: %s" % [room_id, result.error])

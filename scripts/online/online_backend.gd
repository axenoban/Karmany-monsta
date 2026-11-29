class_name KarmanyOnlineBackend
extends Node

# M3.3: operaciones del juego en línea sobre Supabase, con el usuario que
# inició sesión. Todas las escrituras van por las funciones SQL de M3.1.
# Cada método devuelve {"ok": bool, "data": ..., "error": "mensaje legible"}.

var client: KarmanySupabaseClient = null
var username: String = ""


func configure(url: String, anon_key: String, rest_prefix: String = "/rest/v1") -> bool:
	client = KarmanySupabaseClient.new()
	add_child(client)
	client.rest_prefix = rest_prefix
	return client.configure(url, anon_key)


func configure_from_project() -> bool:
	var values := KarmanyOnlineConfig.get_values()
	return configure(String(values.url), String(values.key), String(values.rest_prefix))


func is_signed_in() -> bool:
	return client != null and client.is_signed_in()


func get_user_id() -> String:
	return client.user_id if client != null else ""


# --- Cuenta -----------------------------------------------------------------

func sign_up(email: String, password: String, p_username: String) -> Dictionary:
	if p_username.length() < 3 or p_username.length() > 20:
		return _bad("El nombre debe tener entre 3 y 20 caracteres.")
	if password.length() < 8:
		return _bad("La contraseña debe tener al menos 8 caracteres.")
	var result: Dictionary = await client.sign_up(email.strip_edges(), password, p_username)
	if not result.ok:
		return _bad(result.error)
	if not client.is_signed_in():
		return {"ok": true, "data": {"confirm_email": true}, "error": ""}
	return await _load_profile()


func sign_in(email: String, password: String) -> Dictionary:
	var result: Dictionary = await client.sign_in(email.strip_edges(), password)
	if not result.ok:
		return _bad("Correo o contraseña incorrectos." if int(result.status) == 400 else result.error)
	return await _load_profile()


func restore_session() -> Dictionary:
	if not client.load_saved_session():
		return _bad("Sin sesión guardada.")
	var result: Dictionary = await client.refresh_session()
	if not result.ok:
		return _bad(result.error)
	return await _load_profile()


func sign_out() -> void:
	await client.sign_out()
	username = ""


func _load_profile() -> Dictionary:
	var result: Dictionary = await client.select("profiles?select=username&id=eq.%s" % client.user_id)
	if result.ok and result.data is Array and not (result.data as Array).is_empty():
		username = String(result.data[0].get("username", ""))
	return {"ok": true, "data": {"username": username}, "error": ""}


# --- Salas ------------------------------------------------------------------

func list_open_rooms() -> Dictionary:
	return _wrap(await client.call_rpc("list_open_rooms"))


func create_room(max_humans: int, is_public: bool) -> Dictionary:
	return _wrap(await client.call_rpc("create_room", {"p_max_humans": max_humans, "p_is_public": is_public}))


func join_room(code: String) -> Dictionary:
	return _wrap(await client.call_rpc("join_room", {"p_code": code.strip_edges().to_upper()}))


func set_ready(room_id: String, ready: bool) -> Dictionary:
	return _wrap(await client.call_rpc("set_ready", {"p_room": room_id, "p_ready": ready}))


func leave_room(room_id: String) -> Dictionary:
	return _wrap(await client.call_rpc("leave_room", {"p_room": room_id}))


func start_room(room_id: String) -> Dictionary:
	return _wrap(await client.call_rpc("start_room", {"p_room": room_id}))


# Sala y sus miembros (solo visibles para quien pertenece a la sala).
func get_room_state(room_id: String) -> Dictionary:
	var room: Dictionary = await client.select("rooms?select=id,code,host_id,max_humans,status,is_public&id=eq.%s" % room_id)
	if not room.ok or not (room.data is Array) or (room.data as Array).is_empty():
		return _bad("La sala ya no está disponible.")
	var members: Dictionary = await client.select("room_members?select=seat,ready,user_id,profiles(username)&room_id=eq.%s&order=seat" % room_id)
	if not members.ok:
		return _bad(members.error)
	return {"ok": true, "data": {"room": room.data[0], "members": members.data}, "error": ""}


# Sala activa del usuario (para volver a ella tras cerrar el juego).
func get_active_room() -> Dictionary:
	var result: Dictionary = await client.select("room_members?select=room_id,seat,rooms(status,code)&user_id=eq.%s" % client.user_id)
	if not result.ok:
		return _bad(result.error)
	for row in result.data:
		var room: Variant = row.get("rooms", {})
		if room is Dictionary and ["lobby", "playing"].has(String(room.get("status", ""))):
			return {"ok": true, "data": {"room_id": String(row.room_id), "status": String(room.status), "code": String(room.code)}, "error": ""}
	return {"ok": true, "data": {}, "error": ""}


func get_seat_ticket(room_id: String) -> Dictionary:
	var result := _wrap(await client.call_rpc("get_my_seat_ticket", {"p_room": room_id}))
	if not result.ok:
		return result
	if not (result.data is Array) or (result.data as Array).is_empty():
		return _bad("Aún no tienes asiento en una partida iniciada.")
	var ticket: Dictionary = result.data[0]
	if String(ticket.get("server_url", "")).is_empty():
		return _bad("El servidor de partidas aún no está configurado.")
	return {"ok": true, "data": ticket, "error": ""}


func _wrap(result: Dictionary) -> Dictionary:
	return {"ok": bool(result.ok), "data": result.data, "error": String(result.error)}


func _bad(message: String) -> Dictionary:
	return {"ok": false, "data": null, "error": message}

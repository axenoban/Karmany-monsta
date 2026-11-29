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


# M4: Google. En web se redirige la página y, al volver con ?code=, se
# completa con complete_web_oauth(). En escritorio se abre el navegador y el
# juego recibe el retorno en un puerto local (debe estar permitido como URL
# de redirección en Supabase: http://127.0.0.1:48765/callback).
const DESKTOP_OAUTH_PORT: int = 48765
const DESKTOP_OAUTH_WAIT_S: float = 180.0


func sign_in_with_google() -> Dictionary:
	if OS.has_feature("web"):
		var page := String(JavaScriptBridge.eval("window.location.origin + window.location.pathname", true))
		var url := client.build_oauth_url("google", page)
		JavaScriptBridge.eval("window.location.assign(%s)" % JSON.stringify(url), true)
		return {"ok": true, "data": {"redirecting": true}, "error": ""}
	var listener := TCPServer.new()
	if listener.listen(DESKTOP_OAUTH_PORT, "127.0.0.1") != OK:
		return _bad("No se pudo abrir el puerto local %d para el retorno de Google." % DESKTOP_OAUTH_PORT)
	OS.shell_open(client.build_oauth_url("google", "http://127.0.0.1:%d/callback" % DESKTOP_OAUTH_PORT))
	var auth_code := await _wait_oauth_callback(listener)
	listener.stop()
	if auth_code.is_empty():
		return _bad("No llegó la respuesta de Google (tiempo agotado o cancelado).")
	return await _finish_oauth(auth_code)


# Web: si la página volvió de Google con ?code=, termina el inicio de sesión
# y limpia la dirección. Devuelve ok=false con error vacío si no hay código.
func complete_web_oauth() -> Dictionary:
	if not OS.has_feature("web"):
		return _bad("")
	var auth_code := String(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('code') || ''", true))
	if auth_code.is_empty():
		return _bad("")
	JavaScriptBridge.eval("history.replaceState(null, '', window.location.pathname)", true)
	return await _finish_oauth(auth_code)


static func parse_oauth_request(request_text: String) -> String:
	var first_line := request_text.get_slice("\r\n", 0)
	var target := first_line.get_slice(" ", 1)
	if not target.begins_with("/callback?"):
		return ""
	for pair in target.substr(target.find("?") + 1).split("&"):
		if pair.begins_with("code="):
			return pair.substr(5).uri_decode()
	return ""


func _wait_oauth_callback(listener: TCPServer) -> String:
	var deadline := Time.get_ticks_msec() + int(DESKTOP_OAUTH_WAIT_S * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
		if not listener.is_connection_available():
			continue
		var peer := listener.take_connection()
		var text := ""
		var read_until := Time.get_ticks_msec() + 3000
		while Time.get_ticks_msec() < read_until and not text.contains("\r\n\r\n"):
			peer.poll()
			var available := peer.get_available_bytes()
			if available > 0:
				text += peer.get_utf8_string(available)
			else:
				await get_tree().process_frame
		var auth_code := parse_oauth_request(text)
		var body := "<html><body style='font-family:sans-serif'><h2>%s</h2></body></html>" % ("Listo: ya puedes volver a Karmany Monsta." if not auth_code.is_empty() else "No se recibió el código de Google.")
		peer.put_data(("HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nConnection: close\r\nContent-Length: %d\r\n\r\n%s" % [body.to_utf8_buffer().size(), body]).to_utf8_buffer())
		peer.disconnect_from_host()
		if not auth_code.is_empty():
			return auth_code
	return ""


func _finish_oauth(auth_code: String) -> Dictionary:
	var result: Dictionary = await client.exchange_oauth_code(auth_code)
	if not result.ok:
		return _bad(result.error)
	return await _load_profile()


func sign_out() -> void:
	await client.sign_out()
	username = ""


# --- M5: perfil, reportes y borrado ------------------------------------------

func change_username(p_username: String) -> Dictionary:
	var result := _wrap(await client.call_rpc("change_username", {"p_username": p_username.strip_edges()}))
	if result.ok:
		username = String(result.data)
	return result


func report_player(user_id: String, room_id: String, reason: String) -> Dictionary:
	return _wrap(await client.call_rpc("report_player", {"p_user": user_id, "p_room": room_id, "p_reason": reason.strip_edges()}))


func delete_account() -> Dictionary:
	var result := _wrap(await client.call_rpc("delete_my_account"))
	if result.ok:
		client.clear_session()
		username = ""
	return result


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
	var result := _wrap(await client.call_rpc("join_room", {"p_code": code.strip_edges().to_upper()}))
	# M5: un código inexistente llega como fila vacía (cuenta para el límite).
	if result.ok and (not (result.data is Dictionary) or (result.data as Dictionary).get("id") == null):
		return _bad("No existe una sala con ese código.")
	return result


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


# M4: partidas terminadas del usuario (más recientes primero, máximo 100).
func get_match_history() -> Dictionary:
	var result := _wrap(await client.call_rpc("my_match_history"))
	if result.ok and not (result.data is Array):
		return _bad("Respuesta de historial no válida.")
	return result


# Resumen del historial: partidas, victorias y media de puntos de legado.
static func summarize_history(rows: Array) -> Dictionary:
	var games := rows.size()
	var wins := 0
	var points := 0
	for row in rows:
		if row is Dictionary:
			wins += 1 if bool(row.get("won", false)) else 0
			points += int(row.get("legacy_points", 0))
	return {"games": games, "wins": wins, "average_points": (float(points) / games) if games > 0 else 0.0}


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

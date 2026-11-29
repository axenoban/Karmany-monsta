extends Node

# M3 · extremo a extremo con la misma API de datos que Supabase (PostgREST +
# PostgreSQL + migración real + RLS). Solo omite Supabase Auth: el test firma
# JWT de prueba. Requiere la pila local (tools/dev/local_supabase.sh) y las
# variables KARMANY_LOCAL_REST y KARMANY_LOCAL_JWT_SECRET; sin ellas se omite.
#
# Flujo: Alice crea sala → Bob la ve y se une → listo → inicio → cada uno
# obtiene solo su ticket → servidor de partida (resolutor Supabase con rol de
# servicio) → partida completa → resultado registrado en la base de datos.

const ALICE: String = "00000000-0000-0000-0000-0000000000a1"
const BOB: String = "00000000-0000-0000-0000-0000000000b2"
const CAROL: String = "00000000-0000-0000-0000-0000000000c3"
const DANA: String = "00000000-0000-0000-0000-0000000000d4"   # M5: cuenta que se borra
const GAME_PORT: int = 18930
const BotScript := preload("res://tests/m2_network_match_test.gd")

var _failures: Array[String] = []
var rest_url := ""
var secret := ""


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M3 ONLINE E2E TEST")
	print("================================")
	rest_url = OS.get_environment("KARMANY_LOCAL_REST")
	secret = OS.get_environment("KARMANY_LOCAL_JWT_SECRET")
	if rest_url.is_empty() or secret.is_empty():
		print("M3 ONLINE E2E OK (omitido: sin pila local de Supabase; lo ejecuta el job de integración en CI)")
		get_tree().quit(0)
		return
	await _run()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M3 ONLINE E2E OK - sala creada, unión, listo, inicio, tickets privados, partida por WebSocket y resultado guardado, todo contra PostgREST + RLS reales.")
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 10):
		push_error(failure)
	get_tree().quit(1)


func _backend(user_id: String) -> KarmanyOnlineBackend:
	var backend := KarmanyOnlineBackend.new()
	add_child(backend)
	backend.configure(rest_url, "anon-no-usada", "")
	backend.client.persist_session = false
	backend.client.access_token = _jwt({"sub": user_id, "role": "authenticated"})
	backend.client.user_id = user_id
	return backend


func _run() -> void:
	var alice := _backend(ALICE)
	var bob := _backend(BOB)
	var carol := _backend(CAROL)

	var created: Dictionary = await alice.create_room(2, true)
	if not created.ok:
		_fail("Alice no pudo crear sala: %s" % created.error)
		return
	var room_id := String(created.data.id)
	var code := String(created.data.code)
	var listed: Dictionary = await bob.list_open_rooms()
	_expect(listed.ok and (listed.data as Array).any(func(r: Dictionary) -> bool: return String(r.id) == room_id and String(r.host) == "Alice"), "Bob no ve la sala de Alice en la lista pública.")
	var joined: Dictionary = await bob.join_room(code.to_lower())
	_expect(joined.ok, "Bob no pudo unirse: %s" % joined.error)
	var full: Dictionary = await carol.join_room(code)
	_expect(not full.ok and String(full.error).contains("llena"), "Carol entró a una sala llena (%s)." % full.error)
	var state: Dictionary = await bob.get_room_state(room_id)
	_expect(state.ok and (state.data.members as Array).size() == 2, "Bob no ve los 2 miembros.")
	if state.ok:
		var names := (state.data.members as Array).map(func(m: Dictionary) -> String: return String((m.get("profiles", {}) as Dictionary).get("username", "")))
		_expect(names.has("Alice") and names.has("Bob"), "Los nombres de los miembros no llegan: %s" % str(names))
	var outsider: Dictionary = await carol.get_room_state(room_id)
	_expect(outsider.ok and (outsider.data.members as Array).is_empty(), "Carol ve los miembros de una sala ajena.")
	var early: Dictionary = await alice.start_room(room_id)
	_expect(not early.ok, "Se inició sin que Bob estuviera listo.")
	_expect((await bob.set_ready(room_id, true)).ok, "Bob no pudo marcarse listo.")
	var guest_start: Dictionary = await bob.start_room(room_id)
	_expect(not guest_start.ok, "Un invitado pudo iniciar la sala.")
	var started: Dictionary = await alice.start_room(room_id)
	_expect(started.ok and String(started.data.status) == "playing", "Alice no pudo iniciar: %s" % started.error)

	# Abusos por la API REST.
	var forbidden: Dictionary = await bob.client.call_rpc("server_get_room", {"p_room": room_id})
	_expect(not forbidden.ok, "Un cliente llamó a una función de servidor.")
	var direct: Dictionary = await bob.client._request(HTTPClient.METHOD_PATCH, "/rooms?id=eq.%s" % room_id, {"status": "finished"}, true)
	_expect(not direct.ok, "Un cliente modificó la sala directamente.")
	var ticket_carol: Dictionary = await carol.get_seat_ticket(room_id)
	_expect(not ticket_carol.ok, "Carol obtuvo un ticket de una sala ajena.")

	var ticket_a: Dictionary = await alice.get_seat_ticket(room_id)
	var ticket_b: Dictionary = await bob.get_seat_ticket(room_id)
	if not (ticket_a.ok and ticket_b.ok):
		_fail("Tickets no disponibles: %s / %s" % [ticket_a.error, ticket_b.error])
		return
	_expect(String(ticket_a.data.seat) == "player_1" and String(ticket_b.data.seat) == "player_2", "Asientos inesperados en los tickets.")
	_expect(String(ticket_a.data.code) != String(ticket_b.data.code), "Los dos jugadores recibieron el mismo código.")

	# Servidor de partida con el resolutor real (rol de servicio).
	var resolver := KarmanySupabaseRoomResolver.new()
	add_child(resolver)
	# Camino de producción: clave pública + secreto propio del servidor.
	resolver.configure(rest_url, _jwt({"role": "anon"}), "", OS.get_environment("KARMANY_LOCAL_SERVER_SECRET"))
	var server := KarmanyMatchServer.new()
	add_child(server)
	# Sin carpeta de estado: como en Render gratis, el disco no se conserva.
	if not server.start_service(GAME_PORT, resolver, ""):
		_fail("El servidor de partida no arrancó: %s" % server.last_error)
		return
	var bots: Array = []
	for ticket in [ticket_a.data, ticket_b.data]:
		var bot = BotScript.NetBot.new()
		bot.policy_seed = 400 + bots.size()
		add_child(bot)
		bot.client.server_error.connect(func(err_code: String, message: String) -> void: push_warning("M3 E2E | error del servidor: %s %s" % [err_code, message]))
		bot.client.connect_to(String(ticket.server_url), StringName(String(ticket.seat)), String(ticket.code), String(ticket.room_id))
		bots.append(bot)
	var start := Time.get_ticks_msec()
	var restarted := false
	while Time.get_ticks_msec() - start < 180000:
		await get_tree().process_frame
		for bot in bots:
			bot.act()
		var room_authority := server.get_room_authority(room_id)
		if room_authority != null and room_authority.is_finished():
			break
		if not restarted and room_authority != null and room_authority.commands.size() >= 14:
			# M4: reinicio sin disco; la partida debe volver desde la base.
			restarted = true
			for _i in range(300):   # espera a que el último registro llegue a la base
				await get_tree().process_frame
				if not resolver._saving.has(room_id) and not resolver._latest_record.has(room_id):
					break
			var fingerprint := room_authority.compute_fingerprint()
			var count := room_authority.commands.size()
			server.stop()
			server.queue_free()
			await get_tree().create_timer(0.5).timeout
			server = KarmanyMatchServer.new()
			add_child(server)
			if not server.start_service(GAME_PORT, resolver, ""):
				_fail("El servidor no se pudo reiniciar: %s" % server.last_error)
				return
			for _i in range(1200):
				await get_tree().process_frame
				if server.get_room_authority(room_id) != null:
					break
			var back := server.get_room_authority(room_id)
			_expect(back != null and back.commands.size() == count and back.compute_fingerprint() == fingerprint, "La partida no volvió idéntica desde la base tras el reinicio.")
	var finished_authority := server.get_room_authority(room_id)
	_expect(restarted, "No se llegó a reiniciar el servidor.")
	_expect(finished_authority != null and finished_authority.is_finished(), "La partida en línea no terminó.")
	if finished_authority != null:
		_expect(finished_authority.match_seed == int(started.data.match_seed), "El servidor no usó la seed sorteada por la base de datos.")
	# El resultado se registra de forma asíncrona.
	var result_rows: Array = []
	for _i in range(100):
		await get_tree().create_timer(0.1).timeout
		var results: Dictionary = await bob.client.select("match_results?room_id=eq.%s" % room_id)
		if results.ok and not (results.data as Array).is_empty():
			result_rows = results.data
			break
	_expect(result_rows.size() == 1 and (result_rows[0].ranking as Array).size() == 4, "El resultado no quedó registrado en la base de datos.")
	var final_state: Dictionary = await alice.get_room_state(room_id)
	_expect(final_state.ok and String(final_state.data.room.status) == "finished", "La sala no quedó terminada.")
	# M4: historial por jugador, solo con sus propias partidas.
	var history_a: Dictionary = await alice.get_match_history()
	var history_c: Dictionary = await carol.get_match_history()
	var row_a: Dictionary = {}
	if history_a.ok:
		for row in history_a.data:
			if String(row.get("room_id", "")) == room_id:
				row_a = row
	_expect(String(row_a.get("room_id", "")) == room_id and String(row_a.get("seat", "")) == "player_1" and int(row_a.get("humans", 0)) == 2 and int(row_a.get("rank", 0)) >= 1, "El historial de Alice no muestra su partida: %s" % str(history_a))
	if result_rows.size() == 1:
		for ranked in result_rows[0].ranking:
			if String(ranked.get("player_id", "")) == "player_1":
				_expect(int(row_a.get("legacy_points", -1)) == int(ranked.legacy_points) and bool(row_a.get("won", false)) == (int(ranked.rank) == 1), "El historial de Alice no coincide con el resultado registrado.")
	_expect(history_c.ok and not (history_c.data as Array).any(func(r: Dictionary) -> bool: return String(r.get("room_id", "")) == room_id), "Carol ve partidas ajenas en su historial.")
	var summary := KarmanyOnlineBackend.summarize_history(history_a.data if history_a.ok else [])
	_expect(int(summary.games) == (history_a.data as Array).size() and int(summary.games) >= 1, "El resumen del historial no cuenta las partidas.")
	# M5: código falso, nombres, reportes y borrado de cuenta.
	var fake: Dictionary = await carol.join_room("ZZZZZZ")
	_expect(not fake.ok and String(fake.error).contains("No existe"), "Un código inexistente no dio el error esperado (%s)." % fake.error)
	var banned: Dictionary = await bob.change_username("fuck_m5")
	_expect(not banned.ok and String(banned.error).contains("no está permitido"), "Se aceptó un nombre prohibido.")
	var renamed: Dictionary = await bob.change_username("Bob_M5")
	_expect(renamed.ok and bob.username == "Bob_M5", "Bob no pudo cambiar su nombre: %s" % renamed.error)
	_expect((await bob.change_username("Bob")).ok, "Bob no pudo recuperar su nombre.")
	_expect((await alice.report_player(BOB, room_id, "Prueba de reporte")).ok, "Alice no pudo reportar a Bob.")
	_expect(not (await carol.report_player(BOB, room_id, "Sin sala común")).ok, "Carol reportó a alguien de una sala ajena.")
	var dana := _backend(DANA)
	var deleted: Dictionary = await dana.delete_account()
	_expect(deleted.ok and not dana.is_signed_in(), "Dana no pudo borrar su cuenta: %s" % deleted.error)
	var gone: Dictionary = await alice.client.select("profiles?select=id&id=eq.%s" % DANA)
	_expect(gone.ok and (gone.data as Array).is_empty(), "El perfil de Dana sigue existiendo.")
	print("M3 E2E | sala %s | comandos=%d | reinicio sin disco recuperado desde la base=%s | resultado guardado=%s" % [code, finished_authority.commands.size() if finished_authority != null else 0, str(restarted), str(result_rows.size() == 1)])
	for bot in bots:
		bot.client.disconnect_from_server()
	server.stop()


func _jwt(claims: Dictionary) -> String:
	var payload := claims.duplicate()
	payload["exp"] = int(Time.get_unix_time_from_system()) + 3600
	var header := _b64url(JSON.stringify({"alg": "HS256", "typ": "JWT"}).to_utf8_buffer())
	var body := _b64url(JSON.stringify(payload).to_utf8_buffer())
	var hmac := HMACContext.new()
	hmac.start(HashingContext.HASH_SHA256, secret.to_utf8_buffer())
	hmac.update(("%s.%s" % [header, body]).to_utf8_buffer())
	return "%s.%s.%s" % [header, body, _b64url(hmac.finish())]


func _b64url(bytes: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(bytes).replace("+", "-").replace("/", "_").replace("=", "")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M3 ONLINE E2E TEST ERROR: %s" % message)

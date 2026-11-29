extends Node

# M2 · criterio de cierre: 4 clientes reales (WebSocket en localhost) juegan
# una partida completa contra el servidor, con una caída de conexión a mitad
# de partida y reconexión automática. Cada cliente decide solo con su vista.
# También: código incorrecto, comando fuera de turno, mensaje basura y que
# ningún cliente reciba datos privados de otro.

const SEED: int = 472001
const LIMIT_MS: int = 180000

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M2 NETWORK MATCH TEST")
	print("================================")
	await _run()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M2 NETWORK MATCH OK - 4 clientes por WebSocket hasta FINISHED con caída y reconexión; código falso, fuera de turno y basura rechazados; sin fugas entre asientos.")
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 8):
		push_error(failure)
	get_tree().quit(1)


func _run() -> void:
	var server := KarmanyMatchServer.new()
	add_child(server)
	if not server.start_new(0, SEED, &"player_1", [&"player_2", &"player_3", &"player_4"]):
		_fail("El servidor no arrancó: %s" % server.last_error)
		return
	var url := "ws://127.0.0.1:%d" % server.get_port()
	var bots: Array[NetBot] = []
	for i in range(4):
		var bot := NetBot.new()
		bot.policy_seed = 100 + i
		add_child(bot)
		var seat := StringName("player_%d" % (i + 1))
		bot.client.connect_to(url, seat, server.get_seat_code(seat))
		bots.append(bot)

	# Intruso con código falso: nunca queda identificado.
	var intruder := KarmanyNetClient.new()
	intruder.auto_reconnect = false
	add_child(intruder)
	var intruder_errors: Array[String] = []
	intruder.server_error.connect(func(code: String, _m: String) -> void: intruder_errors.append(code))
	intruder.connect_to(url, &"player_2", "FALSO1")

	var start := Time.get_ticks_msec()
	var dropped := false
	var reconnected := false
	# Las lambdas capturan locales por copia: el contador vive en un diccionario.
	var counters := {"binds_player_3": 0}
	server.client_bound.connect(func(seat: StringName) -> void:
		if seat == &"player_3":
			counters.binds_player_3 += 1)
	var out_of_turn_checked := false
	var garbage_checked := false
	while not server.authority.is_finished() and Time.get_ticks_msec() - start < LIMIT_MS:
		await get_tree().process_frame
		for bot in bots:
			bot.act()
		var accepted := server.authority.commands.size()
		if not garbage_checked and accepted >= 2:
			garbage_checked = true
			await _quiesce(bots)
			var before := server.authority.compute_fingerprint()
			bots[0].client.send_raw('{"t":"command","seq":"x"}')
			bots[0].client.send_raw("no es json")
			await _frames(10)
			_expect(server.authority.compute_fingerprint() == before, "Un mensaje basura cambió la partida.")
			_expect(bots[0].errors.has("bad_message"), "El servidor no respondió error a un mensaje basura.")
		if not out_of_turn_checked and accepted >= 6 and not server.authority.is_setup_phase():
			out_of_turn_checked = true
			await _quiesce(bots)
			var awaited := server.authority.get_awaited_seat()
			for bot in bots:
				if bot.client.seat != awaited and awaited != &"":
					var before_ot := server.authority.compute_fingerprint()
					var seq := bot.client.send_choice(1, [&"choice_x"])
					await _frames(10)
					_expect(bot.rejected.has(seq), "Un comando fuera de turno no fue rechazado por red.")
					_expect(server.authority.compute_fingerprint() == before_ot, "Un comando fuera de turno cambió la partida.")
					break
		if not dropped and accepted >= 20:
			dropped = true
			bots[2].client.drop_connection()
		if dropped and not reconnected and bots[2].client.identified and counters.binds_player_3 >= 2:
			reconnected = true
	_expect(server.authority.is_finished(), "La partida en red no terminó (comandos=%d, esperado=%s)." % [server.authority.commands.size(), server.authority.get_awaited_seat()])
	_expect(dropped and reconnected, "La caída y reconexión de player_3 no ocurrió como se esperaba.")
	_expect(intruder_errors.has("bad_code") and not intruder.identified, "El intruso con código falso no fue rechazado.")
	await _frames(20)
	# Privacidad y coherencia final de lo que recibió cada cliente.
	var missions: Dictionary = {}
	for player in server.authority.runtime.local_session.players:
		var mission := server.authority.runtime.objectives_missions.get_mission_for_viewer(player.player_id, player.player_id)
		if mission != null:
			missions[String(player.player_id)] = String(mission.mission_id)
	for bot in bots:
		var seat := String(bot.client.seat)
		_expect(String(bot.client.view.get("viewer_player_id", "")) == seat, "%s recibió una vista de otro asiento." % seat)
		_expect(bool(bot.client.view.get("finished", false)), "%s no recibió el final de la partida." % seat)
		for owner in missions.keys():
			if owner != seat:
				_expect(not bot.all_views.contains(missions[owner]), "%s recibió la misión secreta de %s." % [seat, owner])
		_expect(bot.client.events.size() == server.authority.events.size(), "%s no recibió todos los eventos públicos (%d/%d)." % [seat, bot.client.events.size(), server.authority.events.size()])
	print("M2 NETWORK | comandos=%d | eventos=%d | identificaciones player_3=%d | resultado=%s" % [server.authority.commands.size(), server.authority.events.size(), counters.binds_player_3, String(server.authority.session.final_result.get("state", ""))])
	for bot in bots:
		bot.client.disconnect_from_server()
	server.stop()


# Espera a que ningún bot tenga comandos en vuelo, para medir sin carreras.
func _quiesce(bots: Array[NetBot]) -> void:
	for bot in bots:
		bot.paused = true
	for _i in range(600):
		var busy := false
		for bot in bots:
			busy = busy or bot.pending_seq >= 0
		if not busy:
			break
		await get_tree().process_frame
	await _frames(5)
	for bot in bots:
		bot.paused = false


func _frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M2 NETWORK MATCH TEST ERROR: %s" % message)


# Cliente automático: decide solo con su propia vista recibida por red.
class NetBot:
	extends Node
	var client := KarmanyNetClient.new()
	var policy := RandomNumberGenerator.new()
	var policy_seed := 1
	var pending_seq := -1
	var paused := false
	var rejected: Array[int] = []
	var errors: Array[String] = []
	var all_views := ""

	func _ready() -> void:
		policy.seed = policy_seed
		add_child(client)
		client.command_result.connect(func(seq: int, ok: bool, _e: String) -> void:
			if seq == pending_seq:
				pending_seq = -1
			if not ok:
				rejected.append(seq))
		client.server_error.connect(func(code: String, _m: String) -> void: errors.append(code))
		# Un comando en vuelo durante una caída puede no tener respuesta: la
		# vista que llega al reconectar dice si hay que volver a decidir.
		client.connection_changed.connect(func(connected: bool) -> void:
			if not connected:
				pending_seq = -1)
		client.view_received.connect(func(_v: int, view: Dictionary) -> void: all_views += JSON.stringify(view))

	func act() -> void:
		if paused or pending_seq >= 0 or not client.identified:
			return
		var view := client.view
		if String(view.get("awaited_seat", "")) != String(client.seat) or bool(view.get("finished", false)):
			return
		if String(view.get("phase", "")) == "SETUP":
			var candidates: Array = view.get("candidates", [])
			if not candidates.is_empty():
				pending_seq = client.send_setup(StringName(String(candidates[policy.randi_range(0, candidates.size() - 1)]["karmany_id"])))
			return
		var choice: Dictionary = view.get("pending_choice", {})
		if choice.is_empty():
			return
		var pool: Array = []
		for row in choice.get("options", []):
			var copies := int(row.get("available_count", 1)) if bool(choice.get("allow_repeated_options", false)) else 1
			for _i in range(copies):
				pool.append(String(row.get("option_id", "")))
		var selected: Array = []
		var start := policy.randi_range(0, maxi(0, pool.size() - 1))
		for i in range(pool.size()):
			if selected.size() < int(choice.get("required_count", 1)):
				selected.append(pool[(start + i) % pool.size()])
		var replacement := ""
		var ids: Array = choice.get("replacement_equipment_ids", [])
		if bool(choice.get("requires_equipment_replacement", false)) and not ids.is_empty():
			replacement = String(ids[0])
		pending_seq = client.send_choice(int(choice.get("kind", 0)), selected, StringName(replacement))

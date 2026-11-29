extends Node

# M4.1: temporizador de turno y relevo por IA.
# B pasa por tres fases: conectado sin actuar (vence el plazo), desconectado
# (vence la gracia) y de vuelta (recupera el control). A juega puntual y nunca
# es relevado. El registro con los comandos "auto" se restaura exacto.

const SEED: int = 474101
const LIMIT_MS: int = 240000
const BotScript := preload("res://tests/m2_network_match_test.gd")

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M4.1 TURN TIMER TEST")
	print("================================")
	await _run()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M4.1 TURN TIMER OK - plazo vencido y desconexión cubiertos por la IA de relevo; el jugador vuelve y recupera el control; el puntual nunca es relevado; registro con relevos restaurado exacto.")
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 8):
		push_error(failure)
	get_tree().quit(1)


func _run() -> void:
	var server := KarmanyMatchServer.new()
	server.turn_seconds = 1.2
	server.away_seconds = 0.4
	add_child(server)
	if not server.start_new(0, SEED, &"player_1", [&"player_2"]):
		_fail("El servidor no arrancó: %s" % server.last_error)
		return
	var url := "ws://127.0.0.1:%d" % server.get_port()
	var a = BotScript.NetBot.new()
	a.policy_seed = 501
	add_child(a)
	a.client.connect_to(url, &"player_1", server.get_seat_code(&"player_1"))
	var b = BotScript.NetBot.new()
	b.policy_seed = 502
	add_child(b)
	b.client.connect_to(url, &"player_2", server.get_seat_code(&"player_2"))

	var phase := "idle"
	var saw_countdown := false
	var saw_away := false
	var start := Time.get_ticks_msec()
	while not server.authority.is_finished() and Time.get_ticks_msec() - start < LIMIT_MS:
		await get_tree().process_frame
		a.act()
		if phase == "back":
			b.act()
		var view: Dictionary = b.client.view
		if phase == "idle" and String(view.get("awaited_seat", "")) == "player_2" and int(view.get("seconds_left", 0)) > 0:
			saw_countdown = true
		if phase == "away" and (a.client.view.get("away_seats", []) as Array).has("player_2"):
			saw_away = true
		var autos := _auto_count(server.authority, "player_2")
		if phase == "idle" and autos >= 3:
			phase = "away"
			b.client.auto_reconnect = false
			b.client.drop_connection()
		elif phase == "away" and autos >= 8:
			phase = "back"
			b.client.auto_reconnect = true
			b.client.connect_to(url, &"player_2", server.get_seat_code(&"player_2"))
	var authority := server.authority
	_expect(authority.is_finished(), "La partida no terminó (fase=%s, comandos=%d)." % [phase, authority.commands.size()])
	_expect(phase == "back", "No se completaron las tres fases (fase=%s)." % phase)
	_expect(saw_countdown, "B nunca vio la cuenta atrás de su turno.")
	_expect(saw_away, "A nunca vio a B como desconectado.")
	_expect(_auto_count(authority, "player_1") == 0, "Se relevó al jugador puntual.")
	var b_manual := 0
	var seen_auto := false
	var manual_after_auto := false
	for command in authority.commands:
		if String(command.seat) == "player_2":
			if bool(command.get("auto", false)):
				seen_auto = true
			elif seen_auto:
				manual_after_auto = true
				b_manual += 1
	_expect(manual_after_auto, "B no recuperó el control al volver.")
	_expect(authority.events.any(func(e: Dictionary) -> bool: return String(e.text).contains("relevo")), "No hay evento público del relevo.")
	var restored := KarmanyMatchAuthority.restore(JSON.parse_string(JSON.stringify(authority.to_record())))
	_expect(bool(restored.get("ok", false)) and (restored.authority as KarmanyMatchAuthority).compute_fingerprint() == authority.compute_fingerprint(), "El registro con relevos no se restaura exacto: %s" % restored.get("error", ""))
	print("M4.1 TIMER | comandos=%d | relevos B=%d | decisiones de B tras volver=%d" % [authority.commands.size(), _auto_count(authority, "player_2"), b_manual])
	a.client.disconnect_from_server()
	b.client.disconnect_from_server()
	server.stop()


func _auto_count(authority: KarmanyMatchAuthority, seat: String) -> int:
	var total := 0
	for command in authority.commands:
		if String(command.seat) == seat and bool(command.get("auto", false)):
			total += 1
	return total


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M4.1 TURN TIMER TEST ERROR: %s" % message)

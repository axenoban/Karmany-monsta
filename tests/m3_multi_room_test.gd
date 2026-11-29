extends Node

# M3.2: un servidor aloja varias salas en línea a la vez. Las salas se cargan
# con un resolutor (aquí simulado; en producción, Supabase) cuando llega el
# primer jugador, no se mezclan entre sí, informan su resultado al terminar y
# se reconstruyen desde disco si el servidor se reinicia, sin volver a pedir
# la sala al resolutor.

const STATE_DIR: String = "user://m3_multi_room_test"
const LIMIT_MS: int = 200000
const BotScript := preload("res://tests/m2_network_match_test.gd")

var _failures: Array[String] = []


class FakeResolver:
	extends RefCounted
	var configs: Dictionary = {}
	var resolve_calls: Dictionary = {}
	var finished: Dictionary = {}

	func resolve_room(room_id: String) -> Dictionary:
		resolve_calls[room_id] = int(resolve_calls.get(room_id, 0)) + 1
		return configs.get(room_id, {"ok": false, "error": "La sala no está en juego."})

	func finish_room(room_id: String, ranking: Array) -> void:
		finished[room_id] = ranking


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M3.2 MULTI ROOM TEST")
	print("================================")
	_clean()
	await _run()
	_clean()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M3.2 MULTI ROOM OK - dos salas en paralelo sin mezclarse, sala inexistente y código de otra sala rechazados, resultados informados y reinicio reconstruido desde disco.")
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 8):
		push_error(failure)
	get_tree().quit(1)


func _run() -> void:
	var resolver := FakeResolver.new()
	resolver.configs["sala-a"] = {"ok": true, "seed": 473201, "seats": [{"seat": "player_1", "code": "AAAAA1"}, {"seat": "player_3", "code": "AAAAA3"}]}
	resolver.configs["sala-b"] = {"ok": true, "seed": 473202, "seats": [{"seat": "player_2", "code": "BBBBB2"}, {"seat": "player_1", "code": "BBBBB1"}]}
	var server := KarmanyMatchServer.new()
	add_child(server)
	if not server.start_service(0, resolver, STATE_DIR):
		_fail("El servidor no arrancó: %s" % server.last_error)
		return
	var port := server.get_port()
	var url := "ws://127.0.0.1:%d" % port
	var plan := [["sala-a", &"player_1", "AAAAA1"], ["sala-a", &"player_3", "AAAAA3"], ["sala-b", &"player_1", "BBBBB1"], ["sala-b", &"player_2", "BBBBB2"]]
	var bots: Array = []
	for i in range(plan.size()):
		var bot = BotScript.NetBot.new()
		bot.policy_seed = 300 + i
		add_child(bot)
		bot.client.connect_to(url, plan[i][1], plan[i][2], plan[i][0])
		bots.append(bot)
	# Rechazos: sala inexistente y código válido de otra sala.
	var ghost := KarmanyNetClient.new()
	ghost.auto_reconnect = false
	add_child(ghost)
	var ghost_errors: Array[String] = []
	ghost.server_error.connect(func(c: String, _m: String) -> void: ghost_errors.append(c))
	ghost.connect_to(url, &"player_1", "ZZZZZ1", "sala-fantasma")
	var crosser := KarmanyNetClient.new()
	crosser.auto_reconnect = false
	add_child(crosser)
	var crosser_errors: Array[String] = []
	crosser.server_error.connect(func(c: String, _m: String) -> void: crosser_errors.append(c))
	crosser.connect_to(url, &"player_2", "BBBBB2", "sala-a")

	var start := Time.get_ticks_msec()
	var restarted := false
	while Time.get_ticks_msec() - start < LIMIT_MS:
		await get_tree().process_frame
		for bot in bots:
			bot.act()
		var a: KarmanyMatchAuthority = server.get_room_authority("sala-a")
		var b: KarmanyMatchAuthority = server.get_room_authority("sala-b")
		if a != null and b != null and a.is_finished() and b.is_finished():
			break
		if not restarted and a != null and a.commands.size() >= 12:
			restarted = true
			var fingerprint := a.compute_fingerprint()
			server.stop()
			server.queue_free()
			await _frames(30)
			server = KarmanyMatchServer.new()
			add_child(server)
			if not server.start_service(port, resolver, STATE_DIR):
				_fail("El servidor no se pudo reiniciar: %s" % server.last_error)
				return
			# La sala se reconstruirá desde disco al reconectar el primer jugador.
			for _i in range(600):
				await get_tree().process_frame
				if server.get_room_authority("sala-a") != null:
					break
			var restored: KarmanyMatchAuthority = server.get_room_authority("sala-a")
			_expect(restored != null and restored.compute_fingerprint() == fingerprint, "La sala A reconstruida difiere tras el reinicio.")
	var room_a: KarmanyMatchAuthority = server.get_room_authority("sala-a")
	var room_b: KarmanyMatchAuthority = server.get_room_authority("sala-b")
	_expect(restarted, "No se llegó a reiniciar el servidor.")
	_expect(room_a != null and room_a.is_finished() and room_b != null and room_b.is_finished(), "Alguna sala no terminó.")
	_expect(room_a.match_seed == 473201 and room_b.match_seed == 473202, "Las salas no usan la seed de su configuración.")
	_expect(int(resolver.resolve_calls.get("sala-a", 0)) == 1 and int(resolver.resolve_calls.get("sala-b", 0)) == 1, "El resolutor se llamó de más (reinicio debía usar disco): %s" % str(resolver.resolve_calls))
	_expect(resolver.finished.has("sala-a") and resolver.finished.has("sala-b"), "No se informó el resultado de ambas salas.")
	_expect(ghost_errors.has("room_unavailable") and not ghost.identified, "Una sala inexistente no fue rechazada.")
	_expect(crosser_errors.has("bad_code") and not crosser.identified, "Un código de otra sala fue aceptado.")
	await _frames(20)
	for i in range(bots.size()):
		var view: Dictionary = bots[i].client.view
		_expect(String(view.get("room", "")) == String(plan[i][0]), "%s recibió una vista de otra sala." % plan[i][1])
		_expect(bool(view.get("finished", false)), "Un cliente de %s no vio el final." % plan[i][0])
	print("M3.2 MULTI ROOM | sala A=%d comandos · sala B=%d comandos · llamadas al resolutor=%s" % [room_a.commands.size(), room_b.commands.size(), str(resolver.resolve_calls)])
	for bot in bots:
		bot.client.disconnect_from_server()
	server.stop()


func _clean() -> void:
	var dir := DirAccess.open(STATE_DIR)
	if dir != null:
		for f in dir.get_files():
			dir.remove(f)


func _frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M3.2 MULTI ROOM TEST ERROR: %s" % message)

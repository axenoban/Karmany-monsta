extends Node

# M2.4: el servidor guarda la partida tras cada comando. Si se detiene a mitad
# de partida, un servidor nuevo la reconstruye desde disco en el mismo puerto,
# los clientes se reconectan solos con sus códigos y la partida termina.

const SEED: int = 472401
const STATE_PATH: String = "user://m2_server_recovery_state.json"
const LIMIT_MS: int = 180000
const BotScript := preload("res://tests/m2_network_match_test.gd")

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M2.4 SERVER RECOVERY TEST")
	print("================================")
	await _run()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(STATE_PATH))
	print("")
	print("================================")
	if _failures.is_empty():
		print("M2.4 SERVER RECOVERY OK - servidor detenido a mitad de partida, reconstruido desde disco sin perder comandos; clientes reconectados hasta FINISHED.")
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 8):
		push_error(failure)
	get_tree().quit(1)


func _run() -> void:
	var server := KarmanyMatchServer.new()
	add_child(server)
	if not server.start_new(0, SEED, &"player_1", [&"player_2", &"player_3"], STATE_PATH):
		_fail("El servidor no arrancó: %s" % server.last_error)
		return
	var port := server.get_port()
	var url := "ws://127.0.0.1:%d" % port
	var codes: Dictionary = server.seat_codes.duplicate()
	var bots: Array = []
	for i in range(3):
		var bot = BotScript.NetBot.new()
		bot.policy_seed = 200 + i
		add_child(bot)
		var seat := StringName("player_%d" % (i + 1))
		bot.client.connect_to(url, seat, codes[seat])
		bots.append(bot)
	var start := Time.get_ticks_msec()
	var restarted := false
	while Time.get_ticks_msec() - start < LIMIT_MS:
		await get_tree().process_frame
		if server == null or server.authority.is_finished():
			break
		for bot in bots:
			bot.act()
		if not restarted and server.authority.commands.size() >= 15:
			restarted = true
			var commands_before := server.authority.commands.size()
			var fingerprint_before := server.authority.compute_fingerprint()
			server.stop()
			server.queue_free()
			await _frames(30)   # los clientes detectan la caída y reintentan
			server = KarmanyMatchServer.new()
			add_child(server)
			if not server.start_from_state(port, STATE_PATH):
				_fail("El servidor no se pudo reconstruir: %s" % server.last_error)
				return
			_expect(server.authority.commands.size() == commands_before, "Se perdieron comandos al reiniciar (%d/%d)." % [server.authority.commands.size(), commands_before])
			_expect(server.authority.compute_fingerprint() == fingerprint_before, "La partida reconstruida difiere de la anterior al reinicio.")
			_expect(server.seat_codes == codes, "Los códigos de asiento cambiaron al reiniciar.")
	_expect(restarted, "No llegó a reiniciarse el servidor.")
	_expect(server != null and server.authority.is_finished(), "La partida no terminó tras el reinicio.")
	await _frames(20)
	for bot in bots:
		_expect(bool(bot.client.view.get("finished", false)), "%s no recibió el final tras el reinicio." % bot.client.seat)
	print("M2.4 RECOVERY | comandos=%d | resultado=%s" % [server.authority.commands.size(), String(server.authority.session.final_result.get("state", ""))])
	for bot in bots:
		bot.client.disconnect_from_server()
	server.stop()


func _frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M2.4 SERVER RECOVERY TEST ERROR: %s" % message)

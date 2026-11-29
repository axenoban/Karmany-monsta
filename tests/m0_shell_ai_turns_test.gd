extends Node

# M0: en el Game Shell con HUD F46, P1 juega desde el panel de decisiones y la
# IA debe avanzar sola hasta el resultado. Reproduce el bloqueo reportado por
# el propietario: tras unas acciones de P1 la partida quedaba esperando a la IA.

const SHELL_SCENE: PackedScene = preload("res://scenes/app/main.tscn")
const SEEDS: Array[int] = [47001, 47002, 47003]
const STALL_SECONDS: float = 30.0
const MATCH_LIMIT_SECONDS: float = 900.0
const TIME_SCALE: float = 1.0
# A muchos fps el antiguo limite de 360 frames vencia antes que la animacion
# de un turno IA (~0,9 s a 400 fps): condicion del bloqueo en Windows.
const MAX_FPS: int = 400

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M0 SHELL AI TURNS TEST")
	print("================================")
	Engine.time_scale = TIME_SCALE
	Engine.max_fps = MAX_FPS
	for seed_value in SEEDS:
		await _play_match(seed_value)
		if not _failures.is_empty():
			break
	Engine.time_scale = 1.0
	Engine.max_fps = 0
	print("")
	print("================================")
	if _failures.is_empty():
		print("M0 SHELL AI TURNS OK - P1 decide desde el HUD F46 y la IA avanza sola hasta RESULT en %d partidas a %d fps." % [SEEDS.size(), MAX_FPS])
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _play_match(seed_value: int) -> void:
	var shell := SHELL_SCENE.instantiate() as KarmanyAlphaGameShell
	add_child(shell)
	await get_tree().process_frame
	if not (shell.start_new_match(seed_value) and shell.select_starting_karmany(0) and shell.confirm_starting_karmany() and shell.start_current_match()):
		_fail("seed %d: no se pudo llegar a PLAYING: %s" % [seed_value, shell.last_error])
		shell.queue_free()
		return
	await get_tree().process_frame
	await get_tree().process_frame
	var hud := shell.get_active_match_hud()
	var session := shell.get_active_full_session()
	if hud == null or session == null:
		_fail("seed %d: falta HUD o sesión en PLAYING." % seed_value)
		shell.queue_free()
		return
	var manager := session.runtime.local_session.turn_manager
	var last_signature := ""
	var last_change_ms := Time.get_ticks_msec()
	var start_ms := Time.get_ticks_msec()
	var human_decisions := 0
	while shell.app_state == KarmanyAlphaGameShell.AppState.PLAYING:
		await get_tree().process_frame
		var active := manager.get_active_player()
		var signature := "%d|%s|%d|%d" % [manager.current_round, String(active.player_id) if active != null else "-", manager.actions_remaining, session.alpha_log.size()]
		if signature != last_signature:
			last_signature = signature
			last_change_ms = Time.get_ticks_msec()
		if active != null and session.runtime.ai_match_controller.is_human_player(active.player_id):
			if _decide_first_option(hud):
				human_decisions += 1
		var idle_s := float(Time.get_ticks_msec() - last_change_ms) / 1000.0 * TIME_SCALE
		if idle_s > STALL_SECONDS:
			_fail("seed %d: partida detenida %.0fs de juego sin cambios. %s" % [seed_value, idle_s, _diagnose(shell, hud, session)])
			break
		if float(Time.get_ticks_msec() - start_ms) / 1000.0 * TIME_SCALE > MATCH_LIMIT_SECONDS:
			_fail("seed %d: la partida no terminó en %.0fs de juego. %s" % [seed_value, MATCH_LIMIT_SECONDS, _diagnose(shell, hud, session)])
			break
	if _failures.is_empty():
		_expect(shell.app_state == KarmanyAlphaGameShell.AppState.RESULT, "seed %d: la partida no llegó a RESULT." % seed_value)
		_expect(human_decisions > 0, "seed %d: P1 no tomó ninguna decisión desde el HUD." % seed_value)
		print("M0 SHELL AI TURNS | seed=%d | rondas=%d | decisiones P1=%d | estado=%s" % [seed_value, manager.current_round, human_decisions, String(shell.final_result.get("state", ""))])
	shell.return_to_main_menu()
	shell.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


# Pulsa la primera opción del panel de decisiones y confirma, como un jugador.
func _decide_first_option(hud: KarmanyPhase46AlphaHudController) -> bool:
	if hud.choice_options == null or hud.confirm_button == null:
		return false
	var buttons := hud.choice_options.get_children().filter(func(n: Node) -> bool: return n is Button and not n.is_queued_for_deletion())
	if buttons.is_empty():
		return false
	var required: int = int(hud._choice_data.get("required_count", 1))
	var index := 0
	while hud.confirm_button.disabled and index < buttons.size() and hud._selected_option_ids.size() < required:
		(buttons[index] as Button).pressed.emit()
		index += 1
	if hud.confirm_button.disabled:
		return false
	hud.confirm_button.pressed.emit()
	return true


func _diagnose(shell: KarmanyAlphaGameShell, hud: KarmanyPhase46AlphaHudController, session: KarmanyFullMatchSession) -> String:
	var manager := session.runtime.local_session.turn_manager
	var active := manager.get_active_player()
	var bridge := shell.active_match_root
	return "ronda=%d activo=%s humano=%s acciones=%d running=%s state=%d | ai_busy=%s auto_busy=%s | label='%s' | last_error='%s' | prompt='%s' | opciones=%d | log='%s'" % [
		manager.current_round,
		String(active.player_id) if active != null else "-",
		str(active != null and session.runtime.ai_match_controller.is_human_player(active.player_id)),
		manager.actions_remaining,
		str(manager.is_running),
		int(session.match_state),
		str(bridge._ai_driver_busy), str(bridge._auto_match_busy),
		bridge.action_label.text if bridge.action_label != null else "",
		session.last_error,
		hud.choice_prompt.text if hud.choice_prompt != null else "",
		hud.choice_options.get_child_count() if hud.choice_options != null else -1,
		session.alpha_log[session.alpha_log.size() - 1] if session.alpha_log.size() > 0 else "",
	]


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M0 SHELL AI TURNS TEST ERROR: %s" % message)

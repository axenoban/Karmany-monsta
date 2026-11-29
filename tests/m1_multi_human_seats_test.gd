extends Node

# M1.1: cualquier combinación de asientos humanos/IA. Cada humano decide con el
# mismo ChoiceRouter que usa el HUD F46; la IA solo juega sus propios asientos.

const SEED: int = 471101

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M1.1 MULTI HUMAN SEATS TEST")
	print("================================")
	_test_default_single_human()
	_test_invalid_configurations()
	_test_match(&"player_1", [&"player_3"])
	_test_match(&"player_2", [&"player_1", &"player_3", &"player_4"])
	print("")
	print("================================")
	if _failures.is_empty():
		print("M1.1 MULTI HUMAN SEATS OK - 1, 2 y 4 humanos; cada humano recibe solo sus decisiones y la IA solo juega sus asientos hasta FINISHED.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _test_default_single_human() -> void:
	var runtime := KarmanyMultiAiAlphaRuntime.new()
	_expect(runtime.configure_new(4, SEED), "Configuración por defecto (1 humano) falló.")
	var controller := runtime.ai_match_controller
	_expect(controller.get_human_player_ids() == ([&"player_1"] as Array[StringName]), "Por defecto solo player_1 debe ser humano.")
	_expect(controller.get_ai_player_ids() == ([&"player_2", &"player_3", &"player_4"] as Array[StringName]), "Por defecto P2-P4 deben ser IA.")
	_expect(controller.get_ai_profile_name(&"player_2") != "", "La IA por defecto perdió su perfil.")


func _test_invalid_configurations() -> void:
	var duplicated := KarmanyMultiAiAlphaRuntime.new()
	_expect(not duplicated.configure_new(4, SEED, &"player_1", [&"player_1"]), "Un asiento humano repetido debe rechazarse.")
	var unknown := KarmanyMultiAiAlphaRuntime.new()
	_expect(not unknown.configure_new(4, SEED, &"player_1", [&"player_9"]), "Un asiento inexistente debe rechazarse.")


func _test_match(primary: StringName, extra: Array[StringName]) -> void:
	var label := "%d humanos" % (extra.size() + 1)
	var runtime := KarmanyMultiAiAlphaRuntime.new()
	if not runtime.configure_new(4, SEED, primary, extra):
		_fail("%s: el runtime no aceptó la configuración." % label)
		return
	var humans: Array[StringName] = runtime.ai_match_controller.get_human_player_ids()
	_expect(humans.size() == extra.size() + 1, "%s: número de asientos humanos incorrecto." % label)
	_expect(runtime.ai_match_controller.get_ai_controller_count() == 4 - humans.size(), "%s: número de controladores IA incorrecto." % label)
	var session := KarmanyFullMatchSession.new()
	session.verbose_console_output = false
	if not session.configure(runtime) or not session.start_playing():
		_fail("%s: no se pudo iniciar la partida: %s" % [label, session.last_error])
		return
	var router := KarmanyPhase46ChoiceRouter.new()
	router.configure(session)
	var manager := runtime.local_session.turn_manager
	var decisions: Dictionary = {}
	var ai_turns := 0
	var guard := 0
	while session.match_state == KarmanyFullMatchSession.MatchState.PLAYING and guard < 4000:
		guard += 1
		var active := manager.get_active_player()
		if active == null:
			_fail("%s: PLAYING sin jugador activo." % label)
			return
		var choice := router.get_pending_choice()
		if runtime.ai_match_controller.is_ai_player(active.player_id):
			if not choice.is_empty():
				_fail("%s: se ofreció una decisión humana en el turno IA de %s." % [label, active.player_id])
				return
			if not session.run_automated_current_turn():
				_fail("%s: la IA de %s no pudo jugar: %s" % [label, active.player_id, session.last_error])
				return
			ai_turns += 1
			continue
		if choice.is_empty():
			if manager.actions_remaining == 0 and session.finish_human_turn_if_ready():
				continue
			_fail("%s: el humano %s no tiene decisión ni puede cerrar turno (acciones=%d)." % [label, active.player_id, manager.actions_remaining])
			return
		_expect(_choice_belongs_to(session, active.player_id), "%s: la decisión pendiente no pertenece a %s." % [label, active.player_id])
		var selected := _first_valid_selection(choice)
		if not router.resolve_choice(int(choice.get("kind", 0)), selected, _replacement_for(choice)):
			_fail("%s: %s no pudo resolver su decisión (%s)." % [label, active.player_id, String(choice.get("prompt", ""))])
			return
		decisions[active.player_id] = int(decisions.get(active.player_id, 0)) + 1
		if manager.actions_remaining == 0:
			session.finish_human_turn_if_ready()
	_expect(session.match_state == KarmanyFullMatchSession.MatchState.FINISHED, "%s: la partida no llegó a FINISHED (guard=%d)." % [label, guard])
	for human_id in humans:
		_expect(int(decisions.get(human_id, 0)) > 0, "%s: %s nunca recibió una decisión." % [label, human_id])
	_expect((ai_turns > 0) == (humans.size() < 4), "%s: turnos IA inesperados (%d)." % [label, ai_turns])
	print("M1.1 SEATS | %s | humanos=%s | decisiones=%s | turnos IA=%d | estado=%d" % [label, str(humans), str(decisions), ai_turns, int(session.match_state)])


func _choice_belongs_to(session: KarmanyFullMatchSession, player_id: StringName) -> bool:
	var request := session.get_pending_human_choice_request()
	return request == null or request.player_id == player_id


func _first_valid_selection(choice: Dictionary) -> Array[StringName]:
	var selected: Array[StringName] = []
	var required: int = int(choice.get("required_count", 1))
	var repeat: bool = bool(choice.get("allow_repeated_options", false))
	for row in choice.get("options", []):
		var option_id := StringName(row.get("option_id", ""))
		var copies: int = int(row.get("available_count", 1)) if repeat else 1
		for _i in range(copies):
			if selected.size() < required:
				selected.append(option_id)
	return selected


func _replacement_for(choice: Dictionary) -> StringName:
	if not bool(choice.get("requires_equipment_replacement", false)):
		return &""
	var ids: Array = choice.get("replacement_equipment_ids", [])
	return StringName(ids[0]) if not ids.is_empty() else &""


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M1.1 MULTI HUMAN SEATS TEST ERROR: %s" % message)

extends Node

# M1.2: cada asiento humano elige en privado y en orden de asiento su Karmany
# inicial entre sus 3 candidatos. La partida se materializa con todas las
# elecciones humanas y la IA conserva su eleccion determinista.

const SEED: int = 471201

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M1.2 SEAT SETUP TEST")
	print("================================")
	_run_case("P1+P3", &"player_1", [&"player_3"], [2, 1])
	_run_case("P2+P4 (IA elige antes)", &"player_2", [&"player_4"], [0, 2])
	_run_case("4 humanos", &"player_1", [&"player_2", &"player_3", &"player_4"], [1, 0, 2, 1])
	print("")
	print("================================")
	if _failures.is_empty():
		print("M1.2 SEAT SETUP OK - elecciones privadas y secuenciales por asiento humano, coherentes con la partida materializada.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _run_case(label: String, primary: StringName, extra: Array[StringName], picks: Array[int]) -> void:
	var runtime := KarmanyMultiAiAlphaRuntime.new()
	if not runtime.configure_new(4, SEED, primary, extra):
		_fail("%s: runtime no configurado." % label)
		return
	var flow := KarmanyHumanSetupFlow.new()
	if not flow.configure(runtime):
		_fail("%s: setup no configurado: %s" % [label, flow.last_error])
		return
	var seats: Array[StringName] = runtime.ai_match_controller.get_human_player_ids()
	var chosen: Dictionary = {}
	var confirmed_events: Array[StringName] = []
	flow.seat_setup_confirmed.connect(func(player_id: StringName) -> void: confirmed_events.append(player_id))

	for i in range(seats.size()):
		var seat: StringName = seats[i]
		_expect(flow.get_pending_setup_player_id() == seat, "%s: el asiento pendiente debería ser %s y es %s." % [label, seat, flow.get_pending_setup_player_id()])
		var candidates := flow.get_human_starting_candidates(seat)
		_expect(candidates.size() == 3, "%s: %s no ve exactamente 3 candidatos en su turno." % [label, seat])
		_expect(flow.get_human_trainer(seat) != null, "%s: %s no ve su Entrenador en su turno." % [label, seat])
		for j in range(i + 1, seats.size()):
			var later: StringName = seats[j]
			_expect(flow.get_human_starting_candidates(later).is_empty(), "%s: %s ve candidatos antes de su turno." % [label, later])
			_expect(flow.get_human_private_snapshot(later).is_empty(), "%s: %s ve su snapshot privado antes de su turno." % [label, later])
			_expect(not flow.select_starting_candidate_for(later, 0), "%s: %s pudo elegir fuera de turno." % [label, later])
		for ai_id in runtime.ai_match_controller.get_ai_player_ids():
			_expect(flow.get_human_starting_candidates(ai_id).is_empty(), "%s: un asiento IA (%s) expone candidatos." % [label, ai_id])
		_expect(not flow.confirm_starting_candidate_for(seat), "%s: %s confirmó sin seleccionar." % [label, seat])
		if not flow.select_starting_candidate_for(seat, picks[i]):
			_fail("%s: %s no pudo seleccionar." % [label, seat])
			return
		chosen[seat] = candidates[picks[i]].karmany_id
		if not flow.confirm_starting_candidate_for(seat):
			_fail("%s: %s no pudo confirmar: %s" % [label, seat, flow.last_error])
			return
		if i < seats.size() - 1:
			_expect(not flow.is_ready_to_play() and flow.get_full_session() == null, "%s: la partida se materializó antes de que eligieran todos." % label)
			_expect(runtime.local_session.turn_manager.is_running == false, "%s: TurnManager corre durante el setup." % label)
		# Tras confirmar, el asiento sigue viendo solo lo suyo.
		_expect(flow.get_human_starting_candidates(seat).size() == 3, "%s: %s perdió la vista de sus candidatos tras confirmar." % [label, seat])

	_expect(confirmed_events == seats, "%s: señales de confirmación por asiento incorrectas: %s." % [label, str(confirmed_events)])
	_expect(flow.is_ready_to_play(), "%s: el setup no quedó READY_TO_PLAY." % label)
	var session := flow.get_full_session()
	if session == null:
		_fail("%s: no se materializó la partida." % label)
		return
	for seat in seats:
		var player := runtime.local_session.get_player_by_id(seat)
		var active := player.get_active_karmany() if player != null else null
		_expect(active != null and active.karmany_data.karmany_id == chosen[seat], "%s: el Karmany activo de %s no es el elegido." % [label, seat])
		_expect(session.starting_karmany_by_player.get(seat) != null and (session.starting_karmany_by_player[seat] as KarmanyData).karmany_id == chosen[seat], "%s: la sesión registra otro inicial para %s." % [label, seat])
	for ai_id in runtime.ai_match_controller.get_ai_player_ids():
		_expect(session.starting_karmany_by_player.get(ai_id) != null, "%s: la IA %s quedó sin Karmany inicial." % [label, ai_id])
	_expect(flow.start_playing(), "%s: no se pudo iniciar PLAYING: %s" % [label, flow.last_error])
	_expect(runtime.local_session.turn_manager.get_active_player() == runtime.local_session.players[0], "%s: la Ronda 1 no empieza por el primer asiento." % label)
	print("M1.2 SETUP | %s | asientos=%s | elegidos=%s" % [label, str(seats), str(chosen)])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M1.2 SEAT SETUP TEST ERROR: %s" % message)

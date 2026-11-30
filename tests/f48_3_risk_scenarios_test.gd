extends Node

# F48.3 · Dado de Riesgo contra Bestias por el camino real (autoridad → router
# → sesión → ejecutor → combate). Se fija la cara del dado en la decisión
# pendiente y se controla victoria/derrota con la defensa de la Bestia (copia de
# sus datos canónicos). Cubre K-03, K-11, K-28, R-02 y las caras 1, 2, 4, 5 y 6.

const SEED: int = 731177

var _failures: Array[String] = []
var _logs: PackedStringArray = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.3 RISK SCENARIOS")
	print("================================")
	_case("K-03 cara 6 gana → +1 PL", "k_03_pyrox", "", 6, true, "reward:pl")
	_case("K-03 cara 6 gana → 2 recursos", "k_03_pyrox", "", 6, true, "reward:res")
	_case("K-03 cara 2 → descarta carta", "k_03_pyrox", "", 2, true, "rcard")
	_case("K-03 cara 4 → roba 1 y descarta 1", "k_03_pyrox", "", 4, true, "rfilter")
	_case("K-03 cara 1 pierde → −3 Poder", "k_03_pyrox", "", 1, false, "")
	_case("K-11 cara 6 gana → +1 PL extra", "k_11_rauk", "", 6, true, "reward:pl")
	_case("K-28 cara 5 gana → +1 recurso", "k_28_vulkai", "", 5, true, "k28")
	_case("R-02 con Karmany sin Riesgo", "k_01_terrakor", "r_02_golpe_salvaje", 3, true, "hand")
	_case("Sin autorización no se ofrece", "k_01_terrakor", "", 0, true, "")
	_case("Omitir el dado", "k_03_pyrox", "", -1, true, "")
	if _failures.is_empty():
		print("F48.3 RISK SCENARIOS OK - decisión de Riesgo, caras 1/2/4/5/6, K-03/K-11/K-28 y R-02 por el camino real.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


# face: 1..6 fija la cara; 0 = no debe ofrecerse; -1 = el jugador omite el dado.
func _case(label: String, karmany_file: String, resonance_file: String, face: int, win: bool, expected: String) -> void:
	_logs.clear()
	KarmanyAbilityRuntimeService.clear_test_tracking()
	var authority := KarmanyMatchAuthority.new()
	var extra: Array[StringName] = []
	if not authority.create(SEED, &"player_1", extra):
		return _fail(label, "no se pudo crear")
	while authority.is_setup_phase():
		var seat := authority.get_awaited_seat()
		var candidates: Array = authority.get_seat_view(seat).get("candidates", [])
		authority.submit_setup_choice(seat, StringName(candidates[0].karmany_id))
	authority.session.alpha_log_event.connect(func(m: String) -> void: _logs.append(m))
	authority.advance()
	var runtime := authority.runtime
	var session := authority.session
	var player := runtime.local_session.turn_manager.get_active_player()
	player.get_active_karmany().karmany_data = load("res://data/karmanys/%s.tres" % karmany_file) as KarmanyData
	for t in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
		player.add_resource(t, 2 - player.get_resource(t))
	# Mano controlada: solo cartas sin efectos posteriores (y R-02 si se pide).
	for card in player.get_resonance_hand():
		player.resonance_hand.remove_card_by_id(card.resonance_id)
	for file in ["r_01_impulso_luminico", "r_13_defensa_instintiva"]:
		player.resonance_hand.add_card(load("res://data/resonances/%s.tres" % file) as KarmanyResonanceData)
	if not resonance_file.is_empty():
		player.resonance_hand.add_card(load("res://data/resonances/%s.tres" % resonance_file) as KarmanyResonanceData)
	var beast_data := (load("res://data/beasts/b_01_garravol.tres") as KarmanyBeastData).duplicate(true) as KarmanyBeastData
	beast_data.base_defense = 1 if win else 99
	var state := KarmanyBeastRuntimeState.new()
	state.configure(beast_data, &"f48_3_beast", player.current_coord)
	runtime.board_state.set_beast(player.current_coord, state)
	session._pending_human_choice_request = null
	var fight_id := ""
	for row in authority.get_seat_view(&"player_1").get("pending_choice", {}).get("options", []):
		if int(row.get("action_type", -1)) == KarmanyAiActionCandidate.ActionType.FIGHT_BEAST:
			fight_id = String(row.option_id)
	if fight_id.is_empty():
		return _fail(label, "no se ofreció combatir")
	var pl_before := runtime.local_session.legacy_points.get_total(player.player_id)
	var basic_before := KarmanyBeastDefeatFlow.total_basic(player)
	authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(fight_id)])
	var offered := false
	var stages: PackedStringArray = []
	var hand_at_stage := -1
	for _step in range(14):
		var choice: Dictionary = authority.get_seat_view(&"player_1").get("pending_choice", {})
		var kind := int(choice.get("kind", -1))
		if choice.is_empty() or kind == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		var first := String(options[0].option_id)
		var selected: Array[StringName] = []
		if kind == KarmanyPhase46ChoiceRouter.ChoiceKind.COMBAT_RESONANCE:
			var want := "R-02" if not resonance_file.is_empty() else "R-01"
			for row in options:
				if String(row.get("resonance_id", "")) == want:
					selected = [StringName(row.option_id)]
			if selected.is_empty():
				selected = [StringName(options[options.size() - 1].option_id)]
		elif kind == KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT and first.begins_with("risk:"):
			offered = true
			if face > 0:
				# Fija la cara: el contexto ya llevará la tirada y se omite la tirada aleatoria.
				(session._risk_candidate.payload["combat_context"] as KarmanyBeastCombatContext).risk_roll = face
			selected = [&"risk:skip"]
		elif kind == KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT:
			var prefix := first.get_slice(":", 0)
			stages.append(prefix)
			hand_at_stage = player.get_resonance_count()
			if expected.begins_with("reward:") and prefix == "reward":
				for row in options:
					if String(row.option_id).begins_with(expected):
						selected = [StringName(row.option_id)]
						break
			else:
				for row in options:
					if selected.size() < int(choice.get("required_count", 1)):
						selected.append(StringName(row.option_id))
		else:
			for row in options:
				if selected.size() < int(choice.get("required_count", 1)):
					selected.append(StringName(row.option_id))
		if not authority.submit_choice(&"player_1", kind, selected):
			return _fail(label, "elección rechazada %s: %s" % [str(selected), authority.last_error])
	# Comprobaciones.
	_expect(offered == (face != 0), label, "decisión de Riesgo ofrecida=%s" % str(offered))
	var won := runtime.board_state.get_beast(player.current_coord) == null
	_expect(won == win, label, "resultado inesperado (ganó=%s)" % str(won))
	var expected_prefix := expected.get_slice(":", 0)
	var risk_stages := Array(stages).filter(func(p: String) -> bool: return p in ["rcard", "rfilter", "reward", "k28", "hand"])
	if expected.is_empty():
		_expect(risk_stages.is_empty(), label, "etapas de Riesgo inesperadas %s" % str(stages))
	else:
		_expect(risk_stages == [expected_prefix], label, "etapas %s, esperada %s" % [str(stages), expected])
	var pl_gain := runtime.local_session.legacy_points.get_total(player.player_id) - pl_before
	var beast_pl := int(beast_data.reward_legacy_points) if win else 0
	if expected == "reward:pl":
		var k11 := 1 if karmany_file.ends_with("k_11_rauk") else 0
		_expect(pl_gain == beast_pl + 1 + k11, label, "PL ganados %d, esperado %d" % [pl_gain, beast_pl + 1 + k11])
	if expected == "reward:res":
		_expect(KarmanyBeastDefeatFlow.total_basic(player) >= basic_before + 2, label, "no llegaron los 2 recursos")
	if expected == "k28":
		_expect(KarmanyBeastDefeatFlow.total_basic(player) >= basic_before + 1, label, "no llegó el recurso de K-28")
	print("F48.3 ESCENARIO | %s | ofrecido=%s | etapas=%s | PL +%d | recursos %d→%d" % [label, str(offered), str(stages), pl_gain, basic_before, KarmanyBeastDefeatFlow.total_basic(player)])


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.3 ESCENARIO [%s]: %s" % [label, message])

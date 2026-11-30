extends Node

# F48.6 · Combate contra Aeterna con la misma paridad que Bestias y PvP. El
# candidato se construye como el generador de la sesión y entra por el mismo
# punto que usa el router tras elegir la acción; desde ahí es el camino real
# (decisiones humanas → ejecutor → coordinador → AeternaResolver).

const SEED: int = 731177

var _failures: Array[String] = []
var _logs: PackedStringArray = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.6 AETERNA PARITY")
	print("================================")
	_case("K-03 cara 6 gana", {"karmany": "k_03_pyrox", "face": 6, "power": 40}, ["risk", "reward"], "")
	_case("K-03 cara 2 pierde", {"karmany": "k_03_pyrox", "face": 2, "power": 1}, ["risk", "rcard"], "")
	_case("K-11 cara 6 gana: +1 PL extra", {"karmany": "k_11_rauk", "face": 6, "power": 40}, ["risk", "reward"], "K-11 +1 PL")
	_case("R-02 con Karmany sin Riesgo", {"resonance": "r_02_golpe_salvaje", "face": 3, "power": 40}, ["risk", "hand"], "")
	_case("R-03 con loseta explorada", {"resonance": "r_03_corte_de_bruma", "explored": true, "power": 40}, ["hand"], "")
	_case("R-06 (Libro III)", {"resonance": "r_06_eco_del_libro", "power": 40}, ["hand"], "")
	_case("K-04 antes de Aeterna", {"karmany": "k_04_lumirra", "power": 40}, ["k04", "k04d", "k04p"], "")
	_case("EQ-05 antes de Aeterna", {"equipment": "eq_05_nucleo_luminico", "power": 40}, ["eq05"], "")
	_case("R-13 pierde: no retrocede", {"resonance": "r_13_defensa_instintiva", "power": 1}, [], "no retrocede ante Aeterna")
	_test_ai()
	if _failures.is_empty():
		print("F48.6 AETERNA PARITY OK - dado del Karmany, condiciones, filtros, consecuencias y R-13 contra Aeterna.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _start(label: String, setup: Dictionary) -> Dictionary:
	_logs.clear()
	KarmanyAbilityRuntimeService.clear_test_tracking()
	var authority := KarmanyMatchAuthority.new()
	var extra: Array[StringName] = []
	if not authority.create(SEED, &"player_1", extra):
		_fail(label, "no se pudo crear")
		return {}
	while authority.is_setup_phase():
		var seat := authority.get_awaited_seat()
		authority.submit_setup_choice(seat, StringName(authority.get_seat_view(seat).candidates[0].karmany_id))
	authority.session.alpha_log_event.connect(func(m: String) -> void: _logs.append(m))
	authority.advance()
	var runtime := authority.runtime
	var manager := runtime.local_session.turn_manager
	manager.current_round = 8
	var player := manager.get_active_player()
	var data := (load("res://data/karmanys/%s.tres" % String(setup.get("karmany", "k_01_terrakor"))) as KarmanyData).duplicate(true) as KarmanyData
	data.power = int(setup.get("power", 10))
	player.get_active_karmany().karmany_data = data
	for card in player.get_resonance_hand():
		player.resonance_hand.remove_card_by_id(card.resonance_id)
	player.resonance_hand.add_card(load("res://data/resonances/r_01_impulso_luminico.tres") as KarmanyResonanceData)
	if setup.has("resonance"):
		player.resonance_hand.add_card(load("res://data/resonances/%s.tres" % String(setup.resonance)) as KarmanyResonanceData)
	if setup.has("equipment"):
		player.equipment_inventory.add_equipment(load("res://data/equipment/%s.tres" % String(setup.equipment)) as KarmanyEquipmentData)
	player.add_resource(KarmanyEffectData.ResourceType.FA, 2)
	for t in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
		player.add_resource(t, 3 - player.get_resource(t))
	runtime.coordinator.get_book_state(player.player_id).set_level(3)
	# Al Santuario (escenario: se coloca al jugador directamente).
	for q in range(-4, 5):
		for r in range(-4, 5):
			var tile := runtime.board_state.get_tile_data(Vector2i(q, r))
			if tile != null and tile.level == KarmanyTileData.TileLevel.SANCTUARY:
				player.current_coord = Vector2i(q, r)
	if bool(setup.get("explored", false)):
		authority.session._record_exploration(player)
	return {"authority": authority, "player": player}


func _candidate() -> KarmanyAiActionCandidate:
	var candidate := KarmanyAiActionCandidate.new()
	candidate.action_type = KarmanyAiActionCandidate.ActionType.AETERNA
	candidate.debug_label = "Desafiar a Aeterna"
	candidate.payload["instinct_roll"] = 4
	return candidate


func _case(label: String, setup: Dictionary, expected: Array, expected_log: String) -> void:
	var started := _start(label, setup)
	if started.is_empty():
		return
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var session := authority.session
	var origin := player.current_coord
	if not session._begin_human_combat_decision(player, _candidate()):
		return _fail(label, "no se pudo declarar el combate contra Aeterna")
	var stages: PackedStringArray = []
	for _step in range(16):
		var choice: Dictionary = authority.router.get_pending_choice()
		var kind := int(choice.get("kind", -1))
		if choice.is_empty() or kind == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		var first := String(options[0].option_id)
		var selected: Array[StringName] = []
		if kind == KarmanyPhase46ChoiceRouter.ChoiceKind.COMBAT_RESONANCE:
			var want := String(setup.get("resonance", "")).substr(0, 4).to_upper().replace("_", "-")
			for row in options:
				if want != "" and String(row.get("resonance_id", "")) == want:
					selected = [StringName(row.option_id)]
			if selected.is_empty():
				selected = [StringName(options[0].option_id)]
		elif kind == KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT:
			var prefix := first.get_slice(":", 0)
			stages.append(prefix)
			if prefix == "risk":
				if int(setup.get("face", 0)) > 0:
					session._risk_candidate.payload["risk_roll"] = int(setup.face)
				selected = [&"risk:skip"]
			elif prefix == "k04":
				selected = [&"k04:use"]
			elif prefix == "reward":
				selected = [&"reward:pl"]
			elif prefix == "eq05":
				# Conserva la que no duplica la R-01 que el escenario puso en la mano.
				for row in options:
					if String(row.get("resonance_id", "")) != "R-01":
						selected = [StringName(row.option_id)]
				if selected.is_empty():
					selected = [StringName(first)]
			else:
				for row in options:
					if selected.size() < int(choice.get("required_count", 1)):
						selected.append(StringName(row.option_id))
		elif kind == KarmanyPhase46ChoiceRouter.ChoiceKind.AETERNA_REWARD:
			selected = [StringName(options[options.size() - 1].option_id)]   # Equipo (el test vacía el mazo de robo)
		else:
			for row in options:
				var copies: int = int(row.get("available_count", 1)) if bool(choice.get("allow_repeated_options", false)) else 1
				for _i in range(copies):
					if selected.size() < int(choice.get("required_count", 1)):
						selected.append(StringName(row.option_id))
		var replacement: StringName = &""
		if bool(choice.get("requires_equipment_replacement", false)) and not (choice.get("replacement_equipment_ids", []) as Array).is_empty():
			replacement = StringName(choice.replacement_equipment_ids[0])
		if not authority.router.resolve_choice(kind, selected, replacement):
			return _fail(label, "elección rechazada %d %s | último registro: %s" % [kind, str(selected), _logs[_logs.size() - 1] if not _logs.is_empty() else "-"])
	for prefix in expected:
		_expect(stages.has(prefix), label, "falta la etapa %s en %s" % [prefix, str(stages)])
	var log_text := "\n".join(_logs)
	if expected_log == "no retrocede ante Aeterna":
		_expect(player.current_coord == origin, label, "retrocedió pese a R-13")
	elif not expected_log.is_empty():
		_expect(log_text.contains(expected_log), label, "falta en el registro: %s" % expected_log)
	print("F48.6 ESCENARIO | %s | etapas=%s" % [label, str(stages)])


func _test_ai() -> void:
	var started := _start("IA", {"karmany": "k_03_pyrox", "power": 40})
	if started.is_empty():
		return
	var authority: KarmanyMatchAuthority = started.authority
	var candidate := _candidate()
	authority.session._prepare_aeterna(started.player, candidate)
	_expect(int(candidate.payload.get("risk_roll", 0)) in [1, 2, 3, 4, 5, 6], "IA", "la IA con K-03 no lanzó el dado contra Aeterna")
	_expect(not (candidate.payload.get("aeterna_tags", PackedStringArray()) as PackedStringArray).is_empty(), "IA", "faltan etiquetas de situación (Libro III)")


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.6 [%s]: %s" % [label, message])

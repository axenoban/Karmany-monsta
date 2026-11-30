extends Node

# F48.5 · PvP con paridad de combate. El atacante humano decide (filtros previos,
# Dado de Riesgo y consecuencias) por el router; el defensor usa la política
# automática. El candidato PvP se construye igual que el generador de la sesión
# y entra por el mismo punto que usa el router tras elegir la acción; desde ahí
# todo es el camino real (sesión → ejecutor → coordinador → resolutor PvP).

const SEED: int = 731177

var _failures: Array[String] = []
var _logs: PackedStringArray = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.5 PVP PARITY")
	print("================================")
	_case("K-03 atacante cara 6 gana", {"att_karmany": "k_03_pyrox", "face": 6, "att_power": 9, "def_power": 2}, ["risk", "reward"])
	_case("K-03 atacante cara 2", {"att_karmany": "k_03_pyrox", "face": 2, "att_power": 9, "def_power": 2}, ["risk", "rcard"])
	_case("K-11 atacante 6 gana: +1 PL extra", {"att_karmany": "k_11_rauk", "face": 6, "att_power": 9, "def_power": 2, "expect_k11": true}, ["risk", "reward"])
	_case("R-02 atacante: dado y descarte", {"att_resonance": "r_02_golpe_salvaje", "face": 3, "att_power": 9, "def_power": 2}, ["risk", "hand"])
	_case("R-13 atacante pierde: no retrocede", {"att_resonance": "r_13_defensa_instintiva", "att_power": 1, "def_power": 30, "expect_no_retreat": true}, [])
	_case("R-03 atacante con loseta explorada", {"att_resonance": "r_03_corte_de_bruma", "explored": true, "att_power": 9, "def_power": 2}, ["hand"])
	_case("R-06 atacante con Libro II", {"att_resonance": "r_06_eco_del_libro", "book": 2, "att_power": 9, "def_power": 2}, ["hand"])
	_case("K-04 atacante antes del PvP", {"att_karmany": "k_04_lumirra", "att_power": 9, "def_power": 2}, ["k04", "k04d", "k04p"])
	_case("R-05 atacante pierde: dado y descarte adicional", {"att_resonance": "r_05_furia_controlada", "face": 3, "att_power": 1, "def_power": 40}, ["risk", "hand"])
	_case("Defensor automático: K-03 + R-02 + EQ-05", {"def_karmany": "k_03_pyrox", "def_resonance": "r_02_golpe_salvaje", "def_equipment": "eq_05_nucleo_luminico", "att_power": 9, "def_power": 2, "expect_defender_auto": true}, [])
	if _failures.is_empty():
		print("F48.5 PVP PARITY OK - Riesgo, condiciones, filtros, consecuencias y R-13 en PvP; atacante humano decide, defensor automático.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _case(label: String, setup: Dictionary, expected: Array) -> void:
	_logs.clear()
	KarmanyAbilityRuntimeService.clear_test_tracking()
	var authority := KarmanyMatchAuthority.new()
	var extra: Array[StringName] = []
	if not authority.create(SEED, &"player_1", extra):
		return _fail(label, "no se pudo crear")
	while authority.is_setup_phase():
		var seat := authority.get_awaited_seat()
		authority.submit_setup_choice(seat, StringName(authority.get_seat_view(seat).candidates[0].karmany_id))
	authority.session.alpha_log_event.connect(func(m: String) -> void: _logs.append(m))
	authority.advance()
	var runtime := authority.runtime
	var session := authority.session
	var manager := runtime.local_session.turn_manager
	manager.current_round = 2
	var attacker := manager.get_active_player()
	var defender: KarmanyPlayerState = null
	for p in runtime.local_session.players:
		if p != attacker:
			defender = p
			break
	_set_side(attacker, String(setup.get("att_karmany", "k_01_terrakor")), int(setup.att_power), String(setup.get("att_resonance", "")), "")
	_set_side(defender, String(setup.get("def_karmany", "k_01_terrakor")), int(setup.def_power), String(setup.get("def_resonance", "")), String(setup.get("def_equipment", "")))
	runtime.coordinator.get_book_state(attacker.player_id).set_level(int(setup.get("book", 1)))
	if bool(setup.get("explored", false)):
		session._record_exploration(attacker)
	defender.current_coord = attacker.current_coord   # solo para el alcance del escenario
	var origin := attacker.current_coord
	var candidate := KarmanyAiActionCandidate.new()
	candidate.action_type = KarmanyAiActionCandidate.ActionType.PVP
	candidate.target_coord = defender.current_coord
	candidate.debug_label = "PvP contra %s" % String(defender.player_id)
	var authorization := KarmanyPvpAuthorizationContext.new()
	authorization.source_id = &"tile:test"
	authorization.range_mode = KarmanyPvpAuthorizationContext.RangeMode.SAME_TILE
	candidate.payload["defender"] = defender
	candidate.payload["authorization"] = authorization
	if not String(setup.get("def_resonance", "")).is_empty():
		candidate.payload["defender_resonance_id"] = StringName(String(setup.def_resonance).substr(0, 4).to_upper().replace("_", "-"))
	var def_hand_before := defender.get_resonance_count()
	var pl_before := runtime.local_session.legacy_points.get_total(attacker.player_id)
	# Mismo punto de entrada que el router tras elegir la acción PvP.
	if not session._begin_human_combat_decision(attacker, candidate):
		return _fail(label, "no se pudo declarar el PvP")
	var stages: PackedStringArray = []
	var router := authority.router
	for _step in range(14):
		var choice: Dictionary = router.get_pending_choice()
		var kind := int(choice.get("kind", -1))
		if choice.is_empty() or kind == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		var first := String(options[0].option_id)
		var selected: Array[StringName] = []
		if kind == KarmanyPhase46ChoiceRouter.ChoiceKind.COMBAT_RESONANCE:
			var want := String(setup.get("att_resonance", "")).substr(0, 4).to_upper().replace("_", "-")
			for row in options:
				if want != "" and String(row.get("resonance_id", "")) == want:
					selected = [StringName(row.option_id)]
			if selected.is_empty():
				selected = [StringName(options[0].option_id)]
		else:
			var prefix := first.get_slice(":", 0)
			stages.append(prefix)
			if prefix == "risk":
				if int(setup.get("face", 0)) > 0:
					session._risk_candidate.payload["attacker_risk_roll"] = int(setup.face)
				selected = [&"risk:skip"]
			elif prefix == "k04":
				selected = [&"k04:use"]
			elif prefix == "reward":
				selected = [&"reward:pl"]
			else:
				for row in options:
					if selected.size() < int(choice.get("required_count", 1)):
						selected.append(StringName(row.option_id))
		if not router.resolve_choice(kind, selected):
			return _fail(label, "elección rechazada %d %s" % [kind, str(selected)])
	for prefix in expected:
		_expect(stages.has(prefix), label, "falta la etapa %s en %s" % [prefix, str(stages)])
	var log_text := "\n".join(_logs)
	if bool(setup.get("expect_no_retreat", false)):
		_expect(attacker.current_coord == origin, label, "el perdedor retrocedió pese a R-13")
	if bool(setup.get("expect_k11", false)):
		var gain := runtime.local_session.legacy_points.get_total(attacker.player_id) - pl_before
		_expect(log_text.contains("K-11 +1 PL"), label, "no se aplicó K-11")
		_expect(gain >= 2, label, "PL ganados %d" % gain)
	if bool(setup.get("expect_defender_auto", false)):
		_expect(log_text.contains("defensor PvP"), label, "el defensor no lanzó el Dado de Riesgo")
		_expect(log_text.contains("EQ-05"), label, "EQ-05 del defensor no actuó")
		_expect(defender.resonance_hand.get_pending_discard_count() == 0, label, "quedó un descarte pendiente en el defensor")
		_expect(not stages.has("hand"), label, "se le pidió al atacante un descarte del defensor")
	print("F48.5 ESCENARIO | %s | etapas=%s | mano defensor %d→%d" % [label, str(stages), def_hand_before, defender.get_resonance_count()])


func _set_side(player: KarmanyPlayerState, karmany_file: String, power: int, resonance_file: String, equipment_file: String) -> void:
	var data := (load("res://data/karmanys/%s.tres" % karmany_file) as KarmanyData).duplicate(true) as KarmanyData
	data.power = power
	player.get_active_karmany().karmany_data = data
	for card in player.get_resonance_hand():
		player.resonance_hand.remove_card_by_id(card.resonance_id)
	player.resonance_hand.add_card(load("res://data/resonances/r_01_impulso_luminico.tres") as KarmanyResonanceData)
	if not resonance_file.is_empty():
		player.resonance_hand.add_card(load("res://data/resonances/%s.tres" % resonance_file) as KarmanyResonanceData)
	if not equipment_file.is_empty():
		player.equipment_inventory.add_equipment(load("res://data/equipment/%s.tres" % equipment_file) as KarmanyEquipmentData)


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.5 [%s]: %s" % [label, message])

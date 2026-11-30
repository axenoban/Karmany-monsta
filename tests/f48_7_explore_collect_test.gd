extends Node

# F48.7 · Estado tras explorar (K-25 Zephyr, EQ-03 Báculo de Bruma) y
# recolección (K-05 Floravia, K-27 Gemmir, EQ-19 Pico Rúnico), por el camino
# real: el humano explora e interactúa con las opciones de acción del router.

const SEED: int = 731177

var _failures: Array[String] = []
var _logs: PackedStringArray = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.7 EXPLORE & COLLECT")
	print("================================")
	_explore_then_fight("K-25 explora y combate: +2", "k_25_zephyr", "", "K-25 +2 Poder")
	_explore_then_fight("EQ-03 explora y combate: +2", "k_01_terrakor", "eq_03_baculo_de_bruma", "EQ-03 +2 Poder")
	_k25_no_combat()
	_collect("K-05 recolecta MN: +2 MN una vez por ronda", "k_05_floravia")
	_collect("K-27 recolecta y convierte", "k_27_gemmir")
	_test_units()
	if _failures.is_empty():
		print("F48.7 EXPLORE & COLLECT OK - K-25, EQ-03, K-05, K-27 y EQ-19 por el camino real y política de la IA.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _start(karmany_file: String, equipment_file: String) -> Dictionary:
	_logs.clear()
	KarmanyAbilityRuntimeService.clear_test_tracking()
	var authority := KarmanyMatchAuthority.new()
	var extra: Array[StringName] = []
	authority.create(SEED, &"player_1", extra)
	while authority.is_setup_phase():
		var seat := authority.get_awaited_seat()
		authority.submit_setup_choice(seat, StringName(authority.get_seat_view(seat).candidates[0].karmany_id))
	authority.session.alpha_log_event.connect(func(m: String) -> void: _logs.append(m))
	authority.advance()
	var player := authority.runtime.local_session.turn_manager.get_active_player()
	player.get_active_karmany().karmany_data = load("res://data/karmanys/%s.tres" % karmany_file) as KarmanyData
	if not equipment_file.is_empty():
		player.equipment_inventory.add_equipment(load("res://data/equipment/%s.tres" % equipment_file) as KarmanyEquipmentData)
	authority.session._pending_human_choice_request = null
	return {"authority": authority, "player": player}


func _pick_action(authority: KarmanyMatchAuthority, action_type: int) -> bool:
	for row in authority.get_seat_view(&"player_1").get("pending_choice", {}).get("options", []):
		if int(row.get("action_type", -1)) == action_type:
			return authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(row.option_id)])
	return false


func _drain(authority: KarmanyMatchAuthority, prefer: String = "") -> PackedStringArray:
	var stages: PackedStringArray = []
	for _step in range(12):
		var choice: Dictionary = authority.get_seat_view(&"player_1").get("pending_choice", {})
		var kind := int(choice.get("kind", -1))
		if choice.is_empty() or kind == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		var selected: Array[StringName] = []
		stages.append(String(options[0].option_id).get_slice(":", 0))
		for row in options:
			if prefer != "" and String(row.option_id).begins_with(prefer):
				selected = [StringName(row.option_id)]
				break
		if selected.is_empty():
			# Respeta la cantidad pedida (p. ej. descarte por límite de mano de 2).
			for index in range(mini(int(choice.get("required_count", 1)), options.size())):
				selected.append(StringName(options[options.size() - 1 - index].option_id))
		if not authority.submit_choice(&"player_1", kind, selected):
			_failures.append("F48.7: elección rechazada %s" % str(selected))
			break
	return stages


func _explore_then_fight(label: String, karmany_file: String, equipment_file: String, expected_log: String) -> void:
	var started := _start(karmany_file, equipment_file)
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	if not _pick_action(authority, KarmanyAiActionCandidate.ActionType.EXPLORE):
		return _fail(label, "no se pudo explorar")
	_drain(authority)
	var beast_data := (load("res://data/beasts/b_01_garravol.tres") as KarmanyBeastData).duplicate(true) as KarmanyBeastData
	var state := KarmanyBeastRuntimeState.new()
	state.configure(beast_data, &"f48_7_beast", player.current_coord)
	authority.runtime.board_state.set_beast(player.current_coord, state)
	authority.session._pending_human_choice_request = null
	if not _pick_action(authority, KarmanyAiActionCandidate.ActionType.FIGHT_BEAST):
		return _fail(label, "no se ofreció combatir tras explorar")
	_drain(authority)
	_expect("\n".join(_logs).contains(expected_log), label, "falta «%s»" % expected_log)
	_expect(not "\n".join(_logs).contains("K-25 roba 1"), label, "K-25 robó pese a combatir")
	print("F48.7 ESCENARIO | %s | ok" % label)


func _k25_no_combat() -> void:
	var label := "K-25 explora sin combatir: roba al final del turno"
	var started := _start("k_25_zephyr", "")
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_pick_action(authority, KarmanyAiActionCandidate.ActionType.EXPLORE)
	_drain(authority)
	var hand_before := player.get_resonance_count()
	# Gasta la segunda acción sin combatir (mover o explorar).
	if not _pick_action(authority, KarmanyAiActionCandidate.ActionType.EXPLORE) and not _pick_action(authority, KarmanyAiActionCandidate.ActionType.MOVE) and not _pick_action(authority, KarmanyAiActionCandidate.ActionType.INTERACT):
		return _fail(label, "no hubo segunda acción sin combate")
	_drain(authority)
	_expect("\n".join(_logs).contains("K-25 roba 1 Resonancia"), label, "no robó al final del turno")
	print("F48.7 ESCENARIO | %s | mano %d→%d" % [label, hand_before, player.get_resonance_count()])


func _collect(label: String, karmany_file: String) -> void:
	var started := _start(karmany_file, "")
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var mn_before := player.get_resource(KarmanyEffectData.ResourceType.MN)
	if not _pick_action(authority, KarmanyAiActionCandidate.ActionType.INTERACT):
		return _fail(label, "no hay Interactuar en la loseta inicial")
	var stages := _drain(authority, "k27:0:")
	var mn_gain := player.get_resource(KarmanyEffectData.ResourceType.MN) - mn_before
	if karmany_file == "k_05_floravia":
		_expect("\n".join(_logs).contains("K-05 +2 MN"), label, "no se aplicó K-05 (MN +%d)" % mn_gain)
		_expect(mn_gain >= 4, label, "MN +%d, se esperaba la recolección +2 de Floravia" % mn_gain)
		# Segunda recolección en la ronda: sin bono.
		var count_before := "\n".join(_logs).count("K-05 +2 MN")
		authority.session._on_collect(player, {KarmanyEffectData.ResourceType.MN: 2})
		_expect("\n".join(_logs).count("K-05 +2 MN") == count_before, label, "K-05 se aplicó dos veces en la ronda")
	else:
		_expect(stages.has("k27"), label, "no se ofreció la conversión de Gemmir %s" % str(stages))
		_expect("\n".join(_logs).contains("K-27 convierte"), label, "no se aplicó la conversión elegida")
	print("F48.7 ESCENARIO | %s | etapas=%s | MN +%d" % [label, str(stages), mn_gain])


func _test_units() -> void:
	var started := _start("k_01_terrakor", "eq_19_pico_runico")
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var mr_before := player.get_resource(KarmanyEffectData.ResourceType.MR)
	authority.session._on_collect(player, {KarmanyEffectData.ResourceType.MR: 2})
	authority.session._on_collect(player, {KarmanyEffectData.ResourceType.MR: 2})
	_expect(player.get_resource(KarmanyEffectData.ResourceType.MR) - mr_before == 2, "EQ-19", "MR +%d (debía ser +2 una vez por ronda)" % (player.get_resource(KarmanyEffectData.ResourceType.MR) - mr_before))
	# IA con K-27: convierte hacia el básico más escaso.
	var ai_player: KarmanyPlayerState = null
	for p in authority.runtime.local_session.players:
		if authority.runtime.ai_match_controller.is_ai_player(p.player_id):
			ai_player = p
			break
	ai_player.get_active_karmany().karmany_data = load("res://data/karmanys/k_27_gemmir.tres") as KarmanyData
	for t in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
		ai_player.add_resource(t, 3 - ai_player.get_resource(t))
	ai_player.add_resource(KarmanyEffectData.ResourceType.EK, -3)
	authority.session._on_collect(ai_player, {KarmanyEffectData.ResourceType.MN: 2})
	_expect(ai_player.get_resource(KarmanyEffectData.ResourceType.EK) == 1, "IA K-27", "no convirtió hacia EK (EK=%d)" % ai_player.get_resource(KarmanyEffectData.ResourceType.EK))
	# K-25 como defensor en PvP: +2 en su combate de la ronda.
	var defender := ai_player
	authority.session._k25_round[defender.player_id] = authority.runtime.local_session.turn_manager.current_round
	_expect(authority.session._take_explore_power_bonus(defender, false) == 2, "K-25 defensor", "no aplicó +2 al defender")
	_expect(authority.session._take_explore_power_bonus(defender, false) == 0, "K-25 defensor", "el +2 se aplicó dos veces")
	print("F48.7 UNIDADES | EQ-19, IA K-27 y K-25 defensor comprobados")


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.7 [%s]: %s" % [label, message])

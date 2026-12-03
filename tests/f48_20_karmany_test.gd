extends Node

# F48.20 · Karmany vinculados: reserva visible en la vista del asiento y
# elección «activo o reserva» al vincular (humano) / política de la IA.

const SEED: int = 731177

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.20 KARMANY")
	print("================================")
	_link_choice_human()
	_link_choice_ai()
	_pools()
	_karmany_hooks()
	if _failures.is_empty():
		print("F48.20 KARMANY OK - reserva visible y elección activo/reserva al vincular.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _start() -> KarmanyMatchAuthority:
	KarmanyAbilityRuntimeService.clear_test_tracking()
	var authority := KarmanyMatchAuthority.new()
	var extra: Array[StringName] = []
	authority.create(SEED, &"player_1", extra)
	while authority.is_setup_phase():
		var seat := authority.get_awaited_seat()
		authority.submit_setup_choice(seat, StringName(authority.get_seat_view(seat).candidates[0].karmany_id))
	authority.advance()
	authority.session._trainer_setup_deferred.clear()
	return authority


func _link(player: KarmanyPlayerState, file: String, instance: String) -> KarmanyRuntimeState:
	var state := KarmanyRuntimeState.new()
	state.configure(load("res://data/karmanys/%s.tres" % file) as KarmanyData, StringName(instance))
	state.set_owner_player_id(player.player_id)
	state.set_bond_state(KarmanyRuntimeState.BondState.LINKED)
	player.add_linked_karmany(state)
	return state


func _link_choice_human() -> void:
	var label := "humano: vincular y elegir como activo"
	var authority := _start()
	var player := authority.runtime.local_session.turn_manager.get_active_player()
	var previous := player.get_active_karmany()
	var linked := _link(player, "k_10_brumak" if FileAccess.file_exists("res://data/karmanys/k_10_brumak.tres") else "k_09_verdan", "test_linked_1")
	authority.session._after_karmany_linked(player)
	var view := authority.get_seat_view(&"player_1")
	var options: Array = view.get("pending_choice", {}).get("options", [])
	_expect(options.size() == 2 and String(options[0].label).begins_with("Colocar a"), label, "no se ofreció activo/reserva: %s" % str(options.map(func(o): return o.label)))
	_expect((view.get("reserve_karmanys", []) as Array).size() == 1, label, "la reserva no muestra al recién vinculado antes de elegir")
	authority.submit_choice(&"player_1", int(view.pending_choice.kind), [StringName(options[0].option_id)])
	_expect(player.get_active_karmany() == linked, label, "el vinculado no pasó a ser el activo")
	var reserve: Array = authority.get_seat_view(&"player_1").get("reserve_karmanys", [])
	_expect(reserve.size() == 1 and String(reserve[0].display_name) == previous.karmany_data.display_name, label, "el anterior activo no aparece en la reserva")
	print("F48.20 ESCENARIO | %s | activo %s, reserva %s" % [label, linked.karmany_data.display_name, previous.karmany_data.display_name])


func _link_choice_ai() -> void:
	var authority := _start()
	var ai_player: KarmanyPlayerState = null
	for p in authority.runtime.local_session.players:
		if authority.runtime.ai_match_controller.is_ai_player(p.player_id):
			ai_player = p
			break
	var previous := ai_player.get_active_karmany()
	var strong_data := (load("res://data/karmanys/k_24_aeterna_draconis.tres") as KarmanyData) if FileAccess.file_exists("res://data/karmanys/k_24_aeterna_draconis.tres") else null
	if strong_data == null:
		for f in DirAccess.get_files_at("res://data/karmanys"):
			var d := load("res://data/karmanys/" + f) as KarmanyData
			if d != null and d.power > previous.karmany_data.power:
				strong_data = d
				break
	var state := KarmanyRuntimeState.new()
	state.configure(strong_data, &"test_linked_ai")
	state.set_owner_player_id(ai_player.player_id)
	state.set_bond_state(KarmanyRuntimeState.BondState.LINKED)
	ai_player.add_linked_karmany(state)
	authority.session._after_karmany_linked(ai_player)
	_expect(ai_player.get_active_karmany() == state, "IA", "la IA no activó un Karmany con más Poder")
	print("F48.20 ESCENARIO | IA activa el Karmany con más Poder (%s)" % strong_data.display_name)


func _pools() -> void:
	var authority := _start()
	for rank in [KarmanyData.Rank.N1, KarmanyData.Rank.N2, KarmanyData.Rank.N3]:
		var pool := authority.runtime.get_karmany_pool_for_rank(rank)
		_expect(pool.size() >= 4, "mazos", "el mazo N%d tiene %d cartas" % [rank, pool.size()])
	var ids := authority.runtime.get_karmany_pool_for_rank(KarmanyData.Rank.N3).map(func(k): return String(k.karmany_id))
	_expect(ids.has("K-19") and ids.has("K-23"), "mazos", "faltan Karmany N3: %s" % str(ids))
	print("F48.20 MAZOS | N1=%d N2=%d N3=%d" % [authority.runtime.get_karmany_pool_for_rank(1).size(), authority.runtime.get_karmany_pool_for_rank(2).size(), authority.runtime.get_karmany_pool_for_rank(3).size()])


func _as(player: KarmanyPlayerState, file: String) -> void:
	player.get_active_karmany().karmany_data = load("res://data/karmanys/canonical_pending/%s.tres" % file) as KarmanyData


func _karmany_hooks() -> void:
	var authority := _start()
	var session = authority.session
	var player := authority.runtime.local_session.turn_manager.get_active_player()
	var deck := authority.runtime.coordinator.resonance_deck
	# K-08: robar 1 → roba 1 adicional y deja 1 descarte pendiente (1 vez por ronda).
	_as(player, "k_08_mistolin")
	var hand_before := player.get_resonance_count()
	deck.draw_to_hand(player.resonance_hand, 1)
	_expect(player.get_resonance_count() == hand_before + 2 and player.resonance_hand.get_pending_discard_count() == 1, "K-08", "no robó 1 adicional con descarte pendiente")
	var pending_ids: Array[StringName] = [player.get_resonance_hand()[0].resonance_id]
	authority.runtime.coordinator.resolve_pending_resonance_discard(player, pending_ids)
	hand_before = player.get_resonance_count()
	deck.draw_to_hand(player.resonance_hand, 1)
	_expect(player.get_resonance_count() == hand_before + 1, "K-08", "se aplicó dos veces en la ronda")
	# K-23: una +0 vale +4.
	_as(player, "k_23_eryndra")
	var zero: KarmanyResonanceData = null
	for f in DirAccess.get_files_at("res://data/resonances"):
		var d := load("res://data/resonances/" + f) as KarmanyResonanceData
		if d != null and d.printed_power == 0 and not player.resonance_hand.has_card_id(d.resonance_id):
			zero = d
			break
	player.resonance_hand.add_card(zero)
	_expect(session._trainer_combat_bonus(player, "beast", 0, zero.resonance_id) >= 4, "K-23", "la +0 no valió +4")
	# K-14: gana un combate → roba 1 (1 vez por ronda).
	_as(player, "k_14_selenix")
	var win := KarmanyBeastCombatResult.new()
	win.status = KarmanyBeastCombatResult.Status.RESOLVED
	win.combat_result = KarmanyCombatResult.new()
	win.combat_result.status = KarmanyCombatResult.Status.RESOLVED
	win.combat_result.outcome = KarmanyCombatResult.Outcome.VICTORY
	var execution := KarmanyAiExecutionResult.new()
	execution.success = true
	execution.raw_result = win
	var fight := KarmanyAiActionCandidate.new()
	fight.action_type = KarmanyAiActionCandidate.ActionType.FIGHT_BEAST
	hand_before = player.get_resonance_count()
	session._karmany_after_action(player, fight, execution, player.get_linked_karmanys().size())
	_expect(player.get_resonance_count() == hand_before + 1, "K-14", "no robó tras ganar")
	# K-20: Riesgo 6 y victoria → 2 recursos básicos a elección.
	_as(player, "k_20_dravok")
	win.combat_result.risk_roll = 6
	var basics_before := KarmanyBeastDefeatFlow.total_basic(player)
	session._explicit_human_action_depth += 1
	session._karmany_after_action(player, fight, execution, player.get_linked_karmanys().size())
	session._explicit_human_action_depth -= 1
	for _i in range(4):
		var choice: Dictionary = authority.get_seat_view(&"player_1").get("pending_choice", {})
		if choice.is_empty() or int(choice.get("kind", -1)) == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		authority.submit_choice(&"player_1", int(choice.kind), [StringName(choice.options[0].option_id)])
	_expect(KarmanyBeastDefeatFlow.total_basic(player) == basics_before + 2, "K-20", "no obtuvo 2 recursos (%d→%d)" % [basics_before, KarmanyBeastDefeatFlow.total_basic(player)])
	# K-21 / K-07 ante Aeterna.
	_as(player, "k_21_celestia")
	var aeterna := KarmanyAeternaResult.new()
	aeterna.status = KarmanyAeternaResult.Status.RESOLVED
	aeterna.outcome = KarmanyAeternaResult.Outcome.COMBAT_DEFEAT
	aeterna.basic_resources_discard_pending = 2
	session._mitigate_aeterna_loss(player, aeterna)
	_expect(aeterna.basic_resources_discard_pending == 0, "K-21", "Celestia no anuló la pérdida ante Aeterna")
	# K-18: descartar 1 Resonancia en lugar de perder recursos.
	_as(player, "k_18_torkal")
	var defeat := KarmanyBeastCombatResult.new()
	defeat.basic_resource_loss_pending = 2
	var card_id := player.get_resonance_hand()[0].resonance_id
	_expect(KarmanyBeastDefeatFlow.k18_replace_loss(player, defeat, card_id, deck) and defeat.basic_resource_loss_pending == 0 and not player.resonance_hand.has_card_id(card_id), "K-18", "no sustituyó la pérdida por la Resonancia")
	print("F48.20 KARMANY | K-08, K-14, K-18, K-20, K-21 y K-23 comprobados")


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_failures.append("F48.20 [%s]: %s" % [label, message])

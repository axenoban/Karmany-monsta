extends Node

# F48.9 · K-24 Aeterna Draconis, lectura A aprobada por el propietario: una vez
# por partida, la Resonancia jugada en ese combate se repite y su Poder cuenta
# dos veces. Humano por el camino real (router) e IA.

const SEED: int = 731177

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.9 K-24")
	print("================================")
	_test_human()
	_test_ai()
	if _failures.is_empty():
		print("F48.9 K-24 OK - repetir la Resonancia duplica su Poder, una vez por partida, humano e IA.")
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
	var player := authority.runtime.local_session.turn_manager.get_active_player()
	player.get_active_karmany().karmany_data = load("res://data/karmanys/k_24_aeterna_draconis.tres") as KarmanyData
	for card in player.get_resonance_hand():
		player.resonance_hand.remove_card_by_id(card.resonance_id)
	player.resonance_hand.add_card(load("res://data/resonances/r_01_impulso_luminico.tres") as KarmanyResonanceData)
	player.resonance_hand.add_card(load("res://data/resonances/r_13_defensa_instintiva.tres") as KarmanyResonanceData)
	return authority


func _fight_human(authority: KarmanyMatchAuthority, choice_k24: String) -> PackedStringArray:
	var runtime := authority.runtime
	var player := runtime.local_session.turn_manager.get_active_player()
	runtime.board_state.clear_beast(player.current_coord)
	var beast_data := (load("res://data/beasts/b_01_garravol.tres") as KarmanyBeastData).duplicate(true) as KarmanyBeastData
	beast_data.base_defense = 99
	var state := KarmanyBeastRuntimeState.new()
	state.configure(beast_data, StringName("k24_%d" % Time.get_ticks_usec()), player.current_coord)
	runtime.board_state.set_beast(player.current_coord, state)
	runtime.local_session.turn_manager.actions_remaining = 2
	authority.session._pending_human_choice_request = null
	var logs: PackedStringArray = []
	authority.session.alpha_log_event.connect(func(m: String) -> void: logs.append(m))
	for row in authority.get_seat_view(&"player_1").get("pending_choice", {}).get("options", []):
		if int(row.get("action_type", -1)) == KarmanyAiActionCandidate.ActionType.FIGHT_BEAST:
			authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(row.option_id)])
			break
	var stages: PackedStringArray = []
	for _step in range(12):
		var choice: Dictionary = authority.get_seat_view(&"player_1").get("pending_choice", {})
		var kind := int(choice.get("kind", -1))
		if choice.is_empty() or kind == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		var selected: Array[StringName] = []
		if kind == KarmanyPhase46ChoiceRouter.ChoiceKind.COMBAT_RESONANCE:
			for row in options:
				if String(row.get("resonance_id", "")) == "R-01":
					selected = [StringName(row.option_id)]
		else:
			var first := String(options[0].option_id)
			stages.append(first.get_slice(":", 0))
			if first.begins_with("k24:"):
				selected = [StringName(choice_k24)]
			else:
				for row in options:
					if selected.size() < int(choice.get("required_count", 1)):
						selected.append(StringName(row.option_id))
		if selected.is_empty():
			selected = [StringName(options[0].option_id)]
		authority.submit_choice(&"player_1", kind, selected)
	stages.append_array(logs)
	return stages


func _test_human() -> void:
	var authority := _start()
	var skipped := _fight_human(authority, "k24:skip")
	_expect(skipped.has("k24"), "humano", "no se ofreció K-24")
	_expect(not "\n".join(skipped).contains("K-24 |"), "humano", "se repitió pese a guardarlo")
	authority.runtime.local_session.turn_manager.get_active_player().resonance_hand.add_card(load("res://data/resonances/r_01_impulso_luminico.tres") as KarmanyResonanceData)
	var repeated := _fight_human(authority, "k24:repeat")
	_expect(repeated.has("k24") and "\n".join(repeated).contains("K-24 |"), "humano", "no se aplicó al repetir")
	authority.runtime.local_session.turn_manager.get_active_player().resonance_hand.add_card(load("res://data/resonances/r_01_impulso_luminico.tres") as KarmanyResonanceData)
	var third := _fight_human(authority, "k24:repeat")
	_expect(not third.has("k24"), "humano", "K-24 se ofreció de nuevo en la misma partida")
	print("F48.9 | humano: guardar %s · repetir %s · tercera %s" % [str(skipped.has("k24")), str(repeated.has("k24")), str(third.has("k24"))])


func _test_ai() -> void:
	var authority := _start()
	var runtime := authority.runtime
	var player := runtime.local_session.turn_manager.get_active_player()
	var context := KarmanyBeastCombatContext.new()
	context.turn_manager = runtime.local_session.turn_manager
	context.action_cost = 1
	context.action_id = &"combat_beast"
	context.instinct_roll = 4
	context.effect_context = runtime.coordinator.effect_context
	var candidate := KarmanyAiActionCandidate.new()
	candidate.action_type = KarmanyAiActionCandidate.ActionType.FIGHT_BEAST
	candidate.payload["resonance_id"] = &"R-01"
	candidate.payload["combat_context"] = context
	authority.session._prepare_k24(player, candidate)
	_expect(bool(candidate.payload.get("k24_repeat", false)), "IA", "la IA no usó K-24")
	var again := KarmanyAiActionCandidate.new()
	again.action_type = KarmanyAiActionCandidate.ActionType.FIGHT_BEAST
	again.payload["resonance_id"] = &"R-01"
	authority.session._prepare_k24(player, again)
	_expect(not bool(again.payload.get("k24_repeat", false)), "IA", "la IA usó K-24 dos veces")
	# Poder doble con el controlador real.
	runtime.board_state.clear_beast(player.current_coord)
	var beast_data := (load("res://data/beasts/b_01_garravol.tres") as KarmanyBeastData).duplicate(true) as KarmanyBeastData
	beast_data.base_defense = 99
	var state := KarmanyBeastRuntimeState.new()
	state.configure(beast_data, &"k24_ai", player.current_coord)
	runtime.board_state.set_beast(player.current_coord, state)
	context.repeat_resonance = true
	var result := KarmanyBeastCombatIntegrationController.fight_with_existing_systems(runtime.coordinator, player, player.current_coord, runtime.get_beast_deck_for_tier(0), context, &"R-01")
	_expect(result.combat_result != null and result.combat_result.resonance_power == 8, "IA", "R-01 (+4) repetida debía aportar 8 (%s)" % (str(result.combat_result.resonance_power) if result.combat_result else "-"))


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_failures.append("F48.9 [%s]: %s" % [label, message])

class_name KarmanyFullMatchActionSession
extends KarmanyFullMatchSpecialSession


const EVENT_COMBAT_WON_WITH_RISK: StringName = &"combat_won_with_risk"
const COMBAT_TYPES: Array[int] = [KarmanyAiActionCandidate.ActionType.FIGHT_BEAST, KarmanyAiActionCandidate.ActionType.PVP, KarmanyAiActionCandidate.ActionType.AETERNA, KarmanyAiActionCandidate.ActionType.BOND_COMBAT]

# F48.7: estado transitorio de turno/ronda (se reconstruye al rejugar el registro).
var _k25_round: Dictionary = {}        # player_id -> ronda en la que exploró con K-25
var _eq03_round: Dictionary = {}       # player_id -> ronda en la que exploró con EQ-03 (solo su turno)
var _combat_this_turn: Dictionary = {} # player_id -> combatió en su turno
var _end_effects_round: Dictionary = {}# player_id -> ronda en la que ya aplicó efectos de fin de turno
var _entry_beast_buff: Dictionary = {} # F48.12: player_id -> {min_tier, amount} (+Poder próxima Bestia este turno)
var _tile_victory: Dictionary = {}     # F48.13: player_id -> {coord, victory} (premio si gana la Bestia revelada)
var _tile_usage: Dictionary = {}       # F48.14: "id|player|ronda[|turno]" -> true (límites por ronda/turno)
var _peeked_tiles: Dictionary = {}     # F48.14: player_id -> {coord: tile_id} (losetas ocultas miradas, privado)
var _pvp_entry_buff: Dictionary = {}   # F48.16: player_id -> +Poder en su próximo PvP este turno
var _trainer_setup_done: Dictionary = {} # F48.18: player_id -> true (bono de preparación resuelto)
var _stage_queue: Array = []             # F48.18: [{player_id, source, clause, option}] pendientes tras la etapa actual
var _trainer_usage: Dictionary = {}      # F48.18: "hook|player|ronda" -> true (pasivas/activas 1 vez por ronda)
var _next_combat_power: Dictionary = {}  # F48.18: player_id -> +Poder en su próximo combate esta ronda (Saira)
var _visited_coords: Dictionary = {}     # F48.18: player_id -> {coord: true}
var _visited_levels: Dictionary = {}     # F48.18: player_id -> {nivel: true}
var _trainer_setup_deferred: Dictionary = {} # F48.18: player_id -> opción de preparación del humano (tras su primera acción)
var _trainer_force_queue: bool = false   # F48.18: encolar (no abrir) las elecciones humanas durante la acción


func _execute_candidate(
	player: KarmanyPlayerState,
	candidate: KarmanyAiActionCandidate
) -> bool:
	if candidate == null or player == null:
		return false
	var manager := runtime.local_session.turn_manager
	if manager.get_active_player() != player:
		return false
	_log("ACTION | R%d | %s | %s" % [manager.current_round, String(player.player_id), candidate.debug_label])
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.EXPLORE and not runtime.ai_match_controller.is_human_player(player.player_id) and _r22_playable(player):
		_play_r22(player)   # F48.19: la IA juega R-22 antes de explorar
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.CALL_KARMANY:
		var call_result := runtime.call_random_karmany(player, 0)
		var call_success: bool = call_result != null and call_result.is_success()
		if call_success:
			statistics["karmany_calls"] = int(statistics.get("karmany_calls", 0)) + 1
			var call_execution := KarmanyAiExecutionResult.new()
			call_execution.success = true
			_trainer_after_action(player, candidate, call_execution, player.get_linked_karmanys().size())
		return call_success
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.BOND_COMBAT:
		var linked_before_bond := player.get_linked_karmanys().size()
		var bond_ok := _execute_bond_combat(player, candidate)
		if bond_ok:
			var bond_execution := KarmanyAiExecutionResult.new()
			bond_execution.success = true
			_trainer_after_action(player, candidate, bond_execution, linked_before_bond)
		return bond_ok
	if candidate.payload.has("tile_later"):
		return _execute_tile_later(player, candidate)
	if bool(candidate.payload.get("play_r22", false)):
		return _play_r22(player)
	var linked_before := player.get_linked_karmanys().size()
	var lyra_discount := _apply_lyra_discount(player, candidate)
	_apply_nara_discount(player, candidate)
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.FIGHT_BEAST and bool(candidate.payload.get("spawn_if_missing", false)) and not runtime.board_state.has_beast(player.current_coord):
		var spawn_result := runtime.spawn_beast_from_current_tile(player, false)
		if spawn_result == null or not spawn_result.is_spawned():
			return false
	if COMBAT_TYPES.has(candidate.action_type):
		_combat_this_turn[player.player_id] = true
	var basic_before := _basic_snapshot(player)
	if COMBAT_TYPES.has(candidate.action_type) and candidate.action_type != KarmanyAiActionCandidate.ActionType.BOND_COMBAT:
		_prepare_k24(player, candidate)
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP:
		_prepare_pvp(player, candidate)
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.AETERNA:
		_prepare_aeterna(player, candidate)
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.FIGHT_BEAST:
		_prepare_beast_filters(player, candidate)
		_prepare_beast_context_tags(player, candidate)
		_prepare_beast_risk(player, candidate)
	var actions_before_execution := runtime.local_session.turn_manager.actions_remaining
	var execution := KarmanyAiActionExecutor.execute(runtime.coordinator, player, candidate)
	var success: bool = execution != null and execution.was_executed()
	if lyra_discount >= 0 and not success:
		player.add_resource(lyra_discount, -1)   # el descuento de Lyra no sobrevive a un intento rechazado
	if success:
		# F48.18: las elecciones de Entrenador del humano se encolan aquí y se
		# abren tras las del combate (o al final de la acción).
		_trainer_force_queue = true
		_trainer_after_action(player, candidate, execution, linked_before)
		_trainer_force_queue = false
	if not success:
		# F48.13: la acción concedida para la Bestia revelada no sobrevive a un combate rechazado.
		if bool(candidate.payload.get("tile_reveal", false)) and runtime.local_session.turn_manager.actions_remaining == actions_before_execution:
			runtime.local_session.turn_manager.spend_action(1)
		return false
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.EXPLORE:
		_record_exploration(player)
		_record_explore_bonuses(player)
		_on_tile_explored(player)
		_trainer_after_explore(player)
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.INTERACT:
		var gains := _basic_gains(player, basic_before)
		if int(gains.get(KarmanyEffectData.ResourceType.MN, 0)) > 0 or int(gains.get(KarmanyEffectData.ResourceType.MR, 0)) > 0:
			_on_collect(player, gains)
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.BOND_PAYMENT:
		statistics["karmany_links"] = int(statistics.get("karmany_links", 0)) + 1
	elif candidate.action_type == KarmanyAiActionCandidate.ActionType.FIGHT_BEAST:
		var beast_result: KarmanyBeastCombatResult = execution.raw_result as KarmanyBeastCombatResult
		if beast_result != null and beast_result.is_victory():
			statistics["beast_victories"] = int(statistics.get("beast_victories", 0)) + 1
			if bool(candidate.payload.get("enter_after_victory", false)):
				var origin_coord: Vector2i = player.current_coord
				if runtime._relocate_player(player, candidate.target_coord):
					runtime.coordinator._previous_coord_by_player[player.player_id] = origin_coord
					runtime.coordinator._record_visit(player, candidate.target_coord)
					_record_level_entry(player, origin_coord)
					_resolve_entry_bonus_after_beast(player, candidate.target_coord)
		if beast_result != null and beast_result.is_resolved():
			_apply_tile_victory(player, candidate, beast_result)
			_resolve_beast_after_combat(player, beast_result)
	elif candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP:
		statistics["pvp_resolved"] = int(statistics.get("pvp_resolved", 0)) + 1
		if execution.raw_result is KarmanyPvpCombatResult:
			_resolve_pvp_after_combat(player, candidate, execution.raw_result as KarmanyPvpCombatResult)
	elif candidate.action_type == KarmanyAiActionCandidate.ActionType.AETERNA:
		statistics["aeterna_attempts"] = int(statistics.get("aeterna_attempts", 0)) + 1
		var aeterna_result: KarmanyAeternaResult = execution.raw_result as KarmanyAeternaResult
		if aeterna_result != null:
			_mitigate_aeterna_loss(player, aeterna_result)
			_resolve_aeterna_post_result(player, aeterna_result)
			_resolve_aeterna_risk(player, candidate, aeterna_result)
	var resonance_id: StringName = _candidate_resonance_id(candidate)
	if resonance_id != &"" and _execution_is_victory(execution, player.player_id):
		runtime.objectives_missions.record_event(player, EVENT_COMBAT_WON_WITH_RESONANCE, {"resonance_id": String(resonance_id)}, manager.current_round)
	_record_risk_victory_if_needed(player, candidate, execution)
	_open_queued_stages_if_idle()
	return true


func _execute_bond_combat(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> bool:
	var encounter_value: Variant = candidate.payload.get("encounter", null)
	if not (encounter_value is KarmanyEncounterState):
		return false
	var encounter: KarmanyEncounterState = encounter_value as KarmanyEncounterState
	var begin := runtime.coordinator.encounter_resolver.begin_defeat_bond_attempt(encounter, player)
	if begin == null or begin.status != KarmanyEncounterResult.Status.PENDING_COMBAT:
		return false
	var data := encounter.get_karmany_data()
	var active := player.get_active_karmany()
	if data == null or active == null or active.karmany_data == null:
		runtime.coordinator.encounter_resolver.complete_defeat_bond(encounter, player, false)
		return false
	var modifiers := KarmanyCombatPowerModifiers.new()
	modifiers.other_power += _take_explore_power_bonus(player, true)
	var combat_id := StringName("phase38_bond_%s_r%d_%d" % [String(player.player_id), runtime.local_session.turn_manager.current_round, statistics.get("actions", 0)])
	var resonance_id: StringName = StringName(candidate.payload.get("resonance_id", ""))
	KarmanyEquipmentCombatRules.apply_to_combat_modifiers(player.equipment_inventory, KarmanyCombatRequest.TargetType.UNBOUND_KARMANY, modifiers, KarmanyBeastDefeatFlow.combat_resonance_triggers(player, resonance_id, runtime.local_session.turn_manager.current_round, runtime.local_session.turn_manager.get_instance_id()))
	var played_card: KarmanyResonanceData = null
	var tags := PackedStringArray(["combat", "bond", "unbound_karmany"])
	if resonance_id != &"":
		played_card = runtime.coordinator._play_combat_resonance(player, resonance_id, combat_id, modifiers, tags)
		if played_card == null:
			runtime.coordinator.encounter_resolver.complete_defeat_bond(encounter, player, false)
			return false
	var request := KarmanyCombatRequest.new()
	request.attacker_player_id = player.player_id
	request.attacker_karmany = active.karmany_data
	request.target_id = data.karmany_id
	request.target_type = KarmanyCombatRequest.TargetType.UNBOUND_KARMANY
	request.base_defense = data.encounter_defense
	request.uses_instinct = true
	request.instinct_roll = int(candidate.payload.get("instinct_roll", 0))
	request.modifiers = modifiers
	var combat_result := KarmanyCombatResolver.resolve(request)
	if not combat_result.is_resolved():
		runtime.coordinator.encounter_resolver.complete_defeat_bond(encounter, player, false)
		return false
	if played_card != null and KarmanyBeastDefeatFlow.r07_exact_draw(player, played_card, combat_result, runtime.coordinator.resonance_deck):
		_log("COMBATE | %s | R-07 iguala exactamente la Defensa: roba 1 Resonancia" % String(player.player_id))
	if played_card != null:
		var after_tags: PackedStringArray = tags.duplicate()
		after_tags.append("combat_won" if combat_result.is_victory() else "combat_lost")
		KarmanyResonanceResolver.resolve_effects(played_card, player, &"after_combat", after_tags, runtime.coordinator.effect_context)
		KarmanyResonanceResolver.finish_combat(combat_id, runtime.coordinator.resonance_usage_tracker, runtime.coordinator.resonance_deck)
	var complete := runtime.coordinator.encounter_resolver.complete_defeat_bond(encounter, player, combat_result.is_victory())
	if complete == null:
		return false
	if complete.is_success() and complete.linked_karmany != null:
		runtime.coordinator._on_karmany_linked(player, complete.linked_karmany)
		statistics["karmany_links"] = int(statistics.get("karmany_links", 0)) + 1
		if resonance_id != &"":
			runtime.objectives_missions.record_event(player, EVENT_COMBAT_WON_WITH_RESONANCE, {"resonance_id": String(resonance_id)}, runtime.local_session.turn_manager.current_round)
		return true
	# F48.20 · K-21: perder contra un Karmany sin vincular es una derrota de
	# combate (sin pérdida de recursos) y consume su primera derrota de la ronda.
	if combat_result.is_defeat() and active.karmany_data.karmany_id == &"K-21":
		var manager := runtime.local_session.turn_manager
		if KarmanyAbilityRuntimeService.commit_combat_loss(active.karmany_data, player.player_id, manager.current_round, manager.get_instance_id(), true):
			_log("KARMANY | %s | Celestia: su primera derrota de la ronda fue el combate de vínculo" % String(player.player_id))
	return complete.status == KarmanyEncounterResult.Status.COMBAT_FAILED


# F48.2: consecuencias de derrota contra Bestia. Esta versión decide por la IA
# (y por cualquier controlador automático); la sesión humana la sustituye por
# peticiones explícitas en el mismo orden: K-02, recursos, K-26/carta, retroceso.
# F48.5 · PvP. El atacante IA decide aquí; el atacante humano ya decidió en la
# sesión humana (la clase hija omite esa parte). El defensor —humano o IA—
# usa siempre la política automática (precedente F45.3: las decisiones de red
# son del jugador activo).
func _prepare_pvp(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	var defender: Variant = candidate.payload.get("defender", null)
	if not (defender is KarmanyPlayerState):
		return
	_prepare_pvp_attacker(player, candidate)
	_prepare_pvp_side_filters(defender as KarmanyPlayerState, candidate, "defender_resonance_id", false)
	candidate.payload["attacker_tags"] = _situation_tags(player, true)
	candidate.payload["attacker_trainer_power_bonus"] = int(candidate.payload.get("attacker_trainer_power_bonus", 0)) + _take_explore_power_bonus(player, true) + _take_pvp_entry_buff(player) + _trainer_combat_bonus(player, "pvp", -1, StringName(candidate.payload.get("attacker_resonance_id", "")))
	candidate.payload["defender_power_bonus"] = _take_explore_power_bonus(defender as KarmanyPlayerState, false)
	candidate.payload["defender_tags"] = _situation_tags(defender as KarmanyPlayerState, false)
	if int(candidate.payload.get("defender_risk_roll", 0)) == 0 and KarmanyBeastDefeatFlow.risk_available_pvp(defender as KarmanyPlayerState, StringName(candidate.payload.get("defender_resonance_id", ""))):
		candidate.payload["defender_risk_roll"] = _action_rng.randi_range(1, 6)
		_log("RIESGO | %s | Dado de Riesgo = %d (defensor PvP)" % [String((defender as KarmanyPlayerState).player_id), int(candidate.payload["defender_risk_roll"])])


func _prepare_pvp_attacker(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	_prepare_pvp_side_filters(player, candidate, "attacker_resonance_id", true)
	if int(candidate.payload.get("attacker_risk_roll", 0)) == 0 and _risk_allowed(player, StringName(candidate.payload.get("attacker_resonance_id", "")), true):
		candidate.payload["attacker_risk_roll"] = _oryn_adjust_roll(player, StringName(candidate.payload.get("attacker_resonance_id", "")), _action_rng.randi_range(1, 6), true)
		_log("RIESGO | %s | Dado de Riesgo = %d (atacante PvP)" % [String(player.player_id), int(candidate.payload["attacker_risk_roll"])])


func _situation_tags(player: KarmanyPlayerState, is_active: bool) -> PackedStringArray:
	var tags := PackedStringArray()
	if is_active and (_explored_coords_this_turn.get(player.player_id, []) as Array).has(player.current_coord):
		tags.append("tile_revealed_or_explored_this_turn")
	var book := runtime.coordinator.get_book_state(player.player_id)
	if book != null and book.level >= 2:
		tags.append("book_level_2_plus")
	return tags


# EQ-05 / K-04 automáticos para un lado del PvP (misma política que en Bestias).
func _prepare_pvp_side_filters(side: KarmanyPlayerState, candidate: KarmanyAiActionCandidate, resonance_key: String, _is_attacker: bool) -> void:
	var proxy := KarmanyAiActionCandidate.new()
	proxy.action_type = KarmanyAiActionCandidate.ActionType.PVP
	proxy.payload["resonance_id"] = candidate.payload.get(resonance_key, "")
	_auto_beast_filters(side, proxy)
	var chosen := StringName(proxy.payload.get("resonance_id", ""))
	if chosen != &"" and side.resonance_hand.has_card_id(chosen):
		candidate.payload[resonance_key] = chosen
	elif not side.resonance_hand.has_card_id(StringName(candidate.payload.get(resonance_key, ""))):
		candidate.payload[resonance_key] = &""


func _resolve_pvp_after_combat(attacker: KarmanyPlayerState, candidate: KarmanyAiActionCandidate, pvp: KarmanyPvpCombatResult) -> void:
	if not pvp.is_resolved():
		return
	var defender := candidate.payload.get("defender") as KarmanyPlayerState
	# F48.18 · Dorian (pasiva): cuando ganas un PvP, roba 2 y descarta 1.
	for side_player in [attacker, defender]:
		if pvp.winner_player_id == (side_player as KarmanyPlayerState).player_id and _trainer_id(side_player) == &"dorian":
			var drawn := runtime.coordinator.resonance_deck.draw_to_hand((side_player as KarmanyPlayerState).resonance_hand, 2)
			if drawn > 0:
				(side_player as KarmanyPlayerState).resonance_hand.request_discard(1)
			_log("ENTRENADOR | %s | Dorian gana el PvP: roba 2 y descarta 1" % String((side_player as KarmanyPlayerState).player_id))
	var defender_side := KarmanyBeastDefeatFlow.pvp_side_result(pvp, defender.player_id, int(candidate.payload.get("defender_risk_roll", 0)), pvp.defender_pending_consequences)
	_resolve_pvp_side(defender, defender_side, false)
	# F48.8: EQ-04 «Después de un PvP, roba 1 Resonancia», para cada lado que lo lleve.
	for side_player in [defender, attacker]:
		if (side_player as KarmanyPlayerState).equipment_inventory.has_equipment_id(&"EQ-04") and runtime.coordinator.resonance_deck.draw_to_hand((side_player as KarmanyPlayerState).resonance_hand, 1) == 1:
			_log("PVP | %s | EQ-04 roba 1 Resonancia" % String((side_player as KarmanyPlayerState).player_id))
	var attacker_side := KarmanyBeastDefeatFlow.pvp_side_result(pvp, attacker.player_id, int(candidate.payload.get("attacker_risk_roll", 0)), pvp.attacker_pending_consequences)
	_resolve_pvp_side(attacker, attacker_side, true)


# Base: todo automático (la sesión humana sustituye el lado del atacante humano).
func _resolve_pvp_side(side: KarmanyPlayerState, side_result: KarmanyBeastCombatResult, _is_attacker: bool) -> void:
	KarmanyBeastDefeatFlow.prepare_risk_consequences(side, side_result)
	_apply_k11_bonus(side, side_result)
	_resolve_risk_consequences_ai(side, side_result)
	_resolve_pending_hand_discard_ai(side)


# F48.9 · K-24: la IA repite la Resonancia en cuanto puede (una vez por partida).
# La sesión humana lo decide explícitamente; aquí solo se consume el uso.
func _prepare_k24(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	var scope := runtime.local_session.turn_manager.get_instance_id()
	var resonance_id := StringName(candidate.payload.get(KarmanyBeastDefeatFlow.resonance_key_for(candidate), ""))
	if not candidate.payload.has("k24_repeat") and KarmanyBeastDefeatFlow.k24_available(player, resonance_id, scope):
		candidate.payload["k24_repeat"] = true
	if bool(candidate.payload.get("k24_repeat", false)):
		if KarmanyAbilityRuntimeService.mark_round_usage(KarmanyBeastDefeatFlow.k24_usage_key(player, scope)):
			_log("K-24 | %s | repite %s en este combate" % [String(player.player_id), String(resonance_id)])
		else:
			candidate.payload["k24_repeat"] = false


# F48.6 · Aeterna con la misma paridad: EQ-05/K-04, etiquetas de situación y
# Dado de Riesgo (Karmany o Resonancia); consecuencias 2/4/6, K-11 y
# descartes posteriores tras el combate. La sesión humana decide lo suyo.
func _prepare_aeterna(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	_prepare_aeterna_choices(player, candidate)
	candidate.payload["aeterna_tags"] = _situation_tags(player, true)
	candidate.payload["power_bonus"] = _take_explore_power_bonus(player, true) + _take_entry_beast_buff(player, 4) + _trainer_combat_bonus(player, "aeterna", 4, StringName(candidate.payload.get("resonance_id", "")))


func _prepare_aeterna_choices(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	_auto_beast_filters(player, candidate)
	if int(candidate.payload.get("risk_roll", 0)) == 0 and KarmanyBeastDefeatFlow.risk_available_pvp(player, StringName(candidate.payload.get("resonance_id", ""))):
		candidate.payload["risk_roll"] = _action_rng.randi_range(1, 6)
		_log("RIESGO | %s | Dado de Riesgo = %d (Aeterna)" % [String(player.player_id), int(candidate.payload["risk_roll"])])


func _resolve_aeterna_risk(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate, aeterna: KarmanyAeternaResult) -> void:
	if aeterna.combat_result == null or not aeterna.combat_result.is_resolved():
		return
	var side := KarmanyBeastCombatResult.new()
	side.status = KarmanyBeastCombatResult.Status.RESOLVED
	side.combat_result = aeterna.combat_result
	side.retreat_required = false
	side.from_pvp = true   # sin reglas exclusivas de Bestia (K-02, K-28)
	_resolve_pvp_side(player, side, true)


# --- F48.7 · Estado tras explorar (K-25, EQ-03) --------------------------------
# K-25: tras explorar una loseta oculta, +2 Poder en su próximo combate de la
# ronda (también defendiendo en PvP); si no combate en su turno, roba 1
# Resonancia al final del turno. EQ-03: tras Explorar, +2 Poder en su próximo
# combate de ese turno.
func _record_explore_bonuses(player: KarmanyPlayerState) -> void:
	var round_number := runtime.local_session.turn_manager.current_round
	if KarmanyBeastDefeatFlow.active_karmany_id(player) == &"K-25":
		_k25_round[player.player_id] = round_number
	if player.equipment_inventory.has_equipment_id(&"EQ-03"):
		_eq03_round[player.player_id] = round_number


func _take_explore_power_bonus(player: KarmanyPlayerState, is_active_player: bool) -> int:
	if player == null:
		return 0
	var manager := runtime.local_session.turn_manager
	var bonus := 0
	if int(_k25_round.get(player.player_id, -1)) == manager.current_round:
		_k25_round.erase(player.player_id)
		bonus += 2
		_log("TRAS EXPLORAR | %s | K-25 +2 Poder" % String(player.player_id))
	if is_active_player and manager.get_active_player() == player and int(_eq03_round.get(player.player_id, -1)) == manager.current_round:
		_eq03_round.erase(player.player_id)
		bonus += 2
		_log("TRAS EXPLORAR | %s | EQ-03 +2 Poder" % String(player.player_id))
	return bonus


func _reset_turn_rule_trackers(player: KarmanyPlayerState) -> void:
	super._reset_turn_rule_trackers(player)
	if player != null:
		_combat_this_turn[player.player_id] = false
		_eq03_round.erase(player.player_id)   # EQ-03 solo vale en el turno en que exploró
		_entry_beast_buff.erase(player.player_id)
		_tile_victory.erase(player.player_id)
		_pvp_entry_buff.erase(player.player_id)
		if match_state == MatchState.PLAYING:
			var first_turn := not _trainer_setup_done.has(player.player_id)
			_begin_trainer_setup(player)
			_trainer_turn_start(player, first_turn)


func _apply_end_of_turn_effects(player: KarmanyPlayerState) -> void:
	var manager := runtime.local_session.turn_manager
	if player == null or int(_end_effects_round.get(player.player_id, -1)) == manager.current_round:
		return
	_end_effects_round[player.player_id] = manager.current_round
	if KarmanyBeastDefeatFlow.active_karmany_id(player) == &"K-25" and int(_k25_round.get(player.player_id, -1)) == manager.current_round and not bool(_combat_this_turn.get(player.player_id, false)):
		runtime.coordinator.resonance_deck.draw_to_hand(player.resonance_hand, 1)
		_log("FIN DE TURNO | %s | K-25 roba 1 Resonancia (no combatió)" % String(player.player_id))


func _end_turn_with_hand_limit(player: KarmanyPlayerState) -> bool:
	_apply_end_of_turn_effects(player)
	return super._end_turn_with_hand_limit(player)


func _finish_explicit_human_turn_or_request_discard(player: KarmanyPlayerState) -> bool:
	if player != null and runtime.local_session.turn_manager.actions_remaining == 0:
		_apply_end_of_turn_effects(player)
	return super._finish_explicit_human_turn_or_request_discard(player)


# --- F48.12 · Cláusulas de loseta: «Al explorar» y «Entrada» -----------------
func _on_tile_explored(player: KarmanyPlayerState) -> void:
	var tile := runtime.board_state.get_tile_data(player.current_coord)
	if tile == null or not tile.on_explore_effects.is_empty():
		return
	var options := _legal_tile_options(player, String(tile.tile_id), "explore")
	if options.is_empty():
		return
	_apply_tile_option(player, String(tile.tile_id), "explore", KarmanyTileClauseCatalog.ai_pick(player, options))


func _on_tile_entered(player: KarmanyPlayerState, tile: KarmanyTileData) -> void:
	if tile == null or not tile.entry_effects.is_empty():
		return
	var options := _legal_tile_options(player, String(tile.tile_id), "entry")
	if options.is_empty():
		return
	_apply_tile_option(player, String(tile.tile_id), "entry", KarmanyTileClauseCatalog.ai_pick(player, options))


func _apply_tile_option(player: KarmanyPlayerState, tile_id: String, clause: String, option: Dictionary) -> bool:
	if option.is_empty() or not _tile_option_legal(player, option):
		return false
	if not KarmanyTileClauseCatalog.apply(player, option, runtime.coordinator.resonance_deck):
		return false
	if option.has("buff"):
		_entry_beast_buff[player.player_id] = (option.buff as Dictionary).duplicate()
	if option.has("fa_tile"):
		player.gain_resource(KarmanyEffectData.ResourceType.FA, 1)
		var service: Variant = get("universal_tile_interactions")
		if service != null:
			service._mark_crystal_fa_used(player.player_id, runtime.local_session.turn_manager.current_round)
	_log("LOSETA | %s | %s %s: %s" % [String(player.player_id), tile_id, {"explore": "al explorar", "entry": "entrada", "later": "uso posterior", "setup": "preparación"}.get(clause, clause), String(option.get("label", ""))])
	if option.has("sanctuary_entry"):
		_apply_sanctuary_entry(player)
	if option.has("pvp_entry"):
		if _tile_duel_targets(player, true).is_empty():
			if runtime.coordinator.resonance_deck.draw_to_hand(player.resonance_hand, 1) > 0:
				player.resonance_hand.request_discard(1)
			_log("LOSETA | %s | sin rival legal: roba 1 y descarta 1" % String(player.player_id))
		else:
			_pvp_entry_buff[player.player_id] = 1
	if option.has("round_limit"):
		_tile_usage[_tile_usage_key(player, String(option.round_limit), false)] = true
	if option.has("turn_limit"):
		_tile_usage[_tile_usage_key(player, String(option.turn_limit), true)] = true
	if option.has("book"):
		# Mejorar el Libro gasta una acción en su controlador: la loseta la concede.
		runtime.local_session.turn_manager.grant_bonus_action()
		var book_result := runtime.coordinator.improve_book(player)
		if book_result == null or not book_result.is_success():
			runtime.local_session.turn_manager.spend_action(1)
	if option.has("reveal"):
		_start_tile_reveal(player, option)
		return true
	var choices := _tile_special_choices(player, option)
	if not choices.is_empty():
		_resolve_tile_special(player, option, choices)
	_resolve_post_action_discards(player)
	return true


# --- F48.13 · Opciones especiales: revelar Bestia, Equipo, crafteo, FA ------
func _legal_tile_options(player: KarmanyPlayerState, tile_id: String, clause: String) -> Array:
	var result: Array = []
	for option in KarmanyTileClauseCatalog.options_for(tile_id, clause):
		if _tile_option_legal(player, option):
			result.append(option)
		elif clause == "entry" and option.has("peek") and _tile_peek_targets(player, int(option.peek)).is_empty():
			# v0.74: si la Entrada pide mirar una loseta oculta adyacente y ya no
			# queda ninguna, roba 1 Resonancia y descarta 1.
			result.append({"label": "Robar 1 Resonancia y descartar 1 (no quedan losetas ocultas adyacentes)", "draw": 1, "discard": 1})
	return result


func _tile_option_legal(player: KarmanyPlayerState, option: Dictionary) -> bool:
	if not KarmanyTileClauseCatalog.is_legal(player, option):
		return false
	if option.has("round_limit") and _tile_usage.has(_tile_usage_key(player, String(option.round_limit), false)):
		return false
	if option.has("turn_limit") and _tile_usage.has(_tile_usage_key(player, String(option.turn_limit), true)):
		return false
	if option.has("reveal"):
		if not player.has_active_karmany() or runtime.board_state.has_beast(player.current_coord):
			return false
		var deck := runtime.get_beast_deck_for_tier(int(option.reveal))
		return deck != null and not deck.is_empty()
	if option.has("equip_pick") or option.has("equip_swap") or option.has("equip_peek"):
		return not runtime.coordinator.equipment_market.peek_draw(1).is_empty()
	if option.has("craft"):
		return not _tile_craft_choices(player, str(option.craft) == "advanced").is_empty()
	if option.has("fa_tile"):
		var service: Variant = get("universal_tile_interactions")
		return service == null or not service._has_crystal_fa_used(player.player_id, runtime.local_session.turn_manager.current_round)
	if option.has("book"):
		var book := runtime.coordinator.get_book_state(player.player_id)
		if book == null or not book.can_improve():
			return false
		var cost: Dictionary = KarmanyBookProgressController.get_upgrade_cost(book.get_next_level())
		return not cost.is_empty() and player.can_afford_resources(cost)
	if option.has("equip_renew"):
		return runtime.coordinator.equipment_market.get_visible_count() > 0
	if option.has("karmany_pick"):
		return _tile_karmany_rank(player) >= 0 and runtime.karmany_deck_top(_tile_karmany_rank(player), 2).size() == 2 and _tile_visible_encounter(player) == null and not runtime.board_state.is_blocked_by_beast(player.current_coord)
	if option.has("karmany_peek"):
		return _option_rank(player, option) >= 0 and not runtime.karmany_deck_top(_option_rank(player, option), 1).is_empty()
	if option.has("beast_peek"):
		var peek_deck := runtime.get_beast_deck_for_tier(int(option.beast_peek))
		return peek_deck != null and peek_deck.peek_top() != null
	if option.has("use_or_skip"):
		return _tile_option_legal(player, option.use_or_skip)
	if option.has("saira_move"):
		return not _tile_special_choices(player, option).is_empty()
	if option.has("guided_bond"):
		var book := runtime.coordinator.get_book_state(player.player_id)
		if book == null or not book.can_hold_karmany_count(player.get_linked_karmanys().size() + 1):
			return false
		if _tile_visible_encounter(player) != null:
			return not _tile_bond_choices(player).is_empty()
		return _tile_karmany_rank(player) >= 0 and runtime.karmany_deck_top(_tile_karmany_rank(player), 2).size() == 2 and not runtime.board_state.is_blocked_by_beast(player.current_coord)
	if option.has("move"):
		return not _tile_move_targets(player).is_empty()
	if option.has("duel"):
		return not _tile_duel_targets(player).is_empty()
	if option.has("peek") and not bool(option.get("peek_optional", false)):
		return not _tile_peek_targets(player, int(option.peek)).is_empty()
	return true


# Rivales en tu loseta o adyacentes con Karmany activo (el PvP no se abre en la ronda 1).
func _tile_duel_targets(player: KarmanyPlayerState, ignore_round: bool = false) -> Array[KarmanyPlayerState]:
	var result: Array[KarmanyPlayerState] = []
	if not player.has_active_karmany() or (not ignore_round and runtime.local_session.turn_manager.current_round <= 1):
		return result
	var authorization := KarmanyPvpAuthorizationContext.new()
	authorization.source_id = &"tile:duel"
	authorization.range_mode = KarmanyPvpAuthorizationContext.RangeMode.SAME_OR_ADJACENT
	for defender in runtime.local_session.players:
		if defender == player or not defender.has_active_karmany():
			continue
		if authorization.is_target_in_range(runtime.board_state, player.current_coord, defender.current_coord):
			result.append(defender)
	return result


func _start_tile_duel(player: KarmanyPlayerState, defender: KarmanyPlayerState) -> bool:
	if defender == null or not _tile_duel_targets(player).has(defender):
		return false
	var authorization := KarmanyPvpAuthorizationContext.new()
	authorization.source_id = StringName("tile:%s" % String(runtime.get_public_tile_data(player.current_coord).tile_id))
	authorization.range_mode = KarmanyPvpAuthorizationContext.RangeMode.SAME_OR_ADJACENT
	var candidate := KarmanyAiActionCandidate.new()
	candidate.action_type = KarmanyAiActionCandidate.ActionType.PVP
	candidate.target_coord = defender.current_coord
	candidate.debug_label = "Duelo desde loseta contra %s" % String(defender.player_id)
	candidate.payload["defender"] = defender
	candidate.payload["authorization"] = authorization
	candidate.payload["tile_reveal"] = true
	var attacker_resonance := _choose_automated_combat_resonance(player)
	var defender_resonance := _choose_automated_combat_resonance(defender)
	if attacker_resonance != &"":
		candidate.payload["attacker_resonance_id"] = attacker_resonance
	if defender_resonance != &"":
		candidate.payload["defender_resonance_id"] = defender_resonance
	runtime.local_session.turn_manager.grant_bonus_action()
	_run_tile_reveal_combat(player, candidate)
	return true


func _take_pvp_entry_buff(player: KarmanyPlayerState) -> int:
	if not _pvp_entry_buff.has(player.player_id):
		return 0
	var amount := int(_pvp_entry_buff[player.player_id])
	_pvp_entry_buff.erase(player.player_id)
	_log("LOSETA | %s | +%d Poder en PvP por Entrada" % [String(player.player_id), amount])
	return amount


const RESOURCE_NAMES := {0: "MN", 1: "MR", 2: "EK", 3: "FA"}


# F48.18: ofrece una opción de loseta/Entrenador; si ya hay una etapa humana
# abierta, espera en cola y se abre al resolverse la actual.
func _offer_option(player: KarmanyPlayerState, source: String, clause: String, option: Dictionary) -> void:
	if _human_stage_open() or (_trainer_force_queue and runtime.ai_match_controller.is_human_player(player.player_id)):
		_stage_queue.append({"player_id": player.player_id, "source": source, "clause": clause, "option": option})
		return
	_apply_tile_option(player, source, clause, option)


func _human_stage_open() -> bool:
	return false


func _open_queued_stages_if_idle() -> void:
	pass


func _trainer_round_free(player: KarmanyPlayerState, hook: String) -> bool:
	return not _trainer_usage.has("%s|%s|%d" % [hook, String(player.player_id), runtime.local_session.turn_manager.current_round])


func _mark_trainer_round(player: KarmanyPlayerState, hook: String) -> void:
	_trainer_usage["%s|%s|%d" % [hook, String(player.player_id), runtime.local_session.turn_manager.current_round]] = true


func _option_rank(player: KarmanyPlayerState, option: Dictionary) -> int:
	return int(option.get("rank", _tile_karmany_rank(player)))


# --- F48.18 · Preparación de Entrenadores (al empezar su primer turno) -------
const TRAINER_SETUP_OPTIONS: Dictionary = {
	&"alderion": {"label": "Preparación de Alderion: mirar 1 loseta Nivel 1 adyacente", "peek": 1},
	&"saira": {"label": "Preparación de Saira: mirar 1 loseta Nivel 1 adyacente", "peek": 1},
	&"lyra": {"label": "Preparación de Lyra: mirar la primera carta de Karmany N1", "karmany_peek": 1, "rank": 1},
	&"nara": {"label": "Preparación de Nara: mirar la primera carta de Equipo", "equip_peek": 1},
	&"kael": {"label": "Preparación de Kael: mirar la primera Bestia Básica", "beast_peek": 0},
}


func _trainer_id(player: KarmanyPlayerState) -> StringName:
	var trainer: KarmanyTrainerData = trainer_by_player.get(player.player_id, null) as KarmanyTrainerData
	return trainer.trainer_id if trainer != null else &""


func _begin_trainer_setup(player: KarmanyPlayerState) -> void:
	if player == null or _trainer_setup_done.has(player.player_id):
		return
	_trainer_setup_done[player.player_id] = true
	var trainer_id := _trainer_id(player)
	var option: Dictionary = (TRAINER_SETUP_OPTIONS.get(trainer_id, {}) as Dictionary).duplicate(true)
	var human := runtime.ai_match_controller.is_human_player(player.player_id)
	if trainer_id == &"maelis" and human:
		option = {"label": "Preparación de Maelis: roba 1 Resonancia y descarta 1", "draw": 1, "discard": 1}
	if option.is_empty() or not _tile_option_legal(player, option):
		return
	# El humano la resuelve tras su primera acción: así la partida empieza
	# siempre con su decisión de acción (router, relevo online, pruebas).
	if human:
		_trainer_setup_deferred[player.player_id] = option
		return
	_apply_tile_option(player, String(trainer_id), "setup", option)


func _after_explicit_human_action(player: KarmanyPlayerState) -> void:
	if player == null or not _trainer_setup_deferred.has(player.player_id):
		return
	var option: Dictionary = _trainer_setup_deferred[player.player_id]
	_trainer_setup_deferred.erase(player.player_id)
	if _tile_option_legal(player, option):
		_explicit_human_action_depth += 1
		_offer_option(player, String(_trainer_id(player)), "setup", option)
		_explicit_human_action_depth -= 1


# --- F48.18 · Pasivas y activas de Entrenadores (reglamento v0.74, 16.1) ------
func _trainer_turn_start(player: KarmanyPlayerState, first_turn: bool) -> void:
	# Alderion (pasiva): antes de su primera exploración de la ronda mira 1 loseta
	# oculta adyacente (en su primer turno ya lo hace la preparación).
	if _trainer_id(player) == &"alderion" and not first_turn and _tile_option_legal(player, {"peek": -1}):
		var alderion_option := {"label": "Alderion: mirar 1 loseta oculta adyacente", "peek": -1}
		if runtime.ai_match_controller.is_human_player(player.player_id):
			_trainer_setup_deferred[player.player_id] = alderion_option   # tras su primera acción
		else:
			_offer_trainer(player, alderion_option)


func _offer_trainer(player: KarmanyPlayerState, option: Dictionary) -> void:
	var human := runtime.ai_match_controller.is_human_player(player.player_id)
	if human:
		_explicit_human_action_depth += 1
	_offer_option(player, String(_trainer_id(player)), "trainer", option)
	if human:
		_explicit_human_action_depth -= 1


func _trainer_after_explore(player: KarmanyPlayerState) -> void:
	_mark_visited(player, player.current_coord)
	# K-06 Brisu: después de explorar una loseta Nivel 1, mira 1 loseta oculta adyacente.
	if KarmanyBeastDefeatFlow.active_karmany_id(player) == &"K-06" and runtime.board_state.get_structural_level(player.current_coord) == KarmanyTileData.TileLevel.N1 and _tile_option_legal(player, {"peek": -1}):
		_offer_trainer(player, {"label": "Brisu: mirar 1 loseta oculta adyacente", "peek": -1})
	if _trainer_id(player) != &"alderion":
		return
	var coord := player.current_coord
	if (_peeked_tiles.get(player.player_id, {}) as Dictionary).has(coord):
		_offer_trainer(player, {"label": "Alderion: revelaste una loseta que miraste", "pick_basic": 1})
	if runtime.board_state.get_structural_level(coord) >= KarmanyTileData.TileLevel.N2 and _trainer_round_free(player, "alderion_n2"):
		_mark_trainer_round(player, "alderion_n2")
		_offer_trainer(player, {"label": "Alderion: primera loseta Nivel 2+ de la ronda", "pick_basic": 1, "or_draw": 1})
	if _trainer_round_free(player, "alderion_active"):
		_mark_trainer_round(player, "alderion_active")
		_offer_trainer(player, {"label": "Alderion (activa)", "source": "alderion", "use_or_skip": {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}})


func _mark_visited(player: KarmanyPlayerState, coord: Vector2i) -> Array:
	var coords: Dictionary = _visited_coords.get(player.player_id, {})
	var levels: Dictionary = _visited_levels.get(player.player_id, {})
	var start: Variant = _turn_start_coord_by_player.get(player.player_id, null)
	if coords.is_empty() and start is Vector2i:
		coords[start] = true
		levels[runtime.board_state.get_structural_level(start)] = true
	var new_tile := not coords.has(coord)
	var level := runtime.board_state.get_structural_level(coord)
	var new_level := not levels.has(level)
	coords[coord] = true
	levels[level] = true
	_visited_coords[player.player_id] = coords
	_visited_levels[player.player_id] = levels
	return [new_tile, new_level]


func _after_player_moved(player: KarmanyPlayerState, _from: Vector2i, to: Vector2i) -> void:
	var novelty := _mark_visited(player, to)
	if _trainer_id(player) != &"saira":
		return
	if bool(novelty[0]) and _trainer_round_free(player, "saira_new_tile"):
		_mark_trainer_round(player, "saira_new_tile")
		_offer_trainer(player, {"label": "Saira: loseta nueva para ti", "pick_basic": 1, "or_power": 1})
	if bool(novelty[1]):
		_offer_trainer(player, {"label": "Saira: primer nivel nuevo de la partida", "pick_basic": 1, "or_draw": 1})
	if _trainer_round_free(player, "saira_active") and _tile_option_legal(player, {"saira_move": true}):
		_offer_trainer(player, {"label": "Saira (activa): mirar N2/N3 oculta o moverte 1 más", "saira_move": true})


# Poder de Entrenador para un combate. kind: beast / aeterna / pvp.
func _trainer_combat_bonus(player: KarmanyPlayerState, kind: String, tier: int, resonance_id: StringName) -> int:
	var bonus := int(_next_combat_power.get(player.player_id, 0))
	_next_combat_power.erase(player.player_id)
	var trainer := _trainer_id(player)
	if trainer == &"kael" and kind != "pvp" and _trainer_round_free(player, "kael_passive"):
		_mark_trainer_round(player, "kael_passive")
		if _trainer_round_free(player, "pvp_initiated"):
			bonus += 1 if tier == KarmanyBeastData.Tier.BASIC else 2
	if trainer == &"dorian" and kind == "pvp" and runtime.local_session.turn_manager.current_round >= 2 and _trainer_round_free(player, "dorian_first_pvp"):
		_mark_trainer_round(player, "dorian_first_pvp")
		bonus += KarmanyDorianPvpController.FIRST_PVP_POWER_BONUS
	if trainer == &"maelis" and resonance_id != &"" and _trainer_round_free(player, "maelis_active"):
		var card := player.resonance_hand.get_card_by_id(resonance_id)
		if card != null and card.printed_power == 0:
			_mark_trainer_round(player, "maelis_active")
			bonus += 4
	if bonus > 0:
		_log("ENTRENADOR | %s | +%d Poder de Entrenador" % [String(player.player_id), bonus])
	# K-23 Eryndra: una Resonancia +0 en combate puede valer +4 (una vez por combate).
	if KarmanyBeastDefeatFlow.active_karmany_id(player) == &"K-23" and resonance_id != &"":
		var zero_card := player.resonance_hand.get_card_by_id(resonance_id)
		if zero_card != null and zero_card.printed_power == 0:
			bonus += 4
			_log("KARMANY | %s | Eryndra: la +0 vale +4" % String(player.player_id))
	return bonus


func _trainer_after_action(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate, execution: KarmanyAiExecutionResult, linked_before: int) -> void:
	if player.get_linked_karmanys().size() > linked_before:
		_after_karmany_linked(player)
	_karmany_after_action(player, candidate, execution, linked_before)
	var trainer := _trainer_id(player)
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP:
		_mark_trainer_round(player, "pvp_initiated")
		if bool(candidate.payload.get("dorian_active", false)):
			_mark_trainer_round(player, "dorian_active")
	# Maelis (pasiva): la primera Resonancia +0 jugada en la ronda roba 1.
	var played := StringName(candidate.payload.get("attacker_resonance_id" if candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP else "resonance_id", ""))
	if trainer == &"maelis" and played != &"" and _trainer_round_free(player, "maelis_passive"):
		var played_card: KarmanyResonanceData = runtime.coordinator._resonance_data_by_id(played)
		if played_card != null and played_card.printed_power == 0 and not player.resonance_hand.has_card_id(played):
			_mark_trainer_round(player, "maelis_passive")
			runtime.coordinator.resonance_deck.draw_to_hand(player.resonance_hand, 1)
			_log("ENTRENADOR | %s | Maelis roba 1 por jugar una +0" % String(player.player_id))
	# Oryn (pasiva): primer Dado de Riesgo de la ronda.
	var roll := 0
	var won := false
	if execution.raw_result is KarmanyBeastCombatResult:
		roll = KarmanyBeastDefeatFlow.risk_roll_of(execution.raw_result as KarmanyBeastCombatResult)
		won = (execution.raw_result as KarmanyBeastCombatResult).is_victory()
	elif execution.raw_result is KarmanyPvpCombatResult:
		roll = int(candidate.payload.get("attacker_risk_roll", 0))
		won = (execution.raw_result as KarmanyPvpCombatResult).winner_player_id == player.player_id
	if trainer == &"oryn" and roll > 0 and _trainer_round_free(player, "oryn_passive"):
		_mark_trainer_round(player, "oryn_passive")
		if roll == 3 or roll == 4:
			runtime.coordinator.resonance_deck.draw_to_hand(player.resonance_hand, 1)
			_log("ENTRENADOR | %s | Oryn: Riesgo %d, roba 1" % [String(player.player_id), roll])
		elif roll >= 5 and won and int(_trainer_usage.get("oryn_pl|%s" % String(player.player_id), 0)) < 2:
			_trainer_usage["oryn_pl|%s" % String(player.player_id)] = int(_trainer_usage.get("oryn_pl|%s" % String(player.player_id), 0)) + 1
			var manager := runtime.local_session.turn_manager
			runtime.local_session.legacy_points.award_points(player.player_id, KarmanyLegacyPointsEntry.SourceType.CARD_EFFECT, &"E-08", 1, manager.current_round, StringName("oryn_pl:%s:%d" % [String(player.player_id), manager.current_round]), "Oryn: Riesgo 5-6 y victoria, +1 PL.")
			_log("ENTRENADOR | %s | Oryn: Riesgo %d y victoria, +1 PL" % [String(player.player_id), roll])
	# Kael (activa): tras derrotar una Bestia, +2 del recurso de la recompensa o mirar su mazo.
	if trainer == &"kael" and execution.raw_result is KarmanyBeastCombatResult and (execution.raw_result as KarmanyBeastCombatResult).is_victory() and _trainer_round_free(player, "kael_active"):
		var beast_data := _defeated_beast_data(execution.raw_result as KarmanyBeastCombatResult)
		if beast_data != null:
			_offer_trainer(player, {"label": "Kael (activa): tras derrotar a %s" % beast_data.display_name, "kael_reward": {"type": _reward_resource_type(beast_data), "tier": int(beast_data.tier)}})
	# Lyra: primer vínculo de la partida (pasiva) y vincular tras Llamar (activa).
	if trainer == &"lyra" and player.get_linked_karmanys().size() > linked_before and not _trainer_usage.has("lyra_first_bond|%s" % String(player.player_id)):
		_trainer_usage["lyra_first_bond|%s" % String(player.player_id)] = true
		if runtime.coordinator.resonance_deck.draw_to_hand(player.resonance_hand, 2) > 0:
			player.resonance_hand.request_discard(1)
		_log("ENTRENADOR | %s | Lyra: primer vínculo, roba 2 y descarta 1" % String(player.player_id))
		_resolve_post_action_discards(player)
	if trainer == &"lyra" and candidate.action_type == KarmanyAiActionCandidate.ActionType.CALL_KARMANY and _trainer_round_free(player, "lyra_active") and not _tile_bond_choices(player).is_empty():
		_mark_trainer_round(player, "lyra_active")
		_offer_trainer(player, {"label": "Lyra (activa): intentar vincular al llamado", "bond_attempt": true})
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.CRAFT_EQUIPMENT or bool(candidate.payload.get("nara_active", false)):
		if bool(candidate.payload.get("nara_active", false)):
			_mark_trainer_round(player, "nara_active")


# Al vincular un Karmany, el jugador decide si pasa a ser el activo o queda en
# la reserva del Libro (la IA lo activa si tiene más Poder que el actual).
func _after_karmany_linked(player: KarmanyPlayerState) -> void:
	var linked_list := player.get_linked_karmanys()
	if linked_list.is_empty():
		return
	var newest: KarmanyRuntimeState = linked_list[linked_list.size() - 1]
	var current := player.get_active_karmany()
	if newest == null or newest == current or newest.karmany_data == null:
		return
	if runtime.ai_match_controller.is_human_player(player.player_id):
		_offer_trainer(player, {"label": "Vinculaste a %s" % newest.karmany_data.display_name, "karmany_slot": String(newest.instance_id)})
		return
	if current == null or current.karmany_data == null or newest.karmany_data.power > current.karmany_data.power:
		player.set_active_karmany(newest.instance_id)
		_log("KARMANY | %s | %s pasa a ser su Karmany activo" % [String(player.player_id), newest.karmany_data.display_name])


func _linked_by_instance(player: KarmanyPlayerState, instance_id: StringName) -> KarmanyRuntimeState:
	for karmany in player.get_linked_karmanys():
		if karmany.instance_id == instance_id:
			return karmany
	return null


# --- F48.20 · Karmany activados (K-06..K-08, K-12..K-23) ----------------------
func _karmany_after_action(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate, execution: KarmanyAiExecutionResult, linked_before: int) -> void:
	var karmany := KarmanyBeastDefeatFlow.active_karmany_id(player)
	var manager := runtime.local_session.turn_manager
	var scope := manager.get_instance_id()
	var won := false
	var roll := 0
	if execution.raw_result is KarmanyBeastCombatResult:
		won = (execution.raw_result as KarmanyBeastCombatResult).is_victory()
		roll = KarmanyBeastDefeatFlow.risk_roll_of(execution.raw_result as KarmanyBeastCombatResult)
	elif execution.raw_result is KarmanyPvpCombatResult:
		won = (execution.raw_result as KarmanyPvpCombatResult).winner_player_id == player.player_id
		roll = int(candidate.payload.get("attacker_risk_roll", 0))
	elif execution.raw_result is KarmanyAeternaResult:
		won = (execution.raw_result as KarmanyAeternaResult).is_victory()
		roll = int(candidate.payload.get("risk_roll", 0))
	elif candidate.action_type == KarmanyAiActionCandidate.ActionType.BOND_COMBAT:
		won = player.get_linked_karmanys().size() > linked_before
	# K-14 Selenix: una vez por ronda, después de ganar un combate, roba 1.
	if karmany == &"K-14" and won:
		var key := KarmanyAbilityRuntimeService.round_usage_key(scope, player.player_id, &"K-14", manager.current_round, "win_draw")
		if KarmanyAbilityRuntimeService.mark_round_usage(key):
			runtime.coordinator.resonance_deck.draw_to_hand(player.resonance_hand, 1)
			_log("KARMANY | %s | Selenix: gana y roba 1" % String(player.player_id))
	# K-16 Volcrin: si el Riesgo sale 1, además descarta 1 Resonancia.
	if karmany == &"K-16" and roll == 1 and player.get_resonance_count() > 0:
		_offer_trainer(player, {"label": "Volcrin: el Riesgo salió 1, descarta 1 Resonancia", "discard": 1})
	# K-20 Dravok: si gana con Riesgo 6, obtiene 2 recursos básicos.
	if karmany == &"K-20" and roll == 6 and won:
		_offer_trainer(player, {"label": "Dravok: Riesgo 6 y victoria (1 de 2)", "pick_basic": 1})
		_offer_trainer(player, {"label": "Dravok: Riesgo 6 y victoria (2 de 2)", "pick_basic": 1})


# K-07 (primera derrota de la ronda que te hace perder recursos: -2) y K-21
# (primera derrota de la ronda: no pierdes recursos) también ante Aeterna.
func _mitigate_aeterna_loss(player: KarmanyPlayerState, result: KarmanyAeternaResult) -> void:
	if not result.is_defeat() or result.basic_resources_discard_pending <= 0:
		return
	var karmany := player.get_active_karmany()
	if karmany == null or karmany.karmany_data == null:
		return
	var manager := runtime.local_session.turn_manager
	var scope := manager.get_instance_id()
	var id: StringName = karmany.karmany_data.karmany_id
	if id == &"K-07":
		var key := "%d:%s:%s:r%d:defeat_resource_loss" % [scope, String(player.player_id), String(id), manager.current_round]
		if KarmanyAbilityRuntimeService.mark_round_usage(key):
			result.basic_resources_discard_pending = maxi(0, result.basic_resources_discard_pending - 2)
			_log("KARMANY | %s | Rocerno: pierde 2 recursos menos ante Aeterna" % String(player.player_id))
	elif id == &"K-21":
		if KarmanyAbilityRuntimeService.commit_combat_loss(karmany.karmany_data, player.player_id, manager.current_round, scope, true):
			result.basic_resources_discard_pending = 0
			_log("KARMANY | %s | Celestia: no pierde recursos por su primera derrota de la ronda" % String(player.player_id))


# K-08 Mistolin: una vez por ronda, cuando robas Resonancias, roba 1 más y
# descarta 1 (el descarte queda pendiente para la siguiente elección o el fin de turno).
var _k08_busy: bool = false


func _on_resonance_drawn(hand: KarmanyResonanceHand, _drawn: int) -> void:
	if _k08_busy or match_state != MatchState.PLAYING:
		return
	var owner: KarmanyPlayerState = null
	for candidate_player in runtime.local_session.players:
		if candidate_player.resonance_hand == hand:
			owner = candidate_player
	if owner == null or KarmanyBeastDefeatFlow.active_karmany_id(owner) != &"K-08":
		return
	var manager := runtime.local_session.turn_manager
	var key := KarmanyAbilityRuntimeService.round_usage_key(manager.get_instance_id(), owner.player_id, &"K-08", manager.current_round, "draw_extra")
	if not KarmanyAbilityRuntimeService.mark_round_usage(key):
		return
	_k08_busy = true
	var extra := runtime.coordinator.resonance_deck.draw_to_hand(hand, 1)
	_k08_busy = false
	if extra > 0:
		hand.request_discard(1)
		if not runtime.ai_match_controller.is_human_player(owner.player_id):
			_resolve_pending_hand_discard_ai(owner)
		_log("KARMANY | %s | Mistolin: roba 1 adicional y descarta 1" % String(owner.player_id))


# K-15 Lignar: al recolectar con Interactuar, puede convertir 1 recurso obtenido en otro.
func _lignar_offer(player: KarmanyPlayerState, gains: Dictionary) -> void:
	if KarmanyBeastDefeatFlow.active_karmany_id(player) != &"K-15":
		return
	var types: Array = []
	for t in gains.keys():
		if int(gains[t]) > 0 and int(t) <= KarmanyEffectData.ResourceType.EK and player.get_resource(int(t)) > 0:
			types.append(int(t))
	if types.is_empty():
		return
	if runtime.ai_match_controller.is_human_player(player.player_id):
		_offer_trainer(player, {"label": "Lignar: convertir 1 recurso recolectado", "lignar_convert": types})
		return
	var target := KarmanyBeastDefeatFlow.ai_scarcest_resource(player)
	if not types.has(target):
		player.spend_resource(int(types[0]), 1)
		player.gain_resource(target, 1)
		_log("KARMANY | %s | Lignar convierte 1 %s en 1 %s" % [String(player.player_id), RESOURCE_NAMES[int(types[0])], RESOURCE_NAMES[target]])


func _defeated_beast_data(result: KarmanyBeastCombatResult) -> KarmanyBeastData:
	var value: Variant = result.get("beast_data")
	if value is KarmanyBeastData:
		return value
	var state: Variant = result.get("beast_state")
	if state != null and state.get("beast_data") is KarmanyBeastData:
		return state.beast_data
	return null


func _reward_resource_type(beast: KarmanyBeastData) -> int:
	for effect in beast.reward_effects:
		if effect != null and effect.effect_type == KarmanyEffectData.EffectType.ADD_RESOURCE and effect.resource_type <= KarmanyEffectData.ResourceType.EK:
			return int(effect.resource_type)
	return KarmanyEffectData.ResourceType.MN


# Oryn (activa): una vez por ronda, un Karmany no Salvaje puede lanzar Riesgo.
func _risk_allowed(player: KarmanyPlayerState, resonance_id: StringName, pvp: bool = false) -> bool:
	var normal := KarmanyBeastDefeatFlow.risk_available_pvp(player, resonance_id) if pvp else KarmanyBeastDefeatFlow.risk_available(player, resonance_id)
	return normal or (_trainer_id(player) == &"oryn" and _trainer_round_free(player, "oryn_active"))


# Si el lanzamiento usa la autorización de Oryn, un 1 o 2 cuenta como 3.
func _oryn_adjust_roll(player: KarmanyPlayerState, resonance_id: StringName, roll: int, pvp: bool = false) -> int:
	var normal := KarmanyBeastDefeatFlow.risk_available_pvp(player, resonance_id) if pvp else KarmanyBeastDefeatFlow.risk_available(player, resonance_id)
	if normal or _trainer_id(player) != &"oryn" or not _trainer_round_free(player, "oryn_active"):
		return roll
	_mark_trainer_round(player, "oryn_active")
	if roll <= 2:
		_log("ENTRENADOR | %s | Oryn: el %d cuenta como 3" % [String(player.player_id), roll])
		return 3
	return roll


# Nara (pasiva): primer crafteo de la ronda, -1 recurso común (nunca FA).
func _nara_discount_for(player: KarmanyPlayerState, context: KarmanyEquipmentCraftContext, cost: Dictionary) -> void:
	if _trainer_id(player) != &"nara" or not _trainer_round_free(player, "nara_passive") or context == null:
		return
	var best := -1
	for t in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
		if int(cost.get(t, 0)) > 0 and (best < 0 or int(cost.get(t, 0)) > int(cost.get(best, 0))):
			best = t
	if best >= 0:
		context.resource_discounts[best] = int(context.resource_discounts.get(best, 0)) + 1
		_mark_trainer_round(player, "nara_passive")
		_log("ENTRENADOR | %s | Nara: -1 %s al craftear" % [String(player.player_id), RESOURCE_NAMES[best]])


func _apply_nara_discount(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	if candidate.action_type != KarmanyAiActionCandidate.ActionType.CRAFT_EQUIPMENT:
		return
	var context: Variant = candidate.payload.get("craft_context", null)
	var equipment := runtime.coordinator.equipment_market.get_visible_at(int(candidate.payload.get("visible_index", -1)))
	if context is KarmanyEquipmentCraftContext and equipment != null:
		_nara_discount_for(player, context as KarmanyEquipmentCraftContext, equipment.get_cost())


# Lyra (pasiva): primer intento de vínculo de la ronda pagando, -1 recurso común.
# Devuelve el tipo adelantado (para revertir si el intento se rechaza) o -1.
func _apply_lyra_discount(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> int:
	if candidate.action_type != KarmanyAiActionCandidate.ActionType.BOND_PAYMENT or _trainer_id(player) != &"lyra" or not _trainer_round_free(player, "lyra_passive"):
		return -1
	var cost: Dictionary = candidate.payload.get("resource_cost", {})
	for t in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
		if int(cost.get(t, 0)) > 0:
			_mark_trainer_round(player, "lyra_passive")
			player.add_resource(t, 1)
			_log("ENTRENADOR | %s | Lyra: -1 %s al vincular" % [String(player.player_id), RESOURCE_NAMES[t]])
			return t
	return -1


# Activas que son acciones: Dorian (PvP propio) y Nara (crafteo remoto).
func _trainer_action_candidates(player: KarmanyPlayerState) -> Array[KarmanyAiActionCandidate]:
	var result: Array[KarmanyAiActionCandidate] = []
	var manager := runtime.local_session.turn_manager
	var trainer := _trainer_id(player)
	if trainer == &"dorian" and manager.current_round >= 2 and player.has_active_karmany() and _trainer_round_free(player, "dorian_active"):
		var legacy := runtime.local_session.legacy_points
		for defender in _tile_duel_targets(player):
			if legacy.get_total(defender.player_id) < legacy.get_total(player.player_id):
				continue
			var authorization := KarmanyPvpAuthorizationContext.new()
			authorization.source_id = KarmanyDorianPvpController.SOURCE_ID
			authorization.range_mode = KarmanyPvpAuthorizationContext.RangeMode.SAME_OR_ADJACENT
			var candidate := KarmanyAiActionCandidate.new()
			candidate.action_type = KarmanyAiActionCandidate.ActionType.PVP
			candidate.target_coord = defender.current_coord
			candidate.debug_label = "Dorian: PvP contra %s" % String(defender.player_id)
			candidate.base_utility = 0.9
			candidate.aggression_value = 3.0
			candidate.risk_value = 1.5
			candidate.payload["defender"] = defender
			candidate.payload["authorization"] = authorization
			candidate.payload["dorian_active"] = true
			var attacker_resonance := _choose_automated_combat_resonance(player)
			var defender_resonance := _choose_automated_combat_resonance(defender)
			if attacker_resonance != &"":
				candidate.payload["attacker_resonance_id"] = attacker_resonance
			if defender_resonance != &"":
				candidate.payload["defender_resonance_id"] = defender_resonance
			result.append(candidate)
	if trainer == &"nara" and _trainer_round_free(player, "nara_active") and runtime.board_state.is_revealed(player.current_coord) and player.get_equipment_count() < 3:
		var advanced := runtime.board_state.get_structural_level(player.current_coord) >= KarmanyTileData.TileLevel.N2
		var visible := runtime.coordinator.equipment_market.get_visible()
		for index in range(visible.size()):
			var equipment := visible[index]
			var allowed := equipment.rarity == KarmanyEquipmentData.Rarity.BASIC or (advanced and equipment.rarity == KarmanyEquipmentData.Rarity.ADVANCED)
			if not allowed or player.equipment_inventory.has_equipment_id(equipment.equipment_id):
				continue
			var context := KarmanyEquipmentCraftContext.new()
			context.source_id = &"trainer:nara"
			context.allow_basic = true
			context.allow_advanced = advanced
			context.action_cost = 1
			var preview := KarmanyEquipmentCraftContext.new()
			preview.source_id = &"trainer:nara"
			preview.allow_basic = true
			if _trainer_round_free(player, "nara_passive"):
				for t in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
					if int(equipment.get_cost().get(t, 0)) > 0:
						preview.resource_discounts[t] = 1
						break
			if not player.can_afford_resources(preview.get_discounted_cost(equipment.get_cost())):
				continue
			var candidate := KarmanyAiActionCandidate.new()
			candidate.action_type = KarmanyAiActionCandidate.ActionType.CRAFT_EQUIPMENT
			candidate.target_coord = player.current_coord
			candidate.debug_label = "Nara: crear %s" % equipment.display_name
			candidate.base_utility = 1.25
			candidate.economy_value = 2.0
			candidate.progress_value = 2.0
			candidate.payload["craft_context"] = context
			candidate.payload["visible_index"] = index
			candidate.payload["market_equipment_id"] = equipment.equipment_id
			candidate.payload["resource_cost"] = equipment.get_cost()
			candidate.payload["nara_active"] = true
			result.append(candidate)
	return result


# --- F48.19 · R-22 Mirada del Sendero y descarte forzado por rival (K-26) -----
# R-22 se juega fuera de combate antes de explorar: no gasta acción.
func _r22_playable(player: KarmanyPlayerState) -> bool:
	if player == null or not player.resonance_hand.has_card_id(&"R-22"):
		return false
	if _tile_peek_targets(player, -1).is_empty():
		return false
	var manager := runtime.local_session.turn_manager
	return manager.get_active_player() == player and manager.can_spend_action(1)


func _r22_candidates(player: KarmanyPlayerState) -> Array[KarmanyAiActionCandidate]:
	var result: Array[KarmanyAiActionCandidate] = []
	if not runtime.ai_match_controller.is_human_player(player.player_id) or not _r22_playable(player):
		return result
	var candidate := KarmanyAiActionCandidate.new()
	candidate.action_type = KarmanyAiActionCandidate.ActionType.INTERACT
	candidate.target_coord = player.current_coord
	candidate.option_index = 900
	candidate.debug_label = "Jugar Mirada del Sendero (R-22) antes de explorar"
	candidate.base_utility = 0.5
	candidate.payload["play_r22"] = true
	result.append(candidate)
	return result


func _play_r22(player: KarmanyPlayerState) -> bool:
	if not _r22_playable(player):
		return false
	if not KarmanyBeastDefeatFlow.discard_card(player, &"R-22", runtime.coordinator.resonance_deck):
		return false
	_log("RESONANCIA | %s | juega R-22 Mirada del Sendero" % String(player.player_id))
	_offer_option(player, "R-22", "resonance", {"label": "R-22: mirar 1 loseta oculta adyacente", "r22_peek": true})
	return true


# K-26 · Gancho común para cualquier descarte que un rival te obligue a hacer
# (hoy ninguna carta ni regla del juego base lo provoca; la parte «Bestia» ya
# está en el flujo de derrota). Devuelve true si el descarte quedó resuelto o
# pendiente de la elección del jugador.
func _rival_forced_discard(victim: KarmanyPlayerState, count: int, source: String) -> bool:
	if victim == null or count <= 0 or victim.get_resonance_count() == 0:
		return false
	var manager := runtime.local_session.turn_manager
	if KarmanyBeastDefeatFlow.k26_available(victim, manager.current_round, manager.get_instance_id()):
		var human := runtime.ai_match_controller.is_human_player(victim.player_id)
		if human:
			_explicit_human_action_depth += 1
			_offer_option(victim, "K-26", "reaction", {"label": "%s te obliga a descartar %d" % [source, count], "k26_window": count})
			_explicit_human_action_depth -= 1
			return true
		var pay := KarmanyBeastDefeatFlow.ai_k26_payment(victim)
		if pay >= 0 and KarmanyBeastDefeatFlow.pay_k26(victim, pay, manager.current_round, manager.get_instance_id()):
			_log("K-26 | %s | paga 1 %s y evita el descarte de %s" % [String(victim.player_id), RESOURCE_NAMES[pay], source])
			return true
	victim.resonance_hand.request_discard(mini(count, victim.get_resonance_count()))
	_resolve_pending_hand_discard_ai(victim)
	return true


func _tile_karmany_rank(player: KarmanyPlayerState) -> int:
	return _rank_from_tile_level(runtime.get_public_level(player.current_coord))


func _tile_visible_encounter(player: KarmanyPlayerState) -> KarmanyEncounterState:
	var visible := runtime.coordinator.encounter_resolver.get_visible_encounters_at(player.current_coord)
	return visible[0] if visible.size() == 1 else null


# Intento de vínculo inmediato (pagar o combatir) o no intentarlo.
func _tile_bond_choices(player: KarmanyPlayerState) -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	var built: Array[KarmanyAiActionCandidate] = []
	_append_bond_candidate(built, player)
	if not built.is_empty():
		choices.append({"label": built[0].debug_label + " (pagar)", "a": 0, "b": 0, "bond": 0})
	built.clear()
	_append_bond_combat_candidate(built, player)
	if not built.is_empty():
		choices.append({"label": built[0].debug_label, "a": 1, "b": 0, "bond": 1})
	if not choices.is_empty() or _tile_visible_encounter(player) != null:
		choices.append({"label": "No intentar vincular ahora", "a": 2, "b": 0, "bond": 2})
	return choices


func _attempt_tile_bond(player: KarmanyPlayerState, kind: int) -> bool:
	if kind == 2:
		return true
	var built: Array[KarmanyAiActionCandidate] = []
	if kind == 0:
		_append_bond_candidate(built, player)
	else:
		_append_bond_combat_candidate(built, player)
	if built.is_empty():
		return false
	built[0].payload["tile_reveal"] = true
	var manager := runtime.local_session.turn_manager
	manager.grant_bonus_action()
	var granted := manager.actions_remaining
	if kind == 0:
		_execute_candidate(player, built[0])
	else:
		_run_tile_reveal_combat(player, built[0])
	# Vínculo por combate de la IA rechazado: la acción concedida no sobrevive.
	if kind == 1 and manager.actions_remaining == granted and not _tile_combat_pending():
		manager.spend_action(1)
	return true


func _tile_combat_pending() -> bool:
	return false


func _tile_move_targets(player: KarmanyPlayerState) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var board := runtime.board_state
	if board.is_blocked_by_beast(player.current_coord):
		return result
	var own_unit := runtime.local_session.get_unit_id_for_player(player.player_id)
	for coord in board.get_existing_neighbors(player.current_coord):
		if not board.is_revealed(coord) or board.is_blocked_by_beast(coord):
			continue
		var occupant := board.get_occupying_unit_id(coord)
		if occupant != &"" and occupant != own_unit:
			continue
		result.append(coord)
	return result


func _tile_peek_targets(player: KarmanyPlayerState, level: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for coord in runtime.board_state.get_existing_neighbors(player.current_coord):
		if runtime.board_state.is_revealed(coord):
			continue
		if level >= 0 and runtime.board_state.get_structural_level(coord) != level:
			continue
		result.append(coord)
	return result


# Cada jugador tiene un turno por ronda: «por turno» y «por ronda» comparten clave.
func _tile_usage_key(player: KarmanyPlayerState, limit_id: String, _per_turn: bool) -> String:
	return "%s|%s|%d" % [limit_id, String(player.player_id), runtime.local_session.turn_manager.current_round]


# Elecciones de seguimiento (privadas del jugador activo): {label, a, b}.
func _tile_special_choices(player: KarmanyPlayerState, option: Dictionary) -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	var market := runtime.coordinator.equipment_market
	if option.has("equip_pick") or option.has("equip_swap"):
		var looked := market.peek_draw(int(option.get("equip_pick", option.get("equip_swap", 1))))
		var visible := market.get_visible()
		for i in range(looked.size()):
			for v in range(visible.size()):
				choices.append({"label": "Dejar %s en lugar de %s" % [looked[i].display_name, visible[v].display_name], "a": i, "b": v})
	elif option.has("equip_peek"):
		var top := market.peek_draw(1)
		if not top.is_empty():
			choices.append({"label": "Dejar %s arriba del mazo" % top[0].display_name, "a": 0, "b": 0})
			choices.append({"label": "Poner %s al fondo del mazo" % top[0].display_name, "a": 1, "b": 0})
	elif option.has("craft"):
		choices = _tile_craft_choices(player, str(option.craft) == "advanced")
	elif option.has("equip_renew"):
		var shown := market.get_visible()
		for v in range(shown.size()):
			choices.append({"label": "Renovar %s" % shown[v].display_name, "a": v, "b": 0})
	elif option.has("karmany_pick") or (option.has("guided_bond") and _tile_visible_encounter(player) == null):
		var looked := runtime.karmany_deck_top(_tile_karmany_rank(player), 2)
		for i in range(looked.size()):
			choices.append({"label": "Dejar visible a %s" % looked[i].display_name, "a": i, "b": 0})
	elif option.has("guided_bond") or option.has("bond_attempt"):
		choices = _tile_bond_choices(player)
	elif option.has("pick_basic"):
		var amount := int(option.pick_basic)
		for t in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
			choices.append({"label": "Obtener %d %s" % [amount, RESOURCE_NAMES[t]], "a": t, "b": amount})
		if int(option.get("or_draw", 0)) > 0:
			choices.append({"label": "Robar %d Resonancia" % int(option.or_draw), "a": -1, "b": int(option.or_draw)})
		if int(option.get("or_power", 0)) > 0:
			choices.append({"label": "+%d Poder en tu próximo combate esta ronda" % int(option.or_power), "a": -2, "b": int(option.or_power)})
	elif option.has("r22_peek"):
		for coord in _tile_peek_targets(player, -1):
			choices.append({"label": "Mirar la loseta oculta %s" % str(coord), "a": coord.x, "b": coord.y})
	elif option.has("k26_window"):
		for t in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
			if player.get_resource(t) > 0:
				choices.append({"label": "K-26: pagar 1 %s para evitar el descarte" % RESOURCE_NAMES[t], "a": t, "b": 0})
		choices.append({"label": "Descartar", "a": -1, "b": 0})
	elif option.has("karmany_slot"):
		var linked := _linked_by_instance(player, StringName(option.karmany_slot))
		var current := player.get_active_karmany()
		if linked != null:
			choices.append({"label": "Colocar a %s como Karmany activo%s" % [linked.karmany_data.display_name, (" (%s pasa a la reserva)" % current.karmany_data.display_name) if current != null and current != linked else ""], "a": 0, "b": 0})
			choices.append({"label": "Dejar a %s en la reserva" % linked.karmany_data.display_name, "a": 1, "b": 0})
	elif option.has("lignar_convert"):
		for from_type in option.lignar_convert:
			for to_type in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
				if to_type != int(from_type):
					choices.append({"label": "Convertir 1 %s en 1 %s" % [RESOURCE_NAMES[int(from_type)], RESOURCE_NAMES[to_type]], "a": int(from_type), "b": to_type})
		choices.append({"label": "No convertir", "a": -1, "b": 0})
	elif option.has("kael_reward"):
		var reward: Dictionary = option.kael_reward
		choices.append({"label": "Obtener 2 %s" % RESOURCE_NAMES[int(reward.type)], "a": 0, "b": int(reward.type)})
		var kael_deck := runtime.get_beast_deck_for_tier(int(reward.tier))
		if kael_deck != null and kael_deck.peek_top() != null:
			choices.append({"label": "Mirar la primera carta del mazo de Bestias de ese nivel", "a": 1, "b": int(reward.tier)})
		choices.append({"label": "No usar", "a": 2, "b": 0})
	elif option.has("use_or_skip"):
		choices.append({"label": "Usar: %s" % String((option.use_or_skip as Dictionary).get("label", "")), "a": 0, "b": 0})
		choices.append({"label": "No usar", "a": 1, "b": 0})
	elif option.has("saira_move"):
		for coord in _tile_peek_targets(player, -1):
			if runtime.board_state.get_structural_level(coord) >= KarmanyTileData.TileLevel.N2:
				choices.append({"label": "Mirar la loseta oculta %s" % str(coord), "a": 0, "b": coord.x, "c": coord.y})
		for coord in _tile_move_targets(player):
			choices.append({"label": "Moverte a %s" % str(coord), "a": 1, "b": coord.x, "c": coord.y})
		if not choices.is_empty():
			choices.append({"label": "No usar", "a": 2, "b": 0})
	elif option.has("beast_peek"):
		var beast_top := runtime.get_beast_deck_for_tier(int(option.beast_peek)).peek_top()
		if beast_top != null:
			choices.append({"label": "Dejar a %s arriba del mazo de Bestias" % beast_top.display_name, "a": 0, "b": 0})
			choices.append({"label": "Poner a %s al fondo del mazo de Bestias" % beast_top.display_name, "a": 1, "b": 0})
	elif option.has("karmany_peek"):
		var top := runtime.karmany_deck_top(_option_rank(player, option), 1)
		if not top.is_empty():
			choices.append({"label": "Dejar a %s arriba del mazo" % top[0].display_name, "a": 0, "b": 0})
			choices.append({"label": "Poner a %s al fondo del mazo" % top[0].display_name, "a": 1, "b": 0})
	elif option.has("duel"):
		for defender in _tile_duel_targets(player):
			choices.append({"label": "Duelo contra %s" % String(defender.player_id), "a": runtime.local_session.players.find(defender), "b": 0})
	elif option.has("move"):
		for coord in _tile_move_targets(player):
			var tile := runtime.get_public_tile_data(coord)
			choices.append({"label": "Moverte a %s %s" % [tile.display_name if tile != null else "", str(coord)], "a": coord.x, "b": coord.y})
	elif option.has("peek"):
		for coord in _tile_peek_targets(player, int(option.peek)):
			choices.append({"label": "Mirar la loseta oculta %s" % str(coord), "a": coord.x, "b": coord.y})
	return choices


# advanced=true: Avanzado o Ancestral (Forja Antigua); si no, solo Básico.
func _tile_craft_choices(player: KarmanyPlayerState, advanced: bool = false) -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	var market := runtime.coordinator.equipment_market
	var inventory := player.equipment_inventory
	var visible := market.get_visible()
	for v in range(visible.size()):
		var equipment := visible[v]
		if equipment == null or (equipment.rarity == KarmanyEquipmentData.Rarity.BASIC) == advanced:
			continue
		if inventory.has_equipment_id(equipment.equipment_id) or not player.can_afford_resources(equipment.get_cost()):
			continue
		if inventory.is_full():
			for owned in player.get_equipped_equipment():
				choices.append({"label": "Craftear %s (descarta %s)" % [equipment.display_name, owned.display_name], "a": v, "b": String(owned.equipment_id)})
		else:
			choices.append({"label": "Craftear %s" % equipment.display_name, "a": v, "b": ""})
	return choices


# IA: primera elección (dejar arriba / primer Equipo legal).
func _resolve_tile_special(player: KarmanyPlayerState, option: Dictionary, choices: Array[Dictionary]) -> void:
	_apply_tile_special_choice(player, option, choices[0])


func _apply_tile_special_choice(player: KarmanyPlayerState, option: Dictionary, choice: Dictionary) -> bool:
	var market := runtime.coordinator.equipment_market
	if option.has("equip_pick") or option.has("equip_swap"):
		if not market.replace_visible_with_drawn(int(choice.a), int(choice.b)):
			return false
		_log("LOSETA | %s | cambia 1 Equipo del mercado" % String(player.player_id))
		return true
	if option.has("equip_peek"):
		if int(choice.a) == 1:
			market.move_top_to_bottom()
		_log("LOSETA | %s | mira 1 Equipo del mazo" % String(player.player_id))
		return true
	if option.has("pick_basic"):
		var kind := int(choice.a)
		if kind == -1:
			runtime.coordinator.resonance_deck.draw_to_hand(player.resonance_hand, int(choice.b))
		elif kind == -2:
			_next_combat_power[player.player_id] = int(_next_combat_power.get(player.player_id, 0)) + int(choice.b)
		else:
			player.gain_resource(kind, int(choice.b))
		_log("ENTRENADOR | %s | %s" % [String(player.player_id), String(choice.label)])
		return true
	if option.has("r22_peek"):
		var first := Vector2i(int(choice.a), int(choice.b))
		if not _apply_tile_special_choice(player, {"peek": -1}, {"a": first.x, "b": first.y}):
			return false
		# Si era Nivel 1, puede mirar otra N1 adyacente; después roba 1 y descarta 1.
		if runtime.board_state.get_structural_level(first) == KarmanyTileData.TileLevel.N1:
			var second := {"peek": KarmanyTileData.TileLevel.N1}
			if _tile_option_legal(player, second):
				_offer_option(player, "R-22", "resonance", {"label": "R-22: mirar otra loseta Nivel 1", "source": "R-22", "use_or_skip": {"label": "Mirar otra loseta Nivel 1 adyacente", "peek": KarmanyTileData.TileLevel.N1}})
		_offer_option(player, "R-22", "resonance", {"label": "R-22: roba 1 y descarta 1", "draw": 1, "discard": 1})
		return true
	if option.has("k26_window"):
		var manager := runtime.local_session.turn_manager
		if int(choice.a) >= 0 and KarmanyBeastDefeatFlow.pay_k26(player, int(choice.a), manager.current_round, manager.get_instance_id()):
			_log("K-26 | %s | paga 1 %s y evita el descarte" % [String(player.player_id), RESOURCE_NAMES[int(choice.a)]])
			return true
		var forced := mini(int(option.k26_window), player.get_resonance_count())
		if forced > 0:
			player.resonance_hand.request_discard(forced)
			_resolve_post_action_discards(player)
		return true
	if option.has("karmany_slot"):
		if int(choice.a) == 0 and player.set_active_karmany(StringName(option.karmany_slot)):
			_log("KARMANY | %s | %s pasa a ser su Karmany activo" % [String(player.player_id), player.get_active_karmany().karmany_data.display_name])
		return true
	if option.has("lignar_convert"):
		if int(choice.a) >= 0 and player.get_resource(int(choice.a)) > 0:
			player.spend_resource(int(choice.a), 1)
			player.gain_resource(int(choice.b), 1)
			_log("KARMANY | %s | Lignar convierte 1 %s en 1 %s" % [String(player.player_id), RESOURCE_NAMES[int(choice.a)], RESOURCE_NAMES[int(choice.b)]])
		return true
	if option.has("kael_reward"):
		if int(choice.a) == 2:
			return true
		_mark_trainer_round(player, "kael_active")
		if int(choice.a) == 0:
			player.gain_resource(int(choice.b), 2)
			_log("ENTRENADOR | %s | Kael: +2 %s" % [String(player.player_id), RESOURCE_NAMES[int(choice.b)]])
			return true
		var peek_option := {"label": "Kael: mirar la primera Bestia", "beast_peek": int(choice.b)}
		_resolve_tile_special(player, peek_option, _tile_special_choices(player, peek_option))
		return true
	if option.has("use_or_skip"):
		if int(choice.a) == 0:
			return _apply_tile_option(player, String(option.get("source", "")), String(option.get("clause", "trainer")), option.use_or_skip)
		return true
	if option.has("saira_move"):
		var saira_coord := Vector2i(int(choice.b), int(choice.get("c", 0)))
		if int(choice.a) != 2:
			_mark_trainer_round(player, "saira_active")
		if int(choice.a) == 0:
			return _apply_tile_special_choice(player, {"peek": -1}, {"a": saira_coord.x, "b": saira_coord.y})
		if int(choice.a) == 1:
			return _apply_tile_special_choice(player, {"move": 1}, {"a": saira_coord.x, "b": saira_coord.y})
		return true
	if option.has("beast_peek"):
		if int(choice.a) == 1:
			runtime.get_beast_deck_for_tier(int(option.beast_peek)).move_top_to_bottom()
		_log("ENTRENADOR | %s | mira la primera carta de Bestias" % String(player.player_id))
		return true
	if option.has("karmany_peek"):
		var rank := _option_rank(player, option)
		var top := runtime.karmany_deck_top(rank, 1)
		if top.is_empty():
			return false
		if int(choice.a) == 1:
			runtime.karmany_deck_send_to_bottom(rank, top[0])
		_log("LOSETA | %s | mira la primera carta de Karmany" % String(player.player_id))
		return true
	if option.has("bond_attempt") or (option.has("guided_bond") and int(choice.get("bond", -1)) >= 0):
		return _attempt_tile_bond(player, int(choice.get("bond", 2)))
	if option.has("karmany_pick") or option.has("guided_bond"):
		var pick_rank := _tile_karmany_rank(player)
		var looked := runtime.karmany_deck_top(pick_rank, 2)
		var index := int(choice.a)
		if looked.size() != 2 or index < 0 or index > 1:
			return false
		var encounter := runtime.coordinator.encounter_resolver.create_visible_encounter(looked[index], player.current_coord, pick_rank, player.player_id)
		if encounter == null:
			return false
		runtime.karmany_deck_send_to_bottom(pick_rank, looked[1 - index])
		runtime.karmany_deck_send_to_bottom(pick_rank, looked[index])
		_log("LOSETA | %s | deja visible a %s" % [String(player.player_id), looked[index].display_name])
		if option.has("guided_bond"):
			var bond_choices := _tile_bond_choices(player)
			if not bond_choices.is_empty():
				_resolve_tile_special(player, {"label": "Intentar vincular ahora", "bond_attempt": true}, bond_choices)
		return true
	if option.has("duel"):
		return _start_tile_duel(player, runtime.local_session.players[int(choice.a)])
	if option.has("move"):
		var target := Vector2i(int(choice.a), int(choice.b))
		var manager := runtime.local_session.turn_manager
		manager.grant_bonus_action()
		if not _full_move_executor(player, target):
			manager.spend_action(1)
			return false
		_log("LOSETA | %s | se mueve a %s sin gastar acción" % [String(player.player_id), str(target)])
		return true
	if option.has("peek"):
		var peek_coord := Vector2i(int(choice.a), int(choice.b))
		var hidden: KarmanyTileData = runtime.content_session._hidden_content.get(peek_coord, null)
		if hidden == null or runtime.board_state.is_revealed(peek_coord):
			return false
		var known: Dictionary = _peeked_tiles.get(player.player_id, {})
		known[peek_coord] = String(hidden.tile_id)
		_peeked_tiles[player.player_id] = known
		_log("LOSETA | %s | mira 1 loseta oculta en %s" % [String(player.player_id), str(peek_coord)])
		_after_tile_peek(player, peek_coord, hidden)
		return true
	if option.has("equip_renew"):
		if market.discard_visible(int(choice.a)) == null:
			return false
		_log("LOSETA | %s | renueva 1 carta del mercado de Equipo" % String(player.player_id))
		return true
	if option.has("craft"):
		var context := KarmanyEquipmentCraftContext.new()
		context.source_id = &"tile_clause_craft"
		context.allow_basic = str(option.craft) != "advanced"
		context.allow_advanced = str(option.craft) == "advanced"
		context.allow_ancestral = str(option.craft) == "advanced"
		context.action_cost = 0
		var craft_equipment := market.get_visible_at(int(choice.a))
		if craft_equipment != null:
			_nara_discount_for(player, context, craft_equipment.get_cost())
		var result := runtime.coordinator.craft_from_market(player, int(choice.a), context, StringName(String(choice.b)))
		return result != null and result.is_success()
	return false


# --- F48.14 · «Uso posterior» del catálogo (perfil clause) --------------------
func build_full_legal_actions(player: KarmanyPlayerState) -> Array[KarmanyAiActionCandidate]:
	var result := super(player)
	for candidate in _tile_later_candidates(player):
		result.append(candidate)
	if player != null and match_state == MatchState.PLAYING and runtime.local_session.turn_manager.get_active_player() == player and runtime.local_session.turn_manager.can_spend_action(1):
		for candidate in _trainer_action_candidates(player):
			result.append(candidate)
		for candidate in _r22_candidates(player):
			result.append(candidate)
	return result


func _tile_later_candidates(player: KarmanyPlayerState) -> Array[KarmanyAiActionCandidate]:
	var result: Array[KarmanyAiActionCandidate] = []
	if player == null or runtime == null:
		return result
	var manager := runtime.local_session.turn_manager
	if manager == null or manager.get_active_player() != player or not manager.can_spend_action(1):
		return result
	var tile := runtime.get_public_tile_data(player.current_coord)
	if tile == null or tile.interaction_profile_id != KarmanyUniversalTileInteractionService.PROFILE_CLAUSE:
		return result
	if not KarmanyTileInteractionResolver.validate_interaction(player, runtime.board_state, manager).is_success():
		return result
	var options := KarmanyTileClauseCatalog.options_for(String(tile.tile_id), "later")
	for index in range(options.size()):
		var option: Dictionary = options[index]
		if not _tile_option_legal(player, option):
			continue
		var candidate := KarmanyAiActionCandidate.new()
		candidate.action_type = KarmanyAiActionCandidate.ActionType.INTERACT
		candidate.target_coord = player.current_coord
		candidate.option_index = index
		candidate.debug_label = "Interactuar · %s" % String(option.get("label", ""))
		candidate.base_utility = 1.0
		candidate.economy_value = 1.5 if option.has("gain") or option.has("draw") else 0.75
		candidate.opportunity_value = candidate.economy_value + 0.5
		if option.has("reveal"):
			candidate.aggression_value = 2.5
			candidate.progress_value = 2.0
			candidate.risk_value = 1.25
		if option.has("book") or option.has("craft"):
			candidate.progress_value = 3.0
		candidate.payload["tile_later"] = index
		candidate.payload["public_tile_id"] = String(tile.tile_id)
		result.append(candidate)
	return result


func _execute_tile_later(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> bool:
	var manager := runtime.local_session.turn_manager
	var tile := runtime.get_public_tile_data(player.current_coord)
	if tile == null or String(tile.tile_id) != String(candidate.payload.get("public_tile_id", "")):
		return false
	if not KarmanyTileInteractionResolver.validate_interaction(player, runtime.board_state, manager).is_success():
		return false
	var options := KarmanyTileClauseCatalog.options_for(String(tile.tile_id), "later")
	var index := int(candidate.payload.get("tile_later", -1))
	if index < 0 or index >= options.size() or not _tile_option_legal(player, options[index]):
		return false
	if not manager.spend_action_for(KarmanyTileInteractionResolver.ACTION_ID_INTERACT, 1):
		return false
	var basic_before := _basic_snapshot(player)
	if not _apply_tile_option(player, String(tile.tile_id), "later", options[index]):
		return false
	var gains := _basic_gains(player, basic_before)
	if int(gains.get(KarmanyEffectData.ResourceType.MN, 0)) > 0 or int(gains.get(KarmanyEffectData.ResourceType.MR, 0)) > 0:
		_on_collect(player, gains)
	return true


func _apply_sanctuary_entry(player: KarmanyPlayerState) -> void:
	var aeterna := runtime.coordinator.aeterna_state
	var deck := runtime.coordinator.resonance_deck
	if aeterna != null and not aeterna.defeated and not aeterna.has_used_aeterna_sync(player.player_id) and deck.get_draw_count() + deck.get_discard_count() >= 3:
		var drawn := deck.draw_to_hand(player.resonance_hand, 3)
		player.resonance_hand.request_discard(mini(2, drawn))
		aeterna.mark_aeterna_sync_used(player.player_id)
		_log("LOSETA | %s | Sintonizar con Aeterna (Entrada): roba 3 y conserva 1" % String(player.player_id))
		return
	var drawn_one := deck.draw_to_hand(player.resonance_hand, 1)
	if drawn_one > 0:
		player.resonance_hand.request_discard(1)
	_log("LOSETA | %s | Santuario (Entrada): roba 1 y descarta 1" % String(player.player_id))


# La IA no usa la información; el humano la ve en una elección privada.
func _after_tile_peek(_player: KarmanyPlayerState, _coord: Vector2i, _tile: KarmanyTileData) -> void:
	pass


func get_peeked_tiles(player_id: StringName) -> Dictionary:
	var known: Dictionary = _peeked_tiles.get(player_id, {})
	var result: Dictionary = {}
	for coord in known.keys():
		if not runtime.board_state.is_revealed(coord):
			result[coord] = known[coord]
	return result


func _start_tile_reveal(player: KarmanyPlayerState, option: Dictionary) -> void:
	var deck := runtime.get_beast_deck_for_tier(int(option.reveal))
	var spawn := runtime.coordinator.spawn_beast(player.current_coord, deck, true)
	if spawn == null or not spawn.is_spawned():
		return
	if option.has("victory"):
		_tile_victory[player.player_id] = {"coord": player.current_coord, "victory": (option.victory as Dictionary).duplicate(true)}
	var manager := runtime.local_session.turn_manager
	manager.grant_bonus_action()
	var built: Array[KarmanyAiActionCandidate] = []
	_append_existing_beast_combat_candidate(built, player, player.current_coord, int(option.reveal), false)
	if built.is_empty():
		manager.spend_action(1)
		return
	built[0].debug_label = "Combatir Bestia revelada"
	built[0].payload["tile_reveal"] = true
	_run_tile_reveal_combat(player, built[0])


func _run_tile_reveal_combat(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	var manager := runtime.local_session.turn_manager
	var before := manager.actions_remaining
	if candidate.payload.get("resonance_id", &"") == &"":
		var resonance_id := _choose_automated_combat_resonance(player)
		if resonance_id != &"":
			candidate.payload["resonance_id"] = resonance_id
	_execute_candidate(player, candidate)


func _apply_tile_victory(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate, result: KarmanyBeastCombatResult) -> void:
	var pending: Dictionary = _tile_victory.get(player.player_id, {})
	if pending.is_empty() or candidate.target_coord != pending.coord:
		return
	_tile_victory.erase(player.player_id)
	if not result.is_victory():
		return
	var bonus: Dictionary = pending.victory
	KarmanyTileClauseCatalog.apply(player, bonus, runtime.coordinator.resonance_deck)
	_log("LOSETA | %s | premio por vencer a la Bestia revelada" % String(player.player_id))


func _take_entry_beast_buff(player: KarmanyPlayerState, tier_value: int) -> int:
	var buff: Dictionary = _entry_beast_buff.get(player.player_id, {})
	if buff.is_empty() or tier_value < int(buff.get("min_tier", 99)):
		return 0
	_entry_beast_buff.erase(player.player_id)
	_log("LOSETA | %s | +%d Poder por Entrada" % [String(player.player_id), int(buff.get("amount", 0))])
	return int(buff.get("amount", 0))


# Descartes pendientes tras una acción de loseta: la IA los resuelve ya; la
# sesión humana abre la elección inmediata.
func _resolve_post_action_discards(player: KarmanyPlayerState) -> void:
	_resolve_pending_hand_discard_ai(player)


# --- F48.7 · Recolección (K-05, K-27, EQ-19) ----------------------------------
# «Recolectar» = recursos básicos que una loseta da al Interactuar con ella.
func _basic_snapshot(player: KarmanyPlayerState) -> Dictionary:
	var snapshot: Dictionary = {}
	for resource_type in KarmanyBeastDefeatFlow.BASIC_TYPES:
		snapshot[resource_type] = player.get_resource(resource_type)
	return snapshot


func _basic_gains(player: KarmanyPlayerState, before: Dictionary) -> Dictionary:
	var gains: Dictionary = {}
	for resource_type in KarmanyBeastDefeatFlow.BASIC_TYPES:
		gains[resource_type] = maxi(player.get_resource(resource_type) - int(before.get(resource_type, 0)), 0)
	return gains


func _on_collect(player: KarmanyPlayerState, gains: Dictionary) -> void:
	_apply_collect_bonuses(player, gains)
	var obtained := _k27_obtained(player, gains)
	if not obtained.is_empty():
		_resolve_k27(player, obtained)
	_lignar_offer(player, gains)


func _apply_collect_bonuses(player: KarmanyPlayerState, gains: Dictionary) -> void:
	var manager := runtime.local_session.turn_manager
	var scope := manager.get_instance_id()
	if int(gains.get(KarmanyEffectData.ResourceType.MN, 0)) > 0 and KarmanyBeastDefeatFlow.active_karmany_id(player) == &"K-05":
		if KarmanyAbilityRuntimeService.mark_round_usage(KarmanyAbilityRuntimeService.round_usage_key(scope, player.player_id, &"K-05", manager.current_round, "collect_mn_bonus")):
			player.gain_resource(KarmanyEffectData.ResourceType.MN, 2)
			_log("RECOLECCIÓN | %s | K-05 +2 MN" % String(player.player_id))
	if int(gains.get(KarmanyEffectData.ResourceType.MR, 0)) > 0 and player.equipment_inventory.has_equipment_id(&"EQ-19"):
		if KarmanyAbilityRuntimeService.mark_round_usage(KarmanyAbilityRuntimeService.round_usage_key(scope, player.player_id, &"EQ-19", manager.current_round, "collect_mr_bonus")):
			player.gain_resource(KarmanyEffectData.ResourceType.MR, 2)
			_log("RECOLECCIÓN | %s | EQ-19 +2 MR" % String(player.player_id))


# K-27: la primera recolección de MN o MR de la ronda abre la conversión
# opcional de 1 recurso obtenido. Devuelve los tipos convertibles (vacío si no aplica).
func _k27_obtained(player: KarmanyPlayerState, gains: Dictionary) -> Array[int]:
	var obtained: Array[int] = []
	if KarmanyBeastDefeatFlow.active_karmany_id(player) != &"K-27":
		return obtained
	var manager := runtime.local_session.turn_manager
	if not KarmanyAbilityRuntimeService.mark_round_usage(KarmanyAbilityRuntimeService.round_usage_key(manager.get_instance_id(), player.player_id, &"K-27", manager.current_round, "first_collect_conversion")):
		return obtained
	for resource_type in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR]:
		if int(gains.get(resource_type, 0)) > 0 and player.get_resource(resource_type) > 0:
			obtained.append(resource_type)
	return obtained


# IA: convierte 1 del tipo obtenido más abundante al básico que menos tiene, si es distinto.
func _resolve_k27(player: KarmanyPlayerState, obtained: Array[int]) -> void:
	var from_type: int = obtained[0]
	for resource_type in obtained:
		if player.get_resource(resource_type) > player.get_resource(from_type):
			from_type = resource_type
	var to_type := KarmanyBeastDefeatFlow.ai_scarcest_resource(player)
	if to_type != from_type and player.spend_resource(from_type, 1):
		player.gain_resource(to_type, 1)
		_log("RECOLECCIÓN | %s | K-27 convierte 1 %d → %d" % [String(player.player_id), from_type, to_type])


# F48.4: loseta explorada (revelada) este turno, para R-03.
func _record_exploration(player: KarmanyPlayerState) -> void:
	_explored_this_turn_by_player[player.player_id] = true
	var coords: Array = _explored_coords_this_turn.get(player.player_id, [])
	coords.append(player.current_coord)
	_explored_coords_this_turn[player.player_id] = coords


func _prepare_beast_context_tags(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	var context: Variant = candidate.payload.get("combat_context", null)
	if not (context is KarmanyBeastCombatContext):
		return
	var tags := PackedStringArray()
	if (_explored_coords_this_turn.get(player.player_id, []) as Array).has(player.current_coord):
		tags.append("tile_revealed_or_explored_this_turn")
	var book := runtime.coordinator.get_book_state(player.player_id)
	if book != null and book.level >= 2:
		tags.append("book_level_2_plus")
	(context as KarmanyBeastCombatContext).extra_context_tags = tags
	(context as KarmanyBeastCombatContext).repeat_resonance = bool(candidate.payload.get("k24_repeat", false))
	(context as KarmanyBeastCombatContext).combat_modifiers.other_power += _take_explore_power_bonus(player, true)
	var target_beast := runtime.board_state.get_beast(candidate.target_coord)
	if target_beast != null and target_beast.beast_data != null:
		(context as KarmanyBeastCombatContext).combat_modifiers.other_power += _trainer_combat_bonus(player, "beast", int(target_beast.beast_data.tier), StringName(candidate.payload.get("resonance_id", "")))
	if target_beast != null and target_beast.beast_data != null:
		(context as KarmanyBeastCombatContext).combat_modifiers.other_power += _take_entry_beast_buff(player, int(target_beast.beast_data.tier))


# F48.4: efectos de «robar y quedarse con» antes de combatir, decididos por la IA.
# EQ-05 (una vez por ronda): roba 2, conserva la de más poder. K-04 (una vez por
# combate): si no lleva Resonancia elegida, descarta la de menor poder, roba 2
# y juega la de más poder de las robadas; descarta la otra.
func _prepare_beast_filters(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	_auto_beast_filters(player, candidate)


func _auto_beast_filters(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	# F48.11: una Resonancia «solo PvP» no se lleva a un combate PvE.
	var preset := StringName(candidate.payload.get("resonance_id", ""))
	if candidate.action_type != KarmanyAiActionCandidate.ActionType.PVP and preset != &"":
		var preset_card := player.resonance_hand.get_card_by_id(preset)
		if preset_card != null and preset_card.tags.has("pvp_only"):
			candidate.payload["resonance_id"] = &""
	var manager := runtime.local_session.turn_manager
	if KarmanyBeastDefeatFlow.eq05_available(player, manager.current_round, manager.get_instance_id()):
		var drawn := KarmanyBeastDefeatFlow.draw_tracked(player, runtime.coordinator.resonance_deck, 2)
		KarmanyBeastDefeatFlow.mark_eq05(player, manager.current_round, manager.get_instance_id())
		if drawn.size() == 2:
			var keep := KarmanyBeastDefeatFlow.higher_power(player, drawn)
			for resonance_id in drawn:
				if resonance_id != keep:
					KarmanyBeastDefeatFlow.discard_card(player, resonance_id, runtime.coordinator.resonance_deck)
			_log("FILTRO | %s | EQ-05 conserva %s" % [String(player.player_id), String(keep)])
	if KarmanyBeastDefeatFlow.active_karmany_id(player) == KarmanyBeastDefeatFlow.K04_ID and StringName(candidate.payload.get("resonance_id", "")) == &"" and not player.get_resonance_hand().is_empty():
		var hand: Array[KarmanyResonanceData] = []
		for card in player.get_resonance_hand():
			if card != null:
				hand.append(card)
		_sort_resonances_low_power_first(hand)
		KarmanyBeastDefeatFlow.discard_card(player, hand[0].resonance_id, runtime.coordinator.resonance_deck)
		var drawn_k04 := KarmanyBeastDefeatFlow.draw_tracked(player, runtime.coordinator.resonance_deck, 2)
		# Solo cartas que la IA puede jugar en este combate (automatizadas, de
		# combate y no «solo PvP» fuera de PvP); si ninguna vale, se conserva la
		# de más Poder sin jugarla.
		var playable_k04: Array[StringName] = []
		for resonance_id in drawn_k04:
			var drawn_card := player.resonance_hand.get_card_by_id(resonance_id)
			if drawn_card != null and KarmanyV074CanonicalRuntimeCatalog.is_resonance_automated(resonance_id) and drawn_card.can_use_in(KarmanyResonanceUseContext.WINDOW_COMBAT) and (candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP or not drawn_card.tags.has("pvp_only")):
				playable_k04.append(resonance_id)
		var pick := KarmanyBeastDefeatFlow.higher_power(player, playable_k04 if not playable_k04.is_empty() else drawn_k04, true)
		for resonance_id in drawn_k04:
			if resonance_id != pick:
				KarmanyBeastDefeatFlow.discard_card(player, resonance_id, runtime.coordinator.resonance_deck)
		if pick != &"" and playable_k04.has(pick):
			candidate.payload["resonance_id"] = pick
		_log("FILTRO | %s | K-04 juega %s" % [String(player.player_id), String(pick)])


# F48.3: decisión de lanzar el Dado de Riesgo antes del combate. La IA lanza
# siempre que está autorizada (valor esperado +2,3 de Poder en la tabla 2.0).
# La sesión humana la sustituye por una decisión explícita.
func _prepare_beast_risk(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	var context: Variant = candidate.payload.get("combat_context", null)
	if not (context is KarmanyBeastCombatContext) or (context as KarmanyBeastCombatContext).risk_roll != 0:
		return
	if _risk_allowed(player, StringName(candidate.payload.get("resonance_id", ""))):
		_roll_beast_risk(player, context as KarmanyBeastCombatContext, StringName(candidate.payload.get("resonance_id", "")))


func _roll_beast_risk(player: KarmanyPlayerState, context: KarmanyBeastCombatContext, resonance_id: StringName = &"") -> void:
	context.risk_authorized = true
	context.risk_roll = _oryn_adjust_roll(player, resonance_id, _action_rng.randi_range(1, 6))
	_log("RIESGO | %s | Dado de Riesgo = %d" % [String(player.player_id), context.risk_roll])


# F48.2/F48.3: todo lo que el combate contra Bestia deja pendiente.
func _resolve_beast_after_combat(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	KarmanyBeastDefeatFlow.prepare_risk_consequences(player, result)
	_apply_k11_bonus(player, result)
	if result.is_defeat():
		_resolve_beast_defeat(player, result)
	_resolve_risk_consequences_ai(player, result)
	_resolve_pending_hand_discard_ai(player)
	if result.is_defeat():
		_finish_beast_defeat(player, result)


func _apply_k11_bonus(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	if not KarmanyBeastDefeatFlow.k11_applies(player, result):
		return
	var manager := runtime.local_session.turn_manager
	var award := runtime.local_session.legacy_points.award_points(player.player_id, KarmanyLegacyPointsEntry.SourceType.CARD_EFFECT, &"K-11", 1, manager.current_round, StringName("k11_risk_6:%s" % String(player.player_id)), "K-11: Riesgo 6 y victoria, +1 PL (una vez por partida).")
	if award != null and award.was_applied():
		_log("RIESGO | %s | K-11 +1 PL" % String(player.player_id))


func _resolve_risk_consequences_ai(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	var deck := runtime.coordinator.resonance_deck
	if result.risk_card_pending > 0:
		result.risk_card_pending = 0
		KarmanyBeastDefeatFlow.clear_risk_consequence(result, KarmanyCombatResolver.CONSEQUENCE_RISK_DISCARD_CARD)
		_discard_lowest_card(player, "Riesgo 2")
	if result.risk_filter_pending > 0:
		result.risk_filter_pending = 0
		KarmanyBeastDefeatFlow.clear_risk_consequence(result, KarmanyCombatResolver.CONSEQUENCE_RISK_FILTER_RESONANCE)
		deck.draw_to_hand(player.resonance_hand, 1)
		_discard_lowest_card(player, "Riesgo 4")
	if result.risk_reward_pending:
		result.risk_reward_pending = false
		var award := KarmanyCombatConsequenceResolver.resolve_risk_win_legacy_point(player, result.combat_result, runtime.local_session.legacy_points, runtime.local_session.turn_manager.current_round, &"risk_6")
		_log("RIESGO | %s | 6 y victoria: +1 PL%s" % [String(player.player_id), "" if award != null and award.was_applied() else " (no aplicado)"])
	if result.k28_reward_pending:
		result.k28_reward_pending = false
		var resource := KarmanyBeastDefeatFlow.ai_scarcest_resource(player)
		player.gain_resource(resource, 1)
		_log("RIESGO | %s | K-28 +1 recurso %d" % [String(player.player_id), resource])


func _discard_lowest_card(player: KarmanyPlayerState, reason: String) -> void:
	var hand: Array[KarmanyResonanceData] = []
	for card in player.get_resonance_hand():
		if card != null:
			hand.append(card)
	if hand.is_empty():
		return
	_sort_resonances_low_power_first(hand)
	if KarmanyBeastDefeatFlow.discard_card(player, hand[0].resonance_id, runtime.coordinator.resonance_deck):
		_log("RIESGO | %s | %s: descarta %s" % [String(player.player_id), reason, String(hand[0].resonance_id)])


# Descartes «después del combate» que un efecto dejó pendientes (p. ej. R-02):
# se resuelven al momento, no al final del turno.
func _resolve_pending_hand_discard_ai(player: KarmanyPlayerState) -> void:
	var pending := player.resonance_hand.get_pending_discard_count()
	if pending <= 0:
		return
	var hand: Array[KarmanyResonanceData] = []
	for card in player.get_resonance_hand():
		if card != null:
			hand.append(card)
	_sort_resonances_low_power_first(hand)
	var ids: Array[StringName] = []
	for index in range(mini(pending, hand.size())):
		ids.append(hand[index].resonance_id)
	if ids.size() == pending and runtime.coordinator.resolve_pending_resonance_discard(player, ids):
		_log("COMBATE | %s | descarte posterior %s" % [String(player.player_id), str(ids)])


func _resolve_beast_defeat(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	var k02 := KarmanyBeastDefeatFlow.k02_options(player, result)
	if not k02.is_empty():
		var option := KarmanyBeastDefeatFlow.ai_k02(k02)
		KarmanyBeastDefeatFlow.apply_k02(result, option)
		_log("BEAST DEFEAT | %s | %s | K-02 %s" % [String(player.player_id), _beast_label(result), String(option)])
	KarmanyBeastDefeatFlow.clamp_loss_to_available(player, result)
	# K-18 Torkal (IA): descarta la Resonancia más débil si le quedan 3+ cartas.
	if KarmanyBeastDefeatFlow.k18_available(player, result) and player.get_resonance_count() >= 3:
		var weakest: Array[KarmanyResonanceData] = []
		for card in player.get_resonance_hand():
			weakest.append(card)
		_sort_resonances_low_power_first(weakest)
		if KarmanyBeastDefeatFlow.k18_replace_loss(player, result, weakest[0].resonance_id, runtime.coordinator.resonance_deck):
			_log("BEAST DEFEAT | %s | K-18 descarta %s en lugar de recursos" % [String(player.player_id), String(weakest[0].resonance_id)])
	if result.basic_resource_loss_pending > 0:
		var picks := KarmanyBeastDefeatFlow.ai_resources(player, result.basic_resource_loss_pending)
		if KarmanyCombatConsequenceResolver.resolve_beast_basic_resource_loss_choice(player, result, picks):
			_log("BEAST DEFEAT | %s | %s | recursos descartados=%s" % [String(player.player_id), _beast_label(result), str(picks)])
	if result.card_discard_pending > 0:
		_resolve_beast_defeat_card_ai(player, result)


func _resolve_beast_defeat_card_ai(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	var manager := runtime.local_session.turn_manager
	var scope := manager.get_instance_id()
	if KarmanyBeastDefeatFlow.k26_available(player, manager.current_round, scope):
		var payment := KarmanyBeastDefeatFlow.ai_k26_payment(player)
		if payment >= 0 and KarmanyBeastDefeatFlow.pay_k26(player, payment, manager.current_round, scope):
			result.card_discard_pending = 0
			_log("BEAST DEFEAT | %s | K-26 paga 1 recurso y evita el descarte" % String(player.player_id))
			return
	var hand: Array[KarmanyResonanceData] = []
	for card in player.get_resonance_hand():
		if card != null:
			hand.append(card)
	result.card_discard_pending = 0
	if hand.is_empty():
		return
	_sort_resonances_low_power_first(hand)
	if KarmanyBeastDefeatFlow.discard_card(player, hand[0].resonance_id, runtime.coordinator.resonance_deck):
		_log("BEAST DEFEAT | %s | descarta %s" % [String(player.player_id), String(hand[0].resonance_id)])


func _beast_label(result: KarmanyBeastCombatResult) -> String:
	if result == null or result.beast_state == null or result.beast_state.beast_data == null:
		return "Bestia"
	return String(result.beast_state.beast_data.beast_id)


func _finish_beast_defeat(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	if result.retreat_required:
		if not runtime.coordinator._apply_retreat(player.player_id):
			_log("WATCHDOG | no se pudo aplicar retroceso tras derrota contra Bestia.")
	elif result.retreat_prevented_by != &"":
		_log("BEAST DEFEAT | %s | sin retroceso (%s)" % [String(player.player_id), String(result.retreat_prevented_by)])


func _resolve_aeterna_post_result(
	player: KarmanyPlayerState,
	aeterna_result: KarmanyAeternaResult
) -> void:
	if player == null or aeterna_result == null or not aeterna_result.is_resolved():
		return
	if aeterna_result.is_victory() and aeterna_result.reward_choice_required:
		# Para controladores IA/Auto-P1 la opcion Alpha determinista es la
		# recompensa reglamentaria de Resonancias. No se inventa una tercera
		# recompensa ni se altera el premio de 8 PL ya otorgado por Aeterna.
		if runtime.coordinator.resolve_aeterna_resonance_reward(player, aeterna_result):
			_log("AETERNA REWARD | %s | roba 3 Resonancias y conserva 2" % String(player.player_id))
		else:
			_log("AETERNA REWARD PENDING | %s | no se pudo resolver la opcion de Resonancias" % String(player.player_id))
		return
	if aeterna_result.is_defeat() and aeterna_result.basic_resources_discard_pending > 0:
		var requested: int = aeterna_result.basic_resources_discard_pending
		var discarded: int = _discard_basic_resources_by_choice(player, requested)
		_log("AETERNA DEFEAT | %s | descarta %d/%d recursos basicos" % [
			String(player.player_id),
			discarded,
			requested
		])


func _discard_basic_resources_by_choice(
	player: KarmanyPlayerState,
	amount: int
) -> int:
	if player == null or amount <= 0:
		return 0
	var discarded: int = 0
	while discarded < amount:
		var selected_type: int = -1
		var selected_amount: int = 0
		for resource_type in [
			KarmanyEffectData.ResourceType.MN,
			KarmanyEffectData.ResourceType.MR,
			KarmanyEffectData.ResourceType.EK
		]:
			var available: int = player.get_resource(resource_type)
			if available > selected_amount:
				selected_amount = available
				selected_type = resource_type
		if selected_type < 0 or selected_amount <= 0:
			break
		if not player.spend_resource(selected_type, 1):
			break
		discarded += 1
	return discarded


func _resolve_entry_bonus_after_beast(player: KarmanyPlayerState, target_coord: Vector2i) -> void:
	var status: StringName = get_entry_bonus_status(player, target_coord)
	if status == &"eligible":
		var tile := runtime.get_public_tile_data(target_coord)
		if tile == null:
			return
		var used_value: Variant = _entry_bonus_coords_by_player.get(player.player_id, {})
		var used: Dictionary = used_value if used_value is Dictionary else {}
		used[target_coord] = true
		_entry_bonus_coords_by_player[player.player_id] = used
		_entry_bonus_count_by_player[player.player_id] = int(_entry_bonus_count_by_player.get(player.player_id, 0)) + 1
		for effect in tile.entry_effects:
			KarmanyEffectResolver.apply_effect(effect, player, runtime.coordinator.effect_context)
		_on_tile_entered(player, tile)
	elif status == &"text_only":
		var tile := runtime.get_public_tile_data(target_coord)
		if tile != null:
			_log("ENTRY AUTOMATION PENDING | %s | %s" % [String(player.player_id), String(tile.tile_id)])


func _execution_is_victory(execution: KarmanyAiExecutionResult, acting_player_id: StringName) -> bool:
	if execution == null:
		return false
	var raw: Variant = execution.raw_result
	if raw is KarmanyBeastCombatResult:
		return (raw as KarmanyBeastCombatResult).is_victory()
	if raw is KarmanyPvpCombatResult:
		return (raw as KarmanyPvpCombatResult).is_resolved() and (raw as KarmanyPvpCombatResult).winner_player_id == acting_player_id
	if raw is KarmanyAeternaResult:
		return (raw as KarmanyAeternaResult).is_victory()
	return false


func _candidate_resonance_id(candidate: KarmanyAiActionCandidate) -> StringName:
	if candidate == null:
		return &""
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP:
		return StringName(candidate.payload.get("attacker_resonance_id", ""))
	return StringName(candidate.payload.get("resonance_id", ""))


func _record_risk_victory_if_needed(
	player: KarmanyPlayerState,
	candidate: KarmanyAiActionCandidate,
	execution: KarmanyAiExecutionResult
) -> void:
	if player == null or candidate == null or execution == null:
		return
	if not _execution_is_victory(execution, player.player_id):
		return

	var risk_roll: int = 0
	var raw: Variant = execution.raw_result
	if raw is KarmanyBeastCombatResult:
		var beast_result := raw as KarmanyBeastCombatResult
		if beast_result.combat_result != null:
			risk_roll = beast_result.combat_result.risk_roll
	elif raw is KarmanyAeternaResult:
		risk_roll = int(candidate.payload.get("risk_roll", 0))
	else:
		return

	if risk_roll < 1 or risk_roll > 6:
		return
	runtime.objectives_missions.record_event(
		player,
		EVENT_COMBAT_WON_WITH_RISK,
		{"risk_roll": risk_roll},
		runtime.local_session.turn_manager.current_round
	)


func _record_level_entry(player: KarmanyPlayerState, coord_before: Vector2i) -> void:
	if player == null or player.current_coord == coord_before:
		return
	_last_coord_by_player[player.player_id] = player.current_coord
	var level: int = runtime.get_public_level(player.current_coord)
	var payload: Dictionary = {
		"coord_key": _coord_key(player.current_coord),
		"tile_level": level,
	}
	if level >= KarmanyTileData.TileLevel.N2:
		runtime.objectives_missions.record_event(
			player,
			KarmanyMatchCoordinator.EVENT_ENTERED_N2_OR_HIGHER,
			payload,
			runtime.local_session.turn_manager.current_round
		)
	if level == KarmanyTileData.TileLevel.N2:
		runtime.objectives_missions.record_event(player, EVENT_ENTERED_N2, {"coord_key": _coord_key(player.current_coord)})
	elif level == KarmanyTileData.TileLevel.N3:
		runtime.objectives_missions.record_event(player, EVENT_ENTERED_N3, {"coord_key": _coord_key(player.current_coord)})

class_name KarmanyFullMatchHumanBeastDefeatSession
extends KarmanyFullMatchHumanAeternaSession

# F48.2/F48.3 · Decisiones humanas alrededor del combate contra Bestia.
# Antes del combate: lanzar o no el Dado de Riesgo, si está autorizado.
# Después: secuencia obligatoria en el mismo orden que la IA:
#   derrota → K-02 → recursos → K-26 o carta;
#   Riesgo → cara 2 (carta) → cara 4 (roba 1, descarta 1) → cara 6 (PL o recursos) → K-28;
#   descarte posterior pendiente (p. ej. R-02) → retroceso si hubo derrota.
# Mientras haya una pendiente no se ofrecen acciones ni se termina el turno.
# Opciones con prefijo de etapa (tipo de router BEAST_DEFEAT):
#   risk:<roll|skip> · k02:<…> · res:<tipo> · k26:pay:<tipo> · k26:decline · card:<id>
#   rcard:<id> · rfilter:<id> · reward:pl · reward:res:<a>:<b> · k28:<tipo> · hand:<id>

enum Stage { NONE, RISK_DECISION, K02, RESOURCES, K26, CARD, RISK_CARD, RISK_FILTER, RISK_REWARD, K28, HAND, K18 }

var _beast_defeat_player_id: StringName = &""
var _beast_defeat_result: KarmanyBeastCombatResult = null
var _beast_defeat_stage: int = Stage.NONE
var _explicit_human_beast_in_progress: bool = false
var _risk_candidate: KarmanyAiActionCandidate = null
var _risk_player_id: StringName = &""
var _k24_candidate: KarmanyAiActionCandidate = null
var _k24_player_id: StringName = &""
# F48.4: acciones antes de combatir (EQ-05 / K-04) previas a elegir Resonancia.
enum PreStage { NONE, EQ05_KEEP, K04_OFFER, K04_DISCARD, K04_PICK }
var _pre_candidate: KarmanyAiActionCandidate = null
var _pre_player_id: StringName = &""
var _pre_stage: int = PreStage.NONE
var _pre_drawn: Array[StringName] = []
# F48.7: conversión opcional de K-27 tras la primera recolección de la ronda.
var _k27_player_id: StringName = &""
var _k27_types: Array[int] = []
# F48.12: elección de opción de loseta («Al explorar» / «Entrada»).
var _tile_choice: Dictionary = {}


func build_human_action_choice_request() -> KarmanyChoiceRequest:
	if _has_pending_human_beast_defeat():
		return null
	return super.build_human_action_choice_request()


func build_human_resonance_discard_request() -> KarmanyResonanceDiscardChoiceRequest:
	if _has_pending_human_beast_defeat():
		return null
	return super.build_human_resonance_discard_request()


func finish_human_turn_if_ready() -> bool:
	if _has_pending_human_beast_defeat():
		return false
	return super.finish_human_turn_if_ready()


func _finish_explicit_human_turn_or_request_discard(player: KarmanyPlayerState) -> bool:
	if _has_pending_human_beast_defeat():
		return true
	return super._finish_explicit_human_turn_or_request_discard(player)


func _complete_explicit_human_action(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> bool:
	# F48.9: K-24 se decide antes que el Dado de Riesgo, ya elegida la Resonancia.
	if candidate != null and candidate.action_type in [KarmanyAiActionCandidate.ActionType.FIGHT_BEAST, KarmanyAiActionCandidate.ActionType.PVP, KarmanyAiActionCandidate.ActionType.AETERNA] and not candidate.payload.has("k24_repeat"):
		if KarmanyBeastDefeatFlow.k24_available(player, StringName(candidate.payload.get(KarmanyBeastDefeatFlow.resonance_key_for(candidate), "")), runtime.local_session.turn_manager.get_instance_id()):
			_k24_candidate = candidate
			_k24_player_id = player.player_id
			return true
	if candidate != null and candidate.action_type == KarmanyAiActionCandidate.ActionType.AETERNA:
		# F48.6: dado autorizado por el Karmany o la Resonancia, antes de Aeterna.
		if not bool(candidate.payload.get("risk_decided", false)) and int(candidate.payload.get("risk_roll", 0)) == 0 and KarmanyBeastDefeatFlow.risk_available_pvp(player, StringName(candidate.payload.get("resonance_id", ""))):
			_risk_candidate = candidate
			_risk_player_id = player.player_id
			return true
		_explicit_human_beast_in_progress = true
		var aeterna_success: bool = super._complete_explicit_human_action(player, candidate)
		_explicit_human_beast_in_progress = false
		return aeterna_success
	if candidate != null and candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP:
		# F48.5: el atacante humano decide el Dado de Riesgo antes del PvP.
		if not bool(candidate.payload.get("risk_decided", false)) and int(candidate.payload.get("attacker_risk_roll", 0)) == 0 and _risk_allowed(player, StringName(candidate.payload.get("attacker_resonance_id", "")), true):
			_risk_candidate = candidate
			_risk_player_id = player.player_id
			return true
		_explicit_human_beast_in_progress = true
		var pvp_success: bool = super._complete_explicit_human_action(player, candidate)
		_explicit_human_beast_in_progress = false
		return pvp_success
	if candidate == null or candidate.action_type != KarmanyAiActionCandidate.ActionType.FIGHT_BEAST:
		return super._complete_explicit_human_action(player, candidate)
	# Riesgo autorizado y aún sin decidir: se pregunta antes de combatir.
	var context: Variant = candidate.payload.get("combat_context", null)
	if not bool(candidate.payload.get("risk_decided", false)) and context is KarmanyBeastCombatContext and (context as KarmanyBeastCombatContext).risk_roll == 0 and _risk_allowed(player, StringName(candidate.payload.get("resonance_id", ""))):
		_risk_candidate = candidate
		_risk_player_id = player.player_id
		return true
	_explicit_human_beast_in_progress = true
	var success: bool = super._complete_explicit_human_action(player, candidate)
	_explicit_human_beast_in_progress = false
	return success


# F48.4: antes de abrir la elección de Resonancia de un combate contra Bestia,
# EQ-05 (roba 2 y conserva 1, obligatorio una vez por ronda) y K-04 (opcional:
# descarta 1, roba 2 y juega 1 de las robadas en este combate).
func _begin_human_combat_decision(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> bool:
	# K-19 Velkar: en PvP el rival declara su Resonancia antes; la ves al elegir la tuya.
	if candidate != null and candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP and KarmanyBeastDefeatFlow.active_karmany_id(player) == &"K-19" and not bool(candidate.payload.get("k19_shown", false)):
		candidate.payload["k19_shown"] = true
		var defender_card := StringName(candidate.payload.get("defender_resonance_id", ""))
		var declared: KarmanyResonanceData = runtime.coordinator._resonance_data_by_id(defender_card) if defender_card != &"" else null
		candidate.debug_label += " · El rival declara: %s" % ("%s (+%d)" % [declared.display_name, declared.printed_power] if declared != null else "ninguna Resonancia")
	if candidate == null or not (candidate.action_type in [KarmanyAiActionCandidate.ActionType.FIGHT_BEAST, KarmanyAiActionCandidate.ActionType.PVP, KarmanyAiActionCandidate.ActionType.AETERNA]) or bool(candidate.payload.get("pre_combat_done", false)):
		return super._begin_human_combat_decision(player, candidate)
	_pre_candidate = candidate
	_pre_player_id = player.player_id
	_pre_stage = PreStage.NONE
	return _advance_pre_combat(player)


func _advance_pre_combat(player: KarmanyPlayerState) -> bool:
	var manager := runtime.local_session.turn_manager
	var deck := runtime.coordinator.resonance_deck
	if _pre_stage == PreStage.NONE and KarmanyBeastDefeatFlow.eq05_available(player, manager.current_round, manager.get_instance_id()):
		KarmanyBeastDefeatFlow.mark_eq05(player, manager.current_round, manager.get_instance_id())
		_pre_drawn = KarmanyBeastDefeatFlow.draw_tracked(player, deck, 2)
		if _pre_drawn.size() == 2:
			_pre_stage = PreStage.EQ05_KEEP
			return true
	if _pre_stage in [PreStage.NONE, PreStage.EQ05_KEEP] and KarmanyBeastDefeatFlow.active_karmany_id(player) == KarmanyBeastDefeatFlow.K04_ID and not player.get_resonance_hand().is_empty():
		_pre_stage = PreStage.K04_OFFER
		return true
	return _finish_pre_combat(player, &"")


func _finish_pre_combat(player: KarmanyPlayerState, chosen_resonance: StringName) -> bool:
	var candidate := _pre_candidate
	_pre_candidate = null
	_pre_player_id = &""
	_pre_stage = PreStage.NONE
	_pre_drawn.clear()
	candidate.payload["pre_combat_done"] = true
	if chosen_resonance != &"":
		# K-04: la elegida es la Resonancia de este combate. Se sigue el flujo
		# normal (Instinto primero) y la elección de Resonancia solo la ofrece a ella.
		candidate.payload["k04_resonance_id"] = chosen_resonance
	return _begin_human_combat_decision(player, candidate)


func _get_selectable_human_combat_resonances(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> Array[KarmanyResonanceData]:
	var forced := StringName(candidate.payload.get("k04_resonance_id", "")) if candidate != null else &""
	if forced == &"":
		var selectable := super._get_selectable_human_combat_resonances(player, candidate)
		if candidate == null or candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP:
			return selectable
		var pve_only: Array[KarmanyResonanceData] = []
		for card in selectable:
			if card != null and not card.tags.has("pvp_only"):
				pve_only.append(card)
		return pve_only
	var result: Array[KarmanyResonanceData] = []
	var card := player.resonance_hand.get_card_by_id(forced)
	if card != null:
		result.append(card)
	return result


func _pre_combat_choice(player: KarmanyPlayerState) -> Dictionary:
	match _pre_stage:
		PreStage.EQ05_KEEP:
			return _choice("Núcleo Lumínico: robaste 2 Resonancias; elige la que conservas", 1, _ids_options(player, _pre_drawn, "eq05"))
		PreStage.K04_OFFER:
			return _choice("Lumirra: ¿descartas 1 Resonancia para robar 2 y elegir 1 para este combate?", 1, [
				{"option_id": &"k04:use", "label": "Usar Lumirra", "detail": "Descartas 1, robas 2, juegas 1 en este combate y descartas la otra."},
				{"option_id": &"k04:skip", "label": "No usar", "detail": ""},
			])
		PreStage.K04_DISCARD:
			return _choice("Lumirra: elige la Resonancia que descartas", 1, _card_options(player, "k04d"))
		PreStage.K04_PICK:
			return _choice("Lumirra: elige la Resonancia para este combate (la otra se descarta)", 1, _ids_options(player, _pre_drawn, "k04p"))
	return {}


func _resolve_pre_combat(player: KarmanyPlayerState, option_ids: Array[StringName]) -> bool:
	if option_ids.size() != 1:
		return false
	var value := String(option_ids[0])
	var deck := runtime.coordinator.resonance_deck
	match _pre_stage:
		PreStage.EQ05_KEEP:
			if not value.begins_with("eq05:") or not _pre_drawn.has(StringName(value.substr(5))):
				return false
			for resonance_id in _pre_drawn:
				if resonance_id != StringName(value.substr(5)):
					KarmanyBeastDefeatFlow.discard_card(player, resonance_id, deck)
			_log("FILTRO HUMANO | %s | EQ-05 conserva %s" % [String(player.player_id), value.substr(5)])
			_pre_drawn.clear()
			return _advance_pre_combat(player)
		PreStage.K04_OFFER:
			if value == "k04:skip":
				return _finish_pre_combat(player, &"")
			if value != "k04:use":
				return false
			_pre_stage = PreStage.K04_DISCARD
			return true
		PreStage.K04_DISCARD:
			if not value.begins_with("k04d:") or not KarmanyBeastDefeatFlow.discard_card(player, StringName(value.substr(5)), deck):
				return false
			_pre_drawn = KarmanyBeastDefeatFlow.draw_tracked(player, deck, 2)
			if _pre_drawn.is_empty():
				return _finish_pre_combat(player, &"")
			_pre_stage = PreStage.K04_PICK
			return true
		PreStage.K04_PICK:
			var pick := StringName(value.substr(5))
			if not value.begins_with("k04p:") or not _pre_drawn.has(pick):
				return false
			for resonance_id in _pre_drawn:
				if resonance_id != pick:
					KarmanyBeastDefeatFlow.discard_card(player, resonance_id, deck)
			_log("FILTRO HUMANO | %s | K-04 juega %s" % [String(player.player_id), String(pick)])
			var card := player.resonance_hand.get_card_by_id(pick)
			return _finish_pre_combat(player, pick if card != null and card.can_use_in(KarmanyResonanceUseContext.WINDOW_COMBAT) else &"")
	return false


func _ids_options(player: KarmanyPlayerState, ids: Array[StringName], prefix: String) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	for resonance_id in ids:
		var card := player.resonance_hand.get_card_by_id(resonance_id)
		if card != null:
			options.append({"option_id": StringName("%s:%s" % [prefix, String(resonance_id)]), "label": card.display_name, "detail": card.rules_text, "resonance_id": String(resonance_id)})
	return options


func _resolve_k27(player: KarmanyPlayerState, obtained: Array[int]) -> void:
	if not _explicit_human_beast_in_progress and not runtime.ai_match_controller.is_human_player(player.player_id):
		super._resolve_k27(player, obtained)
		return
	if not runtime.ai_match_controller.is_human_player(player.player_id):
		super._resolve_k27(player, obtained)
		return
	_k27_player_id = player.player_id
	_k27_types = obtained.duplicate()


func _resolve_k27_choice(option: String, count: int) -> bool:
	var player := runtime.local_session.turn_manager.get_active_player()
	if count != 1 or player == null or player.player_id != _k27_player_id:
		return false
	if option != "k27:skip":
		var from_type := int(option.get_slice(":", 1))
		var to_type := int(option.get_slice(":", 2))
		if not option.begins_with("k27:") or not _k27_types.has(from_type) or not KarmanyBeastDefeatFlow.BASIC_TYPES.has(to_type) or to_type == from_type:
			return false
		if not player.spend_resource(from_type, 1):
			return false
		player.gain_resource(to_type, 1)
		_log("RECOLECCIÓN HUMANA | %s | K-27 convierte 1 %d → %d" % [String(player.player_id), from_type, to_type])
	_k27_player_id = &""
	_k27_types.clear()
	var manager := runtime.local_session.turn_manager
	if manager.get_active_player() == player and manager.actions_remaining == 0:
		return _finish_explicit_human_turn_or_request_discard(player)
	return true


# F48.12: el humano elige la opción de loseta si hay más de una; si solo hay
# una, se aplica directamente. Los descartes resultantes se piden al momento.
func _on_tile_explored(player: KarmanyPlayerState) -> void:
	if not _tile_interactive(player):
		super._on_tile_explored(player)
		return
	var tile := runtime.board_state.get_tile_data(player.current_coord)
	if tile == null or not tile.on_explore_effects.is_empty():
		return
	_offer_tile_options(player, String(tile.tile_id), "explore")


func _on_tile_entered(player: KarmanyPlayerState, tile: KarmanyTileData) -> void:
	if not _tile_interactive(player):
		super._on_tile_entered(player, tile)
		return
	if tile == null or not tile.entry_effects.is_empty():
		return
	_offer_tile_options(player, String(tile.tile_id), "entry")


func _tile_interactive(player: KarmanyPlayerState) -> bool:
	return _explicit_human_action_depth > 0 and runtime.ai_match_controller.is_human_player(player.player_id)


func _offer_tile_options(player: KarmanyPlayerState, tile_id: String, clause: String) -> void:
	var options := _legal_tile_options(player, tile_id, clause)
	if options.is_empty():
		return
	if options.size() == 1:
		_apply_tile_option(player, tile_id, clause, options[0])
		return
	_tile_choice = {"player_id": player.player_id, "tile_id": tile_id, "clause": clause, "options": options}


func _auto_resolve_human_stages(player: KarmanyPlayerState) -> void:
	for _step in range(12):
		if _tile_choice.is_empty() and _beast_defeat_result == null:
			if _stage_queue.is_empty():
				return
			_drain_stage_queue()
			if _tile_choice.is_empty() and _beast_defeat_result == null:
				continue
		var choice := get_pending_human_beast_defeat_choice()
		var options: Array = choice.get("options", [])
		if options.is_empty():
			return
		var ids: Array[StringName] = []
		for index in range(mini(int(choice.get("required_count", 1)), options.size())):
			ids.append(StringName(options[index].option_id))
		if not resolve_human_beast_defeat_choice(ids):
			return


func _tile_combat_pending() -> bool:
	return get_pending_human_combat_resonance_request() != null or _has_pending_human_beast_defeat()


func _after_tile_peek(player: KarmanyPlayerState, coord: Vector2i, tile: KarmanyTileData) -> void:
	if not _tile_interactive(player):
		return
	_tile_choice = {"player_id": player.player_id, "info": "Has visto en %s: %s (%s)" % [str(coord), tile.display_name, String(tile.tile_id)]}


func _resolve_tile_special(player: KarmanyPlayerState, option: Dictionary, choices: Array[Dictionary]) -> void:
	if not _tile_interactive(player):
		super._resolve_tile_special(player, option, choices)
		return
	_tile_choice = {"player_id": player.player_id, "option": option, "choices": choices}


# El humano elige la Resonancia y demás ventanas del combate como en
# «Combatir Bestia»; la acción concedida es la que paga ese combate.
func _run_tile_reveal_combat(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	if not _tile_interactive(player):
		super._run_tile_reveal_combat(player, candidate)
		return
	var manager := runtime.local_session.turn_manager
	var before := manager.actions_remaining
	if not _begin_human_combat_decision(player, candidate) and manager.actions_remaining == before:
		manager.spend_action(1)


func _resolve_post_action_discards(player: KarmanyPlayerState) -> void:
	if not _tile_interactive(player):
		super._resolve_post_action_discards(player)
		return
	if player.resonance_hand.get_pending_discard_count() <= 0 or _beast_defeat_result != null:
		return
	var holder := KarmanyBeastCombatResult.new()
	holder.status = KarmanyBeastCombatResult.Status.RESOLVED
	holder.combat_result = KarmanyCombatResult.new()
	holder.combat_result.status = KarmanyCombatResult.Status.RESOLVED
	holder.from_pvp = true
	_beast_defeat_player_id = player.player_id
	_beast_defeat_result = holder
	_beast_defeat_stage = Stage.NONE
	_advance_beast_defeat(player)


# La decisión humana ya se tomó (o no aplica): no se lanza automáticamente.
func _prepare_beast_risk(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	if _explicit_human_beast_in_progress:
		return
	super._prepare_beast_risk(player, candidate)


# F48.5: en un PvP humano el atacante ya decidió filtros y dado; el defensor
# sigue en automático (lo hace la clase base).
func _prepare_pvp_attacker(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	if _explicit_human_beast_in_progress:
		return
	super._prepare_pvp_attacker(player, candidate)


func _prepare_aeterna_choices(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	if _explicit_human_beast_in_progress:
		return
	super._prepare_aeterna_choices(player, candidate)


func _resolve_pvp_side(side: KarmanyPlayerState, side_result: KarmanyBeastCombatResult, is_attacker: bool) -> void:
	if not (_explicit_human_beast_in_progress and is_attacker):
		super._resolve_pvp_side(side, side_result, is_attacker)
		return
	_resolve_beast_after_combat(side, side_result)


# En la acción humana los filtros previos ya se decidieron explícitamente.
func _prepare_beast_filters(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	if _explicit_human_beast_in_progress:
		return
	super._prepare_beast_filters(player, candidate)


func _resolve_beast_after_combat(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	if not _explicit_human_beast_in_progress:
		super._resolve_beast_after_combat(player, result)
		return
	KarmanyBeastDefeatFlow.prepare_risk_consequences(player, result)
	_apply_k11_bonus(player, result)
	_beast_defeat_player_id = player.player_id
	_beast_defeat_result = result
	_beast_defeat_stage = Stage.NONE
	if result.is_defeat():
		var k02 := KarmanyBeastDefeatFlow.k02_options(player, result)
		if k02.size() == 1:
			KarmanyBeastDefeatFlow.apply_k02(result, k02[0])
		elif k02.size() > 1:
			_beast_defeat_stage = Stage.K02
			return
	_advance_beast_defeat(player)


# Compatibilidad F48.2 (tests): la derrota entra por la misma secuencia.
func _resolve_beast_defeat(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	if _explicit_human_beast_in_progress and _beast_defeat_result == null:
		_resolve_beast_after_combat(player, result)
		return
	super._resolve_beast_defeat(player, result)


# Presentación para el router (formato de get_pending_choice). Vacío si no hay.
func get_pending_human_beast_defeat_choice() -> Dictionary:
	if not _tile_choice.is_empty():
		var tile_player := runtime.local_session.turn_manager.get_active_player()
		if tile_player == null or tile_player.player_id != StringName(_tile_choice.player_id):
			return {}
		var tile_options: Array[Dictionary] = []
		var index := 0
		if _tile_choice.has("info"):
			return _choice(String(_tile_choice.info), 1, [{"option_id": &"tinfo:ok", "label": "Entendido", "detail": String(_tile_choice.info)}])
		if _tile_choice.has("choices"):
			for row in _tile_choice.choices:
				tile_options.append({"option_id": StringName("tsub:%d" % index), "label": String(row.get("label", "")), "detail": String(_tile_choice.option.get("label", ""))})
				index += 1
			return _choice(String(_tile_choice.option.get("label", "Loseta")), 1, tile_options)
		for option in _tile_choice.options:
			tile_options.append({"option_id": StringName("tile:%d" % index), "label": String(option.get("label", "")), "detail": "Loseta %s" % String(_tile_choice.tile_id)})
			index += 1
		return _choice("%s: elige una opción" % ("Al explorar" if _tile_choice.clause == "explore" else "Entrada"), 1, tile_options)
	if _k24_candidate != null:
		return _choice("Aeterna Draconis (una vez por partida): ¿repites la Resonancia de este combate?", 1, [
			{"option_id": &"k24:repeat", "label": "Repetir la Resonancia", "detail": "Su Poder cuenta dos veces en este combate."},
			{"option_id": &"k24:skip", "label": "Guardarlo para otro combate", "detail": ""},
		])
	if _k27_player_id != &"":
		var k27_player := runtime.local_session.turn_manager.get_active_player()
		if k27_player == null or k27_player.player_id != _k27_player_id:
			return {}
		var k27_options: Array[Dictionary] = [{"option_id": &"k27:skip", "label": "No convertir", "detail": ""}]
		for from_type in _k27_types:
			for to_type in KarmanyBeastDefeatFlow.BASIC_TYPES:
				if to_type != from_type:
					k27_options.append({"option_id": StringName("k27:%d:%d" % [from_type, to_type]), "label": "Gemmir: convertir 1 %s en 1 %s" % [_basic_label(from_type), _basic_label(to_type)], "detail": "Primera recolección de la ronda."})
		return _choice("Gemmir: ¿conviertes 1 recurso recolectado en otro básico?", 1, k27_options)
	if _pre_candidate != null:
		var pre_player := runtime.local_session.turn_manager.get_active_player()
		return _pre_combat_choice(pre_player) if pre_player != null and pre_player.player_id == _pre_player_id else {}
	if _risk_candidate != null:
		return _choice("Dado de Riesgo 2.0 disponible: ¿lo lanzas en este combate?", 1, [
			{"option_id": &"risk:roll", "label": "Lanzar el Dado de Riesgo", "detail": "1: −3 Poder · 2: descarta 1 carta · 3: sin efecto · 4: roba 1 y descarta 1 · 5: +7 · 6: +10 y premio si ganas."},
			{"option_id": &"risk:skip", "label": "Combatir sin el Dado de Riesgo", "detail": ""},
		])
	var player := _beast_defeat_player()
	if player == null:
		return {}
	var options: Array[Dictionary] = []
	match _beast_defeat_stage:
		Stage.K02:
			options.append({"option_id": &"k02:avoid_retreat", "label": "Aquaris: evitar el retroceso", "detail": "No retrocedes tras la derrota."})
			options.append({"option_id": &"k02:reduce_loss", "label": "Aquaris: reducir en 2 la pérdida", "detail": "Pierdes 2 recursos básicos menos."})
			return _choice("Derrota contra Bestia: elige el efecto de Aquaris", 1, options)
		Stage.RESOURCES:
			for resource_type in KarmanyBeastDefeatFlow.BASIC_TYPES:
				var amount := player.get_resource(resource_type)
				if amount > 0:
					options.append({"option_id": StringName("res:%d" % resource_type), "label": "%s disponible: %d" % [_basic_label(resource_type), amount], "detail": "Puedes elegir este recurso más de una vez si tienes suficientes unidades.", "available_count": amount})
			var choice := _choice("Derrota contra Bestia: elige %d recursos básicos para descartar" % _beast_defeat_result.basic_resource_loss_pending, _beast_defeat_result.basic_resource_loss_pending, options)
			choice["allow_repeated_options"] = true
			return choice
		Stage.K18:
			var k18_options: Array[Dictionary] = []
			for card in player.get_resonance_hand():
				k18_options.append({"option_id": StringName("k18:%s" % String(card.resonance_id)), "label": "Torkal: descartar %s en lugar de perder recursos" % card.display_name, "detail": card.rules_text})
			k18_options.append({"option_id": &"k18:resources", "label": "Perder los recursos básicos", "detail": ""})
			return _choice("Derrota contra Bestia: Torkal puede descartar 1 Resonancia en lugar de perder recursos", 1, k18_options)
		Stage.K26:
			for resource_type in KarmanyBeastDefeatFlow.BASIC_TYPES:
				if player.get_resource(resource_type) > 0:
					options.append({"option_id": StringName("k26:pay:%d" % resource_type), "label": "Umbrio: pagar 1 %s y no descartar carta" % _basic_label(resource_type), "detail": "Una vez por ronda."})
			options.append({"option_id": &"k26:decline", "label": "Descartar una carta de la mano", "detail": "Después eliges la carta."})
			return _choice("Derrota contra Bestia: debes descartar 1 carta de la mano", 1, options)
		Stage.CARD:
			return _choice("Derrota contra Bestia: elige 1 carta de la mano para descartar", 1, _card_options(player, "card"))
		Stage.RISK_CARD:
			return _choice("Dado de Riesgo 2: elige 1 carta de la mano para descartar", 1, _card_options(player, "rcard"))
		Stage.RISK_FILTER:
			return _choice("Dado de Riesgo 4: robaste 1 Resonancia; elige 1 para descartar", 1, _card_options(player, "rfilter"))
		Stage.RISK_REWARD:
			options.append({"option_id": &"reward:pl", "label": "+1 PL", "detail": "Recompensa del Dado de Riesgo 6 con victoria."})
			for pair in KarmanyBeastDefeatFlow.resource_pairs():
				options.append({"option_id": StringName("reward:res:%d:%d" % [pair[0], pair[1]]), "label": "+1 %s y +1 %s" % [_basic_label(pair[0]), _basic_label(pair[1])], "detail": "2 recursos básicos."})
			return _choice("Dado de Riesgo 6 y victoria: elige tu recompensa", 1, options)
		Stage.K28:
			for resource_type in KarmanyBeastDefeatFlow.BASIC_TYPES:
				options.append({"option_id": StringName("k28:%d" % resource_type), "label": "Vulkai: +1 %s" % _basic_label(resource_type), "detail": "Victoria con Riesgo 5 o 6."})
			return _choice("Vulkai: elige 1 recurso básico", 1, options)
		Stage.HAND:
			var pending := player.resonance_hand.get_pending_discard_count()
			return _choice("Después del combate: elige %d carta(s) para descartar" % pending, pending, _card_options(player, "hand"))
	return {}


func resolve_human_beast_defeat_choice(option_ids: Array[StringName]) -> bool:
	if option_ids.is_empty():
		return false
	var handled := false
	if not _tile_choice.is_empty():
		_explicit_human_action_depth += 1
		handled = _resolve_tile_choice(option_ids)
		_explicit_human_action_depth -= 1
	else:
		handled = _resolve_beast_defeat_choice_rest(option_ids)
	# Una elección rechazada no cambia nada (M1.5): la cola solo avanza si se aceptó.
	if handled and not _stage_queue.is_empty():
		_drain_stage_queue()
	return handled


# F48.18: abre la siguiente opción en cola cuando no queda ninguna etapa abierta
# y, si el turno ya no tiene acciones, lo cierra como harían los handlers.
func _drain_stage_queue() -> void:
	var drained := false
	while not _stage_queue.is_empty() and not _human_stage_open():
		var next: Dictionary = _stage_queue.pop_front()
		var queued_player := runtime.local_session.get_player_by_id(StringName(next.player_id))
		if queued_player == null:
			continue
		drained = true
		_explicit_human_action_depth += 1
		_apply_tile_option(queued_player, String(next.source), String(next.clause), next.option)
		_explicit_human_action_depth -= 1
	if drained and not _has_pending_human_beast_defeat() and get_pending_human_combat_resonance_request() == null:
		var manager := runtime.local_session.turn_manager
		var active := manager.get_active_player()
		if active != null and manager.actions_remaining == 0 and runtime.ai_match_controller.is_human_player(active.player_id):
			_finish_explicit_human_turn_or_request_discard(active)


func _open_queued_stages_if_idle() -> void:
	if not _stage_queue.is_empty() and not _human_stage_open():
		_drain_stage_queue()


func _human_stage_open() -> bool:
	return not _tile_choice.is_empty() or _beast_defeat_result != null or get_pending_human_combat_resonance_request() != null or _risk_candidate != null or _pre_candidate != null or _k24_candidate != null or _k27_player_id != &""


func _resolve_tile_choice(option_ids: Array[StringName]) -> bool:
	if true:
		var tile_player := runtime.local_session.turn_manager.get_active_player()
		var tile_value := String(option_ids[0])
		if option_ids.size() != 1 or tile_player == null or tile_player.player_id != StringName(_tile_choice.player_id):
			return false
		if _tile_choice.has("info"):
			if tile_value != "tinfo:ok":
				return false
			_tile_choice = {}
			var info_manager := runtime.local_session.turn_manager
			if not _has_pending_human_beast_defeat() and info_manager.get_active_player() == tile_player and info_manager.actions_remaining == 0:
				return _finish_explicit_human_turn_or_request_discard(tile_player)
			return true
		if _tile_choice.has("choices"):
			if not tile_value.begins_with("tsub:"):
				return false
			var sub_index := int(tile_value.substr(5))
			if sub_index < 0 or sub_index >= (_tile_choice.choices as Array).size():
				return false
			var special: Dictionary = _tile_choice.option
			var picked: Dictionary = _tile_choice.choices[sub_index]
			_tile_choice = {}
			if not _apply_tile_special_choice(tile_player, special, picked):
				return false
			_resolve_post_action_discards(tile_player)
			var sub_manager := runtime.local_session.turn_manager
			if not _has_pending_human_beast_defeat() and sub_manager.get_active_player() == tile_player and sub_manager.actions_remaining == 0:
				return _finish_explicit_human_turn_or_request_discard(tile_player)
			return true
		if not tile_value.begins_with("tile:"):
			return false
		var tile_index := int(tile_value.substr(5))
		if tile_index < 0 or tile_index >= (_tile_choice.options as Array).size():
			return false
		var chosen: Dictionary = _tile_choice.options[tile_index]
		var tile_id := String(_tile_choice.tile_id)
		var clause := String(_tile_choice.clause)
		_tile_choice = {}
		if not _apply_tile_option(tile_player, tile_id, clause, chosen):
			return false
		var tile_manager := runtime.local_session.turn_manager
		if not _has_pending_human_beast_defeat() and get_pending_human_combat_resonance_request() == null and tile_manager.get_active_player() == tile_player and tile_manager.actions_remaining == 0:
			return _finish_explicit_human_turn_or_request_discard(tile_player)
		return true
	return false


func _resolve_beast_defeat_choice_rest(option_ids: Array[StringName]) -> bool:
	if _k24_candidate != null:
		var k24_player := runtime.local_session.turn_manager.get_active_player()
		var k24_option := String(option_ids[0])
		if option_ids.size() != 1 or k24_player == null or k24_player.player_id != _k24_player_id or not (k24_option in ["k24:repeat", "k24:skip"]):
			return false
		var k24_candidate := _k24_candidate
		_k24_candidate = null
		_k24_player_id = &""
		k24_candidate.payload["k24_repeat"] = k24_option == "k24:repeat"
		return _complete_explicit_human_action(k24_player, k24_candidate)
	if _k27_player_id != &"":
		return _resolve_k27_choice(String(option_ids[0]), option_ids.size())
	if _pre_candidate != null:
		var pre_player := runtime.local_session.turn_manager.get_active_player()
		if pre_player == null or pre_player.player_id != _pre_player_id:
			return false
		return _resolve_pre_combat(pre_player, option_ids)
	if _risk_candidate != null:
		return _resolve_risk_decision(String(option_ids[0]), option_ids.size())
	var player := _beast_defeat_player()
	if player == null:
		return false
	var manager := runtime.local_session.turn_manager
	var deck := runtime.coordinator.resonance_deck
	var first := String(option_ids[0])
	match _beast_defeat_stage:
		Stage.K02:
			if option_ids.size() != 1 or not first.begins_with("k02:"):
				return false
			if not KarmanyBeastDefeatFlow.apply_k02(_beast_defeat_result, StringName(first.substr(4))):
				return false
			_log("BEAST DEFEAT HUMAN | %s | K-02 %s" % [String(player.player_id), first.substr(4)])
		Stage.RESOURCES:
			var picks: Array[int] = []
			for option_id in option_ids:
				var value := String(option_id)
				if not value.begins_with("res:"):
					return false
				picks.append(int(value.substr(4)))
			if not KarmanyCombatConsequenceResolver.resolve_beast_basic_resource_loss_choice(player, _beast_defeat_result, picks):
				return false
			_log("BEAST DEFEAT HUMAN | %s | recursos descartados=%s" % [String(player.player_id), str(picks)])
		Stage.K18:
			if option_ids.size() != 1 or not first.begins_with("k18:"):
				return false
			if first == "k18:resources":
				_beast_defeat_stage = Stage.RESOURCES
				return true
			if not KarmanyBeastDefeatFlow.k18_replace_loss(player, _beast_defeat_result, StringName(first.substr(4)), runtime.coordinator.resonance_deck):
				return false
			_log("BEAST DEFEAT HUMAN | %s | K-18 descarta %s en lugar de recursos" % [String(player.player_id), first.substr(4)])
		Stage.K26:
			if option_ids.size() != 1:
				return false
			if first == "k26:decline":
				_beast_defeat_stage = Stage.CARD
				return true
			if not first.begins_with("k26:pay:") or not KarmanyBeastDefeatFlow.pay_k26(player, int(first.substr(8)), manager.current_round, manager.get_instance_id()):
				return false
			_beast_defeat_result.card_discard_pending = 0
			_log("BEAST DEFEAT HUMAN | %s | K-26 evita el descarte" % String(player.player_id))
		Stage.CARD:
			if not _discard_chosen(player, option_ids, "card:"):
				return false
			_beast_defeat_result.card_discard_pending = 0
		Stage.RISK_CARD:
			if not _discard_chosen(player, option_ids, "rcard:"):
				return false
			_beast_defeat_result.risk_card_pending = 0
			KarmanyBeastDefeatFlow.clear_risk_consequence(_beast_defeat_result, KarmanyCombatResolver.CONSEQUENCE_RISK_DISCARD_CARD)
		Stage.RISK_FILTER:
			if not _discard_chosen(player, option_ids, "rfilter:"):
				return false
			_beast_defeat_result.risk_filter_pending = 0
			KarmanyBeastDefeatFlow.clear_risk_consequence(_beast_defeat_result, KarmanyCombatResolver.CONSEQUENCE_RISK_FILTER_RESONANCE)
		Stage.RISK_REWARD:
			if option_ids.size() != 1:
				return false
			var ok := false
			if first == "reward:pl":
				var award := KarmanyCombatConsequenceResolver.resolve_risk_win_legacy_point(player, _beast_defeat_result.combat_result, runtime.local_session.legacy_points, manager.current_round, &"risk_6")
				ok = award != null and award.was_applied()
			elif first.begins_with("reward:res:"):
				ok = KarmanyCombatConsequenceResolver.resolve_risk_win_basic_resources(player, _beast_defeat_result.combat_result, int(first.get_slice(":", 2)), int(first.get_slice(":", 3)))
			if not ok:
				return false
			_beast_defeat_result.risk_reward_pending = false
			_log("RIESGO HUMANO | %s | recompensa %s" % [String(player.player_id), first])
		Stage.K28:
			if option_ids.size() != 1 or not first.begins_with("k28:") or not KarmanyBeastDefeatFlow.BASIC_TYPES.has(int(first.substr(4))):
				return false
			player.gain_resource(int(first.substr(4)), 1)
			_beast_defeat_result.k28_reward_pending = false
		Stage.HAND:
			var ids: Array[StringName] = []
			for option_id in option_ids:
				var value := String(option_id)
				if not value.begins_with("hand:"):
					return false
				ids.append(StringName(value.substr(5)))
			if not runtime.coordinator.resolve_pending_resonance_discard(player, ids):
				return false
		_:
			return false
	return _advance_beast_defeat(player)


func _resolve_risk_decision(option: String, count: int) -> bool:
	var candidate := _risk_candidate
	var player := runtime.local_session.turn_manager.get_active_player()
	if count != 1 or player == null or player.player_id != _risk_player_id or not (option in ["risk:roll", "risk:skip"]):
		return false
	_risk_candidate = null
	_risk_player_id = &""
	candidate.payload["risk_decided"] = true
	if option == "risk:roll":
		if candidate.action_type == KarmanyAiActionCandidate.ActionType.AETERNA:
			candidate.payload["risk_roll"] = _action_rng.randi_range(1, 6)
			_log("RIESGO | %s | Dado de Riesgo = %d (Aeterna)" % [String(player.player_id), int(candidate.payload["risk_roll"])])
		elif candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP:
			candidate.payload["attacker_risk_roll"] = _oryn_adjust_roll(player, StringName(candidate.payload.get("attacker_resonance_id", "")), _action_rng.randi_range(1, 6), true)
			_log("RIESGO | %s | Dado de Riesgo = %d (atacante PvP)" % [String(player.player_id), int(candidate.payload["attacker_risk_roll"])])
		else:
			_roll_beast_risk(player, candidate.payload["combat_context"] as KarmanyBeastCombatContext, StringName(candidate.payload.get("resonance_id", "")))
	return _complete_explicit_human_action(player, candidate)


# Abre la siguiente etapa pendiente o, si no queda ninguna, aplica el retroceso
# y continúa el turno.
func _advance_beast_defeat(player: KarmanyPlayerState) -> bool:
	var manager := runtime.local_session.turn_manager
	var result := _beast_defeat_result
	var has_hand := not player.get_resonance_hand().is_empty()
	if result.is_defeat():
		KarmanyBeastDefeatFlow.clamp_loss_to_available(player, result)
		if _beast_defeat_stage != Stage.K18 and _beast_defeat_stage != Stage.RESOURCES and KarmanyBeastDefeatFlow.k18_available(player, result):
			_beast_defeat_stage = Stage.K18
			return true
		if result.basic_resource_loss_pending > 0:
			_beast_defeat_stage = Stage.RESOURCES
			return true
		if result.card_discard_pending > 0:
			if not has_hand:
				result.card_discard_pending = 0
			elif _beast_defeat_stage != Stage.CARD and KarmanyBeastDefeatFlow.k26_available(player, manager.current_round, manager.get_instance_id()):
				_beast_defeat_stage = Stage.K26
				return true
			else:
				_beast_defeat_stage = Stage.CARD
				return true
	if result.risk_card_pending > 0:
		if has_hand:
			_beast_defeat_stage = Stage.RISK_CARD
			return true
		result.risk_card_pending = 0
	if result.risk_filter_pending > 0:
		if _beast_defeat_stage != Stage.RISK_FILTER:
			runtime.coordinator.resonance_deck.draw_to_hand(player.resonance_hand, 1)
		if not player.get_resonance_hand().is_empty():
			_beast_defeat_stage = Stage.RISK_FILTER
			return true
		result.risk_filter_pending = 0
	if result.risk_reward_pending:
		_beast_defeat_stage = Stage.RISK_REWARD
		return true
	if result.k28_reward_pending:
		_beast_defeat_stage = Stage.K28
		return true
	var pending_hand := player.resonance_hand.get_pending_discard_count()
	if pending_hand > 0 and player.get_resonance_count() >= pending_hand:
		_beast_defeat_stage = Stage.HAND
		return true
	return _finish_human_beast_defeat(player)


func _finish_human_beast_defeat(player: KarmanyPlayerState) -> bool:
	var result := _beast_defeat_result
	_beast_defeat_result = null
	_beast_defeat_player_id = &""
	_beast_defeat_stage = Stage.NONE
	if result.is_defeat():
		_finish_beast_defeat(player, result)
	# F48.18: las opciones que esperaban a que terminara este flujo se abren ya.
	if not _stage_queue.is_empty():
		_drain_stage_queue()
		if _has_pending_human_beast_defeat():
			return true
	var manager := runtime.local_session.turn_manager
	if manager != null and manager.get_active_player() == player and manager.actions_remaining == 0:
		# Una elección de loseta/Entrenador abierta mantiene el turno.
		if _has_pending_human_beast_defeat():
			return true
		return super._finish_explicit_human_turn_or_request_discard(player)
	return true


func _discard_chosen(player: KarmanyPlayerState, option_ids: Array[StringName], prefix: String) -> bool:
	var value := String(option_ids[0])
	if option_ids.size() != 1 or not value.begins_with(prefix):
		return false
	var resonance_id := StringName(value.substr(prefix.length()))
	if not KarmanyBeastDefeatFlow.discard_card(player, resonance_id, runtime.coordinator.resonance_deck):
		return false
	_log("COMBATE HUMANO | %s | descarta %s (%s)" % [String(player.player_id), String(resonance_id), prefix.trim_suffix(":")])
	return true


func _card_options(player: KarmanyPlayerState, prefix: String) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	for card in player.get_resonance_hand():
		if card != null:
			options.append({"option_id": StringName("%s:%s" % [prefix, String(card.resonance_id)]), "label": card.display_name, "detail": card.rules_text, "resonance_id": String(card.resonance_id)})
	return options


func _choice(prompt: String, required: int, options: Array[Dictionary]) -> Dictionary:
	return {"kind": KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, "prompt": prompt, "required_count": required, "options": options}


func _has_pending_human_beast_defeat() -> bool:
	return _beast_defeat_result != null or _risk_candidate != null or _pre_candidate != null or _k27_player_id != &"" or _k24_candidate != null or not _tile_choice.is_empty() or not _stage_queue.is_empty()


func _beast_defeat_player() -> KarmanyPlayerState:
	if _beast_defeat_result == null or runtime == null or runtime.local_session == null:
		return null
	var player := runtime.local_session.turn_manager.get_active_player()
	if player == null or player.player_id != _beast_defeat_player_id:
		return null
	return player


static func _basic_label(resource_type: int) -> String:
	match resource_type:
		KarmanyEffectData.ResourceType.MN:
			return "MN"
		KarmanyEffectData.ResourceType.MR:
			return "MR"
		KarmanyEffectData.ResourceType.EK:
			return "EK"
	return "?"

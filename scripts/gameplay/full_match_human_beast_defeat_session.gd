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

enum Stage { NONE, RISK_DECISION, K02, RESOURCES, K26, CARD, RISK_CARD, RISK_FILTER, RISK_REWARD, K28, HAND }

var _beast_defeat_player_id: StringName = &""
var _beast_defeat_result: KarmanyBeastCombatResult = null
var _beast_defeat_stage: int = Stage.NONE
var _explicit_human_beast_in_progress: bool = false
var _risk_candidate: KarmanyAiActionCandidate = null
var _risk_player_id: StringName = &""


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
	if candidate == null or candidate.action_type != KarmanyAiActionCandidate.ActionType.FIGHT_BEAST:
		return super._complete_explicit_human_action(player, candidate)
	# Riesgo autorizado y aún sin decidir: se pregunta antes de combatir.
	var context: Variant = candidate.payload.get("combat_context", null)
	if not bool(candidate.payload.get("risk_decided", false)) and context is KarmanyBeastCombatContext and (context as KarmanyBeastCombatContext).risk_roll == 0 and KarmanyBeastDefeatFlow.risk_available(player, StringName(candidate.payload.get("resonance_id", ""))):
		_risk_candidate = candidate
		_risk_player_id = player.player_id
		return true
	_explicit_human_beast_in_progress = true
	var success: bool = super._complete_explicit_human_action(player, candidate)
	_explicit_human_beast_in_progress = false
	return success


# La decisión humana ya se tomó (o no aplica): no se lanza automáticamente.
func _prepare_beast_risk(player: KarmanyPlayerState, candidate: KarmanyAiActionCandidate) -> void:
	if _explicit_human_beast_in_progress:
		return
	super._prepare_beast_risk(player, candidate)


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
		_roll_beast_risk(player, candidate.payload["combat_context"] as KarmanyBeastCombatContext)
	return _complete_explicit_human_action(player, candidate)


# Abre la siguiente etapa pendiente o, si no queda ninguna, aplica el retroceso
# y continúa el turno.
func _advance_beast_defeat(player: KarmanyPlayerState) -> bool:
	var manager := runtime.local_session.turn_manager
	var result := _beast_defeat_result
	var has_hand := not player.get_resonance_hand().is_empty()
	if result.is_defeat():
		KarmanyBeastDefeatFlow.clamp_loss_to_available(player, result)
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
	var manager := runtime.local_session.turn_manager
	if manager != null and manager.get_active_player() == player and manager.actions_remaining == 0:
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
	return _beast_defeat_result != null or _risk_candidate != null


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

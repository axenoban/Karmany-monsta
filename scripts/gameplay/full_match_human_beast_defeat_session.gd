class_name KarmanyFullMatchHumanBeastDefeatSession
extends KarmanyFullMatchHumanAeternaSession

# F48.2 · Consecuencias de derrota contra Bestia elegidas por el humano.
# Tras una derrota en una acción humana explícita se abre una secuencia de
# decisiones obligatorias (mismo orden que la IA): K-02 → recursos básicos →
# K-26 o carta de la mano → retroceso. Mientras haya una pendiente no se
# ofrecen acciones ni se termina el turno. Opciones con prefijo de etapa:
#   k02:<avoid_retreat|reduce_loss> · res:<tipo> · k26:pay:<tipo> · k26:decline · card:<id>

enum Stage { NONE, K02, RESOURCES, K26, CARD }

var _beast_defeat_player_id: StringName = &""
var _beast_defeat_result: KarmanyBeastCombatResult = null
var _beast_defeat_stage: int = Stage.NONE
var _explicit_human_beast_in_progress: bool = false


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
	_explicit_human_beast_in_progress = true
	var success: bool = super._complete_explicit_human_action(player, candidate)
	_explicit_human_beast_in_progress = false
	return success


func _resolve_beast_defeat(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	if not _explicit_human_beast_in_progress:
		super._resolve_beast_defeat(player, result)
		return
	_beast_defeat_player_id = player.player_id
	_beast_defeat_result = result
	_beast_defeat_stage = Stage.NONE
	var k02 := KarmanyBeastDefeatFlow.k02_options(player, result)
	if k02.size() == 1:
		# Una sola alternativa aplicable: no hay nada que elegir.
		KarmanyBeastDefeatFlow.apply_k02(result, k02[0])
	elif k02.size() > 1:
		_beast_defeat_stage = Stage.K02
		return
	_advance_beast_defeat(player)


# Presentación para el router (formato de get_pending_choice). Vacío si no hay.
func get_pending_human_beast_defeat_choice() -> Dictionary:
	var player := _beast_defeat_player()
	if player == null:
		return {}
	var options: Array[Dictionary] = []
	match _beast_defeat_stage:
		Stage.K02:
			options.append({"option_id": &"k02:avoid_retreat", "label": "Aquaris: evitar el retroceso", "detail": "No retrocedes tras la derrota."})
			options.append({"option_id": &"k02:reduce_loss", "label": "Aquaris: reducir en 2 la pérdida", "detail": "Pierdes 2 recursos básicos menos."})
			return {"kind": KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, "prompt": "Derrota contra Bestia: elige el efecto de Aquaris", "required_count": 1, "options": options}
		Stage.RESOURCES:
			for resource_type in KarmanyBeastDefeatFlow.BASIC_TYPES:
				var amount := player.get_resource(resource_type)
				if amount > 0:
					options.append({"option_id": StringName("res:%d" % resource_type), "label": "%s disponible: %d" % [_basic_label(resource_type), amount], "detail": "Puedes elegir este recurso más de una vez si tienes suficientes unidades.", "available_count": amount})
			return {"kind": KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, "prompt": "Derrota contra Bestia: elige %d recursos básicos para descartar" % _beast_defeat_result.basic_resource_loss_pending, "required_count": _beast_defeat_result.basic_resource_loss_pending, "allow_repeated_options": true, "options": options}
		Stage.K26:
			for resource_type in KarmanyBeastDefeatFlow.BASIC_TYPES:
				if player.get_resource(resource_type) > 0:
					options.append({"option_id": StringName("k26:pay:%d" % resource_type), "label": "Umbrio: pagar 1 %s y no descartar carta" % _basic_label(resource_type), "detail": "Una vez por ronda."})
			options.append({"option_id": &"k26:decline", "label": "Descartar una carta de la mano", "detail": "Después eliges la carta."})
			return {"kind": KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, "prompt": "Derrota contra Bestia: debes descartar 1 carta de la mano", "required_count": 1, "options": options}
		Stage.CARD:
			for card in player.get_resonance_hand():
				if card != null:
					options.append({"option_id": StringName("card:%s" % String(card.resonance_id)), "label": card.display_name, "detail": card.rules_text, "resonance_id": String(card.resonance_id)})
			return {"kind": KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, "prompt": "Derrota contra Bestia: elige 1 carta de la mano para descartar", "required_count": 1, "options": options}
	return {}


func resolve_human_beast_defeat_choice(option_ids: Array[StringName]) -> bool:
	var player := _beast_defeat_player()
	if player == null or option_ids.is_empty():
		return false
	var manager := runtime.local_session.turn_manager
	match _beast_defeat_stage:
		Stage.K02:
			var text := String(option_ids[0])
			if option_ids.size() != 1 or not text.begins_with("k02:"):
				return false
			if not KarmanyBeastDefeatFlow.apply_k02(_beast_defeat_result, StringName(text.substr(4))):
				return false
			_log("BEAST DEFEAT HUMAN | %s | K-02 %s" % [String(player.player_id), text.substr(4)])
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
			var choice := String(option_ids[0])
			if option_ids.size() != 1:
				return false
			if choice == "k26:decline":
				_beast_defeat_stage = Stage.CARD
				return _skip_card_if_empty(player)
			if not choice.begins_with("k26:pay:"):
				return false
			if not KarmanyBeastDefeatFlow.pay_k26(player, int(choice.substr(8)), manager.current_round, manager.get_instance_id()):
				return false
			_beast_defeat_result.card_discard_pending = 0
			_log("BEAST DEFEAT HUMAN | %s | K-26 evita el descarte" % String(player.player_id))
		Stage.CARD:
			var card_text := String(option_ids[0])
			if option_ids.size() != 1 or not card_text.begins_with("card:"):
				return false
			if not KarmanyBeastDefeatFlow.discard_card(player, StringName(card_text.substr(5)), runtime.coordinator.resonance_deck):
				return false
			_beast_defeat_result.card_discard_pending = 0
			_log("BEAST DEFEAT HUMAN | %s | descarta %s" % [String(player.player_id), card_text.substr(5)])
		_:
			return false
	return _advance_beast_defeat(player)


# Abre la siguiente etapa pendiente o, si no queda ninguna, aplica el retroceso
# y continúa el turno.
func _advance_beast_defeat(player: KarmanyPlayerState) -> bool:
	var manager := runtime.local_session.turn_manager
	KarmanyBeastDefeatFlow.clamp_loss_to_available(player, _beast_defeat_result)
	if _beast_defeat_result.basic_resource_loss_pending > 0:
		_beast_defeat_stage = Stage.RESOURCES
		return true
	if _beast_defeat_result.card_discard_pending > 0:
		if KarmanyBeastDefeatFlow.k26_available(player, manager.current_round, manager.get_instance_id()) and not player.get_resonance_hand().is_empty():
			_beast_defeat_stage = Stage.K26
			return true
		_beast_defeat_stage = Stage.CARD
		return _skip_card_if_empty(player)
	return _finish_human_beast_defeat(player)


func _skip_card_if_empty(player: KarmanyPlayerState) -> bool:
	if not player.get_resonance_hand().is_empty():
		return true
	_beast_defeat_result.card_discard_pending = 0
	return _advance_beast_defeat(player)


func _finish_human_beast_defeat(player: KarmanyPlayerState) -> bool:
	var result := _beast_defeat_result
	_beast_defeat_result = null
	_beast_defeat_player_id = &""
	_beast_defeat_stage = Stage.NONE
	_finish_beast_defeat(player, result)
	var manager := runtime.local_session.turn_manager
	if manager != null and manager.get_active_player() == player and manager.actions_remaining == 0:
		return super._finish_explicit_human_turn_or_request_discard(player)
	return true


func _has_pending_human_beast_defeat() -> bool:
	return _beast_defeat_result != null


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

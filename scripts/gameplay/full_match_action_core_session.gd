class_name KarmanyFullMatchActionCoreSession
extends KarmanyFullMatchSetupSession


var _next_human_choice_request_id: int = 1
var _pending_human_choice_request: KarmanyChoiceRequest = null
# F48.13: >0 mientras se ejecuta una decisión explícita del humano (router). El
# bucle automático (relevo, pruebas legadas) usa la política de la IA.
var _explicit_human_action_depth: int = 0
var _next_human_resonance_discard_request_id: int = 1
var _pending_human_resonance_discard_request: KarmanyResonanceDiscardChoiceRequest = null


func build_full_legal_actions(
	player: KarmanyPlayerState
) -> Array[KarmanyAiActionCandidate]:
	var candidates := KarmanyAiLegalActionGenerator.build_legal_actions(
		runtime.coordinator,
		player
	)
	# Los candidatos especiales de F38 se construyen solo cuando su contexto
	# real es legal. Se anexan despues del generador base porque el mecanismo
	# legacy de special_candidates exige un Callable legal_check en payload;
	# duplicarlo aqui crearia una segunda capa de legalidad.
	for special in _build_special_candidates(player):
		if special != null and special.is_valid():
			candidates.append(special)
	var filtered: Array[KarmanyAiActionCandidate] = []
	for candidate in candidates:
		if candidate == null:
			continue
		
		if candidate.action_type == KarmanyAiActionCandidate.ActionType.MOVE:
			var own_unit_id: StringName = runtime.local_session.get_unit_id_for_player(
				player.player_id
			)

			var target_occupant: StringName = runtime.board_state.get_occupying_unit_id(
				candidate.target_coord
			)

			# F38: una posicion ocupada por otro entrenador no es un destino
			# ejecutable para Mover. Evitamos ofrecer a la IA una accion que
			# _relocate_player() rechazaria posteriormente.
			if target_occupant != &"" and target_occupant != own_unit_id:
				continue

			var entry_status: StringName = get_entry_bonus_status(
				player,
				candidate.target_coord
			)

			if entry_status != &"eligible":
				candidate.economy_value = 0.0
				candidate.opportunity_value = minf(
					candidate.opportunity_value,
					0.5
				)
			if entry_status != &"eligible":
				# El generador F34 valora entry_effects publicos. Si F38 ya
				# consumio esa bonificacion segun v0.74, no permitimos que la IA
				# siga persiguiendo una utilidad que ya no recibira.
				candidate.economy_value = 0.0
				candidate.opportunity_value = minf(
					candidate.opportunity_value,
					0.5
				)
		filtered.append(candidate)
	return filtered


func get_pending_human_choice_request() -> KarmanyChoiceRequest:
	if _pending_human_choice_request == null:
		return null
	if not _is_human_choice_request_current(_pending_human_choice_request):
		_pending_human_choice_request = null
		return null
	return _pending_human_choice_request


func build_human_action_choice_request() -> KarmanyChoiceRequest:
	if not configured or match_state != MatchState.PLAYING or runtime == null:
		return null
	if runtime.ai_match_controller == null:
		return null
	var manager := runtime.local_session.turn_manager
	if manager == null or not manager.is_running:
		return null
	var player := manager.get_active_player()
	if player == null or not runtime.ai_match_controller.is_human_player(player.player_id):
		return null
	if manager.actions_remaining <= 0:
		return null

	if _pending_human_choice_request != null:
		if _is_human_choice_request_current(_pending_human_choice_request):
			return _pending_human_choice_request
		_pending_human_choice_request = null

	var candidates := build_full_legal_actions(player)
	if candidates.is_empty():
		return null
	var request := KarmanyChoiceRequest.new()
	if not request.configure(
		_next_human_choice_request_id,
		player.player_id,
		manager.current_round,
		manager.actions_remaining,
		candidates
	):
		return null
	_next_human_choice_request_id += 1
	_pending_human_choice_request = request
	return request


func get_pending_human_resonance_discard_request() -> KarmanyResonanceDiscardChoiceRequest:
	if _pending_human_resonance_discard_request == null:
		return null
	if not _is_human_resonance_discard_request_current(
		_pending_human_resonance_discard_request
	):
		_pending_human_resonance_discard_request = null
		return null
	return _pending_human_resonance_discard_request


func build_human_resonance_discard_request() -> KarmanyResonanceDiscardChoiceRequest:
	if not configured or match_state != MatchState.PLAYING or runtime == null:
		return null
	if runtime.ai_match_controller == null or runtime.local_session == null:
		return null
	var manager := runtime.local_session.turn_manager
	if manager == null or not manager.is_running or manager.actions_remaining != 0:
		return null
	var player := manager.get_active_player()
	if player == null or not runtime.ai_match_controller.is_human_player(player.player_id):
		return null
	var pending: int = player.get_pending_resonance_discard_count()
	if pending <= 0:
		return null

	if _pending_human_resonance_discard_request != null:
		if _is_human_resonance_discard_request_current(
			_pending_human_resonance_discard_request
		):
			return _pending_human_resonance_discard_request
		_pending_human_resonance_discard_request = null

	var request := KarmanyResonanceDiscardChoiceRequest.new()
	if not request.configure(
		_next_human_resonance_discard_request_id,
		player.player_id,
		manager.current_round,
		pending,
		player.get_resonance_hand()
	):
		return null
	_next_human_resonance_discard_request_id += 1
	_pending_human_resonance_discard_request = request
	return request


func resolve_human_action_choice(option_id: StringName) -> bool:
	var request := get_pending_human_choice_request()
	if request == null:
		return false
	var manager := runtime.local_session.turn_manager
	var player := manager.get_active_player()
	if player == null:
		_pending_human_choice_request = null
		return false

	var candidate := request.resolve_option(option_id)
	if candidate == null:
		# Un option_id desconocido no consume la solicitud: la UI puede
		# corregir la seleccion sin regenerar candidatos ni tiradas.
		return false

	# Desde este punto la solicitud es one-shot incluso si el ejecutor rechaza
	# la accion por una mutacion externa inesperada del estado.
	_pending_human_choice_request = null
	_explicit_human_action_depth += 1
	var success: bool = _execute_candidate(player, candidate)
	_explicit_human_action_depth -= 1
	full_action_resolved.emit(player.player_id, candidate.debug_label, success)
	if not success:
		return false
	statistics["actions"] = int(statistics.get("actions", 0)) + 1
	if candidate.action_type == KarmanyAiActionCandidate.ActionType.EXPLORE:
		statistics["explorations"] = int(statistics.get("explorations", 0)) + 1
	if manager.actions_remaining == 0 and manager.get_active_player() == player:
		return _finish_explicit_human_turn_or_request_discard(player)
	return true


func resolve_human_resonance_discard_choice(option_ids: Array[StringName]) -> bool:
	var request := get_pending_human_resonance_discard_request()
	if request == null:
		return false
	var manager := runtime.local_session.turn_manager
	var player := manager.get_active_player()
	if player == null:
		_pending_human_resonance_discard_request = null
		return false

	var resonance_ids: Array[StringName] = request.resolve_options(option_ids)
	if resonance_ids.size() != request.required_count:
		# Igual que F45.1, una seleccion invalida no consume la solicitud.
		return false

	_pending_human_resonance_discard_request = null
	if not runtime.coordinator.resolve_pending_resonance_discard(player, resonance_ids):
		return false
	_log("HAND LIMIT HUMAN | %s descarta %s" % [String(player.player_id), str(resonance_ids)])
	# El descarte ya se aplicó: la decisión está aceptada. Si el cierre de turno
	# exige otro descarte por límite de mano, queda una nueva decisión pendiente
	# (antes devolvía false tras mutar el estado: el comando no se registraba y
	# el cliente reintentaba con una solicitud ya consumida).
	runtime.coordinator.end_turn()
	return true


func _is_human_choice_request_current(request: KarmanyChoiceRequest) -> bool:
	if request == null or request.is_resolved():
		return false
	if not configured or match_state != MatchState.PLAYING or runtime == null:
		return false
	if runtime.ai_match_controller == null or runtime.local_session == null:
		return false
	var manager := runtime.local_session.turn_manager
	if manager == null or not manager.is_running:
		return false
	var player := manager.get_active_player()
	if player == null or not runtime.ai_match_controller.is_human_player(player.player_id):
		return false
	return (
		player.player_id == request.player_id
		and manager.current_round == request.round_number
		and manager.actions_remaining == request.actions_remaining
	)


func _is_human_resonance_discard_request_current(
	request: KarmanyResonanceDiscardChoiceRequest
) -> bool:
	if request == null or request.is_resolved():
		return false
	if not configured or match_state != MatchState.PLAYING or runtime == null:
		return false
	if runtime.ai_match_controller == null or runtime.local_session == null:
		return false
	var manager := runtime.local_session.turn_manager
	if manager == null or not manager.is_running or manager.actions_remaining != 0:
		return false
	var player := manager.get_active_player()
	if player == null or not runtime.ai_match_controller.is_human_player(player.player_id):
		return false
	return (
		player.player_id == request.player_id
		and manager.current_round == request.round_number
		and player.get_pending_resonance_discard_count() == request.required_count
		and request.matches_cards(player.get_resonance_hand())
	)


func run_automated_current_turn() -> bool:
	if not configured or match_state != MatchState.PLAYING:
		return false
	var manager := runtime.local_session.turn_manager
	if manager == null or not manager.is_running:
		return runtime.coordinator.is_finished
	var player := manager.get_active_player()
	if player == null:
		return _fail("Turno sin jugador activo.")
	if manager.actions_remaining < 0 or manager.actions_remaining > KarmanyTurnManager.ACTIONS_PER_TURN:
		return _fail("Presupuesto de acciones invalido.")

	var controller: KarmanyAiTurnController = null
	var brain: KarmanyAiBrain = _auto_human_brain
	if runtime.ai_match_controller.is_ai_player(player.player_id):
		controller = runtime.ai_match_controller.get_ai_controller(player.player_id)
		if controller == null:
			return _fail("IA sin controlador: %s." % String(player.player_id))
		brain = controller.brain

	var failed_attempts: int = 0
	while (
		match_state == MatchState.PLAYING
		and manager.is_running
		and manager.get_active_player() == player
		and manager.actions_remaining > 0
	):
		_auto_resolve_human_stages(player)
		var legal_actions: Array[KarmanyAiActionCandidate] = []
		# Las jugadas sin coste de acción (R-22 humana) solo se ofrecen por el router.
		for legal in build_full_legal_actions(player):
			if not bool(legal.payload.get("play_r22", false)):
				legal_actions.append(legal)
		if legal_actions.is_empty():
			_log("WATCHDOG | %s sin acciones legales; cede presupuesto inutilizable." % String(player.player_id))
			if not _relinquish_no_legal_budget(player):
				return _fail("No se pudo ceder presupuesto sin acciones legales.")
			break

		var choice := brain.choose_action(legal_actions)
		if choice == null:
			return _fail("%s no pudo seleccionar una accion legal." % String(player.player_id))
		var actions_before: int = manager.actions_remaining
		var success: bool = _execute_candidate(player, choice)
		full_action_resolved.emit(player.player_id, choice.debug_label, success)
		if not success:
			failed_attempts += 1
			_log("ACTION REJECTED | %s | %s" % [String(player.player_id), choice.debug_label])
			if failed_attempts > MAX_FAILED_ACTIONS_PER_TURN:
				return _fail("Mas de %d acciones rechazadas en un turno." % MAX_FAILED_ACTIONS_PER_TURN)
			continue

		failed_attempts = 0
		brain.record_executed_action(choice)
		statistics["actions"] = int(statistics.get("actions", 0)) + 1
		if choice.action_type == KarmanyAiActionCandidate.ActionType.EXPLORE:
			statistics["explorations"] = int(statistics.get("explorations", 0)) + 1
		if manager.actions_remaining >= actions_before:
			return _fail("Una accion exitosa no consumio presupuesto reglamentario.")

	if (
		match_state == MatchState.PLAYING
		and manager.is_running
		and manager.get_active_player() == player
		and manager.actions_remaining == 0
	):
		if not _end_turn_with_hand_limit(player):
			return _fail("No se pudo cerrar el turno de %s." % String(player.player_id))
	return true


func finish_human_turn_if_ready() -> bool:
	if not configured or match_state != MatchState.PLAYING:
		return false
	var manager := runtime.local_session.turn_manager
	var player := manager.get_active_player()
	if player == null or not runtime.ai_match_controller.is_human_player(player.player_id):
		return false
	if manager.actions_remaining != 0:
		return false
	return _end_turn_with_hand_limit(player)


func execute_human_special(preferred_types: Array[int]) -> bool:
	if not configured or match_state != MatchState.PLAYING:
		return false
	var manager := runtime.local_session.turn_manager
	var player := manager.get_active_player()
	if player == null or not runtime.ai_match_controller.is_human_player(player.player_id):
		return false
	var candidates := build_full_legal_actions(player)
	for preferred_type in preferred_types:
		for candidate in candidates:
			if candidate != null and candidate.action_type == preferred_type:
				var success: bool = _execute_candidate(player, candidate)
				full_action_resolved.emit(player.player_id, candidate.debug_label, success)
				if success:
					statistics["actions"] = int(statistics.get("actions", 0)) + 1
					if manager.actions_remaining == 0 and manager.get_active_player() == player:
						_end_turn_with_hand_limit(player)
				return success
	return false





func _full_explore_executor(
	player: KarmanyPlayerState,
	target_coord: Vector2i
) -> bool:
	if player == null:
		return false

	return runtime._explore_executor(
		player,
		target_coord
	)


func _full_move_executor(
	player: KarmanyPlayerState,
	target_coord: Vector2i
) -> bool:
	if runtime == null or player == null:
		return false
	var manager := runtime.local_session.turn_manager
	if (
		KarmanyMovementRules.validate_move(
			runtime.board_state,
			manager,
			player,
				target_coord
		)
		!= KarmanyMovementRules.MoveValidation.OK
	):
		return false

	var previous_coord: Vector2i = player.current_coord
	if not runtime._relocate_player(player, target_coord):
		return false
	if not manager.spend_action_for(KarmanyMovementRules.ACTION_ID_MOVE, 1):
		runtime._relocate_player(player, previous_coord)
		return false

	var entry_status: StringName = get_entry_bonus_status(player, target_coord)
	if entry_status == &"eligible":
		var tile := runtime.get_public_tile_data(target_coord)
		if tile != null:
			var used_value: Variant = _entry_bonus_coords_by_player.get(
				player.player_id,
				{}
			)
			var used: Dictionary = used_value if used_value is Dictionary else {}
			used[target_coord] = true
			_entry_bonus_coords_by_player[player.player_id] = used
			_entry_bonus_count_by_player[player.player_id] = (
				int(_entry_bonus_count_by_player.get(player.player_id, 0)) + 1
			)
			for effect in tile.entry_effects:
				KarmanyEffectResolver.apply_effect(
					effect,
					player,
					runtime.coordinator.effect_context
				)
			_on_tile_entered(player, tile)
	elif entry_status == &"text_only":
		_log(
			"ENTRY AUTOMATION PENDING | %s | %s"
			% [String(player.player_id), String(runtime.get_public_tile_data(target_coord).tile_id)]
		)
	_after_player_moved(player, previous_coord, target_coord)
	return true


# F48.18: tras un movimiento a una loseta revelada (Saira).
func _after_player_moved(_player: KarmanyPlayerState, _from: Vector2i, _to: Vector2i) -> void:
	pass


func _finish_explicit_human_turn_or_request_discard(player: KarmanyPlayerState) -> bool:
	if player == null or runtime == null or runtime.coordinator == null:
		return false
	var manager := runtime.local_session.turn_manager
	if manager == null or manager.get_active_player() != player or manager.actions_remaining != 0:
		return false
	if runtime.ai_match_controller == null or not runtime.ai_match_controller.is_human_player(player.player_id):
		return false

	var pending: int = player.get_pending_resonance_discard_count()
	if pending <= 0:
		pending = player.request_end_turn_resonance_discard()
	if pending > 0:
		return build_human_resonance_discard_request() != null

	_pending_human_resonance_discard_request = null
	return runtime.coordinator.end_turn()


func _end_turn_with_hand_limit(player: KarmanyPlayerState) -> bool:
	if player == null or runtime == null or runtime.coordinator == null:
		return false
	# F48.16: un descarte pendiente de un efecto y el límite de mano pueden
	# coincidir; se resuelven ambos (como mucho dos pasadas) antes de cerrar.
	for _pass in range(2):
		var pending: int = player.resonance_hand.get_pending_discard_count()
		if pending <= 0:
			pending = player.request_end_turn_resonance_discard()
		if pending <= 0:
			break
		var hand := player.get_resonance_hand()
		if hand.size() < pending:
			return false
		var ordered: Array[KarmanyResonanceData] = []
		for card in hand:
			if card != null:
				ordered.append(card)
		_sort_resonances_low_power_first(ordered)
		var discard_ids: Array[StringName] = []
		for index in range(pending):
			discard_ids.append(ordered[index].resonance_id)
		if not runtime.coordinator.resolve_pending_resonance_discard(player, discard_ids):
			return false
		_log("HAND LIMIT | %s descarta %s" % [String(player.player_id), str(discard_ids)])
	return runtime.coordinator.end_turn()


func _relinquish_no_legal_budget(player: KarmanyPlayerState) -> bool:
	var manager := runtime.local_session.turn_manager
	while manager.is_running and manager.get_active_player() == player and manager.actions_remaining > 0:
		if not manager.spend_action_for(NO_LEGAL_ACTION_BUDGET_ID, 1):
			return false
	return true


func _build_special_candidates(_player: KarmanyPlayerState) -> Array[KarmanyAiActionCandidate]:
	return []


func _execute_candidate(
	_player: KarmanyPlayerState,
	_candidate: KarmanyAiActionCandidate
) -> bool:
	return false


func _choose_automated_combat_resonance(
	_player: KarmanyPlayerState
) -> StringName:
	return &""


# F48.18: tras una acción explícita del humano (preparación aplazada).
func _after_explicit_human_action(_player: KarmanyPlayerState) -> void:
	pass


# F48.18: el bucle automático resuelve con la política de la IA cualquier
# elección de loseta/Entrenador que quedara abierta para un humano.
func _auto_resolve_human_stages(_player: KarmanyPlayerState) -> void:
	pass


# F48.12: cláusula «Entrada» del catálogo (la sesión de acciones la implementa).
func _on_tile_entered(_player: KarmanyPlayerState, _tile: KarmanyTileData) -> void:
	pass

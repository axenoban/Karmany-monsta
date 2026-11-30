class_name KarmanyBeastCombatIntegrationController
extends RefCounted


static func fight_with_existing_systems(
	coordinator: KarmanyMatchCoordinator,
	player: KarmanyPlayerState,
	target_coord: Vector2i,
	deck: KarmanyBeastDeck,
	context: KarmanyBeastCombatContext,
	resonance_id: StringName = &"",
	book_state: KarmanyBookProgressState = null
) -> KarmanyBeastCombatResult:
	if coordinator == null or player == null or deck == null or context == null:
		return KarmanyBeastCombatResult.new()
	if coordinator.board_state == null or coordinator.turn_manager == null:
		return KarmanyBeastCombatResult.new()
	if not coordinator.turn_manager.is_running:
		return KarmanyBeastCombatResult.new()
	if coordinator.turn_manager.get_active_player() != player:
		return KarmanyBeastCombatResult.new()
	if not coordinator.turn_manager.can_spend_action(context.action_cost):
		return KarmanyBeastCombatResult.new()
	if not player.has_active_karmany():
		return KarmanyBeastCombatResult.new()
	if context.combat_modifiers == null:
		context.combat_modifiers = KarmanyCombatPowerModifiers.new()

	var beast_state: KarmanyBeastRuntimeState = coordinator.board_state.get_beast(target_coord)
	if beast_state == null or beast_state.beast_data == null:
		return KarmanyBeastCombatResult.new()

	var effective_book_state: KarmanyBookProgressState = book_state
	if effective_book_state == null:
		effective_book_state = coordinator.get_book_state(player.player_id)
	context.book_level = (
		effective_book_state.level
		if effective_book_state != null
		else KarmanyBookProgressState.MIN_LEVEL
	)
	context.round_number = coordinator.turn_manager.current_round
	context.match_scope_id = coordinator.turn_manager.get_instance_id()

	# Reutiliza el traductor de Equipo de Fase 12. F44.4 distingue Jefe de
	# Bestia basica/compleja para no perder modificadores canonicos target boss.
	var equipment_target_type: int = KarmanyEquipmentAbilityRuntimeService.resolve_beast_target_type(
		beast_state.beast_data
	)
	KarmanyEquipmentCombatRules.apply_to_combat_modifiers(
		player.equipment_inventory,
		equipment_target_type,
		context.combat_modifiers,
		KarmanyBeastDefeatFlow.combat_resonance_triggers(player, resonance_id, context.round_number, context.match_scope_id)
	)

	# Libro III: +2 Poder contra Bestias Complejas, segun v0.74.
	if (
		effective_book_state != null
		and effective_book_state.level >= 3
		and beast_state.beast_data.tier == KarmanyBeastData.Tier.COMPLEX
	):
		context.combat_modifiers.book_power = maxi(
			context.combat_modifiers.book_power,
			2
		)

	var combat_id := StringName(
		"beast:%s:r%d:%d" % [
			String(player.player_id),
			coordinator.turn_manager.current_round,
			context.get_instance_id()
		]
	)
	var played_card: KarmanyResonanceData = null
	var combat_tags := PackedStringArray([
		"combat",
		"pve",
		"beast",
		"target_beast"
	])
	if beast_state.beast_data.tier == KarmanyBeastData.Tier.COMPLEX:
		combat_tags.append("complex")
	combat_tags.append_array(context.extra_context_tags)

	if resonance_id != &"":
		played_card = player.resonance_hand.get_card_by_id(resonance_id)
		if played_card == null or not played_card.can_use_in(KarmanyResonanceUseContext.WINDOW_COMBAT):
			return KarmanyBeastCombatResult.new()

		var use_context := KarmanyResonanceUseContext.new()
		use_context.window_id = KarmanyResonanceUseContext.WINDOW_COMBAT
		use_context.context_tags = combat_tags
		use_context.combat_id = combat_id
		use_context.combat_modifiers = context.combat_modifiers
		use_context.effect_context = coordinator.effect_context
		use_context.usage_tracker = coordinator.resonance_usage_tracker

		var play_result := KarmanyResonanceResolver.play_from_hand(
			player,
			resonance_id,
			coordinator.resonance_deck,
			use_context
		)
		if not play_result.is_success():
			return KarmanyBeastCombatResult.new()
		played_card = play_result.card
		if context.repeat_resonance:
			context.combat_modifiers.resonance_power *= 2   # F48.9: K-24 la repite en este combate
		if played_card != null and played_card.tags.has("risk_authorization"):
			context.risk_authorized = true

	# F44.2: aplica solamente reglas Karmany con hook de combate demostrado.
	# Las habilidades PARTIAL conservan su contrato y no se simulan fuera de
	# las ramas implementadas por KarmanyAbilityRuntimeService.
	var active_state := player.get_active_karmany()
	var target_tile: KarmanyTileData = coordinator.board_state.get_tile_data(target_coord)
	var ability_token: Dictionary = {}
	if active_state != null and active_state.karmany_data != null:
		ability_token = KarmanyAbilityRuntimeService.apply_beast_combat_preflight(
			active_state.karmany_data,
			beast_state.beast_data,
			target_tile,
			coordinator.turn_manager.current_round,
			coordinator.turn_manager.get_instance_id(),
			context
		)

	var result: KarmanyBeastCombatResult = coordinator.fight_beast(
		player,
		target_coord,
		deck,
		context
	)
	KarmanyAbilityRuntimeService.commit_beast_combat(
		ability_token,
		result.is_resolved()
	)

	# F44.2B: las perdidas de recursos basicos por derrota se convierten en una
	# consecuencia estructurada. La habilidad solo modifica la cantidad; nunca
	# elige automaticamente que MN/MR/EK descarta el jugador.
	if (
		result.is_defeat()
		and active_state != null
		and active_state.karmany_data != null
	):
		var defeat_policy := KarmanyAbilityRuntimeService.apply_beast_defeat_resource_policy(
			active_state.karmany_data,
			beast_state.beast_data,
			player.player_id,
			context.round_number,
			context.match_scope_id,
			result.defeat_consequence_ids
		)
		if KarmanyCombatConsequenceResolver.apply_beast_basic_resource_loss_policy(
			result,
			defeat_policy
		):
			KarmanyAbilityRuntimeService.commit_beast_defeat_resource_policy(
				defeat_policy,
				true
			)

	# F48.2: consecuencias de derrota que el runtime deja pendientes para una
	# elección humana o de IA (carta de la mano) y la prevención de retroceso de
	# una Resonancia jugada («Si pierdes, no retrocedes»).
	if result.is_defeat():
		if result.defeat_consequence_ids.has(String(CONSEQUENCE_DISCARD_1_CARD)):
			result.card_discard_pending = 1
		if result.retreat_required and _prevents_retreat_on_loss(played_card):
			result.retreat_required = false
			result.retreat_prevented_by = played_card.resonance_id

	if played_card != null and result.combat_result != null and KarmanyBeastDefeatFlow.r07_exact_draw(player, played_card, result.combat_result, coordinator.resonance_deck):
		coordinator._log("%s iguala exactamente la Defensa con R-07: roba 1 Resonancia" % String(player.player_id))

	if played_card != null:
		var after_tags: PackedStringArray = combat_tags.duplicate()
		if result.is_victory():
			after_tags.append("combat_won")
		elif result.combat_result != null and result.combat_result.is_defeat():
			after_tags.append("combat_lost")

		KarmanyResonanceResolver.resolve_effects(
			played_card,
			player,
			&"after_combat",
			after_tags,
			coordinator.effect_context
		)
		KarmanyResonanceResolver.finish_combat(
			combat_id,
			coordinator.resonance_usage_tracker,
			coordinator.resonance_deck
		)

	return result


const CONSEQUENCE_DISCARD_1_CARD: StringName = &"discard_1_card_choice"
const CONDITION_PREVENT_RETREAT: StringName = &"prevent_retreat_on_combat_loss"


static func _prevents_retreat_on_loss(card: KarmanyResonanceData) -> bool:
	if card == null:
		return false
	for block in card.effect_blocks:
		if block == null or block.timing_id != &"after_combat" or not block.required_context_tags.has("combat_lost"):
			continue
		for effect in block.effects:
			if effect != null and effect.condition_id == CONDITION_PREVENT_RETREAT:
				return true
	return false

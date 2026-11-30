extends Node

# F48.8 · Disparadores de combate (G6) y Equipo Legendario/PvP (G7), con el
# controlador de combate real y el coordinador real: EQ-02 (primera Resonancia
# +0 de la ronda), EQ-08 (Resonancia jugada), R-07 (igualar Defensa exacta),
# R-37 (+2 contra Bestia), EQ-09/EQ-34 contra Aeterna y EQ-04 tras PvP.

const SEED: int = 731177

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.8 COMBAT TRIGGERS")
	print("================================")
	_test_beast_triggers()
	_test_r07()
	_test_aeterna_equipment()
	_test_eq04_pvp()
	if _failures.is_empty():
		print("F48.8 COMBAT TRIGGERS OK - EQ-02, EQ-08, R-07, R-37, EQ-09/EQ-34 contra Aeterna y EQ-04 tras PvP.")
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
	return authority


func _fight(authority: KarmanyMatchAuthority, resonance_file: String, defense: int, instinct: int = 4) -> KarmanyBeastCombatResult:
	var runtime := authority.runtime
	var player := runtime.local_session.turn_manager.get_active_player()
	var resonance_id: StringName = &""
	if not resonance_file.is_empty():
		var card := load("res://data/resonances/%s.tres" % resonance_file) as KarmanyResonanceData
		if not player.resonance_hand.has_card_id(card.resonance_id):
			player.resonance_hand.add_card(card)
		resonance_id = card.resonance_id
	runtime.board_state.clear_beast(player.current_coord)
	var beast_data := (load("res://data/beasts/b_01_garravol.tres") as KarmanyBeastData).duplicate(true) as KarmanyBeastData
	beast_data.base_defense = defense
	var state := KarmanyBeastRuntimeState.new()
	state.configure(beast_data, StringName("f48_8_%d" % Time.get_ticks_usec()), player.current_coord)
	runtime.board_state.set_beast(player.current_coord, state)
	runtime.local_session.turn_manager.actions_remaining = 2
	var context := KarmanyBeastCombatContext.new()
	context.turn_manager = runtime.local_session.turn_manager
	context.action_cost = 1
	context.action_id = &"combat_beast"
	context.instinct_roll = instinct
	context.effect_context = runtime.coordinator.effect_context
	return KarmanyBeastCombatIntegrationController.fight_with_existing_systems(runtime.coordinator, player, player.current_coord, runtime.get_beast_deck_for_tier(0), context, resonance_id, runtime.coordinator.get_book_state(player.player_id))


func _test_beast_triggers() -> void:
	var authority := _start()
	var player := authority.runtime.local_session.turn_manager.get_active_player()
	player.equipment_inventory.add_equipment(load("res://data/equipment/eq_08_prisma_ancestral.tres") as KarmanyEquipmentData)
	var with_card := _fight(authority, "r_01_impulso_luminico", 99)
	var without := _fight(authority, "", 99)
	_expect(with_card.combat_result != null and with_card.combat_result.equipment_power == 2, "EQ-08", "con Resonancia el Equipo debía sumar +2 (sumó %d)" % (with_card.combat_result.equipment_power if with_card.combat_result else -1))
	_expect(without.combat_result != null and without.combat_result.equipment_power == 0, "EQ-08", "sin Resonancia no debía sumar")
	# EQ-02: la primera Resonancia +0 (R-37) de la ronda gana +2; la segunda no.
	var authority2 := _start()
	var player2 := authority2.runtime.local_session.turn_manager.get_active_player()
	player2.equipment_inventory.add_equipment(load("res://data/equipment/eq_02_guante_runico.tres") as KarmanyEquipmentData)
	var first := _fight(authority2, "r_37_instinto_de_caza", 99)
	var second := _fight(authority2, "r_37_instinto_de_caza", 99)
	_expect(first.combat_result.equipment_power == 2, "EQ-02", "la primera +0 de la ronda debía ganar +2 (%d)" % first.combat_result.equipment_power)
	_expect(second.combat_result.equipment_power == 0, "EQ-02", "la segunda +0 de la ronda no debía ganar +2 (%d)" % second.combat_result.equipment_power)
	# R-37: +2 contra Bestia (es su aporte de Resonancia; impresa 0).
	_expect(first.combat_result.resonance_power == 2, "R-37", "contra Bestia debía aportar +2 (%d)" % first.combat_result.resonance_power)
	print("F48.8 | EQ-08 %d/%d | EQ-02 %d→%d | R-37 Resonancia %d" % [with_card.combat_result.equipment_power, without.combat_result.equipment_power, first.combat_result.equipment_power, second.combat_result.equipment_power, first.combat_result.resonance_power])


func _test_r07() -> void:
	var authority := _start()
	var player := authority.runtime.local_session.turn_manager.get_active_player()
	# Primero se mide el poder y la defensa efectiva con la misma tirada.
	var probe := _fight(authority, "r_07_filo_exacto", 99, 4)
	var gap := probe.combat_result.total_power - (probe.combat_result.effective_defense - 99)
	player.resonance_hand.add_card(load("res://data/resonances/r_07_filo_exacto.tres") as KarmanyResonanceData)
	var hand_before := player.get_resonance_count()
	var exact := _fight(authority, "r_07_filo_exacto", gap, 4)
	_expect(exact.combat_result.total_power == exact.combat_result.effective_defense, "R-07", "el escenario no igualó la Defensa (%d vs %d)" % [exact.combat_result.total_power, exact.combat_result.effective_defense])
	# Juega R-07 (−1 de la mano) y roba 1 al igualar: la mano queda igual.
	_expect(player.get_resonance_count() == hand_before, "R-07", "no robó al igualar exactamente (mano %d→%d)" % [hand_before, player.get_resonance_count()])
	player.resonance_hand.add_card(load("res://data/resonances/r_07_filo_exacto.tres") as KarmanyResonanceData)
	var hand_mid := player.get_resonance_count()
	var over := _fight(authority, "r_07_filo_exacto", maxi(gap - 3, 1), 4)
	_expect(player.get_resonance_count() == hand_mid - 1 or over.combat_result.total_power == over.combat_result.effective_defense, "R-07", "robó sin igualar exactamente")
	print("F48.8 | R-07 igualando: mano %d→%d" % [hand_before, hand_mid])


func _test_aeterna_equipment() -> void:
	var authority := _start()
	var runtime := authority.runtime
	var manager := runtime.local_session.turn_manager
	manager.current_round = 8
	var player := manager.get_active_player()
	player.equipment_inventory.add_equipment(load("res://data/equipment/eq_09_catalizador_de_aeterna.tres") as KarmanyEquipmentData)
	player.equipment_inventory.add_equipment(load("res://data/equipment/eq_34_sello_del_santuario.tres") as KarmanyEquipmentData)
	player.add_resource(KarmanyEffectData.ResourceType.FA, 2)
	runtime.coordinator.get_book_state(player.player_id).set_level(3)
	for q in range(-4, 5):
		for r in range(-4, 5):
			var tile := runtime.board_state.get_tile_data(Vector2i(q, r))
			if tile != null and tile.level == KarmanyTileData.TileLevel.SANCTUARY:
				player.current_coord = Vector2i(q, r)
	var result := runtime.coordinator.resolve_aeterna_combat(player, &"", 4)
	_expect(result != null and result.combat_result != null and result.combat_result.equipment_power == 8, "EQ-09/EQ-34", "contra Aeterna el Equipo debía sumar +8 (%s)" % (str(result.combat_result.equipment_power) if result != null and result.combat_result != null else result.message if result != null else "-"))
	print("F48.8 | Aeterna Equipo %s" % (str(result.combat_result.equipment_power) if result != null and result.combat_result != null else "-"))


func _test_eq04_pvp() -> void:
	var authority := _start()
	var runtime := authority.runtime
	var session := authority.session
	var manager := runtime.local_session.turn_manager
	manager.current_round = 2
	var attacker := manager.get_active_player()
	var defender: KarmanyPlayerState = runtime.local_session.players[1]
	attacker.equipment_inventory.add_equipment(load("res://data/equipment/eq_04_daga_de_resonancia.tres") as KarmanyEquipmentData)
	defender.current_coord = attacker.current_coord
	var candidate := KarmanyAiActionCandidate.new()
	candidate.action_type = KarmanyAiActionCandidate.ActionType.PVP
	candidate.target_coord = defender.current_coord
	candidate.debug_label = "PvP contra %s" % String(defender.player_id)
	var authorization := KarmanyPvpAuthorizationContext.new()
	authorization.source_id = &"tile:test"
	authorization.range_mode = KarmanyPvpAuthorizationContext.RangeMode.SAME_TILE
	candidate.payload["defender"] = defender
	candidate.payload["authorization"] = authorization
	candidate.payload["risk_decided"] = true
	candidate.payload["pre_combat_done"] = true
	var logs: PackedStringArray = []
	session.alpha_log_event.connect(func(m: String) -> void: logs.append(m))
	var ok: bool = session._complete_explicit_human_action(attacker, candidate)
	_expect("\n".join(logs).contains("EQ-04 roba 1"), "EQ-04", "no robó tras el PvP (ejecutado=%s, registro: %s)" % [str(ok), " / ".join(logs.slice(maxi(logs.size() - 3, 0)))])


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_failures.append("F48.8 [%s]: %s" % [label, message])

extends Node

# F48.12 · Cláusulas de loseta «Al explorar» (Elige…) y «Entrada» por el camino
# real: el humano explora/mueve con el router de acciones, elige la opción y
# resuelve el descarte al momento; la IA aplica su política. Incluye el +1 Poder
# de Entrada contra la próxima Bestia del nivel indicado.

const SEED: int = 731177
const MN := KarmanyEffectData.ResourceType.MN
const MR := KarmanyEffectData.ResourceType.MR
const EK := KarmanyEffectData.ResourceType.EK

var _failures: Array[String] = []
var _logs: PackedStringArray = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.12 TILES")
	print("================================")
	_explore("N1-01 recolecta 2 MN", "n1_01_bosque_de_raices", "tile:0", {MN: 2}, 0)
	_explore("N1-01 roba 2 y descarta 1", "n1_01_bosque_de_raices", "tile:1", {}, 1)
	_explore("N1-03 recolecta 2 EK", "n1_03_arroyo_karmico", "tile:0", {EK: 2}, 0)
	_explore("N1-06 roba 3 y descarta 1", "canonical_pending/n1_06_claro_de_resonancia", "tile:0", {}, 2)
	_explore("N1-10 recolecta 2 EK", "canonical_pending/n1_10_pozo_de_bruma", "tile:0", {EK: 2}, 0)
	_explore("N1-11 cambia 2 MN por 2 MR", "canonical_pending/n1_11_rocas_del_alba", "tile:1", {MN: -2, MR: 2}, 0, {MN: 2})
	_explore("N1-11 sin MN: única opción automática", "canonical_pending/n1_11_rocas_del_alba", "", {MR: 2}, 0, {MN: -99})
	_explore("N1-16 roba 2 y descarta 1", "canonical_pending/n1_16_fuente_serena", "tile:0", {}, 1)
	_explore("N1-18 recolecta 2 MR", "canonical_pending/n1_18_cruce_de_raices", "tile:1", {MR: 2}, 0)
	_entry("I-04 Entrada: 1 EK", "i_04_sendero_primer_vinculo", "tile:1", {EK: 1}, 0)
	_entry("N1-18 Entrada: 1 MR", "canonical_pending/n1_18_cruce_de_raices", "tile:1", {MR: 1}, 0)
	_entry("N1-11 Entrada: 1 MR (automática)", "canonical_pending/n1_11_rocas_del_alba", "", {MR: 1}, 0)
	_entry("N1-06 Entrada: roba 1 y descarta 1", "canonical_pending/n1_06_claro_de_resonancia", "", {}, 0)
	_entry("I-02 Entrada estructurada: 1 EK", "i_02_campamento_rio_bruma", "", {EK: 1}, 0)
	_entry_buff()
	_ai_policy()
	if _failures.is_empty():
		print("F48.12 TILES OK - Al explorar, Entrada, descarte inmediato, +1 Poder de Entrada y política de la IA.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _plain_tile() -> KarmanyTileData:
	var plain := (load("res://data/tiles/canonical_pending/n1_05_sendero_verde.tres") as KarmanyTileData).duplicate(true) as KarmanyTileData
	plain.tile_id = "TEST-PLAIN"
	return plain


func _tile(file: String) -> KarmanyTileData:
	return load("res://data/tiles/%s.tres" % file) as KarmanyTileData


func _start() -> Dictionary:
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
	authority.session._pending_human_choice_request = null
	return {"authority": authority, "player": player}


func _pending(authority: KarmanyMatchAuthority) -> Dictionary:
	return authority.get_seat_view(&"player_1").get("pending_choice", {})


func _pick_action(authority: KarmanyMatchAuthority, action_type: int, target: Variant = null) -> bool:
	for row in _pending(authority).get("options", []):
		if int(row.get("action_type", -1)) != action_type:
			continue
		if target != null and row.get("target_coord") != target:
			continue
		return authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(row.option_id)])
	return false


func _resources(player: KarmanyPlayerState) -> Dictionary:
	return {MN: player.get_resource(MN), MR: player.get_resource(MR), EK: player.get_resource(EK)}


func _prepare_resources(player: KarmanyPlayerState, adjust: Dictionary) -> void:
	for t in adjust.keys():
		player.add_resource(int(t), maxi(int(adjust[t]), -player.get_resource(int(t))))


# Elige la opción de loseta (si se ofrece) y resuelve el descarte inmediato.
func _resolve_tile_stages(authority: KarmanyMatchAuthority, label: String, option: String) -> PackedStringArray:
	var stages: PackedStringArray = []
	for _step in range(6):
		var choice := _pending(authority)
		var kind := int(choice.get("kind", -1))
		if choice.is_empty() or kind != KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT:
			break
		var options: Array = choice.get("options", [])
		var first := String(options[0].option_id)
		stages.append(first.get_slice(":", 0))
		var selected: Array[StringName] = [StringName(option if first.begins_with("tile:") else first)]
		if not authority.submit_choice(&"player_1", kind, selected):
			_fail(label, "elección rechazada %s" % str(selected))
			break
	return stages


func _hidden_n1_coords(authority: KarmanyMatchAuthority) -> Array:
	var result: Array = []
	var content: KarmanyMap41ContentSession = authority.runtime.content_session
	for coord in content._hidden_content.keys():
		if not authority.runtime.board_state.is_revealed(coord) and int((content._hidden_content[coord] as KarmanyTileData).level) == KarmanyTileData.TileLevel.N1:
			result.append(coord)
	return result


func _explore(label: String, file: String, option: String, delta: Dictionary, hand_delta: int, setup: Dictionary = {}) -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var tile := _tile(file)
	for coord in _hidden_n1_coords(authority):
		authority.runtime.content_session._hidden_content[coord] = tile
	_prepare_resources(player, setup)
	var before := _resources(player)
	var hand_before := player.get_resonance_count()
	if not _pick_action(authority, KarmanyAiActionCandidate.ActionType.EXPLORE):
		return _fail(label, "no se pudo explorar")
	var stages := _resolve_tile_stages(authority, label, option)
	var tile_here := authority.runtime.board_state.get_tile_data(player.current_coord)
	_expect(tile_here != null and tile_here.tile_id == tile.tile_id, label, "el jugador no está en la loseta explorada")
	_expect(option.is_empty() == not stages.has("tile"), label, "etapa de loseta inesperada %s" % str(stages))
	if hand_delta > 0:
		_expect(stages.has("hand"), label, "no se pidió el descarte inmediato %s" % str(stages))
	_check_delta(label, player, before, delta)
	_expect(player.get_resonance_count() - hand_before == hand_delta, label, "mano %d→%d, se esperaba %+d" % [hand_before, player.get_resonance_count(), hand_delta])
	_expect(player.resonance_hand.get_pending_discard_count() == 0, label, "quedó descarte pendiente")
	_expect("\n".join(_logs).contains("LOSETA | player_1 | %s al explorar" % String(tile.tile_id)), label, "falta el registro de la cláusula")
	print("F48.12 ESCENARIO | %s | etapas=%s | mano %+d" % [label, str(stages), player.get_resonance_count() - hand_before])


# Explora una N1 sin cláusula y vuelve a la loseta inicial, que pasa a ser la
# loseta probada: la Entrada se dispara por el movimiento real.
func _entry(label: String, file: String, option: String, delta: Dictionary, hand_delta: int) -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var home := player.current_coord
	var plain := _plain_tile()
	for coord in _hidden_n1_coords(authority):
		authority.runtime.content_session._hidden_content[coord] = plain
	if not _pick_action(authority, KarmanyAiActionCandidate.ActionType.EXPLORE):
		return _fail(label, "no se pudo explorar")
	_resolve_tile_stages(authority, label, "")
	var tile := _tile(file)
	authority.runtime.board_state.set_tile_data(home, tile)
	# Volver a la loseta de inicio de turno no da Entrada (regla F43): se
	# simula que el turno empezó en la loseta explorada.
	authority.session._turn_start_coord_by_player[player.player_id] = player.current_coord
	authority.session._pending_human_choice_request = null
	var before := _resources(player)
	var hand_before := player.get_resonance_count()
	if not _pick_action(authority, KarmanyAiActionCandidate.ActionType.MOVE, home):
		return _fail(label, "no se ofreció volver a la loseta inicial")
	var stages := _resolve_tile_stages(authority, label, option)
	_expect(player.current_coord == home, label, "no se movió a la loseta")
	_expect(option.is_empty() == not stages.has("tile"), label, "etapa de loseta inesperada %s" % str(stages))
	_check_delta(label, player, before, delta)
	_expect(player.get_resonance_count() - hand_before == hand_delta, label, "mano %d→%d, se esperaba %+d" % [hand_before, player.get_resonance_count(), hand_delta])
	_expect(player.resonance_hand.get_pending_discard_count() == 0, label, "quedó descarte pendiente")
	print("F48.12 ESCENARIO | %s | etapas=%s" % [label, str(stages)])


func _entry_buff() -> void:
	var label := "N2-01 Entrada: +1 Poder solo contra Bestia Media o superior"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var session = authority.session
	for coord in _hidden_n1_coords(authority):
		authority.runtime.content_session._hidden_content[coord] = _plain_tile()
	if not _pick_action(authority, KarmanyAiActionCandidate.ActionType.EXPLORE):
		return _fail(label, "no se pudo explorar")
	_resolve_tile_stages(authority, label, "")
	session._explicit_human_action_depth += 1
	session._on_tile_entered(player, _tile("n2_01_nido_de_bruma"))
	_expect(session._take_entry_beast_buff(player, KarmanyBeastData.Tier.BASIC) == 0, label, "se aplicó contra una Bestia Básica")
	_expect(session._take_entry_beast_buff(player, KarmanyBeastData.Tier.MEDIUM) == 1, label, "no se aplicó contra una Bestia Media")
	_expect(session._take_entry_beast_buff(player, KarmanyBeastData.Tier.MEDIUM) == 0, label, "se aplicó dos veces")
	# N3-03: solo Compleja o superior.
	session._on_tile_entered(player, _tile("n3_03_cueva_de_cristal_ancestral"))
	_expect(session._take_entry_beast_buff(player, KarmanyBeastData.Tier.MEDIUM) == 0, "N3-03", "se aplicó contra una Media")
	_expect(session._take_entry_beast_buff(player, KarmanyBeastData.Tier.COMPLEX) == 1, "N3-03", "no se aplicó contra una Compleja")
	# Camino real: combate contra una Bestia Media en la loseta.
	session._on_tile_entered(player, _tile("canonical_pending/n2_07_garganta_del_aullido"))
	session._explicit_human_action_depth -= 1
	# B-15 Vermis (Compleja, con mazo real): cumple «Media o superior». Las
	# Bestias Medias directas (B-07) no tienen mazo en el runtime actual.
	var beast_data := (load("res://data/beasts/b_15_vermis_de_cristal.tres") as KarmanyBeastData).duplicate(true) as KarmanyBeastData
	var state := KarmanyBeastRuntimeState.new()
	state.configure(beast_data, &"f48_12_beast", player.current_coord)
	authority.runtime.board_state.set_beast(player.current_coord, state)
	authority.session._pending_human_choice_request = null
	if not _pick_action(authority, KarmanyAiActionCandidate.ActionType.FIGHT_BEAST):
		return _fail(label, "no se ofreció combatir")
	for _step in range(12):
		var choice := _pending(authority)
		if choice.is_empty() or int(choice.get("kind", -1)) == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		if not authority.submit_choice(&"player_1", int(choice.kind), [StringName(options[options.size() - 1].option_id)]):
			break
	_expect("\n".join(_logs).contains("LOSETA | player_1 | +1 Poder por Entrada"), label, "el combate no aplicó el +1 de Entrada")
	print("F48.12 ESCENARIO | %s | ok" % label)


func _ai_policy() -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var ai_player: KarmanyPlayerState = null
	for p in authority.runtime.local_session.players:
		if authority.runtime.ai_match_controller.is_ai_player(p.player_id):
			ai_player = p
			break
	var session = authority.session
	# Mano corta: roba y descarta al momento (sin descarte pendiente).
	while ai_player.get_resonance_count() > 1:
		KarmanyBeastDefeatFlow.discard_card(ai_player, ai_player.get_resonance_hand()[0].resonance_id, authority.runtime.coordinator.resonance_deck)
	var hand_before := ai_player.get_resonance_count()
	var cell := authority.runtime.board_state.get_cell(ai_player.current_coord)
	var previous := cell.tile_data
	cell.tile_data = _tile("n1_01_bosque_de_raices")
	session._on_tile_explored(ai_player)
	_expect(ai_player.get_resonance_count() == hand_before + 1, "IA", "con mano corta debía robar 2 y descartar 1 (mano %d→%d)" % [hand_before, ai_player.get_resonance_count()])
	_expect(ai_player.resonance_hand.get_pending_discard_count() == 0, "IA", "quedó descarte pendiente")
	# Con mano suficiente: primera opción de recurso.
	for _i in range(3):
		authority.runtime.coordinator.resonance_deck.draw_to_hand(ai_player.resonance_hand, 1)
	var mn_before := ai_player.get_resource(MN)
	session._on_tile_explored(ai_player)
	_expect(ai_player.get_resource(MN) - mn_before == 2, "IA", "con mano suficiente debía recolectar 2 MN")
	cell.tile_data = previous
	_expect(not KarmanyTileClauseCatalog.is_legal(ai_player, {"spend": {MN: 999}}), "Catálogo", "una opción impagable se marcó legal")
	_expect(KarmanyTileClauseCatalog.has_clause("N2-11", "entry") and KarmanyTileClauseCatalog.has_clause("N2-11", "explore"), "Catálogo", "N2-11 debe tener Entrada (tanda 1) y revelar Bestia al explorar (tanda 2)")
	print("F48.12 UNIDADES | política de la IA y catálogo comprobados")


func _check_delta(label: String, player: KarmanyPlayerState, before: Dictionary, delta: Dictionary) -> void:
	for t in [MN, MR, EK]:
		var got := player.get_resource(t) - int(before[t])
		_expect(got == int(delta.get(t, 0)), label, "recurso %d %+d, se esperaba %+d" % [t, got, int(delta.get(t, 0))])


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.12 [%s]: %s" % [label, message])

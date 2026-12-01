extends Node

# F48.14 · Losetas tanda 3a: «Al explorar», «Entrada» y «Uso posterior»
# (perfil clause) de N1-05, N1-07, N1-14, N1-15, N1-17, N2-09, N2-12, N3-04 y
# N3-06, por el camino real del humano (router de elecciones).

const SEED: int = 731177
const MN := KarmanyEffectData.ResourceType.MN
const MR := KarmanyEffectData.ResourceType.MR
const EK := KarmanyEffectData.ResourceType.EK
const FA := KarmanyEffectData.ResourceType.FA

var _failures: Array[String] = []
var _logs: PackedStringArray = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.14 TILES 3A")
	print("================================")
	_explore_reveal_basic()
	_later_collect()
	_later_reveal()
	_book_explore_and_later()
	_market_renew_and_craft_limit()
	_keep_two_of_three()
	_fa_by_cards()
	_entry_buff_any_beast()
	_explore_move()
	_entry_peek_private()
	_later_move()
	_karmany_pick()
	_karmany_entry_peek()
	_guided_bond_payment()
	_tile_duel()
	_pvp_entry()
	_forge_explore()
	_entry_peek_fallback()
	if _failures.is_empty():
		print("F48.14 TILES 3A OK - Bestia Básica, Uso posterior del catálogo, Libro, mercado, conservar 2 de 3 y FA por cartas.")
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


func _submit(authority: KarmanyMatchAuthority, option_id: String) -> bool:
	var choice := _pending(authority)
	return authority.submit_choice(&"player_1", int(choice.get("kind", -1)), [StringName(option_id)])


func _first_option(authority: KarmanyMatchAuthority) -> String:
	var options: Array = _pending(authority).get("options", [])
	return String(options[0].option_id) if not options.is_empty() else ""


# Explora una N1 sin cláusula y deja al jugador en la loseta probada, como si
# acabara de revelarla: la cláusula «Al explorar» se abre por la sesión.
func _explore_onto(authority: KarmanyMatchAuthority, player: KarmanyPlayerState, file: String) -> void:
	var content: KarmanyMap41ContentSession = authority.runtime.content_session
	for coord in content._hidden_content.keys():
		if not authority.runtime.board_state.is_revealed(coord) and int((content._hidden_content[coord] as KarmanyTileData).level) == KarmanyTileData.TileLevel.N1:
			content._hidden_content[coord] = _plain_tile()
	for row in _pending(authority).get("options", []):
		if int(row.get("action_type", -1)) == KarmanyAiActionCandidate.ActionType.EXPLORE:
			authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(row.option_id)])
			break
	authority.runtime.board_state.set_tile_data(player.current_coord, _tile(file))
	authority.session._pending_human_choice_request = null
	authority.session._explicit_human_action_depth += 1
	authority.session._on_tile_explored(player)
	authority.session._explicit_human_action_depth -= 1


func _visible_ids(authority: KarmanyMatchAuthority) -> Array:
	var ids: Array = []
	for card in authority.runtime.coordinator.equipment_market.get_visible():
		ids.append(String(card.equipment_id))
	return ids


func _place(authority: KarmanyMatchAuthority, player: KarmanyPlayerState, file: String) -> void:
	authority.runtime.board_state.set_tile_data(player.current_coord, _tile("canonical_pending/" + file))
	authority.session._pending_human_choice_request = null


func _pick_interact(authority: KarmanyMatchAuthority, label_part: String) -> bool:
	for row in _pending(authority).get("options", []):
		if int(row.get("action_type", -1)) == KarmanyAiActionCandidate.ActionType.INTERACT and String(row.get("label", row.get("debug_label", ""))).contains(label_part):
			return authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(row.option_id)])
	var labels := []
	for row in _pending(authority).get("options", []):
		labels.append(String(row.get("label", "")))
	print("F48.14 DEBUG opciones=", labels, " kind=", _pending(authority).get("kind"), " prompt=", _pending(authority).get("prompt", ""), " req=", _pending(authority).get("required_count"))
	return false


func _drain(authority: KarmanyMatchAuthority) -> PackedStringArray:
	var stages: PackedStringArray = []
	for _step in range(12):
		var choice := _pending(authority)
		if choice.is_empty() or int(choice.get("kind", -1)) == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		stages.append(String(options[0].option_id).get_slice(":", 0))
		var selected: Array[StringName] = []
		for index in range(mini(int(choice.get("required_count", 1)), options.size())):
			selected.append(StringName(options[options.size() - 1 - index].option_id))
		if not authority.submit_choice(&"player_1", int(choice.kind), selected):
			break
	return stages


func _explore_reveal_basic() -> void:
	var label := "N1-07 al explorar: revela Bestia Básica y combate"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_explore_onto(authority, player, "canonical_pending/n1_07_ruinas_del_eco")
	if not _submit(authority, "tile:0"):
		return _fail(label, "no se pudo elegir revelar")
	var beast := authority.runtime.board_state.get_beast(player.current_coord)
	_expect(beast != null and beast.beast_data.tier == KarmanyBeastData.Tier.BASIC, label, "no apareció una Bestia Básica")
	var stages := _drain(authority)
	_expect("\n".join(_logs).contains("Combatir Bestia revelada"), label, "no hubo combate")
	print("F48.14 ESCENARIO | %s | etapas=%s" % [label, str(stages)])


func _later_collect() -> void:
	var label := "N1-07 uso posterior: recolecta 2 EK gastando Interactuar"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var manager := authority.runtime.local_session.turn_manager
	_place(authority, player, "n1_07_ruinas_del_eco")
	var ek_before := player.get_resource(EK)
	var actions_before := manager.actions_remaining
	if not _pick_interact(authority, "Recolectar 2 EK"):
		return _fail(label, "no se ofreció el Uso posterior")
	_expect(player.get_resource(EK) - ek_before == 2, label, "no recolectó 2 EK")
	_expect(manager.actions_remaining == actions_before - 1, label, "no gastó exactamente 1 acción")
	print("F48.14 ESCENARIO | %s | ok" % label)


func _later_reveal() -> void:
	var label := "N1-14 uso posterior: enfrenta Bestia Básica (1 acción en total)"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var manager := authority.runtime.local_session.turn_manager
	_place(authority, player, "n1_14_hierbas_de_vael")
	var actions_before := manager.actions_remaining
	if not _pick_interact(authority, "Enfrentar 1 Bestia Básica"):
		return _fail(label, "no se ofreció enfrentar la Bestia")
	var stages := _drain(authority)
	_expect("\n".join(_logs).contains("Combatir Bestia revelada"), label, "no hubo combate")
	_expect(manager.actions_remaining == actions_before - 1 or manager.get_active_player() != player, label, "acciones %d→%d" % [actions_before, manager.actions_remaining])
	print("F48.14 ESCENARIO | %s | etapas=%s" % [label, str(stages)])


func _book_explore_and_later() -> void:
	var label := "N2-12 mejora el Libro al explorar (sin acción) y como uso posterior"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var manager := authority.runtime.local_session.turn_manager
	for t in [MN, MR, EK, FA]:
		player.add_resource(t, 12)
	var book := authority.runtime.coordinator.get_book_state(player.player_id)
	var level_before := book.level
	_explore_onto(authority, player, "canonical_pending/n2_12_obelisco_menor")
	var actions_before := manager.actions_remaining
	if not _submit(authority, "tile:1"):
		return _fail(label, "no se pudo elegir mejorar el Libro")
	_expect(book.level == level_before + 1, label, "el Libro no subió al explorar")
	_expect(manager.actions_remaining == actions_before, label, "mejorar al explorar gastó acción")
	authority.session._pending_human_choice_request = null
	if not _pick_interact(authority, "Mejorar tu Libro"):
		return _fail(label, "no se ofreció mejorar como uso posterior")
	_expect(book.level == level_before + 2, label, "el Libro no subió con el uso posterior")
	print("F48.14 ESCENARIO | %s | Libro %d→%d" % [label, level_before, book.level])


func _market_renew_and_craft_limit() -> void:
	var label := "N2-09 renueva 1 carta del mercado; crafteo 1 vez por turno"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var market := authority.runtime.coordinator.equipment_market
	_place(authority, player, "n2_09_mercado_de_ruinas")
	var first := String(market.get_visible()[0].equipment_id)
	if not _pick_interact(authority, "Renovar 1 carta"):
		return _fail(label, "no se ofreció renovar")
	if not _submit(authority, "tsub:0"):
		return _fail(label, "no se pudo elegir la carta a renovar")
	_expect(String(market.get_visible()[0].equipment_id) != first or not market.get_visible().map(func(c): return String(c.equipment_id)).has(first), label, "la carta no se renovó")
	var option: Dictionary = KarmanyTileClauseCatalog.options_for("N2-09", "later")[0]
	authority.session._tile_usage[authority.session._tile_usage_key(player, "N2-09", true)] = true
	_expect(not authority.session._tile_option_legal(player, option), label, "el crafteo siguió disponible tras usarlo este turno")
	print("F48.14 ESCENARIO | %s | ok" % label)


func _keep_two_of_three() -> void:
	var label := "N3-04 al explorar: roba 3, conserva 2"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var hand_before := player.get_resonance_count()
	_explore_onto(authority, player, "canonical_pending/n3_04_puerta_del_santuario")
	var stages := _drain(authority)
	_expect(player.get_resonance_count() - hand_before == 2, label, "mano %+d (debía ser +2)" % (player.get_resonance_count() - hand_before))
	_expect(stages.has("hand"), label, "no se pidió el descarte %s" % str(stages))
	print("F48.14 ESCENARIO | %s | etapas=%s" % [label, str(stages)])


func _fa_by_cards() -> void:
	var label := "N3-06 uso posterior: 1 FA descartando 2 cartas, 1 vez por ronda"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_place(authority, player, "n3_06_fisura_ancestral")
	var fa_before := player.get_resource(FA)
	var hand_before := player.get_resonance_count()
	if not _pick_interact(authority, "1 FA descartando"):
		return _fail(label, "no se ofreció FA por cartas")
	_drain(authority)
	_expect(player.get_resource(FA) - fa_before == 1, label, "no obtuvo 1 FA")
	_expect(hand_before - player.get_resonance_count() == 2, label, "no descartó 2 cartas")
	var option: Dictionary = KarmanyTileClauseCatalog.options_for("N3-06", "later")[1]
	_expect(not authority.session._tile_option_legal(player, option), label, "el FA siguió disponible en la ronda")
	print("F48.14 ESCENARIO | %s | ok" % label)


func _entry_buff_any_beast() -> void:
	var label := "N1-05 Entrada: +1 Poder contra cualquier Bestia"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var session = authority.session
	session._explicit_human_action_depth += 1
	session._on_tile_entered(player, _tile("canonical_pending/n1_05_sendero_verde"))
	session._explicit_human_action_depth -= 1
	_expect(session._take_entry_beast_buff(player, KarmanyBeastData.Tier.BASIC) == 1, label, "no se aplicó contra una Básica")
	print("F48.14 ESCENARIO | %s | ok" % label)


func _explore_move() -> void:
	var label := "N1-09 al explorar: muévete 1 loseta revelada sin gastar acción"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var manager := authority.runtime.local_session.turn_manager
	var home := player.current_coord
	_explore_onto(authority, player, "canonical_pending/n1_09_pradera_de_luma")
	var actions_before := manager.actions_remaining
	if not _submit(authority, "tile:0"):
		return _fail(label, "no se pudo elegir moverse")
	var options: Array = _pending(authority).get("options", [])
	var target := ""
	for row in options:
		if String(row.label).contains(str(home)):
			target = String(row.option_id)
	if target.is_empty() or not _submit(authority, target):
		return _fail(label, "no se ofreció volver a %s" % str(home))
	_drain(authority)
	_expect(player.current_coord == home, label, "no se movió")
	_expect(manager.actions_remaining == actions_before, label, "el movimiento gastó acción (%d→%d)" % [actions_before, manager.actions_remaining])
	print("F48.14 ESCENARIO | %s | ok" % label)


func _entry_peek_private() -> void:
	var label := "N1-12 Entrada: mira 1 loseta oculta (privado)"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var session = authority.session
	session._explicit_human_action_depth += 1
	session._on_tile_entered(player, _tile("canonical_pending/n1_12_sendero_partido"))
	session._explicit_human_action_depth -= 1
	if not _submit(authority, "tsub:0"):
		return _fail(label, "no se ofreció elegir la loseta a mirar")
	var info: Dictionary = _pending(authority)
	_expect(String(_first_option(authority)) == "tinfo:ok" and String(info.get("prompt", info.get("title", ""))).contains("Has visto") or String((info.get("options", [{}]) as Array)[0].get("detail", "")).contains("Has visto"), label, "no se mostró la loseta vista")
	_submit(authority, "tinfo:ok")
	var known: Dictionary = session.get_peeked_tiles(&"player_1")
	_expect(known.size() == 1, label, "no se registró la loseta mirada")
	_expect((authority.get_seat_view(&"player_1").get("peeked_tiles", []) as Array).size() == 1, label, "la vista del asiento no lista la loseta mirada")
	_expect((authority.get_seat_view(&"player_2").get("peeked_tiles", []) as Array).is_empty(), label, "otro asiento ve la loseta mirada")
	var leaked := false
	for seat in authority.runtime.local_session.players:
		if seat.player_id == &"player_1":
			continue
		_expect(session.get_peeked_tiles(seat.player_id).is_empty(), label, "otro asiento conoce la loseta")
	print("F48.14 ESCENARIO | %s | %s" % [label, str(known.values())])


func _later_move() -> void:
	var label := "N2-10 uso posterior: muévete 1 loseta revelada (gasta Interactuar)"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var home := player.current_coord
	_explore_onto(authority, player, "canonical_pending/n2_10_puente_de_atalaya")
	# Solo se prueba el Uso posterior: se descarta la elección «Al explorar».
	authority.session._tile_choice = {}
	authority.session._pending_human_choice_request = null
	if not _pick_interact(authority, "Moverte 1 loseta"):
		return _fail(label, "no se ofreció moverse como uso posterior")
	var target := ""
	for row in _pending(authority).get("options", []):
		if String(row.label).contains(str(home)):
			target = String(row.option_id)
	if target.is_empty() or not _submit(authority, target):
		return _fail(label, "no se ofreció volver a %s" % str(home))
	_drain(authority)
	_expect(player.current_coord == home, label, "no se movió")
	print("F48.14 ESCENARIO | %s | ok" % label)


func _karmany_pick() -> void:
	var label := "N1-13 al explorar: mira 2 Karmany N1 y deja 1 visible"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var runtime := authority.runtime
	_explore_onto(authority, player, "canonical_pending/n1_13_refugio_menor")
	var top := runtime.karmany_deck_top(KarmanyData.Rank.N1, 2)
	if not _submit(authority, "tile:0"):
		return _fail(label, "no se pudo elegir mirar Karmany")
	if not _submit(authority, "tsub:1"):
		return _fail(label, "no se pudo elegir el Karmany")
	var visible := runtime.coordinator.encounter_resolver.get_visible_encounters_at(player.current_coord)
	_expect(visible.size() == 1 and visible[0].get_karmany_data() == top[1], label, "no quedó visible el Karmany elegido")
	var deck := runtime.get_karmany_pool_for_rank(KarmanyData.Rank.N1)
	_expect(deck[deck.size() - 2] == top[0] and deck[deck.size() - 1] == top[1], label, "las cartas miradas no fueron al fondo")
	print("F48.14 ESCENARIO | %s | %s visible" % [label, top[1].display_name])


func _karmany_entry_peek() -> void:
	var label := "N1-08 Entrada: mira la primera carta de Karmany N1 y la pone al fondo"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var runtime := authority.runtime
	_explore_onto(authority, player, "canonical_pending/n1_08_puente_de_musgo")
	authority.session._tile_choice = {}
	var top_before := runtime.karmany_deck_top(KarmanyData.Rank.N1, 1)[0]
	authority.session._explicit_human_action_depth += 1
	authority.session._on_tile_entered(player, _tile("canonical_pending/n1_08_puente_de_musgo"))
	authority.session._explicit_human_action_depth -= 1
	if not _submit(authority, "tsub:1"):
		return _fail(label, "no se ofreció arriba/fondo")
	_expect(runtime.karmany_deck_top(KarmanyData.Rank.N1, 1)[0] != top_before, label, "la carta siguió arriba")
	var calls := runtime.build_random_karmany_call_candidates(player)
	_expect(calls.size() == 2 and calls[0] == runtime.karmany_deck_top(KarmanyData.Rank.N1, 1)[0], label, "Llamar no toma las cartas de arriba del mazo")
	print("F48.14 ESCENARIO | %s | ok" % label)


func _guided_bond_payment() -> void:
	var label := "N1-13 uso posterior: vínculo guiado pagando de inmediato"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	for t in [MN, MR, EK, FA]:
		player.add_resource(t, 15)
	authority.runtime.coordinator.get_book_state(player.player_id).set_level(3)
	_explore_onto(authority, player, "canonical_pending/n1_13_refugio_menor")
	authority.session._tile_choice = {}
	authority.session._pending_human_choice_request = null
	var linked_before := player.get_linked_karmanys().size()
	var looked := authority.runtime.karmany_deck_top(KarmanyData.Rank.N1, 2)
	var pick_index := 0 if looked[0].has_payment_method() else 1
	if not looked[pick_index].has_payment_method():
		return _fail(label, "ninguno de los 2 Karmany de arriba admite pago (semilla)")
	if not _pick_interact(authority, "Vínculo guiado"):
		return _fail(label, "no se ofreció el vínculo guiado")
	if not _submit(authority, "tsub:%d" % pick_index):
		return _fail(label, "no se pudo elegir el Karmany")
	var bond_options: Array = _pending(authority).get("options", [])
	var pay := ""
	for row in bond_options:
		if String(row.label).ends_with("(pagar)"):
			pay = String(row.option_id)
	if pay.is_empty():
		return _fail(label, "no se ofreció pagar el vínculo %s" % str(bond_options.map(func(r): return r.label)))
	_submit(authority, pay)
	_drain(authority)
	_expect(player.get_linked_karmanys().size() == linked_before + 1, label, "no se vinculó el Karmany")
	# El turno ya pasó (2 acciones gastadas): se comprueba la marca de esa ronda.
	_expect(authority.session._tile_usage.has("guided|player_1|1"), label, "no se marcó el vínculo guiado de la ronda")
	print("F48.14 ESCENARIO | %s | Karmany %d→%d" % [label, linked_before, player.get_linked_karmanys().size()])


# Coloca un rival IA adyacente al jugador (fixture) y pasa a la ronda 2,
# porque el PvP no se abre en la ronda 1.
func _rival_adjacent(authority: KarmanyMatchAuthority, player: KarmanyPlayerState) -> KarmanyPlayerState:
	var runtime := authority.runtime
	var rival: KarmanyPlayerState = null
	for p in runtime.local_session.players:
		if runtime.ai_match_controller.is_ai_player(p.player_id):
			rival = p
			break
	for coord in runtime.board_state.get_existing_neighbors(player.current_coord):
		if runtime.board_state.is_revealed(coord) and runtime.board_state.get_occupying_unit_id(coord) == &"":
			if runtime._relocate_player(rival, coord):
				break
	runtime.local_session.turn_manager.current_round = 2
	return rival


func _tile_duel() -> void:
	var label := "N3-01 uso posterior: Duelo contra un rival adyacente"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_explore_onto(authority, player, "canonical_pending/n3_01_arena_de_ruinas")
	_drain(authority)
	var rival := _rival_adjacent(authority, player)
	authority.session._pending_human_choice_request = null
	if not _pick_interact(authority, "Iniciar Duelo"):
		return _fail(label, "no se ofreció el Duelo")
	if not _submit(authority, "tsub:0"):
		return _fail(label, "no se pudo elegir al rival")
	var stages := _drain(authority)
	_expect("\n".join(_logs).contains("Duelo desde loseta contra %s" % String(rival.player_id)), label, "no hubo Duelo")
	print("F48.14 ESCENARIO | %s | etapas=%s" % [label, str(stages)])


func _pvp_entry() -> void:
	var label := "N2-04 Entrada: +1 en el próximo PvP o, sin rival, roba 1 y descarta 1"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var session = authority.session
	var tile := _tile("canonical_pending/n2_04_atalaya_exterior")
	_explore_onto(authority, player, "canonical_pending/n1_15_taller_improvisado")
	authority.session._tile_choice = {}
	var hand_before := player.get_resonance_count()
	session._explicit_human_action_depth += 1
	session._on_tile_entered(player, tile)
	session._explicit_human_action_depth -= 1
	_drain(authority)
	_expect(player.get_resonance_count() == hand_before and "\n".join(_logs).contains("sin rival legal"), label, "sin rival debía robar 1 y descartar 1")
	_rival_adjacent(authority, player)
	session._explicit_human_action_depth += 1
	session._on_tile_entered(player, tile)
	session._explicit_human_action_depth -= 1
	_expect(session._take_pvp_entry_buff(player) == 1, label, "con rival no se guardó el +1 de PvP")
	print("F48.14 ESCENARIO | %s | ok" % label)


func _forge_explore() -> void:
	var label := "N3-02 al explorar: mira 3 Equipos y deja 1; craftea solo Avanzado/Ancestral"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_explore_onto(authority, player, "n3_02_forja_antigua")
	var options: Array = _pending(authority).get("options", [])
	var pick := ""
	for row in options:
		if String(row.label).begins_with("Mirar 3 Equipos"):
			pick = String(row.option_id)
	# Sin Avanzado pagable, mirar 3 Equipos es la única opción y se aplica directa.
	if not _first_option(authority).begins_with("tsub:") and (pick.is_empty() or not _submit(authority, pick)):
		return _fail(label, "no se ofreció mirar 3 Equipos")
	var forge_opts: Array = _pending(authority).get("options", [])
	var expected_choices: int = authority.runtime.coordinator.equipment_market.peek_draw(3).size() * authority.runtime.coordinator.equipment_market.get_visible_count()
	_expect(forge_opts.size() == expected_choices and expected_choices > 0, label, "se esperaban %d elecciones (hasta 3 cartas x huecos): %s" % [expected_choices, ""] + "%s" % str(forge_opts.map(func(o): return String(o.option_id) + " " + String(o.label))))
	_submit(authority, "tsub:0")
	for choice in authority.session._tile_craft_choices(player, true):
		_expect(not String(choice.label).is_empty(), label, "elección vacía")
	for v in authority.runtime.coordinator.equipment_market.get_visible():
		if v.rarity == KarmanyEquipmentData.Rarity.BASIC:
			for choice in authority.session._tile_craft_choices(player, true):
				_expect(not String(choice.label).contains(v.display_name), label, "la Forja ofreció craftear un Básico")
	print("F48.14 ESCENARIO | %s | ok" % label)


func _entry_peek_fallback() -> void:
	var label := "Entrada que mira loseta oculta sin ninguna adyacente: roba 1 y descarta 1"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	for coord in authority.runtime.board_state.get_existing_neighbors(player.current_coord):
		authority.runtime.board_state.set_revealed(coord, true)
	var options: Array = authority.session._legal_tile_options(player, "N1-12", "entry")
	_expect(options.size() == 1 and int(options[0].get("draw", 0)) == 1 and int(options[0].get("discard", 0)) == 1, label, "no se sustituyó por robar 1 y descartar 1: %s" % str(options))
	print("F48.14 ESCENARIO | %s | ok" % label)


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.14 [%s]: %s" % [label, message])

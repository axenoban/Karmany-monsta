extends Node

# F48.13 · Losetas tanda 2: revelar Bestia y combatirla (con premio de
# victoria), mirar/cambiar Equipo del mercado, craftear al explorar y FA de la
# Cueva, por el camino real del humano (router de elecciones).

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
	print("KARMANY MONSTA - F48.13 TILES SPECIAL")
	print("================================")
	_equip_pick()
	_equip_swap()
	_craft()
	_entry_peek()
	_reveal("N2-01 revela Bestia Media y combate", "n2_01_nido_de_bruma", false)
	_reveal("N3-03 revela Compleja: si gana +1 FA", "n3_03_cueva_de_cristal_ancestral", true)
	_crystal_fa()
	_sanctuary_entry()
	_b07_in_deck()
	if _failures.is_empty():
		print("F48.13 TILES SPECIAL OK - revelar y combatir, Equipo del mercado, crafteo, FA de la Cueva y B-07 en el mazo de Medias.")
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


func _equip_pick() -> void:
	var label := "N1-02 mira 2 Equipos y deja 1 en el mercado"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var market := authority.runtime.coordinator.equipment_market
	_explore_onto(authority, player, "n1_02_mina_pequena")
	if not _submit(authority, "tile:1"):
		return _fail(label, "no se pudo elegir mirar Equipo")
	var looked := market.peek_draw(2)
	var options: Array = _pending(authority).get("options", [])
	_expect(options.size() == 8 and _first_option(authority).begins_with("tsub:"), label, "se esperaban 8 elecciones (2 cartas x 4 huecos), hay %d" % options.size())
	var chosen := String(looked[1].equipment_id)
	var leaving: String = _visible_ids(authority)[2]
	if not _submit(authority, "tsub:6"):
		return _fail(label, "elección rechazada")
	var visible := _visible_ids(authority)
	_expect(visible[2] == chosen, label, "la carta elegida no ocupa el hueco (%s)" % str(visible))
	_expect(not visible.has(leaving) and market.contains_equipment_id(StringName(leaving)), label, "la carta que sale no volvió al mazo")
	_expect(market.get_visible_count() == 4, label, "el mercado no tiene 4 cartas")
	print("F48.13 ESCENARIO | %s | %s sustituye a %s" % [label, chosen, leaving])


func _equip_swap() -> void:
	var label := "N2-05 recolecta 2 MR y cambia 1 Equipo del mercado"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var market := authority.runtime.coordinator.equipment_market
	_explore_onto(authority, player, "n2_05_paso_de_cristal")
	var mr_before := player.get_resource(MR)
	if not _submit(authority, "tile:0"):
		return _fail(label, "no se pudo elegir la opción")
	var top := String(market.peek_draw(1)[0].equipment_id)
	_expect((_pending(authority).get("options", []) as Array).size() == 4, label, "se esperaban 4 huecos para cambiar")
	if not _submit(authority, "tsub:0"):
		return _fail(label, "elección rechazada")
	_expect(player.get_resource(MR) - mr_before == 2, label, "no recolectó 2 MR")
	_expect(_visible_ids(authority)[0] == top, label, "no se cambió la carta del mercado")
	print("F48.13 ESCENARIO | %s | entra %s" % [label, top])


func _craft() -> void:
	var label := "N1-04 craftea 1 Equipo básico sin gastar acción"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	for t in [MN, MR, EK]:
		player.add_resource(t, 8)
	var manager := authority.runtime.local_session.turn_manager
	var before_equipment := player.get_equipped_equipment().size()
	_explore_onto(authority, player, "n1_04_campamento_antiguo")
	var actions_before := manager.actions_remaining
	if not _submit(authority, "tile:0"):
		return _fail(label, "no se ofreció craftear (¿no hay básico visible?)")
	var options: Array = _pending(authority).get("options", [])
	_expect(not options.is_empty() and String(options[0].label).begins_with("Craftear"), label, "no se abrió la elección de Equipo")
	if not _submit(authority, "tsub:0"):
		return _fail(label, "crafteo rechazado")
	_expect(player.get_equipped_equipment().size() == before_equipment + 1, label, "no obtuvo el Equipo")
	_expect(manager.actions_remaining == actions_before, label, "el crafteo gastó una acción")
	print("F48.13 ESCENARIO | %s | Equipos %d" % [label, player.get_equipped_equipment().size()])


func _entry_peek() -> void:
	var label := "N1-04 Entrada: mira 1 Equipo y lo pone al fondo"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var market := authority.runtime.coordinator.equipment_market
	var top_before := String(market.peek_draw(1)[0].equipment_id)
	authority.session._explicit_human_action_depth += 1
	authority.session._on_tile_entered(player, _tile("n1_04_campamento_antiguo"))
	authority.session._explicit_human_action_depth -= 1
	var options: Array = _pending(authority).get("options", [])
	_expect(options.size() == 2, label, "se esperaban 2 elecciones (arriba/fondo), hay %d" % options.size())
	if not _submit(authority, "tsub:1"):
		return _fail(label, "elección rechazada")
	_expect(String(market.peek_draw(1)[0].equipment_id) != top_before, label, "la carta siguió arriba")
	print("F48.13 ESCENARIO | %s | ok" % label)


func _reveal(label: String, file: String, force_win: bool) -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var manager := authority.runtime.local_session.turn_manager
	_explore_onto(authority, player, file)
	var actions_before := manager.actions_remaining
	var fa_before := player.get_resource(FA)
	if not _submit(authority, "tile:0"):
		return _fail(label, "no se pudo elegir revelar")
	var beast := authority.runtime.board_state.get_beast(player.current_coord)
	if beast == null:
		return _fail(label, "no apareció la Bestia")
	if force_win:
		var weak := beast.beast_data.duplicate(true) as KarmanyBeastData
		weak.base_defense = 1
		beast.beast_data = weak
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
			_fail(label, "elección de combate rechazada %s" % str(selected))
			break
	var all_logs := "\n".join(_logs)
	_expect(all_logs.contains("Combatir Bestia revelada"), label, "no hubo combate contra la Bestia revelada")
	_expect(manager.actions_remaining == actions_before or manager.get_active_player() != player, label, "el combate gastó una acción del turno (%d→%d)" % [actions_before, manager.actions_remaining])
	if force_win:
		_expect(player.get_resource(FA) - fa_before >= 1 and all_logs.contains("premio por vencer"), label, "no recibió +1 FA por vencer")
	print("F48.13 ESCENARIO | %s | %s | etapas=%s" % [label, String(beast.beast_data.beast_id), str(stages)])


func _crystal_fa() -> void:
	var label := "N3-03 recolecta 1 FA (máximo 1 por ronda)"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_explore_onto(authority, player, "n3_03_cueva_de_cristal_ancestral")
	var fa_before := player.get_resource(FA)
	if not _submit(authority, "tile:1"):
		return _fail(label, "no se pudo elegir FA")
	_expect(player.get_resource(FA) - fa_before == 1, label, "no obtuvo 1 FA")
	var options: Array = authority.session._legal_tile_options(player, "N3-03", "explore")
	var has_fa := false
	for option in options:
		has_fa = has_fa or option.has("fa_tile")
	_expect(not has_fa, label, "el FA siguió disponible en la misma ronda")
	print("F48.13 ESCENARIO | %s | ok" % label)


func _drain_hand(authority: KarmanyMatchAuthority) -> PackedStringArray:
	var stages: PackedStringArray = []
	for _step in range(6):
		var choice := _pending(authority)
		if choice.is_empty() or int(choice.get("kind", -1)) == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		stages.append(String(options[0].option_id).get_slice(":", 0))
		var selected: Array[StringName] = []
		for index in range(mini(int(choice.get("required_count", 1)), options.size())):
			selected.append(StringName(options[index].option_id))
		if not authority.submit_choice(&"player_1", int(choice.kind), selected):
			break
	return stages


func _sanctuary_entry() -> void:
	var label := "L-01 Entrada: Sintonizar gratis la primera vez; después roba 1 y descarta 1"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var aeterna := authority.runtime.coordinator.aeterna_state
	var sanctuary := _tile("l_01_santuario_de_aeterna")
	var hand_before := player.get_resonance_count()
	authority.session._explicit_human_action_depth += 1
	authority.session._on_tile_entered(player, sanctuary)
	authority.session._explicit_human_action_depth -= 1
	var stages := _drain_hand(authority)
	_expect(aeterna.has_used_aeterna_sync(player.player_id), label, "no se registró Sintonizar")
	_expect(player.get_resonance_count() - hand_before == 1, label, "Sintonizar debía dejar +1 en mano (roba 3, conserva 1), quedó %+d" % (player.get_resonance_count() - hand_before))
	_expect(stages.has("hand"), label, "no se pidió elegir los descartes %s" % str(stages))
	hand_before = player.get_resonance_count()
	authority.session._explicit_human_action_depth += 1
	authority.session._on_tile_entered(player, sanctuary)
	authority.session._explicit_human_action_depth -= 1
	_drain_hand(authority)
	_expect(player.get_resonance_count() == hand_before, label, "la segunda Entrada debía robar 1 y descartar 1")
	_expect("\n".join(_logs).contains("Santuario (Entrada): roba 1 y descarta 1"), label, "falta la bonificación tras Sintonizar")
	print("F48.13 ESCENARIO | %s | etapas=%s" % [label, str(stages)])


func _b07_in_deck() -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var deck := authority.runtime.get_beast_deck_for_tier(KarmanyBeastData.Tier.MEDIUM)
	_expect(deck != null and not deck.is_empty(), "B-07", "no hay mazo de Bestias Medias")
	print("F48.13 UNIDADES | mazo de Medias con %d carta(s)" % (deck.get_draw_count() if deck != null else 0))


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.13 [%s]: %s" % [label, message])

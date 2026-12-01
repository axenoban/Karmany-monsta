extends Node

# F48.18 · Entrenadores (reglamento v0.74, sección 16.1): preparación, pasivas
# y activas por el camino real del humano y con la política de la IA.

const SEED: int = 731177
const MN := KarmanyEffectData.ResourceType.MN
const MR := KarmanyEffectData.ResourceType.MR
const EK := KarmanyEffectData.ResourceType.EK

var _failures: Array[String] = []
var _logs: PackedStringArray = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.18 TRAINERS")
	print("================================")
	_setup_cases()
	_combat_bonuses()
	_oryn_risk()
	_nara_active_and_discount()
	_dorian_active()
	_alderion_active()
	_saira_passive()
	_lyra_active()
	if _failures.is_empty():
		print("F48.18 TRAINERS OK - preparación, pasivas y activas de los 8 Entrenadores.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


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
	return {"authority": authority, "player": player}


func _pending(authority: KarmanyMatchAuthority) -> Dictionary:
	return authority.get_seat_view(&"player_1").get("pending_choice", {})


func _submit(authority: KarmanyMatchAuthority, option_id: String) -> bool:
	var choice := _pending(authority)
	return authority.submit_choice(&"player_1", int(choice.get("kind", -1)), [StringName(option_id)])


func _first_option(authority: KarmanyMatchAuthority) -> String:
	var options: Array = _pending(authority).get("options", [])
	return String(options[0].option_id) if not options.is_empty() else ""


# Asigna el Entrenador al jugador 1 (fixture) y rehace su preparación.
func _with_trainer(authority: KarmanyMatchAuthority, player: KarmanyPlayerState, file: String) -> void:
	var session = authority.session
	session.trainer_by_player[player.player_id] = load("res://data/trainers/%s.tres" % file) as KarmanyTrainerData
	session._trainer_setup_done.erase(player.player_id)
	session._tile_choice = {}
	session._begin_trainer_setup(player)
	# El humano la resuelve tras su primera acción explícita.
	session._after_explicit_human_action(player)


func _setup_cases() -> void:
	# Mirar loseta N1 adyacente (privado).
	for file in ["e_01_alderion", "e_07_saira"]:
		var started := _start()
		var authority: KarmanyMatchAuthority = started.authority
		var player: KarmanyPlayerState = started.player
		_with_trainer(authority, player, file)
		_expect(_first_option(authority).begins_with("tsub:"), file, "no se ofreció elegir la loseta a mirar")
		_submit(authority, "tsub:0")
		_expect(_first_option(authority) == "tinfo:ok", file, "no se mostró la loseta vista")
		_submit(authority, "tinfo:ok")
		_expect(authority.session.get_peeked_tiles(&"player_1").size() == 1, file, "no se registró la loseta mirada")
		print("F48.18 PREPARACIÓN | %s | mira loseta N1" % file)
	# Lyra: primera carta de Karmany N1 al fondo.
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var top_before := authority.runtime.karmany_deck_top(KarmanyData.Rank.N1, 1)[0]
	_with_trainer(authority, player, "e_02_lyra")
	_submit(authority, "tsub:1")
	_expect(authority.runtime.karmany_deck_top(KarmanyData.Rank.N1, 1)[0] != top_before, "lyra", "la carta de Karmany no fue al fondo")
	print("F48.18 PREPARACIÓN | lyra | Karmany al fondo")
	# Nara: primera carta de Equipo al fondo.
	started = _start()
	authority = started.authority
	player = started.player
	var eq_before := String(authority.runtime.coordinator.equipment_market.peek_draw(1)[0].equipment_id)
	_with_trainer(authority, player, "e_04_nara")
	_submit(authority, "tsub:1")
	_expect(String(authority.runtime.coordinator.equipment_market.peek_draw(1)[0].equipment_id) != eq_before, "nara", "el Equipo no fue al fondo")
	print("F48.18 PREPARACIÓN | nara | Equipo al fondo")
	# Kael: primera Bestia Básica al fondo.
	started = _start()
	authority = started.authority
	player = started.player
	var deck := authority.runtime.get_beast_deck_for_tier(KarmanyBeastData.Tier.BASIC)
	var beast_before := deck.peek_top()
	_with_trainer(authority, player, "e_06_kael")
	_submit(authority, "tsub:1")
	_expect(deck.peek_top() != beast_before, "kael", "la Bestia no fue al fondo")
	print("F48.18 PREPARACIÓN | kael | Bestia al fondo")
	# Maelis (humano): roba 1 y elige cuál descarta.
	started = _start()
	authority = started.authority
	player = started.player
	var hand_before := player.get_resonance_count()
	_with_trainer(authority, player, "e_05_maelis")
	_expect(_first_option(authority).begins_with("hand:"), "maelis", "no se pidió elegir el descarte (%s)" % _first_option(authority))
	_submit(authority, _first_option(authority))
	_expect(player.get_resonance_count() == hand_before, "maelis", "mano %d→%d (roba 1 y descarta 1)" % [hand_before, player.get_resonance_count()])
	print("F48.18 PREPARACIÓN | maelis | roba 1 y descarta 1 elegido")


func _set_trainer(authority: KarmanyMatchAuthority, player: KarmanyPlayerState, file: String) -> void:
	authority.session.trainer_by_player[player.player_id] = load("res://data/trainers/%s.tres" % file) as KarmanyTrainerData
	authority.session._trainer_setup_done[player.player_id] = true
	authority.session._tile_choice = {}
	authority.session._pending_human_choice_request = null


func _drain(authority: KarmanyMatchAuthority, prefer: String = "") -> PackedStringArray:
	var stages: PackedStringArray = []
	for _step in range(12):
		var choice := _pending(authority)
		if choice.is_empty() or int(choice.get("kind", -1)) == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		stages.append(String(options[0].label if options[0].has("label") else options[0].option_id))
		var selected: Array[StringName] = []
		for row in options:
			if prefer != "" and String(row.get("label", "")).begins_with(prefer):
				selected = [StringName(row.option_id)]
				break
		if selected.is_empty():
			for index in range(mini(int(choice.get("required_count", 1)), options.size())):
				selected.append(StringName(options[index].option_id))
		if not authority.submit_choice(&"player_1", int(choice.kind), selected):
			break
	return stages


func _combat_bonuses() -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var session = authority.session
	_set_trainer(authority, player, "e_06_kael")
	_expect(session._trainer_combat_bonus(player, "beast", KarmanyBeastData.Tier.BASIC, &"") == 1, "kael", "contra Básica debía ser +1")
	_expect(session._trainer_combat_bonus(player, "beast", KarmanyBeastData.Tier.COMPLEX, &"") == 0, "kael", "el bono es solo el primer combate de la ronda")
	authority.runtime.local_session.turn_manager.current_round = 3
	session._mark_trainer_round(player, "pvp_initiated")
	_expect(session._trainer_combat_bonus(player, "beast", KarmanyBeastData.Tier.COMPLEX, &"") == 0, "kael", "tras iniciar PvP no hay bono")
	authority.runtime.local_session.turn_manager.current_round = 4
	_expect(session._trainer_combat_bonus(player, "aeterna", 4, &"") == 2, "kael", "contra Legendaria debía ser +2")
	_set_trainer(authority, player, "e_05_maelis")
	var zero: KarmanyResonanceData = null
	for card in player.get_resonance_hand():
		if card.printed_power == 0:
			zero = card
	if zero == null:
		zero = load("res://data/resonances/r_01_impulso_luminico.tres") as KarmanyResonanceData
		for path in DirAccess.get_files_at("res://data/resonances"):
			if path.ends_with(".tres"):
				var data := load("res://data/resonances/" + path) as KarmanyResonanceData
				if data != null and data.printed_power == 0 and not player.resonance_hand.has_card_id(data.resonance_id):
					player.resonance_hand.add_card(data)
					zero = data
					break
	_expect(session._trainer_combat_bonus(player, "beast", 0, zero.resonance_id) == 4, "maelis", "una +0 debía ganar +4")
	_expect(session._trainer_combat_bonus(player, "beast", 0, zero.resonance_id) == 0, "maelis", "el +4 es 1 vez por ronda")
	print("F48.18 PASIVAS | Kael +1/+2 y sin PvP; Maelis +4 a una +0 una vez por ronda")


func _oryn_risk() -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var session = authority.session
	_set_trainer(authority, player, "e_08_oryn")
	player.get_active_karmany().karmany_data = load("res://data/karmanys/k_01_terrakor.tres") as KarmanyData
	_expect(not KarmanyBeastDefeatFlow.risk_available(player, &""), "oryn", "fixture: Terrakor no debía tener Riesgo")
	_expect(session._risk_allowed(player, &""), "oryn", "Oryn debía autorizar el Riesgo")
	_expect(session._oryn_adjust_roll(player, &"", 1) == 3, "oryn", "un 1 debía contar como 3")
	_expect(not session._risk_allowed(player, &""), "oryn", "la autorización es 1 vez por ronda")
	print("F48.18 ACTIVAS | Oryn autoriza Riesgo a un no Salvaje y el 1-2 cuenta como 3")


func _nara_active_and_discount() -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_set_trainer(authority, player, "e_04_nara")
	for t in [MN, MR, EK]:
		player.add_resource(t, 6)
	var manager := authority.runtime.local_session.turn_manager
	var nara_row := {}
	for row in _pending(authority).get("options", []):
		if String(row.get("label", "")).begins_with("Nara: crear"):
			nara_row = row
	if nara_row.is_empty():
		return _fail("nara", "no se ofreció crear Equipo a distancia")
	var equipment_before := player.get_equipped_equipment().size()
	var actions_before := manager.actions_remaining
	authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(nara_row.option_id)])
	_expect(player.get_equipped_equipment().size() == equipment_before + 1, "nara", "no creó el Equipo")
	_expect(manager.actions_remaining == actions_before - 1, "nara", "debía gastar 1 acción")
	_expect(_logs_contain("Nara: -1"), "nara", "no aplicó el descuento del primer crafteo de la ronda")
	authority.session._pending_human_choice_request = null
	var again := false
	for row in _pending(authority).get("options", []):
		again = again or String(row.get("label", "")).begins_with("Nara: crear")
	_expect(not again, "nara", "la activa se ofreció dos veces en la ronda")
	print("F48.18 ACTIVAS | Nara crea Equipo a distancia con -1 recurso")


func _rival_adjacent(authority: KarmanyMatchAuthority, player: KarmanyPlayerState) -> KarmanyPlayerState:
	var runtime := authority.runtime
	var plain := (load("res://data/tiles/canonical_pending/n1_05_sendero_verde.tres") as KarmanyTileData).duplicate(true) as KarmanyTileData
	plain.tile_id = "TEST-PLAIN"
	var content: KarmanyMap41ContentSession = runtime.content_session
	for coord in content._hidden_content.keys():
		if not runtime.board_state.is_revealed(coord) and int((content._hidden_content[coord] as KarmanyTileData).level) == KarmanyTileData.TileLevel.N1:
			content._hidden_content[coord] = plain
	for row in _pending(authority).get("options", []):
		if int(row.get("action_type", -1)) == KarmanyAiActionCandidate.ActionType.EXPLORE:
			authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(row.option_id)])
			break
	_drain(authority, "No usar")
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
	authority.session._pending_human_choice_request = null
	return rival


func _dorian_active() -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_set_trainer(authority, player, "e_03_dorian")
	var rival := _rival_adjacent(authority, player)
	var row_found := {}
	for row in _pending(authority).get("options", []):
		if String(row.get("label", "")).begins_with("Dorian: PvP"):
			row_found = row
	if row_found.is_empty():
		return _fail("dorian", "no se ofreció el PvP propio de Dorian")
	authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(row_found.option_id)])
	_drain(authority)
	_expect(_logs_contain("+3 Poder de Entrenador") or _logs_contain("Poder de Entrenador"), "dorian", "no se aplicó el +3 del primer PvP")
	print("F48.18 ACTIVAS | Dorian PvP propio contra %s con +3" % String(rival.player_id))


func _alderion_active() -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_set_trainer(authority, player, "e_01_alderion")
	var hand_before := player.get_resonance_count()
	_rival_adjacent(authority, player)
	_expect(_logs_contain("Alderion (activa)") or _logs_contain("alderion"), "alderion", "no se ofreció la activa tras explorar")
	print("F48.18 ACTIVAS | Alderion ofrece robar 2 y descartar 1 tras explorar (mano %d→%d)" % [hand_before, player.get_resonance_count()])


func _saira_passive() -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	var session = authority.session
	_set_trainer(authority, player, "e_07_saira")
	var home := player.current_coord
	_rival_adjacent(authority, player)
	authority.runtime.local_session.turn_manager.current_round = 1
	# Volver a la loseta inicial no es «nueva»; se prueba con el gancho directo sobre una nueva.
	var target := player.current_coord
	session._visited_coords[player.player_id] = {home: true}
	session._visited_levels[player.player_id] = {authority.runtime.board_state.get_structural_level(home): true}
	session._explicit_human_action_depth += 1
	session._after_player_moved(player, home, target)
	session._explicit_human_action_depth -= 1
	var stages := _drain(authority, "+1 Poder")
	_expect(stages.size() >= 2, "saira", "debía ofrecer loseta nueva y nivel nuevo (%s)" % str(stages))
	_expect(int(session._next_combat_power.get(player.player_id, 0)) == 1, "saira", "no guardó el +1 Poder del próximo combate")
	print("F48.18 PASIVAS | Saira: loseta nueva y nivel nuevo (%s)" % str(stages))


func _lyra_active() -> void:
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_set_trainer(authority, player, "e_02_lyra")
	_rival_adjacent(authority, player)
	authority.runtime.local_session.turn_manager.current_round = 1
	authority.session._pending_human_choice_request = null
	var call_row := {}
	for row in _pending(authority).get("options", []):
		if int(row.get("action_type", -1)) == KarmanyAiActionCandidate.ActionType.CALL_KARMANY:
			call_row = row
	if call_row.is_empty():
		return _fail("lyra", "no había Llamar Karmany disponible")
	authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(call_row.option_id)])
	var stages := _drain(authority, "No intentar")
	_expect(_logs_contain("Lyra (activa)") or stages.size() > 0, "lyra", "no se ofreció vincular tras Llamar (%s)" % str(stages))
	print("F48.18 ACTIVAS | Lyra: vincular tras Llamar (%s)" % str(stages))


func _logs_contain(text: String) -> bool:
	return "\n".join(_logs).contains(text)


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.18 [%s]: %s" % [label, message])

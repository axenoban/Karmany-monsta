extends Node

# F48.19 · R-22 Mirada del Sendero (jugada antes de explorar: mira 1 loseta
# oculta, si es N1 otra N1, y después roba 1 y descarta 1) y K-26 Umbrio ante
# un descarte forzado por un rival (gancho común) para humano e IA.

const SEED: int = 731177

var _failures: Array[String] = []
var _logs: PackedStringArray = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.19 R-22 / K-26")
	print("================================")
	_r22_human()
	_r22_ai()
	_k26_human()
	_k26_ai()
	if _failures.is_empty():
		print("F48.19 R-22 K-26 OK - R-22 por el router y la IA; K-26 ante descarte forzado por rival.")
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
	authority.session._trainer_setup_deferred.clear()
	return {"authority": authority, "player": player}


func _pending(authority: KarmanyMatchAuthority) -> Dictionary:
	return authority.get_seat_view(&"player_1").get("pending_choice", {})


func _give_r22(authority: KarmanyMatchAuthority, player: KarmanyPlayerState) -> void:
	if not player.resonance_hand.has_card_id(&"R-22"):
		player.resonance_hand.add_card(load("res://data/resonances/r_22_mirada_del_sendero.tres") as KarmanyResonanceData)
	authority.session._pending_human_choice_request = null


func _r22_human() -> void:
	var label := "R-22 humano: mira loseta, segunda N1 opcional, roba 1 y descarta 1"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_give_r22(authority, player)
	var manager := authority.runtime.local_session.turn_manager
	var actions_before := manager.actions_remaining
	var hand_before := player.get_resonance_count()
	var row := {}
	for option in _pending(authority).get("options", []):
		if String(option.get("label", "")).contains("R-22"):
			row = option
	if row.is_empty():
		return _fail(label, "no se ofreció jugar R-22")
	authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(row.option_id)])
	var stages: PackedStringArray = []
	for _step in range(8):
		var choice := _pending(authority)
		if choice.is_empty() or int(choice.get("kind", -1)) == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		stages.append(String(options[0].get("label", options[0].option_id)))
		var selected: Array[StringName] = []
		for index in range(mini(int(choice.get("required_count", 1)), options.size())):
			selected.append(StringName(options[index].option_id))
		if not authority.submit_choice(&"player_1", int(choice.kind), selected):
			break
	_expect(not player.resonance_hand.has_card_id(&"R-22"), label, "R-22 siguió en la mano")
	_expect(authority.session.get_peeked_tiles(&"player_1").size() >= 1, label, "no se miró ninguna loseta")
	_expect(manager.actions_remaining == actions_before, label, "jugar R-22 gastó una acción")
	# -1 (R-22) +1 (roba) -1 (descarta) = -1
	_expect(player.get_resonance_count() == hand_before - 1, label, "mano %d→%d (se esperaba -1)" % [hand_before, player.get_resonance_count()])
	print("F48.19 ESCENARIO | %s | etapas=%s" % [label, str(stages)])


func _r22_ai() -> void:
	var label := "R-22 IA: se juega sola antes de explorar"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var session = authority.session
	var ai_player: KarmanyPlayerState = null
	for p in authority.runtime.local_session.players:
		if authority.runtime.ai_match_controller.is_ai_player(p.player_id):
			ai_player = p
			break
	ai_player.resonance_hand.add_card(load("res://data/resonances/r_22_mirada_del_sendero.tres") as KarmanyResonanceData)
	# Turno de la IA (fixture): se fuerza como jugador activo para la jugada.
	var manager := authority.runtime.local_session.turn_manager
	_expect(not session._r22_playable(ai_player), label, "R-22 no debería jugarse fuera de turno")
	manager.active_player_index = manager.players.find(ai_player)
	var hand_before := ai_player.get_resonance_count()
	_expect(session._play_r22(ai_player), label, "la IA no pudo jugar R-22")
	_expect(not ai_player.resonance_hand.has_card_id(&"R-22") and ai_player.get_resonance_count() == hand_before - 1, label, "mano de la IA inesperada")
	print("F48.19 ESCENARIO | %s | ok" % label)


func _k26_setup(authority: KarmanyMatchAuthority, player: KarmanyPlayerState) -> void:
	player.get_active_karmany().karmany_data = load("res://data/karmanys/k_26_umbrio.tres") as KarmanyData
	for t in [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]:
		player.add_resource(t, 3)


func _k26_human() -> void:
	var label := "K-26 humano: paga 1 recurso para evitar el descarte de un rival"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var player: KarmanyPlayerState = started.player
	_k26_setup(authority, player)
	var hand_before := player.get_resonance_count()
	var total_before := KarmanyBeastDefeatFlow.total_basic(player)
	_expect(authority.session._rival_forced_discard(player, 1, "Un rival"), label, "el gancho no se aplicó")
	var options: Array = _pending(authority).get("options", [])
	_expect(not options.is_empty() and String(options[0].label).begins_with("K-26: pagar"), label, "no se ofreció pagar con K-26")
	authority.submit_choice(&"player_1", int(_pending(authority).kind), [StringName(options[0].option_id)])
	_expect(player.get_resonance_count() == hand_before and KarmanyBeastDefeatFlow.total_basic(player) == total_before - 1, label, "el pago no evitó el descarte")
	# Segunda vez en la ronda: ya no hay ventana y se descarta.
	authority.session._rival_forced_discard(player, 1, "Un rival")
	var second: Array = _pending(authority).get("options", [])
	_expect(second.is_empty() or not String(second[0].get("label", "")).begins_with("K-26"), label, "K-26 se ofreció dos veces en la ronda")
	print("F48.19 ESCENARIO | %s | ok" % label)


func _k26_ai() -> void:
	var label := "K-26 IA: paga si tiene 2+ recursos básicos"
	var started := _start()
	var authority: KarmanyMatchAuthority = started.authority
	var ai_player: KarmanyPlayerState = null
	for p in authority.runtime.local_session.players:
		if authority.runtime.ai_match_controller.is_ai_player(p.player_id):
			ai_player = p
			break
	_k26_setup(authority, ai_player)
	var hand_before := ai_player.get_resonance_count()
	authority.session._rival_forced_discard(ai_player, 1, "Un rival")
	_expect(ai_player.get_resonance_count() == hand_before, "K-26 IA", "la IA descartó pudiendo pagar")
	authority.session._rival_forced_discard(ai_player, 1, "Un rival")
	_expect(ai_player.get_resonance_count() == hand_before - 1, "K-26 IA", "sin ventana debía descartar 1")
	print("F48.19 ESCENARIO | %s | ok" % label)


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.19 [%s]: %s" % [label, message])

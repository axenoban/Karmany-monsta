extends Node

# F48.2 · Consecuencias de derrota contra Bestia: B-01, B-07, B-15, B-22 (descarte
# de recursos a elección y carta de la mano), K-02 (evitar retroceso o reducir la
# pérdida), K-26 (pagar 1 recurso para evitar el descarte de carta, una vez por
# ronda) y R-13 (si pierdes, no retrocedes). Cubre la política de la IA y la
# secuencia de decisiones humanas por el router (la misma que usa la red).

const SEED: int = 482201

var _failures: Array[String] = []
var runtime: KarmanyMultiAiAlphaRuntime = null
var session: KarmanyFullMatchSession = null
var router := KarmanyPhase46ChoiceRouter.new()


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.2 BEAST DEFEAT TEST")
	print("================================")
	_test_data_and_controller()
	if _start():
		_test_ai_resolution()
		_test_human_sequence()
		_test_k26()
	print("")
	if _failures.is_empty():
		print("F48.2 BEAST DEFEAT OK - descartes a elección (B-01/B-07/B-15/B-22), K-02, K-26 y R-13 para humano e IA.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _test_data_and_controller() -> void:
	var expected := {"b_01_garravol": ["discard_2_basic_resources_choice"], "b_07_terranuk": ["discard_2_basic_resources_choice"],
		"b_15_vermis_de_cristal": ["discard_2_basic_resources_choice", "discard_1_card_choice"], "b_22_custodio_del_santuario": ["discard_3_basic_resources_choice"]}
	for file in expected.keys():
		var beast := load("res://data/beasts/%s.tres" % file) as KarmanyBeastData
		_expect(beast != null and Array(beast.defeat_consequence_ids) == expected[file], "%s: consecuencias de derrota inesperadas." % file)
	var r13 := load("res://data/resonances/r_13_defensa_instintiva.tres") as KarmanyResonanceData
	var r01 := load("res://data/resonances/r_01_impulso_luminico.tres") as KarmanyResonanceData
	_expect(KarmanyBeastCombatIntegrationController._prevents_retreat_on_loss(r13), "R-13 no evita el retroceso.")
	_expect(not KarmanyBeastCombatIntegrationController._prevents_retreat_on_loss(r01), "Una Resonancia sin la condición evitó el retroceso.")


func _start() -> bool:
	KarmanyAbilityRuntimeService.clear_test_tracking()
	runtime = KarmanyMultiAiAlphaRuntime.new()
	session = KarmanyFullMatchSession.new()
	session.verbose_console_output = false
	var extra: Array[StringName] = []
	if not (runtime.configure_new(4, SEED, &"player_1", extra) and session.configure(runtime) and session.start_playing()):
		_fail("No se pudo iniciar la partida.")
		return false
	router.configure(session)
	return true


func _active() -> KarmanyPlayerState:
	return runtime.local_session.turn_manager.get_active_player()


func _defeat(loss: int, card: int) -> KarmanyBeastCombatResult:
	var result := KarmanyBeastCombatResult.new()
	result.status = KarmanyBeastCombatResult.Status.RESOLVED
	result.combat_result = KarmanyCombatResult.new()
	result.combat_result.status = KarmanyCombatResult.Status.RESOLVED
	result.combat_result.outcome = KarmanyCombatResult.Outcome.DEFEAT
	result.retreat_required = true
	result.basic_resource_loss_original = loss
	result.basic_resource_loss_pending = loss
	result.basic_resource_loss_consequence_id = &"discard_2_basic_resources_choice"
	result.card_discard_pending = card
	return result


func _set_karmany(player: KarmanyPlayerState, path: String) -> void:
	player.get_active_karmany().karmany_data = load(path) as KarmanyData


func _set_resources(player: KarmanyPlayerState, mn: int, mr: int, ek: int) -> void:
	for pair in [[KarmanyEffectData.ResourceType.MN, mn], [KarmanyEffectData.ResourceType.MR, mr], [KarmanyEffectData.ResourceType.EK, ek]]:
		player.add_resource(pair[0], int(pair[1]) - player.get_resource(pair[0]))


func _basic(player: KarmanyPlayerState) -> Array[int]:
	return [player.get_resource(KarmanyEffectData.ResourceType.MN), player.get_resource(KarmanyEffectData.ResourceType.MR), player.get_resource(KarmanyEffectData.ResourceType.EK)]


func _test_ai_resolution() -> void:
	var player := _active()
	# IA: descarta del recurso más abundante; sin Karmany especial retrocede.
	_set_karmany(player, "res://data/karmanys/k_01_terrakor.tres")
	_set_resources(player, 1, 3, 1)
	var result := _defeat(2, 1)
	var hand_before := player.get_resonance_count()
	var coord_before := player.current_coord
	session._resolve_beast_defeat(player, result)
	_expect(_basic(player) == [1, 1, 1], "IA: descarte de recursos inesperado %s." % str(_basic(player)))
	_expect(player.get_resonance_count() == maxi(hand_before - 1, 0), "IA: no descartó la carta de la mano.")
	_expect(result.basic_resource_loss_pending == 0 and result.card_discard_pending == 0, "IA: quedaron consecuencias pendientes.")
	print("F48.2 IA | recursos %s | mano %d→%d | retrocede %s→%s" % [str(_basic(player)), hand_before, player.get_resonance_count(), str(coord_before), str(player.current_coord)])
	# Pérdida mayor que lo disponible: se limita a lo que hay.
	_set_resources(player, 0, 1, 0)
	var short := _defeat(3, 0)
	short.retreat_required = false
	session._resolve_beast_after_combat(player, short)
	_expect(_basic(player) == [0, 0, 0] and short.basic_resource_loss_pending == 0, "IA: la pérdida no se limitó a lo disponible.")
	# K-02 en la IA: reduce la pérdida en 2.
	_set_karmany(player, "res://data/karmanys/k_02_aquaris.tres")
	_set_resources(player, 2, 2, 2)
	var k02 := _defeat(3, 0)
	session._resolve_beast_after_combat(player, k02)
	_expect(KarmanyBeastDefeatFlow.total_basic(player) == 5 and k02.basic_resource_loss_reduction == 2, "IA K-02: no redujo la pérdida en 2.")


func _test_human_sequence() -> void:
	var player := _active()
	_set_karmany(player, "res://data/karmanys/k_02_aquaris.tres")
	_set_resources(player, 3, 0, 2)
	session._explicit_human_beast_in_progress = true
	var result := _defeat(2, 1)
	session._resolve_beast_defeat(player, result)
	session._explicit_human_beast_in_progress = false
	# 1) K-02 con ambas alternativas: decisión explícita.
	var choice := router.get_pending_choice()
	_expect(int(choice.get("kind", -1)) == KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT and (choice.options as Array).size() == 2, "Humano: falta la elección de K-02.")
	_expect(session.build_human_action_choice_request() == null, "Humano: se ofrecieron acciones con una consecuencia pendiente.")
	_expect(router.resolve_choice(KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, [&"k02:avoid_retreat"]), "Humano: no se aplicó K-02.")
	# 2) Recursos: 2 a elección, con repetición permitida.
	choice = router.get_pending_choice()
	_expect(bool(choice.get("allow_repeated_options", false)) and int(choice.get("required_count", 0)) == 2, "Humano: falta la elección de recursos.")
	_expect(not router.resolve_choice(KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, [StringName("res:%d" % KarmanyEffectData.ResourceType.EK)]), "Humano: aceptó menos recursos de los debidos.")
	var picks: Array[StringName] = [StringName("res:%d" % KarmanyEffectData.ResourceType.EK), StringName("res:%d" % KarmanyEffectData.ResourceType.EK)]
	_expect(router.resolve_choice(KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, picks), "Humano: no se aplicó el descarte elegido.")
	_expect(_basic(player) == [3, 0, 0], "Humano: no se respetó la elección de recursos %s." % str(_basic(player)))
	# 3) Carta: elige una concreta de su mano.
	choice = router.get_pending_choice()
	var hand := player.get_resonance_hand()
	if hand.is_empty():
		_expect(choice.is_empty(), "Humano: se pidió carta sin mano.")
	else:
		var target := hand[hand.size() - 1].resonance_id
		_expect(router.resolve_choice(KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, [StringName("card:%s" % String(target))]), "Humano: no se descartó la carta elegida.")
		_expect(not player.resonance_hand.has_card_id(target), "Humano: la carta elegida sigue en la mano.")
	_expect(router.get_pending_choice().get("kind", -1) != KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, "Humano: la secuencia no terminó.")
	_expect(not result.retreat_required and result.retreat_prevented_by == &"K-02", "Humano: K-02 no evitó el retroceso.")


func _test_k26() -> void:
	var player := _active()
	_set_karmany(player, "res://data/karmanys/k_26_umbrio.tres")
	_set_resources(player, 1, 1, 0)
	var manager := runtime.local_session.turn_manager
	_expect(KarmanyBeastDefeatFlow.k26_available(player, manager.current_round, manager.get_instance_id()), "K-26 no disponible con recursos.")
	session._explicit_human_beast_in_progress = true
	var result := _defeat(0, 1)
	session._resolve_beast_defeat(player, result)
	session._explicit_human_beast_in_progress = false
	if player.get_resonance_hand().is_empty():
		return
	var choice := router.get_pending_choice()
	var ids: Array = (choice.get("options", []) as Array).map(func(o: Dictionary) -> String: return String(o.option_id))
	_expect(ids.has("k26:pay:%d" % KarmanyEffectData.ResourceType.MN) and ids.has("k26:decline"), "K-26: faltan las opciones de pagar o descartar %s." % str(ids))
	var hand_before := player.get_resonance_count()
	_expect(router.resolve_choice(KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, [StringName("k26:pay:%d" % KarmanyEffectData.ResourceType.MN)]), "K-26: no se pudo pagar.")
	_expect(player.get_resonance_count() == hand_before and _basic(player) == [0, 1, 0], "K-26: el pago no evitó el descarte.")
	_expect(not KarmanyBeastDefeatFlow.k26_available(player, manager.current_round, manager.get_instance_id()), "K-26: se pudo usar dos veces en la ronda.")
	# Segunda derrota en la misma ronda: ya no se ofrece K-26, va directo a carta.
	session._explicit_human_beast_in_progress = true
	session._resolve_beast_defeat(player, _defeat(0, 1))
	session._explicit_human_beast_in_progress = false
	var second := router.get_pending_choice()
	var second_ids: Array = (second.get("options", []) as Array).map(func(o: Dictionary) -> String: return String(o.option_id))
	_expect(not second_ids.is_empty() and second_ids.all(func(i: String) -> bool: return i.begins_with("card:")), "K-26: se ofreció de nuevo en la misma ronda.")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("F48.2 TEST ERROR: %s" % message)

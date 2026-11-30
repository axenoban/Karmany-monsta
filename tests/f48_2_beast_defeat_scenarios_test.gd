extends Node

# F48.2 · Escenarios forzados por el camino real (autoridad → router → sesión →
# ejecutor → controlador de combate). Se coloca la Bestia junto al humano con
# defensa 99 (copia de sus datos canónicos, misma consecuencia de derrota) para
# garantizar la derrota y se elige «combatir» como en la interfaz.

const SEED: int = 731177

var _failures: Array[String] = []
var _logs: PackedStringArray = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.2 BEAST DEFEAT SCENARIOS")
	print("================================")
	_scenario("B-01 neutro", "b_01_garravol", "k_01_terrakor", [3, 3, 3], "", "")
	_scenario("B-07 neutro", "b_07_terranuk", "k_01_terrakor", [1, 4, 0], "", "")
	_scenario("B-22 neutro", "b_22_custodio_del_santuario", "k_01_terrakor", [2, 2, 2], "", "")
	_scenario("B-15 neutro", "b_15_vermis_de_cristal", "k_01_terrakor", [2, 2, 2], "", "")
	_scenario("B-01 Aquaris evita retroceso", "b_01_garravol", "k_02_aquaris", [3, 3, 3], "k02:avoid_retreat", "")
	_scenario("B-22 Aquaris reduce pérdida", "b_22_custodio_del_santuario", "k_02_aquaris", [3, 3, 3], "k02:reduce_loss", "")
	_scenario("B-15 Umbrio paga", "b_15_vermis_de_cristal", "k_26_umbrio", [2, 2, 2], "k26:pay", "")
	_scenario("B-15 Umbrio declina", "b_15_vermis_de_cristal", "k_26_umbrio", [2, 2, 2], "k26:decline", "")
	_scenario("B-01 con Defensa Instintiva", "b_01_garravol", "k_01_terrakor", [3, 3, 3], "", "r_13_defensa_instintiva")
	_scenario("B-07 sin recursos", "b_07_terranuk", "k_01_terrakor", [0, 1, 0], "", "")
	if _failures.is_empty():
		print("F48.2 SCENARIOS OK - 10 derrotas forzadas por el camino real con descarte, carta, K-02, K-26 y R-13 correctos.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _scenario(label: String, beast_file: String, karmany_file: String, resources: Array, special: String, resonance_file: String) -> void:
	_logs.clear()
	KarmanyAbilityRuntimeService.clear_test_tracking()
	var authority := KarmanyMatchAuthority.new()
	var extra: Array[StringName] = []
	if not authority.create(SEED, &"player_1", extra):
		return _fail(label, "no se pudo crear")
	while authority.is_setup_phase():
		var seat := authority.get_awaited_seat()
		var candidates: Array = authority.get_seat_view(seat).get("candidates", [])
		if candidates.is_empty() or not authority.submit_setup_choice(seat, StringName(candidates[0].karmany_id)):
			return _fail(label, "preparación fallida")
	authority.session.alpha_log_event.connect(func(m: String) -> void: _logs.append(m))
	if not authority.advance():
		return _fail(label, "advance: %s" % authority.last_error)
	var runtime := authority.runtime
	var player := runtime.local_session.turn_manager.get_active_player()
	if player == null or player.player_id != &"player_1":
		return _fail(label, "no es el turno del humano")
	# Estado del escenario.
	player.get_active_karmany().karmany_data = load("res://data/karmanys/%s.tres" % karmany_file) as KarmanyData
	var types := [KarmanyEffectData.ResourceType.MN, KarmanyEffectData.ResourceType.MR, KarmanyEffectData.ResourceType.EK]
	for i in range(3):
		player.add_resource(types[i], int(resources[i]) - player.get_resource(types[i]))
	if not resonance_file.is_empty():
		player.resonance_hand.add_card(load("res://data/resonances/%s.tres" % resonance_file) as KarmanyResonanceData)
	runtime.coordinator.get_book_state(player.player_id).set_level(2)
	var source := load("res://data/beasts/%s.tres" % beast_file) as KarmanyBeastData
	var beast_data := source.duplicate(true) as KarmanyBeastData
	beast_data.base_defense = 99
	# Las partidas actuales no tienen mazo de nivel medio (Terranuk no se roba
	# nunca); el escenario lo crea solo para poder combatirla por el camino real.
	if runtime.get_beast_deck_for_tier(int(beast_data.tier)) == null:
		var tier_cards: Array[KarmanyBeastData] = [beast_data]
		var deck := KarmanyBeastDeck.new()
		deck.setup(tier_cards, true, SEED)
		runtime.beast_decks_by_tier[int(beast_data.tier)] = deck
	# En el juego la Bestia se combate en la loseta donde está el jugador.
	var target := player.current_coord
	var state := KarmanyBeastRuntimeState.new()
	if not (state.configure(beast_data, &"f48_test_beast", target) and runtime.board_state.set_beast(target, state)):
		return _fail(label, "no se pudo colocar la Bestia")
	# El escenario cambia el tablero por fuera del flujo: se descarta la decisión
	# de acción ya construida para que la sesión la rehaga con la Bestia.
	authority.session._pending_human_choice_request = null
	# Elegir «combatir» contra esa Bestia desde la decisión de acción.
	var fight_id := ""
	for row in authority.get_seat_view(&"player_1").get("pending_choice", {}).get("options", []):
		if int(row.get("action_type", -1)) == KarmanyAiActionCandidate.ActionType.FIGHT_BEAST and row.get("target_coord") == target:
			fight_id = String(row.option_id)
	if fight_id.is_empty():
		return _fail(label, "no se ofreció combatir la Bestia colocada")
	var origin := player.current_coord
	var hand_before := player.get_resonance_count()
	var ids: Array[StringName] = [StringName(fight_id)]
	if not authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, ids):
		return _fail(label, "combatir rechazado: %s" % authority.last_error)
	# Decisiones previas al combate (Instinto / Resonancia) y luego la derrota.
	var played_resonance := false
	var stages: PackedStringArray = []
	var discarded := 0
	for _step in range(12):
		var choice: Dictionary = authority.get_seat_view(&"player_1").get("pending_choice", {})
		var kind := int(choice.get("kind", -1))
		if choice.is_empty() or kind == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		var selected: Array[StringName] = []
		if kind == KarmanyPhase46ChoiceRouter.ChoiceKind.COMBAT_RESONANCE:
			var wanted := "R-13" if not resonance_file.is_empty() else ""
			for row in options:
				if wanted != "" and String(row.get("resonance_id", "")) == wanted:
					selected = [StringName(row.option_id)]
					played_resonance = true
			if selected.is_empty():
				selected = [StringName(options[options.size() - 1].option_id)]
		elif kind == KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT:
			var first := String(options[0].option_id)
			stages.append(first.get_slice(":", 0))
			if first.begins_with("k02:"):
				selected = [StringName(special)]
			elif first.begins_with("k26:"):
				selected = [StringName(String(options[0].option_id) if special == "k26:pay" else "k26:decline")]
			elif first.begins_with("res:"):
				for row in options:
					for _i in range(int(row.available_count)):
						if selected.size() < int(choice.required_count):
							selected.append(StringName(row.option_id))
				discarded = selected.size()
			else:
				selected = [StringName(options[0].option_id)]
		else:
			for row in options:
				if selected.size() < int(choice.get("required_count", 1)):
					selected.append(StringName(row.option_id))
		if not authority.submit_choice(&"player_1", kind, selected):
			return _fail(label, "elección rechazada (%d %s): %s" % [kind, str(selected), authority.last_error])
	_check(label, beast_file, karmany_file, resources, special, stages, discarded, played_resonance, player, origin, hand_before, runtime)


func _check(label: String, beast_file: String, karmany_file: String, resources: Array, special: String, stages: PackedStringArray, discarded: int, played_resonance: bool, player: KarmanyPlayerState, origin: Vector2i, hand_before: int, runtime: KarmanyMultiAiAlphaRuntime) -> void:
	var total_start := int(resources[0]) + int(resources[1]) + int(resources[2])
	var loss := 3 if beast_file.begins_with("b_22") else 2
	if special == "k02:reduce_loss":
		loss = maxi(loss - 2, 0)
	var expected_discard := mini(loss, total_start)
	var paid := 1 if special == "k26:pay" else 0
	_expect(discarded == expected_discard, label, "descartó %d recursos, esperado %d (etapas %s)" % [discarded, expected_discard, str(stages)])
	_expect(KarmanyBeastDefeatFlow.total_basic(player) == total_start - expected_discard - paid, label, "recursos finales %d, esperado %d" % [KarmanyBeastDefeatFlow.total_basic(player), total_start - expected_discard - paid])
	var is_b15 := beast_file.begins_with("b_15")
	_expect(stages.has("card") == (is_b15 and special != "k26:pay"), label, "etapa de carta inesperada %s" % str(stages))
	_expect(stages.has("k26") == (karmany_file == "k_26_umbrio" and is_b15), label, "etapa K-26 inesperada %s" % str(stages))
	_expect(stages.has("k02") == (karmany_file == "k_02_aquaris"), label, "etapa K-02 inesperada %s" % str(stages))
	var prevented := (special == "k02:avoid_retreat") or played_resonance
	var log_text := "\n".join(_logs)
	_expect(log_text.contains("sin retroceso") == prevented, label, "retroceso inesperado (prevenido=%s)" % str(prevented))
	if prevented:
		_expect(player.current_coord == origin, label, "se movió pese a evitar el retroceso")
	print("F48.2 ESCENARIO | %s | etapas=%s | recursos %d→%d | mano %d→%d | sin retroceso=%s" % [label, str(stages), total_start, KarmanyBeastDefeatFlow.total_basic(player), hand_before, player.get_resonance_count(), str(prevented)])


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.2 ESCENARIO [%s]: %s" % [label, message])

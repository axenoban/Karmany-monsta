extends Node

# F48.2 · Prueba interna de punta a punta, con combates reales (sin resultados
# fabricados). Por cada semilla: 1 humano + 3 IA en la autoridad de partida (el
# mismo camino que usa la red). El humano busca combatir Bestias y responde las
# decisiones de derrota al azar entre las legales; se valida cada etapa contra
# el texto canónico. Al final se rehace la partida desde su registro y se
# compara la huella. Las derrotas de la IA se validan por su registro de eventos.

const SEEDS: int = 80
const LOSS := {"B-01": 2, "B-07": 2, "B-15": 2, "B-22": 3}
const CARD := {"B-15": 1}

var _failures: Array[String] = []
var _stats := {"riesgo_lanzado": 0, "riesgo_omitido": 0, "etapa_riesgo_carta": 0, "etapa_riesgo_filtro": 0, "etapa_riesgo_premio": 0, "etapa_k28": 0, "etapa_descarte_posterior": 0, "partidas": 0, "derrotas_humano": 0, "derrotas_ia": 0, "etapa_k02": 0, "etapa_recursos": 0, "etapa_k26": 0, "etapa_carta": 0, "sin_retroceso": 0, "restauradas": 0}
var _by_beast: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _fight: Dictionary = {}   # combate humano en curso: {beast_id, target}


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.2 BEAST DEFEAT E2E")
	print("================================")
	for i in range(SEEDS):
		_play(910000 + i * 7919)
		if _failures.size() > 8:
			break
	print("F48.2 E2E | %s | por Bestia=%s" % [str(_stats), str(_by_beast)])
	if int(_stats.derrotas_humano) == 0 or int(_stats.etapa_recursos) == 0:
		_failures.append("F48.2 E2E: ninguna derrota humana con descarte; ampliar semillas.")
	if _failures.is_empty():
		print("F48.2 BEAST DEFEAT E2E OK - derrotas reales de humano e IA con consecuencias canónicas y registro restaurado idéntico.")
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 12):
		push_error(failure)
	get_tree().quit(1)


func _play(seed_value: int) -> void:
	_rng.seed = seed_value
	var authority := KarmanyMatchAuthority.new()
	var extra: Array[StringName] = []
	if not authority.create(seed_value, &"player_1", extra):
		_fail(seed_value, "no se pudo crear: %s" % authority.last_error)
		return
	var guard := 0
	while authority.is_setup_phase() and guard < 20:
		guard += 1
		var seat := authority.get_awaited_seat()
		var candidates: Array = authority.get_seat_view(seat).get("candidates", [])
		if candidates.is_empty() or not authority.submit_setup_choice(seat, StringName(candidates[0].karmany_id)):
			_fail(seed_value, "preparación fallida")
			return
	authority.session.alpha_log_event.connect(func(message: String) -> void: _on_log(seed_value, message))
	var runtime := authority.runtime
	var seat: StringName = &"player_1"
	_fight = {}
	var steps := 0
	while authority.is_playing() and steps < 6000:
		steps += 1
		if not authority.advance():
			_fail(seed_value, "advance: %s" % authority.last_error)
			return
		if not authority.is_playing():
			break
		var choice: Dictionary = authority.get_seat_view(seat).get("pending_choice", {})
		if choice.is_empty():
			continue
		var kind := int(choice.get("kind", -1))
		var player := runtime.local_session.turn_manager.get_active_player()
		if kind == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			_settle_fight(authority, seed_value, player)
			_human_action(authority, seed_value, player, choice)
		elif kind == KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT:
			var first := String((choice.get("options", []) as Array)[0].option_id)
			if first.get_slice(":", 0) in ["eq05", "k04", "k04d", "k04p", "k27", "tile", "tsub", "tinfo"]:
				# Robar y elegir antes del combate (F48.4): al azar entre las legales.
				var pre_options: Array = choice.get("options", [])
				_stats["etapa_previa_" + first.get_slice(":", 0)] = int(_stats.get("etapa_previa_" + first.get_slice(":", 0), 0)) + 1
				if not authority.submit_choice(seat, kind, [StringName(pre_options[_rng.randi_range(0, pre_options.size() - 1)].option_id)]):
					_fail(seed_value, "etapa previa rechazada %s" % first)
					return
				# F48.13: «revela y combátela» al explorar inicia un combate sin acción de combate.
				var revealed := authority.runtime.board_state.get_beast(player.current_coord)
				if _fight.is_empty() and revealed != null and revealed.beast_data != null and first.begins_with("tile:"):
					_fight = {"beast_id": String(revealed.beast_data.beast_id), "target": player.current_coord, "total": KarmanyBeastDefeatFlow.total_basic(player)}
				continue
			if first.begins_with("risk:"):
				# Decisión previa al combate (F48.3): al azar entre lanzar u omitir.
				var roll := _rng.randi_range(0, 1) == 0
				_stats["riesgo_lanzado" if roll else "riesgo_omitido"] += 1
				if not authority.submit_choice(seat, kind, [StringName("risk:roll" if roll else "risk:skip")]):
					_fail(seed_value, "decisión de Riesgo rechazada")
					return
				continue
			# F48.14: una Bestia revelada por «Interactuar · Enfrentar…» no pasa
			# por la acción de combate: se identifica por la loseta del jugador.
			var here := authority.runtime.board_state.get_beast(player.current_coord)
			if _fight.is_empty() and here != null and here.beast_data != null:
				_fight = {"beast_id": String(here.beast_data.beast_id), "target": player.current_coord, "total": KarmanyBeastDefeatFlow.total_basic(player)}
			var beast_id := String(_fight.get("beast_id", "?"))
			var defeated := not _fight.is_empty() and authority.runtime.board_state.get_beast(_fight.target) != null
			if defeated:
				_stats.derrotas_humano += 1
				_by_beast[beast_id] = int(_by_beast.get(beast_id, 0)) + 1
			_resolve_defeat(authority, seed_value, player, beast_id if defeated else "")
			_fight = {}
		else:
			if not authority.submit_choice(seat, kind, _default_selection(choice), _replacement(choice)):
				_fail(seed_value, "no se pudo resolver %d: %s" % [kind, authority.last_error])
				return
	if not authority.is_finished():
		_fail(seed_value, "la partida no terminó (pasos=%d)" % steps)
		return
	_stats.partidas += 1
	var restored := KarmanyMatchAuthority.restore(authority.to_record())
	if not bool(restored.get("ok", false)) or (restored.authority as KarmanyMatchAuthority).compute_fingerprint() != authority.compute_fingerprint():
		_fail(seed_value, "el registro no se restauró idéntico: %s" % restored.get("error", ""))
	else:
		_stats.restauradas += 1


func _human_action(authority: KarmanyMatchAuthority, seed_value: int, player: KarmanyPlayerState, choice: Dictionary) -> void:
	var options: Array = choice.get("options", [])
	var fight: Dictionary = {}
	for row in options:
		if int(row.get("action_type", -1)) == KarmanyAiActionCandidate.ActionType.FIGHT_BEAST:
			fight = row
			break
	var pick: Dictionary = fight if not fight.is_empty() else options[_rng.randi_range(0, options.size() - 1)]
	var beast_id := ""
	var target := Vector2i.ZERO
	if not fight.is_empty():
		var coord: Variant = fight.get("target_coord")
		target = coord if coord is Vector2i else Vector2i.ZERO
		var beast := authority.runtime.board_state.get_beast(target)
		beast_id = String(beast.beast_data.beast_id) if beast != null and beast.beast_data != null else ""
	var ids: Array[StringName] = [StringName(pick.option_id)]
	if not beast_id.is_empty():
		_fight = {"beast_id": beast_id, "target": target, "total": KarmanyBeastDefeatFlow.total_basic(player)}
	if not authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, ids):
		_fail(seed_value, "acción rechazada: %s" % authority.last_error)


# Al volver a una decisión de acción, el combate anterior ya se resolvió. Si la
# Bestia sigue en la loseta fue derrota: con pérdida canónica y recursos, debía
# haberse pedido el descarte (la rama BEAST_DEFEAT limpia _fight).
func _settle_fight(authority: KarmanyMatchAuthority, seed_value: int, player: KarmanyPlayerState) -> void:
	if _fight.is_empty():
		return
	var beast_id := String(_fight.beast_id)
	var still := authority.runtime.board_state.get_beast(_fight.target)
	var karmany := String(KarmanyBeastDefeatFlow.active_karmany_id(player))
	if still != null and int(LOSS.get(beast_id, 0)) > 0 and int(_fight.total) > 0 and not (karmany in ["K-07", "K-12", "K-21"]):
		_fail(seed_value, "%s: derrota sin decisión de descarte (Karmany %s)" % [beast_id, karmany])
	_fight = {}


func _resolve_defeat(authority: KarmanyMatchAuthority, seed_value: int, player: KarmanyPlayerState, beast_id: String) -> void:
	var karmany := String(KarmanyBeastDefeatFlow.active_karmany_id(player))
	var loss: int = int(LOSS.get(beast_id, 0))
	var mitigated := karmany in ["K-07", "K-12", "K-21"]
	var saw_resources := false
	var reduced := 0
	var hand_card_due: int = int(CARD.get(beast_id, 0))
	var guard := 0
	while guard < 10:
		guard += 1
		var choice: Dictionary = authority.get_seat_view(&"player_1").get("pending_choice", {})
		if int(choice.get("kind", -1)) != KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT:
			break
		var options: Array = choice.get("options", [])
		var first := String(options[0].option_id)
		var selected: Array[StringName] = []
		var total_before := KarmanyBeastDefeatFlow.total_basic(player)
		var hand_before := player.get_resonance_count()
		if first.begins_with("k02:"):
			_stats.etapa_k02 += 1
			_expect(karmany == "K-02", seed_value, "etapa K-02 con Karmany %s" % karmany)
			var option := String(options[_rng.randi_range(0, 1)].option_id)
			if option == "k02:reduce_loss":
				reduced = 2
			selected.append(StringName(option))
		elif first.begins_with("res:"):
			_stats.etapa_recursos += 1
			saw_resources = true
			var required := int(choice.required_count)
			if not mitigated:
				_expect(required == mini(maxi(loss - reduced, 0), total_before), seed_value, "%s: pide %d recursos (pérdida %d, reducción %d, disponibles %d)" % [beast_id, required, loss, reduced, total_before])
			var pool: Array[StringName] = []
			for row in options:
				for _i in range(int(row.available_count)):
					pool.append(StringName(row.option_id))
			for _i in range(required):
				selected.append(pool.pop_at(_rng.randi_range(0, pool.size() - 1)))
		elif first.begins_with("k26:"):
			_stats.etapa_k26 += 1
			_expect(karmany == "K-26" and hand_card_due > 0, seed_value, "etapa K-26 indebida (%s, %s)" % [karmany, beast_id])
			selected.append(StringName(options[_rng.randi_range(0, options.size() - 1)].option_id))
		elif first.begins_with("rcard:") or first.begins_with("rfilter:") or first.begins_with("hand:") or first.begins_with("reward:") or first.begins_with("k28:"):
			var key: String = {"rcard": "etapa_riesgo_carta", "rfilter": "etapa_riesgo_filtro", "hand": "etapa_descarte_posterior", "reward": "etapa_riesgo_premio", "k28": "etapa_k28"}[first.get_slice(":", 0)]
			_stats[key] += 1
			if first.begins_with("k28:"):
				_expect(karmany == "K-28", seed_value, "etapa K-28 con Karmany %s" % karmany)
			var pool: Array = options.duplicate()
			for _i in range(int(choice.get("required_count", 1))):
				selected.append(StringName(pool.pop_at(_rng.randi_range(0, pool.size() - 1)).option_id))
		elif first.begins_with("k18:"):
			# K-18: el arnés conserva la pérdida de recursos para validarla.
			_stats["etapa_k18"] = int(_stats.get("etapa_k18", 0)) + 1
			selected.append(&"k18:resources")
		elif first.get_slice(":", 0) in ["tile", "tsub", "tinfo"]:
			# F48.18: elecciones de loseta/Entrenador encoladas tras el combate.
			_stats["etapa_entrenador_o_loseta"] = int(_stats.get("etapa_entrenador_o_loseta", 0)) + 1
			for index in range(mini(int(choice.get("required_count", 1)), options.size())):
				selected.append(StringName(options[index].option_id))
		elif first.begins_with("card:"):
			_stats.etapa_carta += 1
			_expect(hand_card_due > 0, seed_value, "%s pidió carta sin consecuencia de carta" % beast_id)
			selected.append(StringName(options[_rng.randi_range(0, options.size() - 1)].option_id))
		if not authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.BEAST_DEFEAT, selected):
			_fail(seed_value, "derrota %s: elección rechazada %s" % [beast_id, str(selected)])
			return
		if first.begins_with("res:"):
			_expect(KarmanyBeastDefeatFlow.total_basic(player) == total_before - selected.size(), seed_value, "%s: los recursos no bajaron lo elegido" % beast_id)
		elif first.begins_with("card:") or first.begins_with("rcard:"):
			# Si sigue el filtro de Riesgo 4, ese paso ya robó 1 al abrirse.
			var next_choice: Dictionary = authority.get_seat_view(&"player_1").get("pending_choice", {})
			var next_options: Array = next_choice.get("options", [])
			var filter_drew := 1 if not next_options.is_empty() and String(next_options[0].option_id).begins_with("rfilter:") else 0
			_expect(player.get_resonance_count() == hand_before - 1 + filter_drew, seed_value, "%s: la carta no salió de la mano" % beast_id)
		elif String(selected[0]).begins_with("k26:pay:"):
			_expect(KarmanyBeastDefeatFlow.total_basic(player) == total_before - 1 and player.get_resonance_count() == hand_before, seed_value, "K-26: el pago no evitó el descarte")
	if loss - reduced > 0 and not mitigated and not saw_resources:
		# Solo es legal no pedir recursos si no había ninguno.
		_expect(KarmanyBeastDefeatFlow.total_basic(player) == 0, seed_value, "%s: derrota sin descarte de recursos" % beast_id)


func _on_log(seed_value: int, message: String) -> void:
	if message.begins_with("LOSETA |"):
		_stats["losetas"] = int(_stats.get("losetas", 0)) + 1
	if message.contains("Combatir Bestia revelada"):
		_stats["bestia_revelada"] = int(_stats.get("bestia_revelada", 0)) + 1
	if message.begins_with("RIESGO |") and message.contains("Dado de Riesgo ="):
		_stats["riesgo_lanzado_total"] = int(_stats.get("riesgo_lanzado_total", 0)) + 1
	if not message.begins_with("BEAST DEFEAT |"):
		return
	if message.contains("recursos descartados="):
		_stats.derrotas_ia += 1
		var parts := message.split(" | ")
		var beast_id := parts[2] if parts.size() > 3 else ""
		var picks := message.get_slice("recursos descartados=", 1).count(",") + 1
		_expect(picks <= int(LOSS.get(beast_id, 0)), seed_value, "IA %s descartó %d recursos" % [beast_id, picks])
	if message.begins_with("RIESGO |") and message.contains("Dado de Riesgo ="):
		_stats["riesgo_ia"] = int(_stats.get("riesgo_ia", 0)) + 1
	if message.contains("sin retroceso"):
		_stats.sin_retroceso += 1


func _default_selection(choice: Dictionary) -> Array[StringName]:
	var selected: Array[StringName] = []
	for row in choice.get("options", []):
		var copies: int = int(row.get("available_count", 1)) if bool(choice.get("allow_repeated_options", false)) else 1
		for _i in range(copies):
			if selected.size() < int(choice.get("required_count", 1)):
				selected.append(StringName(row.get("option_id", "")))
	return selected


func _replacement(choice: Dictionary) -> StringName:
	if bool(choice.get("requires_equipment_replacement", false)) and not (choice.get("replacement_equipment_ids", []) as Array).is_empty():
		return StringName(choice["replacement_equipment_ids"][0])
	return &""


func _expect(condition: bool, seed_value: int, message: String) -> void:
	if not condition:
		_fail(seed_value, message)


func _fail(seed_value: int, message: String) -> void:
	_failures.append("F48.2 E2E [semilla %d]: %s" % [seed_value, message])

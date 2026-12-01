extends Node

# F48.4 · Robar y elegir Resonancias en combates contra Bestia, por el camino
# real (autoridad → router → sesión → ejecutor → combate): EQ-05 Núcleo Lumínico,
# K-04 Lumirra, R-03 Corte de Bruma (loseta explorada este turno) y R-06 Chispa
# del Libro (Libro II+). Más la política de la IA para EQ-05 y K-04.

const SEED: int = 731177

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.4 DRAW FILTERS")
	print("================================")
	_case("EQ-05 roba 2 y conserva 1", {"equipment": "eq_05_nucleo_luminico"}, "eq05", true)
	_case("K-04 usar: juega una robada", {"karmany": "k_04_lumirra", "k04": "use"}, "k04", true)
	_case("K-04 no usar", {"karmany": "k_04_lumirra", "k04": "skip"}, "k04skip", true)
	_case("R-03 con loseta explorada", {"resonance": "r_03_corte_de_bruma", "explored": true}, "hand", true)
	_case("R-03 sin explorar", {"resonance": "r_03_corte_de_bruma"}, "", true)
	_case("R-06 con Libro II", {"resonance": "r_06_eco_del_libro", "book": 2}, "hand", true)
	_case("R-06 con Libro I", {"resonance": "r_06_eco_del_libro", "book": 1}, "", true)
	_test_ai()
	_test_pvp_only()
	if _failures.is_empty():
		print("F48.4 DRAW FILTERS OK - EQ-05, K-04, R-03 y R-06 por el camino real y política de la IA.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _start(label: String) -> KarmanyMatchAuthority:
	KarmanyAbilityRuntimeService.clear_test_tracking()
	var authority := KarmanyMatchAuthority.new()
	var extra: Array[StringName] = []
	if not authority.create(SEED, &"player_1", extra):
		_fail(label, "no se pudo crear")
		return null
	while authority.is_setup_phase():
		var seat := authority.get_awaited_seat()
		authority.submit_setup_choice(seat, StringName(authority.get_seat_view(seat).candidates[0].karmany_id))
	authority.advance()
	return authority


func _case(label: String, setup: Dictionary, expected: String, win: bool) -> void:
	var authority := _start(label)
	if authority == null:
		return
	var runtime := authority.runtime
	var session := authority.session
	var player := runtime.local_session.turn_manager.get_active_player()
	player.get_active_karmany().karmany_data = load("res://data/karmanys/%s.tres" % String(setup.get("karmany", "k_01_terrakor"))) as KarmanyData
	for card in player.get_resonance_hand():
		player.resonance_hand.remove_card_by_id(card.resonance_id)
	player.resonance_hand.add_card(load("res://data/resonances/r_13_defensa_instintiva.tres") as KarmanyResonanceData)
	if setup.has("resonance"):
		player.resonance_hand.add_card(load("res://data/resonances/%s.tres" % String(setup.resonance)) as KarmanyResonanceData)
	if setup.has("equipment"):
		player.equipment_inventory.add_equipment(load("res://data/equipment/%s.tres" % String(setup.equipment)) as KarmanyEquipmentData)
	runtime.coordinator.get_book_state(player.player_id).set_level(int(setup.get("book", 1)))
	if bool(setup.get("explored", false)):
		session._record_exploration(player)   # como si hubiera explorado esta loseta en el turno
	var beast_data := (load("res://data/beasts/b_01_garravol.tres") as KarmanyBeastData).duplicate(true) as KarmanyBeastData
	beast_data.base_defense = 1 if win else 99
	var state := KarmanyBeastRuntimeState.new()
	state.configure(beast_data, &"f48_4_beast", player.current_coord)
	runtime.board_state.set_beast(player.current_coord, state)
	session._pending_human_choice_request = null
	var fight_id := ""
	for row in authority.get_seat_view(&"player_1").get("pending_choice", {}).get("options", []):
		if int(row.get("action_type", -1)) == KarmanyAiActionCandidate.ActionType.FIGHT_BEAST:
			fight_id = String(row.option_id)
	if fight_id.is_empty():
		return _fail(label, "no se ofreció combatir")
	authority.submit_choice(&"player_1", KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION, [StringName(fight_id)])
	var stages: PackedStringArray = []
	var k04_pick := ""
	var k04_other := ""
	var eq05_kept := ""
	var eq05_dropped := ""
	var resonance_asked := false
	for _step in range(14):
		var choice: Dictionary = authority.get_seat_view(&"player_1").get("pending_choice", {})
		var kind := int(choice.get("kind", -1))
		if choice.is_empty() or kind == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
			break
		var options: Array = choice.get("options", [])
		var first := String(options[0].option_id)
		var selected: Array[StringName] = []
		if kind == KarmanyPhase46ChoiceRouter.ChoiceKind.COMBAT_RESONANCE:
			resonance_asked = true
			if k04_pick != "":
				_expect(options.size() <= 2 and options.any(func(o: Dictionary) -> bool: return String(o.get("resonance_id", "")) == k04_pick), label, "la elección de Resonancia no ofrece solo la de K-04: %s" % str(options.map(func(o: Dictionary) -> String: return String(o.option_id))))
				for row in options:
					if String(row.get("resonance_id", "")) == k04_pick:
						selected = [StringName(row.option_id)]
			var want := String(setup.get("resonance", "r_13")).substr(0, 4).to_upper().replace("_", "-")
			for row in options:
				if want != "" and String(row.get("resonance_id", "")) == want:
					selected = [StringName(row.option_id)]
			if selected.is_empty():
				selected = [StringName(options[options.size() - 1].option_id)]
		else:
			var prefix := first.get_slice(":", 0)
			stages.append(prefix)
			if prefix == "eq05":
				eq05_kept = first.get_slice(":", 1)
				eq05_dropped = String(options[1].option_id).get_slice(":", 1)
				selected = [StringName(first)]
			elif prefix == "k04":
				selected = [StringName("k04:%s" % String(setup.k04))]
			elif prefix == "k04p":
				k04_pick = first.get_slice(":", 1)
				k04_other = String(options[1].option_id).get_slice(":", 1) if options.size() > 1 else ""
				selected = [StringName(first)]
			else:
				for row in options:
					if selected.size() < int(choice.get("required_count", 1)):
						selected.append(StringName(row.option_id))
		if not authority.submit_choice(&"player_1", kind, selected):
			return _fail(label, "elección rechazada %s: %s" % [str(selected), authority.last_error])
	match expected:
		"eq05":
			_expect(stages.has("eq05"), label, "no apareció EQ-05 %s" % str(stages))
			_expect(player.resonance_hand.has_card_id(StringName(eq05_kept)) and not player.resonance_hand.has_card_id(StringName(eq05_dropped)), label, "EQ-05 no conservó la elegida")
			_expect(resonance_asked, label, "tras EQ-05 no se pidió Resonancia")
		"k04":
			_expect(stages.has("k04") and stages.has("k04d") and stages.has("k04p"), label, "etapas K-04 %s" % str(stages))
			_expect(resonance_asked, label, "tras K-04 debía seguir el flujo normal (Instinto y Resonancia)")
			_expect(not player.resonance_hand.has_card_id(StringName(k04_pick)) and not player.resonance_hand.has_card_id(StringName(k04_other)), label, "la elegida no se jugó o la otra no se descartó")
		"k04skip":
			_expect(stages.has("k04") and not stages.has("k04d") and resonance_asked, label, "no usar K-04 debía seguir al flujo normal %s" % str(stages))
		"hand":
			_expect(stages.has("hand"), label, "no se pidió el descarte de robar 2 y descartar 1 %s" % str(stages))
		"":
			_expect(not stages.has("hand"), label, "descarte inesperado %s" % str(stages))
	print("F48.4 ESCENARIO | %s | etapas=%s | Resonancia pedida=%s" % [label, str(stages), str(resonance_asked)])


func _test_ai() -> void:
	var authority := _start("IA")
	if authority == null:
		return
	var runtime := authority.runtime
	var session := authority.session
	var player := runtime.local_session.turn_manager.get_active_player()
	player.equipment_inventory.add_equipment(load("res://data/equipment/eq_05_nucleo_luminico.tres") as KarmanyEquipmentData)
	player.get_active_karmany().karmany_data = load("res://data/karmanys/k_04_lumirra.tres") as KarmanyData
	var candidate := KarmanyAiActionCandidate.new()
	candidate.action_type = KarmanyAiActionCandidate.ActionType.FIGHT_BEAST
	candidate.payload["combat_context"] = KarmanyBeastCombatContext.new()
	var hand_before := player.get_resonance_count()
	var k04_logs: PackedStringArray = []
	session.alpha_log_event.connect(func(m: String) -> void: k04_logs.append(m))
	session._prepare_beast_filters(player, candidate)
	# EQ-05: +2 −1 ; K-04: −1 +2 −1 → mano +1 respecto a antes (la de K-04 queda para jugar).
	_expect(player.get_resonance_count() == hand_before + 1, "IA", "mano %d → %d" % [hand_before, player.get_resonance_count()])
	# F48.16: K-04 solo fija una robada que la IA pueda jugar (automatizada, de
	# combate y no «solo PvP»); si las robadas no lo son, no fija ninguna.
	var fixed := StringName(candidate.payload.get("resonance_id", ""))
	var k04_line := ""
	for line in k04_logs:
		if line.contains("K-04 juega"):
			k04_line = line
	_expect(not k04_line.is_empty(), "IA", "K-04 no se aplicó")
	if fixed != &"":
		_expect(KarmanyV074CanonicalRuntimeCatalog.is_resonance_automated(fixed) and k04_line.ends_with(String(fixed)), "IA", "K-04 fijó una Resonancia que no es la robada jugable (%s)" % String(fixed))
	else:
		var kept := StringName(k04_line.get_slice("K-04 juega ", 1))
		var kept_card := player.resonance_hand.get_card_by_id(kept)
		_expect(kept_card == null or not KarmanyV074CanonicalRuntimeCatalog.is_resonance_automated(kept) or kept_card.tags.has("pvp_only"), "IA", "K-04 no fijó Resonancia habiendo robado una jugable (%s)" % String(kept))
	var hand_after := player.get_resonance_count()
	session._prepare_beast_filters(player, candidate)
	_expect(player.get_resonance_count() == hand_after, "IA", "EQ-05 o K-04 se repitieron (ronda / Resonancia ya elegida)")


func _expect(condition: bool, label: String, message: String) -> void:
	if not condition:
		_fail(label, message)


func _fail(label: String, message: String) -> void:
	_failures.append("F48.4 [%s]: %s" % [label, message])


# F48.11: R-05 «Solo PvP legal» no se ofrece ni se puede jugar contra una Bestia.
func _test_pvp_only() -> void:
	var authority := _start("R-05")
	var runtime := authority.runtime
	var player := runtime.local_session.turn_manager.get_active_player()
	player.resonance_hand.add_card(load("res://data/resonances/r_05_furia_controlada.tres") as KarmanyResonanceData)
	var candidate := KarmanyAiActionCandidate.new()
	candidate.action_type = KarmanyAiActionCandidate.ActionType.FIGHT_BEAST
	var offered := authority.session._get_selectable_human_combat_resonances(player, candidate).any(func(c: KarmanyResonanceData) -> bool: return c.resonance_id == &"R-05")
	_expect(not offered, "R-05", "se ofreció contra una Bestia")
	candidate.payload["resonance_id"] = &"R-05"
	authority.session._auto_beast_filters(player, candidate)
	_expect(StringName(candidate.payload.get("resonance_id", "")) != &"R-05", "R-05", "la IA la llevó a un combate contra Bestia")
	var use_context := KarmanyResonanceUseContext.new()
	use_context.window_id = KarmanyResonanceUseContext.WINDOW_COMBAT
	use_context.context_tags = PackedStringArray(["combat", "pve", "beast"])
	use_context.combat_id = &"r05_test"
	use_context.combat_modifiers = KarmanyCombatPowerModifiers.new()
	use_context.effect_context = runtime.coordinator.effect_context
	use_context.usage_tracker = runtime.coordinator.resonance_usage_tracker
	var play := KarmanyResonanceResolver.play_from_hand(player, &"R-05", runtime.coordinator.resonance_deck, use_context)
	_expect(not play.is_success(), "R-05", "el resolutor permitió jugarla fuera de PvP")
	print("F48.4 | R-05 fuera de PvP: ofrecida=%s jugable=%s" % [str(offered), str(play.is_success())])

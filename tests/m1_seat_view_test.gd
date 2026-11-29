extends Node

# M1.3: la vista de cada asiento (lo que el servidor enviará a cada cliente)
# solo contiene información que ese asiento puede conocer. Se comprueba en
# cada paso de partidas completas con 4 humanos y con 2 humanos + 2 IA.

const SEED: int = 471301
const ALLOWED_PARTICIPANT_KEYS: Array[String] = ["player_id", "is_human", "is_viewer", "trainer", "pl", "position", "resources", "resonance_count", "book_level", "active_karmany", "equipment"]

var _failures: Array[String] = []
var _views_checked := 0


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M1.3 SEAT VIEW TEST")
	print("================================")
	_run_match("4 humanos", &"player_1", [&"player_2", &"player_3", &"player_4"])
	if _failures.is_empty():
		_run_match("2 humanos + 2 IA", &"player_2", [&"player_4"])
	print("")
	print("================================")
	if _failures.is_empty():
		print("M1.3 SEAT VIEW OK - %d vistas de asiento sin manos, misiones ni losetas ocultas ajenas; decisiones solo para el jugador activo." % _views_checked)
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 10):
		push_error(failure)
	get_tree().quit(1)


func _run_match(label: String, primary: StringName, extra: Array[StringName]) -> void:
	var runtime := KarmanyMultiAiAlphaRuntime.new()
	var session := KarmanyFullMatchSession.new()
	session.verbose_console_output = false
	if not (runtime.configure_new(4, SEED, primary, extra) and session.configure(runtime) and session.start_playing()):
		_fail("%s: no se pudo iniciar la partida." % label)
		return
	var router := KarmanyPhase46ChoiceRouter.new()
	router.configure(session)
	var bridges: Dictionary = {}
	for player in runtime.local_session.players:
		var bridge := KarmanyPhase46AlphaHudBridge.new()
		if not bridge.configure(session, player.player_id):
			_fail("%s: no se pudo crear la vista de %s." % [label, player.player_id])
			return
		bridges[player.player_id] = bridge
	var manager := runtime.local_session.turn_manager
	var guard := 0
	while session.match_state == KarmanyFullMatchSession.MatchState.PLAYING and guard < 4000 and _failures.is_empty():
		guard += 1
		_check_all_views(label, runtime, bridges, router)
		var active := manager.get_active_player()
		if runtime.ai_match_controller.is_ai_player(active.player_id):
			if not session.run_automated_current_turn():
				_fail("%s: la IA no pudo jugar: %s" % [label, session.last_error])
			continue
		var choice := router.get_pending_choice()
		if choice.is_empty():
			if not session.finish_human_turn_if_ready():
				_fail("%s: %s sin decisión ni cierre de turno." % [label, active.player_id])
			continue
		var selected: Array[StringName] = []
		for row in choice.get("options", []):
			var copies: int = int(row.get("available_count", 1)) if bool(choice.get("allow_repeated_options", false)) else 1
			for _i in range(copies):
				if selected.size() < int(choice.get("required_count", 1)):
					selected.append(StringName(row.get("option_id", "")))
		var replacement: StringName = &""
		if bool(choice.get("requires_equipment_replacement", false)) and not (choice.get("replacement_equipment_ids", []) as Array).is_empty():
			replacement = StringName(choice["replacement_equipment_ids"][0])
		if not router.resolve_choice(int(choice.get("kind", 0)), selected, replacement):
			_fail("%s: %s no pudo resolver su decisión." % [label, active.player_id])
			continue
		if manager.actions_remaining == 0:
			session.finish_human_turn_if_ready()
	_expect(session.match_state == KarmanyFullMatchSession.MatchState.FINISHED, "%s: la partida no terminó." % label)
	print("M1.3 SEAT VIEW | %s | pasos=%d | vistas=%d" % [label, guard, _views_checked])


func _check_all_views(label: String, runtime: KarmanyMultiAiAlphaRuntime, bridges: Dictionary, router: KarmanyPhase46ChoiceRouter) -> void:
	var manager := runtime.local_session.turn_manager
	var active := manager.get_active_player()
	var missions: Dictionary = {}
	for player in runtime.local_session.players:
		var mission := runtime.objectives_missions.get_mission_for_viewer(player.player_id, player.player_id)
		if mission != null:
			missions[player.player_id] = String(mission.mission_id)
	var reference_board := ""
	for player in runtime.local_session.players:
		var viewer: StringName = player.player_id
		var view: Dictionary = (bridges[viewer] as KarmanyPhase46AlphaHudBridge).get_seat_view(router)
		_views_checked += 1
		var text := var_to_str(view)
		_expect(view.get("viewer_player_id") == viewer, "%s: vista de %s marcada para otro asiento." % [label, viewer])
		_expect(not view.has("recent_events"), "%s: la vista de %s incluye el registro en bruto." % [label, viewer])
		# Mano: exactamente la del propio asiento.
		var own_hand: Array = []
		for card in player.get_resonance_hand():
			own_hand.append(card.resonance_id)
		var shown_hand: Array = []
		for row in view.get("resonances", []):
			shown_hand.append(row.get("resonance_id"))
		_expect(shown_hand == own_hand, "%s: la vista de %s no muestra exactamente su propia mano." % [label, viewer])
		# Misiones: solo la propia.
		for owner in missions.keys():
			if owner != viewer:
				_expect(not text.contains(missions[owner]), "%s: la vista de %s contiene la misión secreta de %s." % [label, viewer, owner])
		if missions.has(viewer):
			_expect(String((view.get("secret_mission", {}) as Dictionary).get("mission_id", "")) == missions[viewer], "%s: %s no ve su propia misión." % [label, viewer])
		# Tablero: ninguna identidad de loseta oculta; idéntico para todos.
		for row in view.get("board", []):
			var coord: Vector2i = row.get("coord")
			if not runtime.board_state.is_revealed(coord):
				_expect(not row.has("tile_id") and not row.has("display_name"), "%s: la vista de %s revela la loseta oculta %s." % [label, viewer, coord])
		var board_text := var_to_str(view.get("board", []))
		if reference_board.is_empty():
			reference_board = board_text
		else:
			_expect(board_text == reference_board, "%s: el tablero público difiere entre asientos (%s)." % [label, viewer])
		# Participantes: solo campos públicos.
		for row in view.get("participants", []):
			for key in (row as Dictionary).keys():
				_expect(ALLOWED_PARTICIPANT_KEYS.has(String(key)), "%s: la vista de %s expone el campo privado '%s' de %s." % [label, viewer, key, row.get("player_id")])
		# Decisiones: solo para el humano activo.
		var pending: Dictionary = view.get("pending_choice", {})
		if active == null or active.player_id != viewer:
			_expect(pending.is_empty(), "%s: %s recibe una decisión fuera de su turno." % [label, viewer])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M1.3 SEAT VIEW TEST ERROR: %s" % message)

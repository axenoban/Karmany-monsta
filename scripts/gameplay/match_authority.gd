class_name KarmanyMatchAuthority
extends RefCounted

# M1.4/M1.5: autoridad de una partida multijugador.
#
# Punto único por el que entran las decisiones humanas (setup y ChoiceRequests).
# Cada comando aceptado se registra en orden. El registro (seed + asientos +
# comandos) basta para reconstruir la partida exacta rejugándola en una sesión
# nueva, porque todo el azar sale de RNG con semilla de la partida.
#
# Decisión del propietario (2026-11-29): persistencia por repetición de
# comandos. Un registro solo es válido para la misma versión de reglas; la
# huella del estado final detecta cualquier divergencia y el registro se
# rechaza sin tocar la partida activa.

const FORMAT_ID: String = "karmany_match_record"
const FORMAT_VERSION: int = 1
# Subir cuando un cambio de reglas o contenido altere el resultado de rejugar.
const RULES_VERSION: String = "m1-2026-11-29"
const MAX_COMMANDS: int = 20000
const MAX_AI_TURNS_PER_ADVANCE: int = 64

const CMD_SETUP: String = "setup"
const CMD_CHOICE: String = "choice"

var runtime: KarmanyMultiAiAlphaRuntime = null
var setup_flow: KarmanyHumanSetupFlow = null
var session: KarmanyFullMatchSession = null
var router: KarmanyPhase46ChoiceRouter = null
var match_seed: int = 0
var primary_seat: StringName = &""
var extra_human_seats: Array[StringName] = []
var commands: Array[Dictionary] = []
# M2.3: eventos públicos (acción resuelta de cada jugador). Se regeneran
# idénticos al rejugar, por eso no forman parte del registro.
var events: Array[Dictionary] = []
var last_error: String = ""

var _bridges: Dictionary = {}
# M4.1: IA de relevo para asientos ausentes o fuera de plazo. Su RNG no forma
# parte del estado de la partida: cada decisión suya se registra como comando
# "auto", y rejugar el registro la reproduce sin consultarla.
var _relief_brain: KarmanyAiBrain = KarmanyAiBrain.new()


# --- Creación -------------------------------------------------------------

func create(seed_value: int, p_primary: StringName, p_extra: Array[StringName] = []) -> bool:
	last_error = ""
	if seed_value == 0:
		return _fail("La partida necesita una seed distinta de 0.")
	var new_runtime := KarmanyMultiAiAlphaRuntime.new()
	if not new_runtime.configure_new(4, seed_value, p_primary, p_extra):
		return _fail("Asientos o seed no válidos.")
	var flow := KarmanyHumanSetupFlow.new()
	if not flow.configure(new_runtime):
		return _fail("Setup no válido: %s" % flow.last_error)
	runtime = new_runtime
	setup_flow = flow
	session = null
	router = null
	match_seed = seed_value
	primary_seat = p_primary
	extra_human_seats = p_extra.duplicate()
	commands.clear()
	events.clear()
	_bridges.clear()
	_relief_brain = KarmanyAiBrain.new()
	_relief_brain.configure(KarmanyAiProfile.ProfileType.OPTIMIZER, seed_value + 4040)
	return true


func get_human_seats() -> Array[StringName]:
	return runtime.ai_match_controller.get_human_player_ids() if runtime != null else ([] as Array[StringName])


func is_setup_phase() -> bool:
	return setup_flow != null and session == null


func is_playing() -> bool:
	return session != null and session.match_state == KarmanyFullMatchSession.MatchState.PLAYING


func is_finished() -> bool:
	return session != null and session.match_state == KarmanyFullMatchSession.MatchState.FINISHED


# Asiento humano que debe decidir ahora (setup o partida), o &"" si nadie.
func get_awaited_seat() -> StringName:
	if is_setup_phase():
		return setup_flow.get_pending_setup_player_id()
	if not is_playing():
		return &""
	var active := runtime.local_session.turn_manager.get_active_player()
	if active != null and runtime.ai_match_controller.is_human_player(active.player_id) and not router.get_pending_choice().is_empty():
		return active.player_id
	return &""


# --- Comandos ---------------------------------------------------------------

func submit_setup_choice(seat: StringName, karmany_id: StringName, auto: bool = false) -> bool:
	last_error = ""
	if not is_setup_phase():
		return _fail("No hay setup en curso.")
	if seat != setup_flow.get_pending_setup_player_id():
		return _fail("No es el turno de setup de %s." % String(seat))
	var candidates := setup_flow.get_human_starting_candidates(seat)
	var index := -1
	for i in range(candidates.size()):
		if candidates[i].karmany_id == karmany_id:
			index = i
	if index < 0:
		return _fail("%s no está entre las opciones de %s." % [String(karmany_id), String(seat)])
	if not setup_flow.select_starting_candidate_for(seat, index) or not setup_flow.confirm_starting_candidate_for(seat):
		return _fail("El setup rechazó la elección: %s" % setup_flow.last_error)
	var command := {"type": CMD_SETUP, "seat": String(seat), "karmany_id": String(karmany_id)}
	if auto:
		command["auto"] = true
	commands.append(command)
	_add_event(seat, "La IA de relevo eligió su Karmany inicial por ausencia." if auto else "Eligió su Karmany inicial.", true)
	if setup_flow.is_ready_to_play():
		if not setup_flow.start_playing():
			return _fail("No se pudo iniciar PLAYING: %s" % setup_flow.last_error)
		session = setup_flow.get_full_session()
		session.verbose_console_output = false
		session.full_action_resolved.connect(_on_action_resolved)
		_add_event(&"", "Preparación completada. Comienza la Ronda 1.", true)
		router = KarmanyPhase46ChoiceRouter.new()
		router.configure(session)
		if not advance():
			return false
	return true


func submit_choice(seat: StringName, kind: int, option_ids: Array[StringName], replacement: StringName = &"", auto: bool = false) -> bool:
	last_error = ""
	if not is_playing():
		return _fail("La partida no está en juego.")
	if seat != get_awaited_seat():
		return _fail("No es el turno de decisión de %s." % String(seat))
	var pending := router.get_pending_choice()
	if int(pending.get("kind", -1)) != kind:
		return _fail("La decisión enviada no corresponde a la pendiente.")
	var before := compute_fingerprint()
	var partial := false
	if not router.resolve_choice(kind, option_ids, replacement):
		# Red de seguridad: si la regla devolvió «rechazada» pero ya cambió el
		# estado, la decisión se registra igualmente. Al rejugar ocurre lo mismo,
		# así registro y clientes nunca se desincronizan.
		if compute_fingerprint() == before:
			return _fail("Decisión rechazada por el estado actual.")
		partial = true
	var ids: Array = []
	for option_id in option_ids:
		ids.append(String(option_id))
	var command := {"type": CMD_CHOICE, "seat": String(seat), "kind": kind, "options": ids, "replacement": String(replacement)}
	if partial:
		command["partial"] = true
	if auto:
		command["auto"] = true
		_add_event(seat, "La IA de relevo decidió por ausencia.", true)
	commands.append(command)
	return advance()


# M4.1: decide por el asiento esperado cuando vence su plazo o está
# desconectado. Acción general: el cerebro IA elige entre las opciones del
# ChoiceRequest. Resto de decisiones: una elección válida por defecto.
func submit_relief(seat: StringName) -> bool:
	last_error = ""
	if seat == &"" or seat != get_awaited_seat():
		return _fail("No hay decisión pendiente para %s." % String(seat))
	if is_setup_phase():
		var candidates := setup_flow.get_human_starting_candidates(seat)
		if candidates.is_empty():
			return _fail("Sin candidatos de setup para el relevo.")
		return submit_setup_choice(seat, candidates[0].karmany_id, true)
	var choice := router.get_pending_choice()
	var kind := int(choice.get("kind", -1))
	var selected: Array[StringName] = []
	if kind == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
		var request := session.get_pending_human_choice_request()
		if request != null:
			var candidates: Array[KarmanyAiActionCandidate] = []
			var ids_by_candidate: Dictionary = {}
			for option_id in request.get_option_ids():
				var candidate := request._candidate_by_option_id.get(option_id, null) as KarmanyAiActionCandidate
				if candidate != null:
					candidates.append(candidate)
					ids_by_candidate[candidate] = option_id
			var best := _relief_brain.choose_action(candidates)
			if best != null:
				selected.append(ids_by_candidate[best])
	if selected.is_empty():
		var required := int(choice.get("required_count", 1))
		var repeat := bool(choice.get("allow_repeated_options", false))
		for row in choice.get("options", []):
			var copies := int(row.get("available_count", 1)) if repeat else 1
			for _i in range(copies):
				if selected.size() < required:
					selected.append(StringName(row.get("option_id", "")))
	var replacement: StringName = &""
	var ids: Array = choice.get("replacement_equipment_ids", [])
	if bool(choice.get("requires_equipment_replacement", false)) and not ids.is_empty():
		replacement = StringName(ids[0])
	return submit_choice(seat, kind, selected, replacement, true)


# Avanza todo lo que no requiere decisión humana: cierre de turno humano sin
# acciones y turnos IA. Determinista: se ejecuta igual al rejugar.
func advance() -> bool:
	var ai_turns := 0
	while is_playing():
		var manager := runtime.local_session.turn_manager
		var active := manager.get_active_player()
		if active == null:
			return _fail("PLAYING sin jugador activo.")
		if runtime.ai_match_controller.is_ai_player(active.player_id):
			ai_turns += 1
			if ai_turns > MAX_AI_TURNS_PER_ADVANCE * 4:
				return _fail("La IA no cede el turno.")
			if not session.run_automated_current_turn():
				return _fail("La IA de %s no pudo jugar: %s" % [String(active.player_id), session.last_error])
			continue
		if not router.get_pending_choice().is_empty():
			return true
		if manager.actions_remaining == 0 and session.finish_human_turn_if_ready():
			continue
		return _fail("%s no tiene decisión pendiente ni puede cerrar turno." % String(active.player_id))
	return true


func get_events_since(index: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i in range(maxi(0, index), events.size()):
		result.append(events[i])
	return result


func _on_action_resolved(player_id: StringName, label: String, success: bool) -> void:
	_add_event(player_id, label, success)


func _add_event(seat: StringName, text: String, success: bool) -> void:
	events.append({"n": events.size(), "seat": String(seat), "text": text, "ok": success})


# --- Vistas -----------------------------------------------------------------

func get_seat_view(seat: StringName) -> Dictionary:
	if session == null:
		return _setup_view(seat)
	if not _bridges.has(seat):
		var bridge := KarmanyPhase46AlphaHudBridge.new()
		if not bridge.configure(session, seat):
			return {}
		_bridges[seat] = bridge
	return (_bridges[seat] as KarmanyPhase46AlphaHudBridge).get_seat_view(router)


func _setup_view(seat: StringName) -> Dictionary:
	if setup_flow == null:
		return {}
	var candidates: Array = []
	for candidate in setup_flow.get_human_starting_candidates(seat):
		candidates.append({"karmany_id": candidate.karmany_id, "display_name": candidate.display_name, "power": candidate.power})
	var trainer := setup_flow.get_human_trainer(seat)
	return {
		"phase": "SETUP",
		"viewer_player_id": seat,
		"awaited_seat": setup_flow.get_pending_setup_player_id(),
		"trainer": trainer.display_name if trainer != null else "",
		"candidates": candidates,
		"public": setup_flow.get_public_setup_snapshot(),
	}


# --- Registro y restauración ---------------------------------------------------

func to_record() -> Dictionary:
	var extra: Array = []
	for seat in extra_human_seats:
		extra.append(String(seat))
	return {
		"format": FORMAT_ID,
		"version": FORMAT_VERSION,
		"rules_version": RULES_VERSION,
		"engine": Engine.get_version_info().get("string", ""),
		"seed": str(match_seed),
		"primary_seat": String(primary_seat),
		"extra_human_seats": extra,
		"commands": commands.duplicate(true),
		"command_count": commands.size(),
		"fingerprint": compute_fingerprint(),
	}


# Reconstruye una partida desde un registro. Nunca toca otra autoridad: si algo
# falla devuelve {"ok": false, "error": ...} y la partida activa sigue intacta.
static func restore(record: Variant) -> Dictionary:
	var problem := validate_record(record)
	if not problem.is_empty():
		return {"ok": false, "error": problem}
	var data: Dictionary = record
	var extra: Array[StringName] = []
	for seat in data["extra_human_seats"]:
		extra.append(StringName(String(seat)))
	var candidate := KarmanyMatchAuthority.new()
	if not candidate.create(int(String(data["seed"])), StringName(String(data["primary_seat"])), extra):
		return {"ok": false, "error": "No se pudo reconstruir la partida: %s" % candidate.last_error}
	var index := 0
	for command in data["commands"]:
		var ok := false
		var seat := StringName(String(command["seat"]))
		if String(command["type"]) == CMD_SETUP:
			ok = candidate.submit_setup_choice(seat, StringName(String(command["karmany_id"])), bool(command.get("auto", false)))
		else:
			var ids: Array[StringName] = []
			for option_id in command["options"]:
				ids.append(StringName(String(option_id)))
			ok = candidate.submit_choice(seat, int(command["kind"]), ids, StringName(String(command["replacement"])), bool(command.get("auto", false)))
		if not ok:
			return {"ok": false, "error": "El comando %d no se pudo rejugar: %s" % [index, candidate.last_error]}
		index += 1
	if candidate.compute_fingerprint() != String(data["fingerprint"]):
		return {"ok": false, "error": "La partida rejugada no coincide con la guardada (versión distinta o registro alterado)."}
	return {"ok": true, "authority": candidate}


static func validate_record(record: Variant) -> String:
	if not (record is Dictionary):
		return "El registro no es un objeto."
	var data: Dictionary = record
	if String(data.get("format", "")) != FORMAT_ID or not (data.get("version") is int or data.get("version") is float) or int(data.get("version", 0)) != FORMAT_VERSION:
		return "Formato o versión de registro no compatibles."
	if String(data.get("rules_version", "")) != RULES_VERSION:
		return "El registro es de otra versión de reglas (%s)." % String(data.get("rules_version", "?"))
	if not (data.get("seed") is String) or not String(data["seed"]).is_valid_int() or int(String(data["seed"])) == 0:
		return "Seed ausente o no válida."
	if not (data.get("primary_seat") is String) or not (data.get("extra_human_seats") is Array):
		return "Asientos ausentes o mal formados."
	for seat in data["extra_human_seats"]:
		if not (seat is String):
			return "Asiento humano mal formado."
	if not (data.get("commands") is Array) or not (data.get("fingerprint") is String):
		return "Comandos o huella ausentes."
	var list: Array = data["commands"]
	if list.size() > MAX_COMMANDS or int(data.get("command_count", -1)) != list.size():
		return "El número de comandos no coincide (registro truncado o alterado)."
	for command in list:
		if not (command is Dictionary) or not (command.get("seat") is String):
			return "Comando mal formado."
		if command.has("auto") and not (command["auto"] is bool):
			return "Marca de relevo mal formada."
		if command.has("partial") and not (command["partial"] is bool):
			return "Marca de aplicación parcial mal formada."
		match String(command.get("type", "")):
			CMD_SETUP:
				if not (command.get("karmany_id") is String):
					return "Comando de setup mal formado."
			CMD_CHOICE:
				if not (command.get("kind") is int or command.get("kind") is float) or not (command.get("options") is Array) or not (command.get("replacement") is String):
					return "Comando de decisión mal formado."
				for option_id in command["options"]:
					if not (option_id is String):
						return "Opción mal formada."
			_:
				return "Tipo de comando desconocido."
	return ""


# Huella del estado completo, incluida la información privada y los RNG.
func compute_fingerprint() -> String:
	var parts: Array = [match_seed, String(primary_seat), extra_human_seats, commands.size()]
	if session == null:
		parts.append(setup_flow.get_pending_setup_player_id() if setup_flow != null else &"")
		parts.append(setup_flow.confirmed_choice_by_player if setup_flow != null else {})
		return var_to_str(parts).sha256_text()
	var manager := runtime.local_session.turn_manager
	parts.append([int(session.match_state), manager.current_round, manager.actions_remaining, String(manager.get_active_player().player_id) if manager.get_active_player() != null else ""])
	parts.append([session._setup_rng.state, session._action_rng.state, runtime._content_rng.state, session._auto_human_brain.rng.state if session._auto_human_brain != null else 0])
	for ai_id in runtime.ai_match_controller.get_ai_player_ids():
		parts.append(runtime.ai_match_controller.get_ai_controller(ai_id).brain.rng.state)
	for player in runtime.local_session.players:
		var hand: Array = []
		for card in player.get_resonance_hand():
			hand.append(String(card.resonance_id))
		var equipment: Array = []
		for card in player.get_equipped_equipment():
			equipment.append(String(card.equipment_id))
		var karmany := player.get_active_karmany()
		var assignment := runtime.objectives_missions.get_mission_assignment(player.player_id)
		var book := runtime.coordinator.get_book_state(player.player_id)
		parts.append([
			String(player.player_id), player.current_coord, player.mn, player.mr, player.ek, player.fa,
			runtime.local_session.legacy_points.get_points(player.player_id), hand, equipment,
			String(karmany.karmany_data.karmany_id) if karmany != null and karmany.karmany_data != null else "",
			book.level if book != null else 0,
			assignment.is_completed() if assignment != null else false,
		])
	for coord in runtime.board_state.get_coords():
		parts.append([coord, runtime.board_state.is_revealed(coord), String(runtime.board_state.get_occupying_unit_id(coord))])
	var market: Array = []
	for card in runtime.equipment_market.get_visible():
		market.append(String(card.equipment_id))
	parts.append(market)
	parts.append("\n".join(session.get_alpha_log()).sha256_text())
	parts.append(var_to_str(router.get_pending_choice()).sha256_text())
	return var_to_str(parts).sha256_text()


# --- Archivo ----------------------------------------------------------------

# Escritura robusta: archivo temporal y renombrado. La política de slots,
# autoguardado y copias (D47-04/05) queda para F47-B; aquí la ruta la decide
# quien llama.
func save_to_file(path: String) -> bool:
	if path.is_empty():
		return _fail("Ruta vacía.")
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return _fail("No se pudo escribir %s." % tmp)
	file.store_string(JSON.stringify(to_record()))
	file.close()
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path)) != OK:
		return _fail("No se pudo reemplazar %s." % path)
	return true


static func load_from_file(path: String) -> Dictionary:
	if path.is_empty() or not FileAccess.file_exists(path):
		return {"ok": false, "error": "No existe el archivo."}
	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	if json.parse(text) != OK:
		return {"ok": false, "error": "El archivo no es JSON válido."}
	return restore(json.data)


func _fail(message: String) -> bool:
	last_error = message
	return false

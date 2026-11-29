extends Node

# M1.4: guardar/restaurar por repetición de comandos.
# - En cada comando, el registro se restaura en una sesión nueva y reproduce la
#   misma huella de estado (incluidos RNG, manos, misiones y decisión pendiente)
#   y las mismas vistas de asiento.
# - Original y restaurada continúan con los mismos comandos y terminan iguales.
# - Disco con escritura temporal + renombrado.
# - Registros alterados, truncados o de otra versión se rechazan sin tocar la
#   partida activa.

const TEST_PATH: String = "user://m1_match_record_test.json"

var _failures: Array[String] = []
var _restores := 0
var _kinds: Dictionary = {}


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M1.4 MATCH RECORD TEST")
	print("================================")
	_test_restore_every_command(471401, &"player_1", [&"player_3"], 11)
	if _failures.is_empty():
		_test_restore_every_command(471402, &"player_1", [&"player_2", &"player_3", &"player_4"], 23)
	if _failures.is_empty():
		_test_continuation_and_disk()
	if _failures.is_empty():
		_test_rejections()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M1.4 MATCH RECORD OK - %d restauraciones exactas por repetición, continuidad hasta FINISHED, disco y rechazos atómicos. Decisiones cubiertas: %s" % [_restores, str(_kinds.keys())])
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 8):
		push_error(failure)
	get_tree().quit(1)


func _new_match(seed_value: int, primary: StringName, extra: Array[StringName]) -> KarmanyMatchAuthority:
	var authority := KarmanyMatchAuthority.new()
	if not authority.create(seed_value, primary, extra):
		_fail("No se pudo crear la partida %d: %s" % [seed_value, authority.last_error])
		return null
	return authority


# Política variada pero determinista para recorrer distintas decisiones.
func _play_one(authority: KarmanyMatchAuthority, policy: RandomNumberGenerator) -> bool:
	var seat := authority.get_awaited_seat()
	if seat == &"":
		return false
	if authority.is_setup_phase():
		var candidates := authority.setup_flow.get_human_starting_candidates(seat)
		return authority.submit_setup_choice(seat, candidates[policy.randi_range(0, candidates.size() - 1)].karmany_id)
	var choice := authority.router.get_pending_choice()
	var kind := int(choice.get("kind", 0))
	_kinds[kind] = true
	var options: Array = choice.get("options", [])
	var required := int(choice.get("required_count", 1))
	var selected: Array[StringName] = []
	var pool: Array[StringName] = []
	for row in options:
		var copies := int(row.get("available_count", 1)) if bool(choice.get("allow_repeated_options", false)) else 1
		for _i in range(copies):
			pool.append(StringName(row.get("option_id", "")))
	var start := policy.randi_range(0, maxi(0, pool.size() - 1))
	for i in range(pool.size()):
		if selected.size() < required:
			selected.append(pool[(start + i) % pool.size()])
	var replacement: StringName = &""
	var ids: Array = choice.get("replacement_equipment_ids", [])
	if bool(choice.get("requires_equipment_replacement", false)) and not ids.is_empty():
		replacement = StringName(ids[0])
	if not authority.submit_choice(seat, kind, selected, replacement):
		_fail("Decisión rechazada en la partida original: %s" % authority.last_error)
		return false
	return true


func _views(authority: KarmanyMatchAuthority) -> String:
	var all: Array = []
	for player in authority.runtime.local_session.players:
		all.append(authority.get_seat_view(player.player_id))
	return var_to_str(all)


func _test_restore_every_command(seed_value: int, primary: StringName, extra: Array[StringName], policy_seed: int) -> void:
	var authority := _new_match(seed_value, primary, extra)
	if authority == null:
		return
	var policy := RandomNumberGenerator.new()
	policy.seed = policy_seed
	var guard := 0
	while not authority.is_finished() and guard < 2000:
		guard += 1
		if not _play_one(authority, policy):
			_fail("seed %d: la partida se detuvo sin terminar: %s" % [seed_value, authority.last_error])
			return
		var record := authority.to_record()
		var restored := KarmanyMatchAuthority.restore(JSON.parse_string(JSON.stringify(record)))
		_restores += 1
		if not bool(restored.get("ok", false)):
			_fail("seed %d, comando %d: restauración fallida: %s" % [seed_value, authority.commands.size(), restored.get("error", "")])
			return
		var copy: KarmanyMatchAuthority = restored["authority"]
		if copy.compute_fingerprint() != authority.compute_fingerprint() or copy.get_awaited_seat() != authority.get_awaited_seat():
			_fail("seed %d, comando %d: la restauración difiere del original." % [seed_value, authority.commands.size()])
			return
		if _views(copy) != _views(authority):
			_fail("seed %d, comando %d: las vistas de asiento difieren tras restaurar." % [seed_value, authority.commands.size()])
			return
	_expect(authority.is_finished(), "seed %d: la partida no terminó." % seed_value)
	print("M1.4 RECORD | seed=%d | humanos=%d | comandos=%d | restauraciones exactas=%d" % [seed_value, authority.get_human_seats().size(), authority.commands.size(), _restores])


func _test_continuation_and_disk() -> void:
	var original := _new_match(471403, &"player_2", [&"player_4"])
	if original == null:
		return
	var policy := RandomNumberGenerator.new()
	policy.seed = 31
	for _i in range(9):
		_play_one(original, policy)
	_expect(original.save_to_file(TEST_PATH), "No se pudo guardar en disco: %s" % original.last_error)
	_expect(not FileAccess.file_exists(TEST_PATH + ".tmp"), "Quedó el archivo temporal tras guardar.")
	var loaded := KarmanyMatchAuthority.load_from_file(TEST_PATH)
	if not bool(loaded.get("ok", false)):
		_fail("No se pudo cargar desde disco: %s" % loaded.get("error", ""))
		return
	var copy: KarmanyMatchAuthority = loaded["authority"]
	# Ambas continúan con la misma política y deben terminar idénticas.
	var policy_a := RandomNumberGenerator.new()
	policy_a.seed = 77
	var policy_b := RandomNumberGenerator.new()
	policy_b.seed = 77
	var guard := 0
	while not original.is_finished() and guard < 2000:
		guard += 1
		_play_one(original, policy_a)
		_play_one(copy, policy_b)
	_expect(original.is_finished() and copy.is_finished(), "Original o copia no terminaron.")
	_expect(original.compute_fingerprint() == copy.compute_fingerprint(), "La partida restaurada desde disco terminó distinta del original.")
	_expect(String(original.session.final_result.get("state", "")) == String(copy.session.final_result.get("state", "")), "Resultados finales distintos.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	print("M1.4 RECORD | continuidad desde disco hasta FINISHED: idéntica (%d comandos)" % original.commands.size())


func _test_rejections() -> void:
	var active := _new_match(471404, &"player_1", [&"player_3"])
	if active == null:
		return
	var policy := RandomNumberGenerator.new()
	policy.seed = 5
	for _i in range(6):
		_play_one(active, policy)
	var before := active.compute_fingerprint()
	var good := active.to_record()

	var cases: Dictionary = {}
	cases["no es objeto"] = "texto"
	var bad_format := good.duplicate(true)
	bad_format["format"] = "karmany_monsta_save"
	cases["formato F26"] = bad_format
	var other_rules := good.duplicate(true)
	other_rules["rules_version"] = "m0"
	cases["otra versión de reglas"] = other_rules
	var truncated := good.duplicate(true)
	(truncated["commands"] as Array).pop_back()
	cases["truncado"] = truncated
	var truncated_consistent := truncated.duplicate(true)
	truncated_consistent["command_count"] = (truncated_consistent["commands"] as Array).size()
	cases["truncado con contador ajustado"] = truncated_consistent
	var tampered := good.duplicate(true)
	var last: Dictionary = (tampered["commands"] as Array).back()
	if last.get("type") == KarmanyMatchAuthority.CMD_CHOICE:
		last["options"] = ["opcion_inexistente"]
	else:
		last["karmany_id"] = "K-99"
	cases["comando alterado"] = tampered
	var foreign_seat := good.duplicate(true)
	foreign_seat["extra_human_seats"] = ["player_9"]
	cases["asiento inexistente"] = foreign_seat
	var bad_seed := good.duplicate(true)
	bad_seed["seed"] = "abc"
	cases["seed inválida"] = bad_seed
	# Rejugables sin error pero con otro estado: solo la huella los detecta.
	var wrong_fingerprint := good.duplicate(true)
	wrong_fingerprint["fingerprint"] = "0".repeat(64)
	cases["huella manipulada"] = wrong_fingerprint
	var other_seed := good.duplicate(true)
	other_seed["seed"] = "471499"
	cases["seed distinta"] = other_seed

	for label in cases.keys():
		var result := KarmanyMatchAuthority.restore(cases[label])
		_expect(not bool(result.get("ok", true)), "Se aceptó un registro inválido: %s." % label)
		_expect(not String(result.get("error", "")).is_empty(), "Rechazo sin mensaje: %s." % label)
		_expect(active.compute_fingerprint() == before, "Un rechazo (%s) alteró la partida activa." % label)
	var garbage := KarmanyMatchAuthority.load_from_file("user://no_existe.json")
	_expect(not bool(garbage.get("ok", true)), "Se aceptó un archivo inexistente.")
	print("M1.4 RECORD | %d registros inválidos rechazados con mensaje y sin tocar la partida activa" % cases.size())


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M1.4 MATCH RECORD TEST ERROR: %s" % message)

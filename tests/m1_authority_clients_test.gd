extends Node

# M1.5 · criterio de cierre de M1: 4 humanos simulados terminan una partida
# sin filtrar información. Cada "cliente" solo recibe su vista de asiento y
# decide a partir de ella, como hará por red en M2. La autoridad rechaza
# comandos fuera de turno o con opciones que el asiento no tiene.

const SEED: int = 471501

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M1.5 AUTHORITY CLIENTS TEST")
	print("================================")
	await _run()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M1.5 AUTHORITY CLIENTS OK - 4 clientes deciden solo con su vista de asiento hasta FINISHED; comandos fuera de turno o falsos rechazados sin cambiar el estado.")
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 8):
		push_error(failure)
	get_tree().quit(1)


func _run() -> void:
	var authority := KarmanyMatchAuthority.new()
	if not authority.create(SEED, &"player_1", [&"player_2", &"player_3", &"player_4"]):
		_fail("No se pudo crear la partida: %s" % authority.last_error)
		return
	var seats: Array[StringName] = authority.get_human_seats()
	var policy := RandomNumberGenerator.new()
	policy.seed = 9
	var rejected := 0
	var steps := 0
	while not authority.is_finished() and steps < 2000 and _failures.is_empty():
		steps += 1
		var awaited := authority.get_awaited_seat()
		if awaited == &"":
			_fail("Nadie tiene el turno y la partida no terminó: %s" % authority.last_error)
			return
		var views: Dictionary = {}
		for seat in seats:
			views[seat] = authority.get_seat_view(seat)
		# Solo el asiento esperado tiene algo que decidir en su vista.
		for seat in seats:
			var view: Dictionary = views[seat]
			var has_decision: bool = false
			if authority.is_setup_phase():
				has_decision = not (view.get("candidates", []) as Array).is_empty() and view.get("awaited_seat") == seat
			else:
				has_decision = not (view.get("pending_choice", {}) as Dictionary).is_empty()
			_expect(has_decision == (seat == awaited), "Paso %d: %s %s decisión en su vista." % [steps, seat, "tiene" if has_decision else "no tiene"])
		# Un asiento fuera de turno intenta jugar: se rechaza sin cambios.
		if steps % 5 == 0:
			var intruder: StringName = seats[(seats.find(awaited) + 1) % seats.size()]
			var before := authority.compute_fingerprint()
			var accepted := false
			if authority.is_setup_phase():
				accepted = authority.submit_setup_choice(intruder, &"K-01")
			else:
				var kind := int((views[awaited]["pending_choice"] as Dictionary).get("kind", 1))
				accepted = authority.submit_choice(intruder, kind, [&"cualquiera"] as Array[StringName])
			_expect(not accepted and authority.compute_fingerprint() == before, "Paso %d: se aceptó un comando fuera de turno de %s." % [steps, intruder])
			rejected += 1
		# El asiento esperado decide usando únicamente su vista.
		var own: Dictionary = views[awaited]
		if authority.is_setup_phase():
			var candidates: Array = own.get("candidates", [])
			if not authority.submit_setup_choice(awaited, StringName(candidates[policy.randi_range(0, candidates.size() - 1)]["karmany_id"])):
				_fail("Paso %d: setup de %s rechazado: %s" % [steps, awaited, authority.last_error])
			continue
		var choice: Dictionary = own["pending_choice"]
		if steps % 7 == 0:
			var before_forged := authority.compute_fingerprint()
			var forged := authority.submit_choice(awaited, int(choice.get("kind", 0)), [&"opcion_falsa"] as Array[StringName])
			_expect(not forged and authority.compute_fingerprint() == before_forged, "Paso %d: se aceptó una opción inexistente." % steps)
			rejected += 1
		var pool: Array[StringName] = []
		for row in choice.get("options", []):
			var copies := int(row.get("available_count", 1)) if bool(choice.get("allow_repeated_options", false)) else 1
			for _i in range(copies):
				pool.append(StringName(row.get("option_id", "")))
		var selected: Array[StringName] = []
		var start := policy.randi_range(0, maxi(0, pool.size() - 1))
		for i in range(pool.size()):
			if selected.size() < int(choice.get("required_count", 1)):
				selected.append(pool[(start + i) % pool.size()])
		var replacement: StringName = &""
		var ids: Array = choice.get("replacement_equipment_ids", [])
		if bool(choice.get("requires_equipment_replacement", false)) and not ids.is_empty():
			replacement = StringName(ids[0])
		if not authority.submit_choice(awaited, int(choice.get("kind", 0)), selected, replacement):
			_fail("Paso %d: decisión de %s rechazada: %s" % [steps, awaited, authority.last_error])
		if steps % 50 == 0:
			await get_tree().process_frame
	_expect(authority.is_finished(), "La partida no terminó (pasos=%d)." % steps)
	# El registro final reproduce la partida.
	var restored := KarmanyMatchAuthority.restore(JSON.parse_string(JSON.stringify(authority.to_record())))
	_expect(bool(restored.get("ok", false)) and (restored["authority"] as KarmanyMatchAuthority).compute_fingerprint() == authority.compute_fingerprint(), "El registro final no reproduce la partida.")
	print("M1.5 CLIENTS | pasos=%d | comandos registrados=%d | rechazos=%d | resultado=%s" % [steps, authority.commands.size(), rejected, String(authority.session.final_result.get("state", ""))])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M1.5 AUTHORITY CLIENTS TEST ERROR: %s" % message)

extends Node

# M2.1: el protocolo acepta solo mensajes bien formados y convierte las vistas a JSON.

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M2.1 PROTOCOL TEST")
	print("================================")
	var P := KarmanyNetProtocol
	# Válidos (incluido el viaje de ida y vuelta de los constructores).
	var hello := P.parse_client_message(P.hello(&"player_2", "ABC123"))
	_expect(hello.ok and hello.msg.seat == &"player_2" and hello.msg.code == "ABC123", "hello válido rechazado.")
	var setup := P.parse_client_message(P.setup_command(3, &"K-01"))
	_expect(setup.ok and setup.msg.seq == 3 and setup.msg.karmany_id == &"K-01", "setup válido rechazado.")
	var choice := P.parse_client_message(P.choice_command(4, 1, [&"choice_1_1"], &""))
	_expect(choice.ok and choice.msg.kind == 1 and choice.msg.options == ([&"choice_1_1"] as Array[StringName]), "choice válido rechazado.")
	_expect(P.parse_client_message('{"t":"ping"}').ok, "ping rechazado.")
	# Inválidos.
	var bad: Dictionary = {
		"vacío": "",
		"no JSON": "hola",
		"array": "[1,2]",
		"tipo desconocido": '{"t":"admin"}',
		"versión": '{"t":"hello","v":99,"seat":"player_1","code":"X"}',
		"asiento fuera de rango": '{"t":"hello","v":1,"seat":"player_9","code":"X"}',
		"código vacío": '{"t":"hello","v":1,"seat":"player_1","code":""}',
		"seq negativa": '{"t":"command","seq":-1,"type":"setup","karmany_id":"K-01"}',
		"seq texto": '{"t":"command","seq":"1","type":"setup","karmany_id":"K-01"}',
		"comando desconocido": '{"t":"command","seq":1,"type":"cheat"}',
		"opciones vacías": '{"t":"command","seq":1,"type":"choice","kind":1,"options":[],"replacement":""}',
		"opción no texto": '{"t":"command","seq":1,"type":"choice","kind":1,"options":[5],"replacement":""}',
		"demasiadas opciones": '{"t":"command","seq":1,"type":"choice","kind":1,"options":%s,"replacement":""}' % JSON.stringify(range(20).map(func(i: int) -> String: return "o%d" % i)),
		"kind fuera de rango": '{"t":"command","seq":1,"type":"choice","kind":99,"options":["a"],"replacement":""}',
		"demasiado grande": '{"t":"ping","x":"%s"}' % "a".repeat(9000),
	}
	for label in bad.keys():
		var result := P.parse_client_message(bad[label])
		_expect(not result.ok and not String(result.get("error", "")).is_empty(), "Se aceptó un mensaje inválido: %s." % label)
	# Conversión a JSON.
	var wire: Variant = P.to_wire({&"a": Vector2i(2, -3), "b": PackedStringArray(["x"]), "c": [&"y"], "d": RefCounted.new()})
	_expect(JSON.stringify(wire) == '{"a":[2,-3],"b":["x"],"c":["y"],"d":null}', "to_wire no convierte bien: %s" % JSON.stringify(wire))
	print("")
	print("================================")
	if _failures.is_empty():
		print("M2.1 PROTOCOL OK - 4 mensajes válidos y %d inválidos rechazados con motivo; vistas convertibles a JSON." % bad.size())
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("M2.1 PROTOCOL TEST ERROR: %s" % message)

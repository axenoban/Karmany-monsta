extends Node

# Servidor de partida sin pantalla (M2). Uso:
#   godot --headless --path . res://server/match_server.tscn -- --port=8910 --seed=12345 --humans=4
#   godot --headless --path . res://server/match_server.tscn -- --port=8910 --resume=user://partida.json
#   SUPABASE_URL=... SUPABASE_SERVICE_ROLE_KEY=... godot --headless --path . res://server/match_server.tscn -- --service --port=8910
# Opciones: --port (8910), --seed (aleatoria), --humans (2-4, asientos player_1..N),
# --state (ruta del estado; por defecto user://karmany_server_state.json), --resume (ruta a reanudar),
# --service (salas en línea de Supabase; claves por variables de entorno), --state-dir (estado por sala),
# --turn-seconds (90) y --away-seconds (20) o TURN_SECONDS / AWAY_SECONDS.

const DEFAULT_PORT: int = 8910
const DEFAULT_STATE: String = "user://karmany_server_state.json"

var server: KarmanyMatchServer = null


func _ready() -> void:
	var args := _parse_args(OS.get_cmdline_user_args())
	server = KarmanyMatchServer.new()
	add_child(server)
	var port := int(args.get("port", DEFAULT_PORT))
	# M4.1: plazo por decisión y gracia por desconexión (segundos).
	server.turn_seconds = float(args.get("turn-seconds", OS.get_environment("TURN_SECONDS") if OS.get_environment("TURN_SECONDS") != "" else "90"))
	server.away_seconds = float(args.get("away-seconds", OS.get_environment("AWAY_SECONDS") if OS.get_environment("AWAY_SECONDS") != "" else "20"))
	var ok := false
	if args.has("service"):
		# Producción: SUPABASE_URL + SUPABASE_ANON_KEY + KARMANY_SERVER_SECRET
		# (mínimo privilegio). Alternativa: SUPABASE_SERVICE_ROLE_KEY.
		var url := OS.get_environment("SUPABASE_URL")
		var secret := OS.get_environment("KARMANY_SERVER_SECRET")
		var key := OS.get_environment("SUPABASE_ANON_KEY") if not secret.is_empty() else OS.get_environment("SUPABASE_SERVICE_ROLE_KEY")
		var resolver := KarmanySupabaseRoomResolver.new()
		add_child(resolver)
		if not resolver.configure(url, key, "/rest/v1", secret):
			push_error("SERVIDOR KARMANY: faltan SUPABASE_URL y SUPABASE_ANON_KEY + KARMANY_SERVER_SECRET (o SUPABASE_SERVICE_ROLE_KEY).")
			get_tree().quit(1)
			return
		if not server.start_service(port, resolver, String(args.get("state-dir", "user://rooms"))):
			push_error("SERVIDOR KARMANY: %s" % server.last_error)
			get_tree().quit(1)
			return
		print("SERVIDOR KARMANY (salas en línea) listo en el puerto %d" % server.get_port())
		return
	if args.has("resume"):
		ok = server.start_from_state(port, String(args["resume"]))
	else:
		var humans := clampi(int(args.get("humans", 4)), 1, 4)
		var extra: Array[StringName] = []
		for i in range(2, humans + 1):
			extra.append(StringName("player_%d" % i))
		var seed_value := int(args.get("seed", 0))
		if seed_value == 0:
			seed_value = absi(int(Crypto.new().generate_random_bytes(4).decode_u32(0))) + 1
		ok = server.start_new(port, seed_value, &"player_1", extra, String(args.get("state", DEFAULT_STATE)))
	if not ok:
		push_error("SERVIDOR KARMANY: %s" % server.last_error)
		get_tree().quit(1)
		return
	print("SERVIDOR KARMANY listo en el puerto %d · seed %d" % [server.get_port(), server.authority.match_seed])
	for seat in server.seat_codes.keys():
		print("  %s · código %s" % [String(seat), server.get_seat_code(seat)])


func _parse_args(raw: PackedStringArray) -> Dictionary:
	var result: Dictionary = {}
	for arg in raw:
		if arg.begins_with("--") and arg.contains("="):
			result[arg.substr(2, arg.find("=") - 2)] = arg.substr(arg.find("=") + 1)
		elif arg.begins_with("--"):
			result[arg.substr(2)] = true
	return result

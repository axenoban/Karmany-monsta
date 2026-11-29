class_name KarmanySupabaseClient
extends Node

# M3.3: cliente HTTP mínimo de Supabase (Auth + funciones RPC + lectura REST).
# Funciona igual en escritorio y en web (HTTPRequest usa fetch en el navegador).
# Con la clave pública (anon/publishable) actúa como el jugador que inició
# sesión; con la clave de servicio (solo en el servidor) actúa como servidor.

const SESSION_PATH: String = "user://karmany_session.json"
const TIMEOUT_S: float = 15.0

var base_url: String = ""
var api_key: String = ""
var access_token: String = ""
var refresh_token: String = ""
var expires_at: int = 0
var user_id: String = ""
var persist_session: bool = true
# Supabase expone PostgREST bajo /rest/v1; un PostgREST local (tests) no.
var rest_prefix: String = "/rest/v1"


func configure(p_url: String, p_api_key: String) -> bool:
	base_url = p_url.strip_edges().trim_suffix("/")
	api_key = p_api_key.strip_edges()
	return base_url.begins_with("http") and not api_key.is_empty()


func is_signed_in() -> bool:
	return not access_token.is_empty()


# --- Auth -------------------------------------------------------------------

func sign_up(email: String, password: String, username: String) -> Dictionary:
	var result := await _request(HTTPClient.METHOD_POST, "/auth/v1/signup", {"email": email, "password": password, "data": {"username": username}}, false)
	if result.ok and result.data is Dictionary and (result.data as Dictionary).has("access_token"):
		_take_session(result.data)
	return result


func sign_in(email: String, password: String) -> Dictionary:
	var result := await _request(HTTPClient.METHOD_POST, "/auth/v1/token?grant_type=password", {"email": email, "password": password}, false)
	if result.ok:
		_take_session(result.data)
	return result


# M4: inicio de sesión con un proveedor externo (Google) por OAuth con PKCE.
# El verificador se guarda en user:// porque en web la página se recarga al
# volver de Google; el código de retorno solo sirve junto a ese verificador.
const PKCE_PATH: String = "user://karmany_pkce.json"


func build_oauth_url(provider: String, redirect_to: String) -> String:
	var verifier := _b64url(Crypto.new().generate_random_bytes(32))
	var file := FileAccess.open(PKCE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"verifier": verifier}))
		file.close()
	return "%s/auth/v1/authorize?provider=%s&redirect_to=%s&code_challenge=%s&code_challenge_method=s256" % [
		base_url, provider.uri_encode(), redirect_to.uri_encode(), pkce_challenge(verifier)]


static func pkce_challenge(verifier: String) -> String:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(verifier.to_utf8_buffer())
	return _b64url(hashing.finish())


func exchange_oauth_code(auth_code: String) -> Dictionary:
	var verifier := ""
	if FileAccess.file_exists(PKCE_PATH):
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(PKCE_PATH)) == OK and json.data is Dictionary:
			verifier = String(json.data.get("verifier", ""))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PKCE_PATH))
	if verifier.is_empty() or auth_code.is_empty():
		return {"ok": false, "status": 0, "data": null, "error": "El inicio de sesión con Google caducó; inténtalo de nuevo."}
	var result := await _request(HTTPClient.METHOD_POST, "/auth/v1/token?grant_type=pkce", {"auth_code": auth_code, "code_verifier": verifier}, false)
	if result.ok:
		_take_session(result.data)
	return result


static func _b64url(bytes: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(bytes).replace("+", "-").replace("/", "_").replace("=", "")


func refresh_session() -> Dictionary:
	if refresh_token.is_empty():
		return {"ok": false, "status": 0, "data": null, "error": "No hay sesión guardada."}
	var result := await _request(HTTPClient.METHOD_POST, "/auth/v1/token?grant_type=refresh_token", {"refresh_token": refresh_token}, false)
	if result.ok:
		_take_session(result.data)
	else:
		clear_session()
	return result


func sign_out() -> void:
	if is_signed_in():
		await _request(HTTPClient.METHOD_POST, "/auth/v1/logout", {}, true)
	clear_session()


func load_saved_session() -> bool:
	if not persist_session or not FileAccess.file_exists(SESSION_PATH):
		return false
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(SESSION_PATH)) != OK or not (json.data is Dictionary):
		return false
	refresh_token = String(json.data.get("refresh_token", ""))
	return not refresh_token.is_empty()


func clear_session() -> void:
	access_token = ""
	refresh_token = ""
	expires_at = 0
	user_id = ""
	if FileAccess.file_exists(SESSION_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SESSION_PATH))


# --- Datos ------------------------------------------------------------------

func call_rpc(function_name: String, args: Dictionary = {}) -> Dictionary:
	await _ensure_fresh()
	return await _request(HTTPClient.METHOD_POST, "%s/rpc/%s" % [rest_prefix, function_name.uri_encode()], args, true)


func select(path_and_query: String) -> Dictionary:
	await _ensure_fresh()
	return await _request(HTTPClient.METHOD_GET, "%s/%s" % [rest_prefix, path_and_query], null, true)


# --- Interno ----------------------------------------------------------------

func _ensure_fresh() -> void:
	if is_signed_in() and expires_at > 0 and Time.get_unix_time_from_system() > expires_at - 60:
		await refresh_session()


func _take_session(data: Variant) -> void:
	if not (data is Dictionary):
		return
	access_token = String(data.get("access_token", ""))
	refresh_token = String(data.get("refresh_token", refresh_token))
	expires_at = int(Time.get_unix_time_from_system()) + int(data.get("expires_in", 3600))
	var user: Variant = data.get("user", {})
	user_id = String((user as Dictionary).get("id", "")) if user is Dictionary else ""
	if persist_session and not refresh_token.is_empty():
		var file := FileAccess.open(SESSION_PATH, FileAccess.WRITE)
		if file != null:
			file.store_string(JSON.stringify({"refresh_token": refresh_token}))
			file.close()


func _request(method: int, path: String, body: Variant, authorized: bool) -> Dictionary:
	if base_url.is_empty():
		return {"ok": false, "status": 0, "data": null, "error": "Servicio en línea no configurado."}
	var http := HTTPRequest.new()
	http.timeout = TIMEOUT_S
	# En web el navegador ya descomprime la respuesta; si Godot ve la cabecera
	# Content-Encoding intenta descomprimir de nuevo y falla
	# (RESULT_BODY_DECOMPRESS_FAILED) aunque el servidor respondió 200.
	http.accept_gzip = not OS.has_feature("web")
	add_child(http)
	var headers := PackedStringArray([
		"apikey: %s" % api_key,
		"Content-Type: application/json",
		"Accept: application/json",
		"Authorization: Bearer %s" % (access_token if authorized and not access_token.is_empty() else api_key),
	])
	var payload := "" if body == null else JSON.stringify(body)
	var err := http.request(base_url + path, headers, method, payload)
	if err != OK:
		http.queue_free()
		return {"ok": false, "status": 0, "data": null, "error": "No se pudo enviar la petición (%d)." % err}
	var response: Array = await http.request_completed
	http.queue_free()
	var status: int = int(response[1])
	var text: String = (response[3] as PackedByteArray).get_string_from_utf8()
	var data: Variant = null
	if not text.is_empty():
		var json := JSON.new()
		if json.parse(text) == OK:
			data = json.data
	if int(response[0]) != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "status": status, "data": data, "error": "Sin conexión con el servicio en línea (código %d)." % int(response[0])}
	if status < 200 or status >= 300:
		return {"ok": false, "status": status, "data": data, "error": _error_message(data, status)}
	return {"ok": true, "status": status, "data": data, "error": ""}


func _error_message(data: Variant, status: int) -> String:
	if data is Dictionary:
		for key in ["message", "msg", "error_description", "error"]:
			if (data as Dictionary).has(key) and String(data[key]) != "":
				return String(data[key])
	return "Error del servicio (%d)." % status

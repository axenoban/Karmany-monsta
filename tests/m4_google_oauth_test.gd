extends Node

# M4.3 · inicio de sesión con Google (OAuth + PKCE). Sin red externa: comprueba
# el reto PKCE contra un valor calculado aparte (SHA-256 + base64url), la URL de
# autorización, el verificador de un solo uso y el retorno en el puerto local
# del escritorio con una petición HTTP real. El canje del código lo valida
# Supabase con la cuenta real (no hay GoTrue en la pila local).

const VERIFIER: String = "karmany-pkce-prueba-0123456789-abcdefghijklmnop"
const EXPECTED_CHALLENGE: String = "8G_X2Mxk0bFI54VVdFGTwiGUGm_0tucbMmSgPp0ZWuM"

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M4 GOOGLE OAUTH TEST")
	print("================================")
	await _run()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M4 GOOGLE OAUTH OK - reto PKCE, URL de autorización, verificador de un solo uso y retorno local del escritorio.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _run() -> void:
	_expect(KarmanySupabaseClient.pkce_challenge(VERIFIER) == EXPECTED_CHALLENGE, "El reto PKCE no coincide con SHA-256 + base64url.")

	var backend := KarmanyOnlineBackend.new()
	add_child(backend)
	backend.configure("https://ejemplo.supabase.co", "clave-publica")
	backend.client.persist_session = false
	var url := backend.client.build_oauth_url("google", "http://127.0.0.1:48765/callback")
	_expect(url.begins_with("https://ejemplo.supabase.co/auth/v1/authorize?provider=google&redirect_to=http%3A%2F%2F127.0.0.1%3A48765%2Fcallback&code_challenge="), "URL de autorización inesperada: %s" % url)
	_expect(url.ends_with("&code_challenge_method=s256"), "Falta el método S256.")
	var stored: Variant = JSON.parse_string(FileAccess.get_file_as_string(KarmanySupabaseClient.PKCE_PATH))
	var verifier := String((stored as Dictionary).get("verifier", "")) if stored is Dictionary else ""
	_expect(verifier.length() >= 43, "El verificador guardado es demasiado corto.")
	_expect(url.contains("code_challenge=%s&" % KarmanySupabaseClient.pkce_challenge(verifier)), "El reto de la URL no corresponde al verificador guardado.")
	var url_2 := backend.client.build_oauth_url("google", "x")
	_expect(url_2.get_slice("code_challenge=", 1) != url.get_slice("code_challenge=", 1), "Dos intentos generaron el mismo reto.")

	# Sin verificador (ya usado o caducado) el canje se rechaza sin red.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(KarmanySupabaseClient.PKCE_PATH))
	var expired: Dictionary = await backend.client.exchange_oauth_code("codigo")
	_expect(not expired.ok and String(expired.error).contains("caducó"), "Se aceptó un canje sin verificador.")

	_expect(KarmanyOnlineBackend.parse_oauth_request("GET /callback?code=abc%2D123&state=x HTTP/1.1\r\nHost: 127.0.0.1\r\n\r\n") == "abc-123", "No se leyó el código del retorno.")
	_expect(KarmanyOnlineBackend.parse_oauth_request("GET /otra?code=abc HTTP/1.1\r\n\r\n") == "", "Se aceptó una ruta distinta de /callback.")
	_expect(KarmanyOnlineBackend.parse_oauth_request("GET /callback?error=access_denied HTTP/1.1\r\n\r\n") == "", "Se inventó un código ante un error.")

	# Retorno local real: el navegador (aquí un cliente TCP) llega al puerto.
	var listener := TCPServer.new()
	_expect(listener.listen(KarmanyOnlineBackend.DESKTOP_OAUTH_PORT, "127.0.0.1") == OK, "No se pudo escuchar en el puerto local.")
	var browser := StreamPeerTCP.new()
	browser.connect_to_host("127.0.0.1", KarmanyOnlineBackend.DESKTOP_OAUTH_PORT)
	var sent := [false]
	var pump := func() -> void:
		browser.poll()
		if not sent[0] and browser.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			sent[0] = true
			browser.put_data("GET /callback?code=codigo-real-42 HTTP/1.1\r\nHost: 127.0.0.1\r\n\r\n".to_utf8_buffer())
	get_tree().process_frame.connect(pump)
	var received: String = await backend._wait_oauth_callback(listener)
	get_tree().process_frame.disconnect(pump)
	listener.stop()
	_expect(received == "codigo-real-42", "El retorno local no entregó el código (%s)." % received)
	var reply := ""
	for _i in range(60):
		browser.poll()
		if browser.get_available_bytes() > 0:
			reply += browser.get_utf8_string(browser.get_available_bytes())
		if reply.contains("volver"):
			break
		await get_tree().process_frame
	_expect(reply.begins_with("HTTP/1.1 200") and reply.contains("ya puedes volver"), "El navegador no recibió la página de confirmación.")
	print("M4 GOOGLE OAUTH | reto=%s | código local=%s" % [KarmanySupabaseClient.pkce_challenge(VERIFIER), received])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("M4 GOOGLE OAUTH TEST ERROR: %s" % message)

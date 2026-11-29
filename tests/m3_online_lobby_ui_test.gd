extends Node

# M3.4: cuentas y lobby desde la interfaz, contra la pila local (PostgREST +
# RLS reales; el JWT lo firma el test en lugar de Supabase Auth). Sin la pila
# (KARMANY_LOCAL_REST / KARMANY_LOCAL_JWT_SECRET) se omite.
# Alice crea la sala desde el menú del shell; Bob se une desde su lobby y se
# marca listo; Alice inicia; ambos pasan solos a la partida y la juegan desde
# su pantalla hasta el resultado.

const SHELL_SCENE: PackedScene = preload("res://scenes/app/main.tscn")
const ALICE: String = "00000000-0000-0000-0000-0000000000a1"
const BOB: String = "00000000-0000-0000-0000-0000000000b2"
const GAME_PORT: int = 18930
const E2E := preload("res://tests/m3_online_e2e_test.gd")

var _failures: Array[String] = []
var _shots: Array[String] = []
var rest_url := ""
var secret := ""


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M3 ONLINE LOBBY UI TEST")
	print("================================")
	rest_url = OS.get_environment("KARMANY_LOCAL_REST")
	secret = OS.get_environment("KARMANY_LOCAL_JWT_SECRET")
	if rest_url.is_empty() or secret.is_empty():
		print("M3 ONLINE LOBBY UI OK (omitido: sin pila local de Supabase; lo ejecuta el job de integración en CI)")
		get_tree().quit(0)
		return
	await _run()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M3 ONLINE LOBBY UI OK - crear sala, unirse, listo, iniciar y partida completa desde la interfaz.%s" % ("" if _shots.is_empty() else " Capturas: %s" % ", ".join(_shots)))
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 10):
		push_error(failure)
	get_tree().quit(1)


func _backend(user_id: String, name: String) -> KarmanyOnlineBackend:
	var helper = E2E.new()
	helper.secret = secret
	var backend := KarmanyOnlineBackend.new()
	backend.configure(rest_url, "anon-no-usada", "")
	backend.client.persist_session = false
	backend.client.access_token = helper._jwt({"sub": user_id, "role": "authenticated"})
	backend.client.user_id = user_id
	backend.username = name
	helper.free()
	return backend


func _run() -> void:
	var resolver := KarmanySupabaseRoomResolver.new()
	add_child(resolver)
	var helper = E2E.new()
	helper.secret = secret
	resolver.configure(rest_url, helper._jwt({"role": "anon"}), "", OS.get_environment("KARMANY_LOCAL_SERVER_SECRET"))
	helper.free()
	var server := KarmanyMatchServer.new()
	add_child(server)
	if not server.start_service(GAME_PORT, resolver, "user://m3_lobby_ui_rooms"):
		_fail("El servidor de partida no arrancó: %s" % server.last_error)
		return

	var shell := SHELL_SCENE.instantiate() as KarmanyAlphaGameShell
	add_child(shell)
	await get_tree().process_frame
	var alice := _backend(ALICE, "Alice")
	add_child(alice)
	shell.open_online_lobby(alice)
	var host_lobby := shell.online_lobby
	_expect(await _until(func() -> bool: return host_lobby.lobby_view.visible), "Alice no llegó a la lista de salas.")
	await _shot("m3_salas")
	host_lobby.humans_option.select(1)   # 2 humanos
	(host_lobby.find_child("CreateRoomButton", true, false) as Button).pressed.emit()
	_expect(await _until(func() -> bool: return host_lobby.room_view.visible and not host_lobby.current_room.is_empty()), "Alice no entró a su sala.")
	var code := String(host_lobby.current_room.get("code", ""))

	var bob := _backend(BOB, "Bob")
	add_child(bob)
	var guest_lobby := KarmanyOnlineLobby.new()
	add_child(guest_lobby)
	guest_lobby.visible = false
	var guest_ticket := {}
	guest_lobby.match_ready.connect(func(url: String, seat: StringName, c: String, room: String) -> void:
		guest_ticket.merge({"url": url, "seat": seat, "code": c, "room": room}))
	guest_lobby.start(bob)
	_expect(await _until(func() -> bool: return guest_lobby.lobby_view.visible and guest_lobby.rooms_box.get_child_count() > 0), "Bob no ve salas.")
	guest_lobby.code_edit.text = code
	(guest_lobby.find_child("JoinCodeButton", true, false) as Button).pressed.emit()
	_expect(await _until(func() -> bool: return guest_lobby.room_view.visible and guest_lobby.current_members.size() == 2), "Bob no entró a la sala de Alice.")
	# La sala de Alice se refresca cada 2 s: espera a ver a Bob dentro.
	_expect(await _until(func() -> bool: return host_lobby.current_members.size() == 2, 15000), "Alice no ve a Bob en su sala.")
	_expect(host_lobby.start_button.disabled, "INICIAR estaba activo con Bob dentro y sin estar listo.")
	(guest_lobby.find_child("ReadyButton", true, false) as Button).pressed.emit()
	_expect(await _until(func() -> bool: return host_lobby.current_members.size() == 2 and not host_lobby.start_button.disabled, 15000), "INICIAR no se activó al estar Bob listo.")
	await _shot("m3_sala")
	(host_lobby.find_child("StartButton", true, false) as Button).pressed.emit()
	_expect(await _until(func() -> bool: return shell.online_screen != null and not guest_ticket.is_empty(), 15000), "La partida no arrancó para ambos.")
	if shell.online_screen == null or guest_ticket.is_empty():
		return
	var host_screen := shell.online_screen
	var guest_client := KarmanyNetClient.new()
	add_child(guest_client)
	var guest_screen := KarmanyOnlineMatchScreen.new()
	add_child(guest_screen)
	guest_screen.visible = false
	guest_screen.connect_client(guest_client)
	guest_client.connect_to(guest_ticket.url, guest_ticket.seat, guest_ticket.code, guest_ticket.room)

	var screens: Array[KarmanyOnlineMatchScreen] = [host_screen, guest_screen]
	var start := Time.get_ticks_msec()
	var decisions := 0
	var mid_shot := false
	while Time.get_ticks_msec() - start < 240000:
		await get_tree().process_frame
		if bool(host_screen._view.get("finished", false)) and bool(guest_screen._view.get("finished", false)):
			break
		for screen in screens:
			if screen._waiting_result or not screen.is_my_turn():
				continue
			var buttons := screen.get_option_buttons()
			if buttons.is_empty():
				continue
			for button in buttons:
				if not screen.confirm_button.disabled:
					break
				if not button.button_pressed:
					button.pressed.emit()
			for _i in range(screen._required()):
				if screen.confirm_button.disabled:
					buttons[0].pressed.emit()
			if not screen.confirm_button.disabled:
				screen.confirm_button.pressed.emit()
				decisions += 1
		if not mid_shot and decisions >= 10 and String(host_screen._view.get("phase", "")) != "SETUP":
			mid_shot = true
			await _shot("m3_partida")
	_expect(bool(host_screen._view.get("finished", false)) and bool(guest_screen._view.get("finished", false)), "La partida en línea no terminó desde la interfaz (decisiones=%d)." % decisions)
	_expect(String(host_screen._view.get("room", "")) == String(host_lobby.current_room_id), "La pantalla no corresponde a la sala del lobby.")
	await _shot("m3_resultado")
	host_screen.leave_requested.emit()
	await get_tree().process_frame
	_expect(shell.app_state == KarmanyAlphaGameShell.AppState.MAIN_MENU and shell.online_lobby == null, "SALIR no volvió al menú liberando el lobby.")
	# M4: MIS PARTIDAS muestra la partida recién terminada (el resultado se
	# registra de forma asíncrona, por eso se reintenta).
	var history_ok := false
	for _i in range(20):
		guest_lobby._show(guest_lobby.lobby_view)
		(guest_lobby.find_child("HistoryButton", true, false) as Button).pressed.emit()
		await _until(func() -> bool: return not guest_lobby._busy)
		if guest_lobby.history_view.visible and guest_lobby.history_box.get_children().any(func(row: Node) -> bool: return row is Label and not row.is_queued_for_deletion() and (row as Label).text.contains("sala %s" % code)):
			history_ok = true
			break
		await get_tree().create_timer(0.5).timeout
	_expect(history_ok, "MIS PARTIDAS no mostró la partida terminada de Bob.")
	print("M3 LOBBY UI | sala %s | decisiones por interfaz=%d | historial=%s" % [code, decisions, str(history_ok)])
	guest_client.disconnect_from_server()
	server.stop()


func _until(condition: Callable, timeout_ms: int = 10000) -> bool:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < timeout_ms:
		if condition.call():
			return true
		await get_tree().process_frame
	return condition.call()


func _shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var path := "user://%s.png" % name
	get_viewport().get_texture().get_image().save_png(path)
	_shots.append(ProjectSettings.globalize_path(path))


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M3 ONLINE LOBBY UI TEST ERROR: %s" % message)

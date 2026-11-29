extends Node

# M2.5/M2.6: partida en red jugada desde la interfaz. El anfitrión aloja el
# servidor desde el menú del shell y entra como player_1; un segundo cliente
# entra como player_2. Ambos pulsan opciones y CONFIRMAR en su pantalla hasta
# el resultado. Con render real guarda capturas en user://.

const SHELL_SCENE: PackedScene = preload("res://scenes/app/main.tscn")
const SEED: int = 472601
const LIMIT_MS: int = 240000

var _failures: Array[String] = []
var _shots: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M2 ONLINE UI TEST")
	print("================================")
	await _run()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M2 ONLINE UI OK - anfitrión y cliente juegan desde la pantalla en red hasta el resultado; menú LAN y salida limpia.%s" % ("" if _shots.is_empty() else " Capturas: %s" % ", ".join(_shots)))
		get_tree().quit(0)
		return
	for failure in _failures.slice(0, 8):
		push_error(failure)
	get_tree().quit(1)


func _run() -> void:
	var shell := SHELL_SCENE.instantiate() as KarmanyAlphaGameShell
	add_child(shell)
	await get_tree().process_frame
	_expect(shell.lan_button != null and shell.lan_button.visible, "El menú no muestra PARTIDA EN RED LOCAL.")
	shell.open_lan_lobby()
	await get_tree().process_frame
	if not shell.host_lan_match(2, 0, SEED):
		_fail("El anfitrión no pudo alojar: %s" % shell.last_error)
		return
	_expect(shell.lan_lobby.enter_button.visible and shell.lan_lobby.host_info.text.contains("player_2"), "El lobby no muestra los códigos tras crear.")
	await _shot("m2_lobby")
	var port := shell.lan_server.get_port()
	shell.lan_lobby.enter_button.pressed.emit()
	_expect(shell.app_state == KarmanyAlphaGameShell.AppState.ONLINE and shell.online_screen != null, "Entrar como anfitrión no abre la pantalla en red.")
	var host_screen := shell.online_screen

	var guest_client := KarmanyNetClient.new()
	add_child(guest_client)
	var guest_screen := KarmanyOnlineMatchScreen.new()
	add_child(guest_screen)
	guest_screen.visible = false   # segunda "app": no se superpone en las capturas
	guest_screen.connect_client(guest_client)
	guest_client.connect_to("ws://127.0.0.1:%d" % port, &"player_2", shell.lan_server.get_seat_code(&"player_2"))

	var screens: Array[KarmanyOnlineMatchScreen] = [host_screen, guest_screen]
	var start := Time.get_ticks_msec()
	var decisions := 0
	var mid_shot := false
	var turn_checks := 0
	while Time.get_ticks_msec() - start < LIMIT_MS:
		await get_tree().process_frame
		if bool(host_screen._view.get("finished", false)) and bool(guest_screen._view.get("finished", false)):
			break
		for screen in screens:
			if screen._waiting_result:
				continue
			var buttons := screen.get_option_buttons()
			if not screen.is_my_turn():
				if not screen._view.is_empty():
					_expect(buttons.is_empty(), "%s ve botones de decisión fuera de su turno." % screen.client.seat)
					turn_checks += 1
				continue
			if buttons.is_empty():
				continue
			var required := screen._required()
			for button in buttons:
				if not screen.confirm_button.disabled:
					break
				if not button.button_pressed:
					button.pressed.emit()
			if screen.confirm_button.disabled:
				# Opción repetible: insistir en la primera.
				for _i in range(required):
					if screen.confirm_button.disabled:
						buttons[0].pressed.emit()
			if not screen.confirm_button.disabled:
				screen.confirm_button.pressed.emit()
				decisions += 1
		if not mid_shot and decisions >= 12 and not host_screen._view.is_empty() and String(host_screen._view.get("phase", "")) != "SETUP":
			mid_shot = true
			_expect(host_screen.board.get_cell_count() == 41, "El tablero en red no muestra las 41 posiciones.")
			await _shot("m2_partida")
	_expect(bool(host_screen._view.get("finished", false)), "El anfitrión no llegó al resultado (decisiones=%d)." % decisions)
	_expect(bool(guest_screen._view.get("finished", false)), "El invitado no llegó al resultado.")
	_expect(host_screen.result_panel.visible and host_screen.result_label.text.contains("PARTIDA TERMINADA"), "No se muestra el resultado final.")
	_expect(turn_checks > 0, "No se comprobó ninguna espera de turno.")
	await _shot("m2_resultado")
	var server_ref: WeakRef = weakref(shell.lan_server)
	host_screen.leave_requested.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_expect(shell.app_state == KarmanyAlphaGameShell.AppState.MAIN_MENU, "SALIR no vuelve al menú.")
	_expect(shell.lan_server == null and server_ref.get_ref() == null, "El servidor alojado no se liberó al salir.")
	print("M2 ONLINE UI | decisiones por interfaz=%d | comprobaciones de espera=%d" % [decisions, turn_checks])
	guest_client.disconnect_from_server()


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
	_failures.append("M2 ONLINE UI TEST ERROR: %s" % message)

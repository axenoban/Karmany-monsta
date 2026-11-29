extends Node

# El cliente recibe la vista por WebSocket. La selección y la confirmación pasan
# por el hit-test del viewport, incluso en la ejecución headless del CI.
var screen := KarmanyOnlineMatchScreen.new()
var server := KarmanyMatchServer.new()
var client := KarmanyNetClient.new()
var errors: Array[String] = []
var tile_clicks := 0
var setup_clicks := 0


func _ready() -> void:
	add_child(server)
	add_child(client)
	add_child(screen)
	screen.connect_client(client)
	if not server.start_new(0, 472601, &"player_1", []):
		errors.append(server.last_error)
	else:
		client.connect_to("ws://127.0.0.1:%d" % server.get_port(), &"player_1", server.get_seat_code(&"player_1"))
		await _play()
		if errors.is_empty():
			await _test_forced_choices()
	client.disconnect_from_server()
	server.stop()
	if errors.is_empty():
		print("UX1 COMPONENT UI OK · preparación, %d clics en losetas y partida completa" % tile_clicks)
	else:
		for message in errors:
			push_error(message)
	get_tree().quit(0 if errors.is_empty() else 1)


func _play() -> void:
	var start := Time.get_ticks_msec()
	var decisions := 0
	while Time.get_ticks_msec() - start < 90000:
		await get_tree().process_frame
		if screen.result_panel.visible:
			break
		if not screen.is_my_turn() or screen._waiting_result:
			continue
		await get_tree().process_frame
		if not screen.is_my_turn() or screen._waiting_result:
			continue
		if screen.list_scroll.visible:
			errors.append("La partida de componentes necesitó la lista.")
			return
		for row: Dictionary in screen._rows():
			var reachable := false
			for button in screen.get_option_buttons():
				if button.get_meta("option_id") == row["option_id"]:
					reachable = true
					break
			if not reachable:
				errors.append("Opción legal ausente en la alternativa accesible.")
				return
			if int(screen._view.pending_choice.kind) == KarmanyPhase46ChoiceRouter.ChoiceKind.ACTION:
				var mapped := false
				for choices: Array in screen.board.legal_coords.values():
					mapped = mapped or choices.has(row)
				for component in screen.components.get_children():
					if component is Button and component.get_meta("rows").has(row):
						mapped = true
				if not mapped:
					errors.append("Acción sin componente: " + str(row))
					return
		if str(screen._view.get("phase", "")) == "SETUP":
			await _capture("ux1_preparacion")
			_click(screen.components.get_child(0))
			setup_clicks += 1
		elif not screen.board.legal_coords.is_empty():
			var coord: Vector2i = screen.board.legal_coords.keys()[0]
			_click_at(screen.board.get_global_transform_with_canvas() * screen.board.cell_center(coord))
			await get_tree().process_frame
			if screen._context_rows != screen.board.legal_coords[coord]:
				errors.append("El clic sobre la loseta no filtró sus opciones exactas.")
				return
			tile_clicks += 1
			if tile_clicks == 1:
				await _capture("ux1_tablero")
			if screen.confirm_button.disabled:
				_click(screen.action_box.get_child(0))
		elif screen.action_box.get_child_count() > 0:
			for button: Button in screen.action_box.get_children():
				if screen.confirm_button.disabled:
					_click(button)
		else:
			for component in screen.components.get_children():
				if component is Button and not component.disabled:
					_click(component)
					break
		if screen.confirm_button.disabled:
			errors.append("La selección mediante clic no habilitó la confirmación.")
			return
		_click(screen.confirm_button)
		decisions += 1
	if not screen.result_panel.visible or decisions < 2 or setup_clicks != 1 or tile_clicks == 0:
		errors.append("Partida incompleta tras %d decisiones." % decisions)


# Filas de prueba con IDs opacos y nombres iguales para detectar una
# asociación accidental por etiqueta. Los comandos no salen del cliente.
func _test_forced_choices() -> void:
	var view := screen._view.duplicate(true)
	view["finished"] = false
	view["awaited_seat"] = str(client.seat)
	view["resonances"] = [{"resonance_id": "r1", "display_name": "Duplicada"}, {"resonance_id": "r2", "display_name": "Duplicada"}]
	view["pending_choice"] = {
		"kind": KarmanyPhase46ChoiceRouter.ChoiceKind.HAND_DISCARD,
		"required_count": 1,
		"options": [{"option_id": "opaca", "label": "Duplicada", "resonance_id": "r2"}],
	}
	screen._on_view(1, view)
	var first_disabled := false
	var second_mapped := false
	for button in screen.components.get_children():
		if button is Button and button.text == "Duplicada":
			if button.disabled:
				first_disabled = true
			elif button.get_meta("rows")[0]["option_id"] == "opaca":
				second_mapped = true
	if not first_disabled or not second_mapped or not screen.modal.visible:
		errors.append("La mano privada debe vincularse por ID y el descarte debe ser explícito.")
	var reward := view.duplicate(true)
	reward["equipment"] = [{"equipment_id": "e1", "display_name": "A"}, {"equipment_id": "e2", "display_name": "B"}]
	reward["pending_choice"] = {
		"kind": KarmanyPhase46ChoiceRouter.ChoiceKind.AETERNA_REWARD,
		"required_count": 1,
		"requires_equipment_replacement": true,
		"replacement_equipment_ids": ["e1", "e2"],
		"options": [{"option_id": "reward", "label": "Equipo", "market_equipment_id": "e3"}],
	}
	screen._on_view(2, reward)
	await get_tree().process_frame
	_click(screen.action_box.get_child(0))
	if not screen.confirm_button.disabled or not screen.replacement_box.visible:
		errors.append("El reemplazo múltiple necesita una elección explícita.")
	await get_tree().process_frame
	_click(screen.replacement_box.get_child(1))
	if screen._replacement != "e2" or screen.confirm_button.disabled:
		errors.append("No se respetó el Equipo elegido para reemplazar.")
	var resources := view.duplicate(true)
	resources["pending_choice"] = {
		"kind": KarmanyPhase46ChoiceRouter.ChoiceKind.AETERNA_RESOURCE_DISCARD,
		"required_count": 2, "allow_repeated_options": true,
		"options": [{"option_id": "x", "label": "X", "available_count": 1}, {"option_id": "y", "label": "Y", "available_count": 2}],
	}
	screen._on_view(3, resources)
	await get_tree().process_frame
	_click(screen.action_box.get_child(0))
	_click(screen.action_box.get_child(0))
	if screen._selected.count("x") > 1 or not screen.confirm_button.disabled:
		errors.append("Se excedió el recurso disponible.")
	_click(screen.action_box.get_child(1))
	_click(screen.action_box.get_child(1))
	if screen._selected.count("y") != 2 or screen.confirm_button.disabled:
		errors.append("No se pudo repetir una opción legal.")


func _click(control: Control) -> void:
	_click_at(control.get_global_transform_with_canvas() * (control.size / 2.0))


func _click_at(point: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.global_position = point
		event.pressed = pressed
		get_viewport().push_input(event, true)


func _capture(filename: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://%s.png" % filename)

class_name KarmanyOnlineLobby
extends CanvasLayer

# M3.4: cuentas y lobby en línea. Acceso (entrar / crear cuenta), salas
# públicas, crear sala, unirse con código y sala de espera (asientos, listo,
# iniciar). Cuando la sala entra en juego emite match_ready con el ticket.

signal match_ready(server_url: String, seat: StringName, code: String, room_id: String)
signal back_requested()

const POLL_SECONDS: float = 2.0

var backend: KarmanyOnlineBackend = null
var current_room_id: String = ""
var current_room: Dictionary = {}
var current_members: Array = []

var auth_view: VBoxContainer = null
var lobby_view: VBoxContainer = null
var room_view: VBoxContainer = null
var history_view: VBoxContainer = null
var history_summary: Label = null
var history_box: VBoxContainer = null
var rename_edit: LineEdit = null
var delete_button: Button = null
var report_target: OptionButton = null
var report_reason: LineEdit = null
var _delete_armed_until := 0
var status_label: Label = null
var email_edit: LineEdit = null
var password_edit: LineEdit = null
var username_edit: LineEdit = null
var hello_label: Label = null
var rooms_box: VBoxContainer = null
var humans_option: OptionButton = null
var public_check: CheckBox = null
var code_edit: LineEdit = null
var room_title: Label = null
var members_label: Label = null
var ready_button: Button = null
var start_button: Button = null

var _poll: Timer = null
var _busy := false
var _ticket_requested := false


func _ready() -> void:
	layer = 115
	_build()
	_poll = Timer.new()
	_poll.wait_time = POLL_SECONDS
	_poll.timeout.connect(_on_poll)
	add_child(_poll)


# Arranca con un backend ya creado (y quizá con sesión).
func start(p_backend: KarmanyOnlineBackend) -> void:
	backend = p_backend
	if backend.is_signed_in():
		await _enter_lobby()
		return
	_show(auth_view)
	var oauth: Dictionary = await backend.complete_web_oauth()
	if oauth.ok:
		await _enter_lobby()
		return
	if not String(oauth.error).is_empty():
		_set_status(oauth.error)
		return
	_set_status("Comprobando sesión guardada…")
	var restored: Dictionary = await backend.restore_session()
	if restored.ok:
		await _enter_lobby()
	else:
		_set_status("")


func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var bg := ColorRect.new()
	bg.color = Color(0.025, 0.035, 0.055)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 560)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var title := Label.new()
	title.text = "KARMANY MONSTA · EN LÍNEA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	box.add_child(title)

	auth_view = _view(box)
	auth_view.add_child(_label("Correo electrónico"))
	email_edit = _edit(auth_view, "")
	auth_view.add_child(_label("Contraseña (mínimo 8 caracteres)"))
	password_edit = _edit(auth_view, "")
	password_edit.secret = true
	auth_view.add_child(_label("Nombre de jugador (solo al crear cuenta)"))
	username_edit = _edit(auth_view, "")
	var auth_row := HBoxContainer.new()
	auth_view.add_child(auth_row)
	_button(auth_row, "ENTRAR", _on_sign_in).name = "SignInButton"
	_button(auth_row, "CREAR CUENTA", _on_sign_up).name = "SignUpButton"
	_button(auth_view, "ENTRAR CON GOOGLE", _on_sign_in_google).name = "GoogleButton"

	lobby_view = _view(box)
	hello_label = _label("")
	hello_label.add_theme_font_size_override("font_size", 18)
	lobby_view.add_child(hello_label)
	lobby_view.add_child(_label("Salas públicas abiertas:"))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 170)
	lobby_view.add_child(scroll)
	rooms_box = VBoxContainer.new()
	rooms_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rooms_box)
	var create_row := HBoxContainer.new()
	lobby_view.add_child(create_row)
	humans_option = OptionButton.new()
	for n in [1, 2, 3, 4]:
		humans_option.add_item("%d humano%s" % [n, "" if n == 1 else "s"], n)
	humans_option.select(1)
	create_row.add_child(humans_option)
	public_check = CheckBox.new()
	public_check.text = "Pública"
	public_check.button_pressed = true
	create_row.add_child(public_check)
	_button(create_row, "CREAR SALA", _on_create_room).name = "CreateRoomButton"
	var join_row := HBoxContainer.new()
	lobby_view.add_child(join_row)
	code_edit = _edit(join_row, "")
	code_edit.placeholder_text = "Código de sala"
	code_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(join_row, "UNIRSE CON CÓDIGO", func() -> void: _join(code_edit.text)).name = "JoinCodeButton"
	var account_row := HBoxContainer.new()
	lobby_view.add_child(account_row)
	_button(account_row, "MIS PARTIDAS", _on_show_history).name = "HistoryButton"
	_button(account_row, "CERRAR SESIÓN", _on_sign_out)

	# M4: historial y perfil del jugador.
	history_view = _view(box)
	var history_title := _label("Mis partidas")
	history_title.add_theme_font_size_override("font_size", 20)
	history_view.add_child(history_title)
	history_summary = _label("")
	history_summary.name = "HistorySummary"
	history_view.add_child(history_summary)
	var history_scroll := ScrollContainer.new()
	history_scroll.custom_minimum_size = Vector2(0, 260)
	history_view.add_child(history_scroll)
	history_box = VBoxContainer.new()
	history_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	history_scroll.add_child(history_box)
	# M5: perfil (cambio de nombre) y borrado de la cuenta.
	var rename_row := HBoxContainer.new()
	history_view.add_child(rename_row)
	rename_edit = _edit(rename_row, "")
	rename_edit.placeholder_text = "Nuevo nombre (3-20 letras, números o _)"
	rename_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(rename_row, "CAMBIAR NOMBRE", _on_rename).name = "RenameButton"
	var profile_row := HBoxContainer.new()
	history_view.add_child(profile_row)
	_button(profile_row, "VOLVER AL LOBBY", _on_hide_history)
	delete_button = _button(profile_row, "BORRAR MI CUENTA", _on_delete_account)
	delete_button.name = "DeleteAccountButton"

	room_view = _view(box)
	room_title = _label("")
	room_title.add_theme_font_size_override("font_size", 20)
	room_view.add_child(room_title)
	members_label = _label("")
	members_label.custom_minimum_size = Vector2(0, 150)
	room_view.add_child(members_label)
	var room_row := HBoxContainer.new()
	room_view.add_child(room_row)
	ready_button = _button(room_row, "ESTOY LISTO", _on_toggle_ready)
	ready_button.name = "ReadyButton"
	start_button = _button(room_row, "INICIAR PARTIDA", _on_start)
	start_button.name = "StartButton"
	_button(room_row, "SALIR DE LA SALA", _on_leave_room)
	# M5: reportar a un jugador de la sala.
	var report_row := HBoxContainer.new()
	room_view.add_child(report_row)
	report_target = OptionButton.new()
	report_target.name = "ReportTarget"
	report_row.add_child(report_target)
	report_reason = _edit(report_row, "")
	report_reason.placeholder_text = "Motivo del reporte"
	report_reason.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(report_row, "REPORTAR", _on_report).name = "ReportButton"

	status_label = _label("")
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(status_label)
	_button(box, "VOLVER AL MENÚ", func() -> void: back_requested.emit())
	_show(auth_view)


# --- Acciones ----------------------------------------------------------------

func _on_sign_in() -> void:
	if not _begin("Entrando…"):
		return
	var result: Dictionary = await backend.sign_in(email_edit.text, password_edit.text)
	_end()
	if result.ok:
		await _enter_lobby()
	else:
		_set_status(result.error)


func _on_sign_in_google() -> void:
	if not _begin("Abriendo Google… (completa el acceso en el navegador)"):
		return
	var result: Dictionary = await backend.sign_in_with_google()
	_end()
	if not result.ok:
		_set_status(result.error)
	elif not bool((result.data as Dictionary).get("redirecting", false)):
		await _enter_lobby()


func _on_sign_up() -> void:
	if not _begin("Creando cuenta…"):
		return
	var result: Dictionary = await backend.sign_up(email_edit.text, password_edit.text, username_edit.text.strip_edges())
	_end()
	if not result.ok:
		_set_status(result.error)
	elif bool((result.data as Dictionary).get("confirm_email", false)):
		_set_status("Cuenta creada. Revisa tu correo para confirmarla y luego entra.")
	else:
		await _enter_lobby()


func _on_show_history() -> void:
	if not _begin("Cargando historial…"):
		return
	var result: Dictionary = await backend.get_match_history()
	_end()
	if not result.ok:
		_set_status(result.error)
		return
	show_history(result.data)
	_set_status("")


func show_history(rows: Array) -> void:
	_poll.stop()
	for child in history_box.get_children():
		child.queue_free()
	var summary := KarmanyOnlineBackend.summarize_history(rows)
	history_summary.text = "%s · partidas %d · victorias %d · media de PL %.1f" % [backend.username if backend != null else "", int(summary.games), int(summary.wins), float(summary.average_points)]
	if rows.is_empty():
		history_box.add_child(_label("Aún no has terminado ninguna partida en línea."))
	for row in rows:
		var when := String(row.get("finished_at", "")).substr(0, 16).replace("T", " ")
		history_box.add_child(_label("%s · sala %s · puesto %d de %d humanos · %d PL%s" % [when, String(row.get("code", "")), int(row.get("rank", 0)), int(row.get("humans", 0)), int(row.get("legacy_points", 0)), " · VICTORIA" if bool(row.get("won", false)) else ""]))
	_show(history_view)


func _on_rename() -> void:
	if not _begin("Cambiando nombre…"):
		return
	var result: Dictionary = await backend.change_username(rename_edit.text)
	_end()
	if result.ok:
		hello_label.text = "Hola, %s" % backend.username
		rename_edit.text = ""
		_set_status("Nombre cambiado a %s." % backend.username)
	else:
		_set_status(result.error)


# Borrar exige pulsar dos veces en 5 segundos.
func _on_delete_account() -> void:
	if Time.get_ticks_msec() > _delete_armed_until:
		_delete_armed_until = Time.get_ticks_msec() + 5000
		_set_status("Pulsa otra vez BORRAR MI CUENTA en 5 s para confirmar. Se borran tu cuenta, tu nombre y tu historial.")
		return
	_delete_armed_until = 0
	if not _begin("Borrando cuenta…"):
		return
	var result: Dictionary = await backend.delete_account()
	_end()
	if result.ok:
		_poll.stop()
		_show(auth_view)
		_set_status("Cuenta borrada.")
	else:
		_set_status(result.error)


func _refresh_report_targets() -> void:
	var previous: Variant = report_target.get_selected_metadata() if report_target.selected >= 0 else null
	report_target.clear()
	for member in current_members:
		if String(member.user_id) == backend.get_user_id():
			continue
		report_target.add_item(String((member.get("profiles", {}) as Dictionary).get("username", "?")))
		report_target.set_item_metadata(report_target.item_count - 1, String(member.user_id))
		if previous != null and String(previous) == String(member.user_id):
			report_target.select(report_target.item_count - 1)
	report_target.get_parent().visible = report_target.item_count > 0


func _on_report() -> void:
	if report_target.selected < 0 or not _begin("Enviando reporte…"):
		return
	var result: Dictionary = await backend.report_player(String(report_target.get_selected_metadata()), current_room_id, report_reason.text)
	_end()
	if result.ok:
		report_reason.text = ""
		_set_status("Reporte enviado. Gracias.")
	else:
		_set_status(result.error)


func _on_hide_history() -> void:
	_show(lobby_view)
	await refresh_rooms()
	_poll.start()


func _on_sign_out() -> void:
	_poll.stop()
	await backend.sign_out()
	_show(auth_view)
	_set_status("Sesión cerrada.")


func _enter_lobby() -> void:
	hello_label.text = "Hola, %s" % backend.username
	var active: Dictionary = await backend.get_active_room()
	if active.ok and not (active.data as Dictionary).is_empty():
		await _open_room(String(active.data.room_id))
		return
	_show(lobby_view)
	_set_status("")
	await refresh_rooms()
	_poll.start()


func refresh_rooms() -> void:
	var result: Dictionary = await backend.list_open_rooms()
	for child in rooms_box.get_children():
		child.queue_free()
	if not result.ok:
		_set_status(result.error)
		return
	if (result.data as Array).is_empty():
		rooms_box.add_child(_label("No hay salas abiertas. Crea una."))
	for row in result.data:
		var line := HBoxContainer.new()
		var text := _label("%s · anfitrión %s · %d/%d" % [String(row.code), String(row.host), int(row.members), int(row.max_humans)])
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(text)
		var code := String(row.code)
		_button(line, "UNIRSE", func() -> void: _join(code))
		rooms_box.add_child(line)


func _on_create_room() -> void:
	if not _begin("Creando sala…"):
		return
	var result: Dictionary = await backend.create_room(humans_option.get_selected_id(), public_check.button_pressed)
	_end()
	if result.ok:
		await _open_room(String(result.data.id))
	else:
		_set_status(result.error)


func _join(code: String) -> void:
	if code.strip_edges().is_empty() or not _begin("Uniéndote…"):
		return
	var result: Dictionary = await backend.join_room(code)
	_end()
	if result.ok:
		await _open_room(String(result.data.id))
	else:
		_set_status(result.error)


func _open_room(room_id: String) -> void:
	current_room_id = room_id
	_ticket_requested = false
	_show(room_view)
	_set_status("")
	await refresh_room()
	_poll.start()


func refresh_room() -> void:
	if current_room_id.is_empty():
		return
	var result: Dictionary = await backend.get_room_state(current_room_id)
	if not result.ok:
		_set_status(result.error)
		current_room_id = ""
		_show(lobby_view)
		return
	current_room = result.data.room
	current_members = result.data.members
	var is_host := String(current_room.host_id) == backend.get_user_id()
	var lines := PackedStringArray()
	var all_ready := true
	var my_ready := false
	for member in current_members:
		var name := String((member.get("profiles", {}) as Dictionary).get("username", "?"))
		var mine := String(member.user_id) == backend.get_user_id()
		var host := String(member.user_id) == String(current_room.host_id)
		lines.append("%s · %s%s%s · %s" % [String(member.seat), name, " (tú)" if mine else "", " · anfitrión" if host else "", "listo" if bool(member.ready) or host else "esperando"])
		if mine:
			my_ready = bool(member.ready)
		if not host and not bool(member.ready):
			all_ready = false
	var free := int(current_room.max_humans) - current_members.size()
	if free > 0:
		lines.append("%d asiento(s) libre(s) · los asientos sin humano los juega la IA" % free)
	members_label.text = "\n".join(lines)
	_refresh_report_targets()
	room_title.text = "Sala %s · %s" % [String(current_room.code), {"lobby": "en espera", "playing": "en juego", "finished": "terminada", "closed": "cerrada"}.get(String(current_room.status), "")]
	ready_button.visible = not is_host
	ready_button.text = "YA NO ESTOY LISTO" if my_ready else "ESTOY LISTO"
	start_button.visible = is_host
	start_button.disabled = not all_ready or String(current_room.status) != "lobby"
	match String(current_room.status):
		"playing":
			await _request_ticket()
		"closed":
			_set_status("El anfitrión cerró la sala.")
			current_room_id = ""
			_show(lobby_view)
			await refresh_rooms()


func _on_toggle_ready() -> void:
	var my_ready := false
	for member in current_members:
		if String(member.user_id) == backend.get_user_id():
			my_ready = bool(member.ready)
	var result: Dictionary = await backend.set_ready(current_room_id, not my_ready)
	if not result.ok:
		_set_status(result.error)
	await refresh_room()


func _on_start() -> void:
	if not _begin("Iniciando partida…"):
		return
	var result: Dictionary = await backend.start_room(current_room_id)
	_end()
	if not result.ok:
		_set_status(result.error)
		return
	await refresh_room()


func _on_leave_room() -> void:
	var result: Dictionary = await backend.leave_room(current_room_id)
	if not result.ok:
		_set_status(result.error)
	current_room_id = ""
	_show(lobby_view)
	await refresh_rooms()


func _request_ticket() -> void:
	if _ticket_requested:
		return
	_ticket_requested = true
	_set_status("La partida comienza…")
	var ticket: Dictionary = await backend.get_seat_ticket(current_room_id)
	if not ticket.ok:
		_ticket_requested = false
		_set_status(ticket.error)
		return
	_poll.stop()
	match_ready.emit(String(ticket.data.server_url), StringName(String(ticket.data.seat)), String(ticket.data.code), String(ticket.data.room_id))


func _on_poll() -> void:
	if _busy:
		return
	if room_view.visible:
		await refresh_room()
	elif lobby_view.visible:
		await refresh_rooms()


# --- UI ---------------------------------------------------------------------

func _show(view: Control) -> void:
	for v in [auth_view, lobby_view, room_view, history_view]:
		v.visible = v == view


func _begin(text: String) -> bool:
	if _busy:
		return false
	_busy = true
	_set_status(text)
	return true


func _end() -> void:
	_busy = false


func _set_status(text: String) -> void:
	status_label.text = text


func _view(parent: Control) -> VBoxContainer:
	var view := VBoxContainer.new()
	view.add_theme_constant_override("separation", 6)
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(view)
	return view


func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	return label


func _edit(parent: Control, text: String) -> LineEdit:
	var edit := LineEdit.new()
	edit.text = text
	parent.add_child(edit)
	return edit


func _button(parent: Control, text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

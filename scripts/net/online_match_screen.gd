class_name KarmanyOnlineMatchScreen
extends CanvasLayer

# M2.5: pantalla de partida en red. Solo muestra la vista de asiento recibida
# del servidor (nunca toca una sesión local) y envía decisiones. Interfaz
# funcional; UX-1 (acciones sobre los componentes) y F50 (arte) la sustituyen.

signal leave_requested()

const LEVEL_COLORS: Dictionary = {0: Color(0.24, 0.55, 0.40), 1: Color(0.33, 0.47, 0.30), 2: Color(0.30, 0.38, 0.55), 3: Color(0.45, 0.32, 0.55), 4: Color(0.70, 0.56, 0.30)}
const SEAT_COLORS: Dictionary = {"player_1": Color(0.31, 0.70, 0.64), "player_2": Color(0.85, 0.54, 0.31), "player_3": Color(0.61, 0.51, 0.84), "player_4": Color(0.83, 0.37, 0.37)}

var client: KarmanyNetClient = null
var root: Control = null
var top_label: Label = null
var status_label: Label = null
var own_label: RichTextLabel = null
var participants_label: RichTextLabel = null
var events_label: RichTextLabel = null
var board: KarmanyOnlineBoard = null
var prompt_label: Label = null
var options_box: HFlowContainer = null
var confirm_button: Button = null
var result_panel: PanelContainer = null
var result_label: Label = null

var _view: Dictionary = {}
var timer_label: Label = null
var _deadline_ms: int = 0
var _selected: Array[String] = []
var _waiting_result := false


func _ready() -> void:
	layer = 60
	_build()


func connect_client(p_client: KarmanyNetClient) -> void:
	client = p_client
	client.view_received.connect(_on_view)
	client.events_received.connect(func(_items: Array) -> void: _render_events())
	client.command_result.connect(_on_result)
	client.connection_changed.connect(func(_c: bool) -> void: _render_status())
	client.server_error.connect(func(code: String, message: String) -> void: status_label.text = "Servidor: %s (%s)" % [message, code])
	_render_status()


func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.09, 0.15)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 8)
	layout.offset_left = 10; layout.offset_top = 8; layout.offset_right = -10; layout.offset_bottom = -8
	root.add_child(layout)

	var top := _panel(layout)
	var top_row := HBoxContainer.new()
	top.add_child(top_row)
	top_label = Label.new()
	top_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_label.add_theme_font_size_override("font_size", 18)
	top_row.add_child(top_label)
	timer_label = Label.new()
	timer_label.name = "TurnTimer"
	timer_label.add_theme_font_size_override("font_size", 18)
	top_row.add_child(timer_label)
	status_label = Label.new()
	top_row.add_child(status_label)
	var leave := Button.new()
	leave.text = "SALIR"
	leave.pressed.connect(func() -> void: leave_requested.emit())
	top_row.add_child(leave)

	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 8)
	layout.add_child(middle)
	own_label = _text_panel(middle, 300)
	board = KarmanyOnlineBoard.new()
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.custom_minimum_size = Vector2(360, 300)
	middle.add_child(board)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(320, 0)
	right.add_theme_constant_override("separation", 8)
	middle.add_child(right)
	participants_label = _text_panel(right, 0)
	events_label = _text_panel(right, 0)

	var decision := _panel(layout)
	decision.name = "DecisionPanel"
	decision.custom_minimum_size = Vector2(0, 150)
	var decision_box := VBoxContainer.new()
	decision.add_child(decision_box)
	prompt_label = Label.new()
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	decision_box.add_child(prompt_label)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 70)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	decision_box.add_child(scroll)
	options_box = HFlowContainer.new()
	options_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(options_box)
	confirm_button = Button.new()
	confirm_button.text = "CONFIRMAR"
	confirm_button.disabled = true
	confirm_button.pressed.connect(_on_confirm)
	decision_box.add_child(confirm_button)

	result_panel = PanelContainer.new()
	result_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	result_panel.custom_minimum_size = Vector2(560, 320)
	result_panel.position = Vector2(-280, -160)
	result_panel.visible = false
	var result_style := StyleBoxFlat.new()
	result_style.bg_color = Color(0.07, 0.10, 0.17, 0.98)
	result_style.border_color = Color(0.78, 0.6, 0.33)
	result_style.set_border_width_all(2)
	result_style.set_corner_radius_all(8)
	result_style.set_content_margin_all(20)
	result_panel.add_theme_stylebox_override("panel", result_style)
	root.add_child(result_panel)
	var result_box := VBoxContainer.new()
	result_panel.add_child(result_box)
	result_label = Label.new()
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	result_box.add_child(result_label)
	var back := Button.new()
	back.text = "VOLVER AL MENÚ"
	back.pressed.connect(func() -> void: leave_requested.emit())
	result_box.add_child(back)
	_render()


func _panel(parent: Control) -> PanelContainer:
	var panel := PanelContainer.new()
	parent.add_child(panel)
	return panel


func _text_panel(parent: Control, width: float) -> RichTextLabel:
	var panel := _panel(parent)
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if width > 0:
		panel.custom_minimum_size = Vector2(width, 0)
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.scroll_active = true
	label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(label)
	return label


# --- Estado -----------------------------------------------------------------

func _process(_delta: float) -> void:
	if timer_label == null:
		return
	if _view.is_empty() or bool(_view.get("finished", false)) or str(_view.get("awaited_seat", "")) == "":
		timer_label.text = ""
		return
	var left := maxi(0, int(ceil((_deadline_ms - Time.get_ticks_msec()) / 1000.0)))
	timer_label.text = "⏱ %d s%s  " % [left, " · tu turno" if is_my_turn() else ""]
	timer_label.modulate = Color(1.0, 0.45, 0.4) if left <= 10 else Color.WHITE


func _on_view(_version: int, view: Dictionary) -> void:
	var previous_key := _decision_key(_view)
	_view = view
	_deadline_ms = Time.get_ticks_msec() + int(view.get("seconds_left", 0)) * 1000
	if _decision_key(view) != previous_key:
		_selected.clear()
		_waiting_result = false
	_render()


func _on_result(_seq: int, ok: bool, error: String) -> void:
	_waiting_result = false
	if not ok:
		prompt_label.text = "Decisión rechazada: %s" % error
	_render_decision()


func _decision_key(view: Dictionary) -> String:
	return "%s|%s|%s" % [str(view.get("awaited_seat", "")), JSON.stringify(view.get("pending_choice", {})), JSON.stringify(view.get("candidates", []))]


func is_my_turn() -> bool:
	return client != null and String(_view.get("awaited_seat", "")) == String(client.seat) and not bool(_view.get("finished", false))


func get_option_buttons() -> Array[Button]:
	var result: Array[Button] = []
	for child in options_box.get_children():
		if child is Button and not child.is_queued_for_deletion():
			result.append(child)
	return result


func _render() -> void:
	_render_status()
	_render_top()
	_render_own()
	_render_participants()
	_render_events()
	board.set_view(_view, String(client.seat) if client != null else "")
	_render_decision()
	_render_result()


func _render_status() -> void:
	if status_label == null:
		return
	if client == null:
		status_label.text = "Sin conexión"
	elif not client.is_open() and client.view_version < 0:
		# Primera conexión: el servidor gratuito se duerme sin uso y tarda en despertar.
		status_label.text = "Conectando con el servidor (puede tardar ~1 min si estaba dormido)…"
	elif not client.is_open():
		status_label.text = "Reconectando…"
	elif not client.identified:
		status_label.text = "Identificando…"
	else:
		status_label.text = "Conectado como %s" % String(client.seat)


func _render_top() -> void:
	if String(_view.get("phase", "")) == "SETUP":
		top_label.text = "PREPARACIÓN · turno de elección: %s" % str(_view.get("awaited_seat", ""))
		return
	if _view.is_empty():
		top_label.text = "Esperando datos del servidor…"
		return
	if bool(_view.get("finished", false)):
		top_label.text = "Partida terminada · Ronda %d" % int(_view.get("round", 0))
		return
	var awaited := str(_view.get("awaited_seat", ""))
	top_label.text = "Ronda %s · Acciones %s · Turno de %s%s" % [
		str(int(_view.get("round", 0))), str(int(_view.get("actions_remaining", 0))),
		str(_view.get("active_player_id", "")), "  · TU DECISIÓN" if is_my_turn() else ("  · esperando a %s" % awaited if awaited != "" else ""),
	]


func _render_own() -> void:
	if String(_view.get("phase", "")) == "SETUP":
		own_label.text = "[b]Tu Entrenador:[/b] %s\n\nElige en privado tu Karmany inicial cuando sea tu turno." % str(_view.get("trainer", "?"))
		return
	if _view.is_empty():
		own_label.text = ""
		return
	var res: Dictionary = _view.get("resources", {})
	var lines := PackedStringArray()
	lines.append("[b]%s[/b] (tú)" % str(_view.get("viewer_player_id", "")))
	lines.append("PL %d · Libro %d" % [int(_view.get("legacy_points", 0)), int(_view.get("book_level", 0))])
	lines.append("MN %d · MR %d · EK %d · FA %d" % [int(res.get("MN", 0)), int(res.get("MR", 0)), int(res.get("EK", 0)), int(res.get("FA", 0))])
	var karmany: Dictionary = _view.get("active_karmany", {})
	lines.append("Karmany: %s (Poder %d)" % [str(karmany.get("display_name", "—")), int(karmany.get("power", 0))])
	var zone: Dictionary = _view.get("zone", {})
	lines.append("Zona: %s" % str(zone.get("display_name", "?")))
	var mission: Dictionary = _view.get("secret_mission", {})
	if not mission.is_empty():
		lines.append("\n[b]Misión secreta:[/b] %s%s\n%s" % [str(mission.get("display_name", "")), " ✔" if bool(mission.get("completed", false)) else "", str(mission.get("condition_text", ""))])
	lines.append("\n[b]Mano de Resonancias[/b]")
	for card in _view.get("resonances", []):
		lines.append("• %s — %s" % [str(card.get("display_name", "")), str(card.get("rules_text", ""))])
	if not (_view.get("equipment", []) as Array).is_empty():
		lines.append("\n[b]Equipo[/b]")
		for card in _view.get("equipment", []):
			lines.append("• %s" % str(card.get("display_name", "")))
	own_label.text = "\n".join(lines)


func _render_participants() -> void:
	var lines := PackedStringArray(["[b]Participantes[/b]"])
	if String(_view.get("phase", "")) == "SETUP":
		for row in (_view.get("public", {}) as Dictionary).get("players", []):
			lines.append("%s · %s · %s" % [str(row.get("player_id", "")), str(row.get("trainer", "")), str(row.get("starting_karmany", ""))])
	else:
		var away: Array = _view.get("away_seats", [])
		for row in _view.get("participants", []):
			var res: Dictionary = row.get("resources", {})
			var seat_id := str(row.get("player_id", ""))
			var tag := " (tú)" if bool(row.get("is_viewer", false)) else ("" if bool(row.get("is_human", false)) else " IA")
			if bool(row.get("is_human", false)) and away.has(seat_id):
				tag += " · desconectado (juega la IA)"
			lines.append("[color=#%s]■[/color] %s%s · %s · %d PL · %d Res · MN%d MR%d EK%d FA%d · %s" % [
				(SEAT_COLORS.get(seat_id, Color.WHITE) as Color).to_html(false),
				seat_id, tag,
				str(row.get("trainer", "")), int(row.get("pl", 0)), int(row.get("resonance_count", 0)),
				int(res.get("MN", 0)), int(res.get("MR", 0)), int(res.get("EK", 0)), int(res.get("FA", 0)),
				str((row.get("active_karmany", {}) as Dictionary).get("display_name", "")),
			])
	participants_label.text = "\n".join(lines)


func _render_events() -> void:
	if client == null:
		return
	var lines := PackedStringArray(["[b]Últimos eventos[/b]"])
	var items: Array = client.events
	for i in range(maxi(0, items.size() - 14), items.size()):
		var item: Dictionary = items[i]
		lines.append("%s %s" % ["[%s]" % str(item.get("seat", "")) if str(item.get("seat", "")) != "" else "·", str(item.get("text", ""))])
	events_label.text = "\n".join(lines)


func _render_decision() -> void:
	for child in options_box.get_children():
		child.queue_free()
	confirm_button.disabled = true
	confirm_button.text = "CONFIRMAR"
	if bool(_view.get("finished", false)):
		prompt_label.text = "Partida terminada."
		return
	if not is_my_turn():
		prompt_label.text = "Esperando a %s…" % str(_view.get("awaited_seat", "otro jugador"))
		return
	if _waiting_result:
		prompt_label.text = "Enviando decisión…"
		return
	if String(_view.get("phase", "")) == "SETUP":
		prompt_label.text = "Elige tu Karmany inicial (privado):"
		for candidate in _view.get("candidates", []):
			_add_option(str(candidate.get("karmany_id", "")), "%s · Poder %d" % [str(candidate.get("display_name", "")), int(candidate.get("power", 0))])
	else:
		var choice: Dictionary = _view.get("pending_choice", {})
		prompt_label.text = str(choice.get("prompt", "Elige una opción"))
		for row in choice.get("options", []):
			_add_option(str(row.get("option_id", "")), str(row.get("label", row.get("option_id", ""))), str(row.get("detail", "")))
	_update_confirm()


func _add_option(option_id: String, text: String, tooltip: String = "") -> void:
	var button := Button.new()
	button.text = text
	button.tooltip_text = tooltip
	button.toggle_mode = true
	button.button_pressed = _selected.has(option_id)
	button.set_meta("option_id", option_id)
	button.pressed.connect(func() -> void: _toggle(option_id))
	options_box.add_child(button)


func _required() -> int:
	return 1 if String(_view.get("phase", "")) == "SETUP" else int((_view.get("pending_choice", {}) as Dictionary).get("required_count", 1))


func _toggle(option_id: String) -> void:
	var repeat := bool((_view.get("pending_choice", {}) as Dictionary).get("allow_repeated_options", false))
	if _required() == 1:
		_selected = [option_id]
	elif _selected.has(option_id) and not repeat:
		_selected.erase(option_id)
	elif _selected.size() < _required():
		_selected.append(option_id)
	for button in get_option_buttons():
		button.button_pressed = _selected.has(String(button.get_meta("option_id")))
	_update_confirm()


func _update_confirm() -> void:
	confirm_button.disabled = _selected.size() != _required()
	confirm_button.text = "CONFIRMAR (%d/%d)" % [_selected.size(), _required()]


func _on_confirm() -> void:
	if confirm_button.disabled or client == null:
		return
	_waiting_result = true
	if String(_view.get("phase", "")) == "SETUP":
		client.send_setup(StringName(_selected[0]))
	else:
		var choice: Dictionary = _view.get("pending_choice", {})
		var replacement := ""
		var ids: Array = choice.get("replacement_equipment_ids", [])
		if bool(choice.get("requires_equipment_replacement", false)) and not ids.is_empty():
			replacement = str(ids[0])
		client.send_choice(int(choice.get("kind", 0)), _selected.duplicate(), StringName(replacement))
	_render_decision()


func _render_result() -> void:
	result_panel.visible = bool(_view.get("finished", false))
	if not result_panel.visible:
		return
	var result: Dictionary = _view.get("final_result", {})
	var lines := PackedStringArray(["PARTIDA TERMINADA", ""])
	var ranking: Array = result.get("ranking", [])
	if ranking.is_empty():
		for row in _view.get("participants", []):
			lines.append("%s · %d PL" % [str(row.get("player_id", "")), int(row.get("pl", 0))])
	else:
		var winners: Array = result.get("winner_ids", [])
		for row in ranking:
			if not (row is Dictionary):
				continue
			lines.append("%d. %s%s · %d PL · objetivos %d · misión %s · Libro %d" % [
				int(row.get("rank", 0)), str(row.get("player_id", "")),
				" (tú)" if client != null and str(row.get("player_id", "")) == String(client.seat) else "",
				int(row.get("legacy_points", 0)), int(row.get("public_objectives", 0)),
				"sí" if bool(row.get("mission_completed", false)) else "no", int(row.get("book_level", 0)),
			])
		lines.append("")
		lines.append("Victoria compartida: %s" % ", ".join(winners.map(func(w: Variant) -> String: return str(w))) if bool(result.get("shared_victory", false)) else "Gana: %s" % (str(winners[0]) if not winners.is_empty() else "—"))
	result_label.text = "\n".join(lines)

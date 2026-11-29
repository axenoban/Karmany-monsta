class_name KarmanyLanLobby
extends CanvasLayer

# M2.6: crear o unirse a una partida en red local. Al crear, la app aloja el
# servidor y muestra la IP y el código de cada asiento para compartirlos.

signal host_requested(humans: int, port: int)
signal join_requested(host: String, port: int, seat: StringName, code: String)
signal enter_as_host_requested()
signal back_requested()

const DEFAULT_PORT: int = 8910

var humans_option: OptionButton = null
var host_port: LineEdit = null
var host_info: Label = null
var enter_button: Button = null
var join_host: LineEdit = null
var join_port: LineEdit = null
var join_seat: OptionButton = null
var join_code: LineEdit = null
var status: Label = null


func _ready() -> void:
	layer = 110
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
	panel.custom_minimum_size = Vector2(760, 520)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var title := Label.new()
	title.text = "PARTIDA EN RED LOCAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	box.add_child(title)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(columns)

	var create := _column(columns, "CREAR PARTIDA")
	create.add_child(_label("Jugadores humanos (el resto, IA):"))
	humans_option = OptionButton.new()
	for n in [2, 3, 4]:
		humans_option.add_item("%d humanos" % n, n)
	humans_option.select(2)
	create.add_child(humans_option)
	create.add_child(_label("Puerto:"))
	host_port = _edit(create, str(DEFAULT_PORT))
	var create_button := Button.new()
	create_button.name = "CreateButton"
	create_button.text = "CREAR Y ALOJAR"
	create_button.pressed.connect(func() -> void: host_requested.emit(humans_option.get_selected_id(), int(host_port.text)))
	create.add_child(create_button)
	host_info = _label("")
	host_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	create.add_child(host_info)
	enter_button = Button.new()
	enter_button.name = "EnterButton"
	enter_button.text = "ENTRAR COMO player_1"
	enter_button.visible = false
	enter_button.pressed.connect(func() -> void: enter_as_host_requested.emit())
	create.add_child(enter_button)

	var join := _column(columns, "UNIRSE A PARTIDA")
	join.add_child(_label("IP del anfitrión:"))
	join_host = _edit(join, "127.0.0.1")
	join.add_child(_label("Puerto:"))
	join_port = _edit(join, str(DEFAULT_PORT))
	join.add_child(_label("Asiento:"))
	join_seat = OptionButton.new()
	for i in range(1, 5):
		join_seat.add_item("player_%d" % i, i)
	join_seat.select(1)
	join.add_child(join_seat)
	join.add_child(_label("Código del asiento:"))
	join_code = _edit(join, "")
	var join_button := Button.new()
	join_button.name = "JoinButton"
	join_button.text = "UNIRSE"
	join_button.pressed.connect(func() -> void: join_requested.emit(join_host.text.strip_edges(), int(join_port.text), StringName("player_%d" % join_seat.get_selected_id()), join_code.text.strip_edges().to_upper()))
	join.add_child(join_button)

	status = _label("")
	box.add_child(status)
	var back := Button.new()
	back.text = "VOLVER"
	back.pressed.connect(func() -> void: back_requested.emit())
	box.add_child(back)


func show_host_info(addresses: PackedStringArray, port: int, codes: Dictionary) -> void:
	var lines := PackedStringArray(["Partida creada. Cada jugador se une con:", "IP: %s · puerto %d" % [", ".join(addresses) if not addresses.is_empty() else "127.0.0.1", port], ""])
	for seat in codes.keys():
		lines.append("%s · código %s" % [String(seat), String(codes[seat])])
	host_info.text = "\n".join(lines)
	enter_button.visible = true


func show_status(text: String) -> void:
	status.text = text


func _column(parent: Control, title: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 6)
	parent.add_child(col)
	var label := _label(title)
	label.add_theme_font_size_override("font_size", 18)
	col.add_child(label)
	return col


func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	return label


func _edit(parent: Control, text: String) -> LineEdit:
	var edit := LineEdit.new()
	edit.text = text
	parent.add_child(edit)
	return edit

class_name KarmanyOnlineBoard
extends Control

# Tablero MAP41 en 2D a partir de la vista pública (M2.5): nivel por color,
# nombre de la loseta solo si está revelada, fichas de los participantes.

signal tile_pressed(coord: Vector2i)

var legal_coords: Dictionary = {}
var cells: Array = []
var participants: Array = []
var viewer: String = ""
var peeked: Dictionary = {}  # F48.14: coord -> nombre de loseta oculta mirada (solo este asiento)


func set_view(view: Dictionary, p_viewer: String) -> void:
	cells = view.get("board", [])
	participants = view.get("participants", [])
	peeked.clear()
	for row in view.get("peeked_tiles", []):
		peeked[_coord(row.get("coord"))] = str(row.get("display_name", ""))
	viewer = p_viewer
	queue_redraw()


func get_cell_count() -> int:
	return cells.size()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.09, 0.13, 0.22))
	if cells.is_empty():
		return
	var radius := _radius()
	var center := size / 2.0
	var font := get_theme_default_font()
	for row in cells:
		var coord := _coord(row.get("coord"))
		var pos := center + _axial(coord, radius)
		var level := int(row.get("level", -1))
		var revealed := bool(row.get("revealed", false))
		var color: Color = KarmanyOnlineMatchScreen.LEVEL_COLORS.get(level, Color(0.3, 0.3, 0.3))
		if not revealed:
			color = color.darkened(0.45)
		var points := _polygon(pos, radius)
		draw_colored_polygon(points, color)
		points.append(points[0])
		draw_polyline(points, Color.AQUAMARINE if legal_coords.has(coord) else Color(0.78, 0.6, 0.33), 3.0 if legal_coords.has(coord) else 1.5)
		var label: String = str(row.get("display_name", "")) if revealed else ("N%d" % level if level >= 1 and level <= 3 else ("S" if level == 4 else ""))
		if not revealed and peeked.has(coord):
			label = "👁 " + str(peeked[coord])
		if label.length() > 12:
			label = label.substr(0, 11) + "…"
		draw_string(font, pos + Vector2(-radius * 0.85, radius * 0.1), label, HORIZONTAL_ALIGNMENT_CENTER, radius * 1.7, maxi(8, int(radius * 0.26)), Color(0.96, 0.92, 0.82))
	var index := 0
	for row in participants:
		var coord := _coord(row.get("position"))
		var pos := center + _axial(coord, radius) + Vector2(-radius * 0.3 + (index % 2) * radius * 0.6, -radius * 0.45)
		var seat := str(row.get("player_id", ""))
		var color: Color = KarmanyOnlineMatchScreen.SEAT_COLORS.get(seat, Color.WHITE)
		draw_circle(pos, radius * 0.24, color)
		if seat == viewer:
			draw_arc(pos, radius * 0.30, 0, TAU, 24, Color.WHITE, 2.0)
		draw_string(font, pos + Vector2(-radius * 0.12, radius * 0.1), seat.substr(seat.length() - 1), HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(8, int(radius * 0.28)), Color.BLACK)
		index += 1


func _axial(coord: Vector2i, radius: float) -> Vector2:
	return Vector2(radius * sqrt(3.0) * (coord.x + coord.y / 2.0), radius * 1.5 * coord.y)


func _coord(value: Variant) -> Vector2i:
	if value is Array and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	if value is Vector2i:
		return value
	return Vector2i.ZERO


func _radius() -> float:
	return minf(size.x / (9.0 * sqrt(3.0)), size.y / 14.0) * 0.98


func cell_center(coord: Vector2i) -> Vector2:
	return size / 2.0 + _axial(coord, _radius())


func _polygon(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(6):
		points.append(center + Vector2.from_angle(deg_to_rad(30.0 + 60.0 * i)) * radius * 0.94)
	return points


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		for coord: Vector2i in legal_coords:
			if Geometry2D.is_point_in_polygon(event.position, _polygon(cell_center(coord), _radius())):
				tile_pressed.emit(coord)
				accept_event()
				return

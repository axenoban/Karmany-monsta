class_name KarmanyOnlineBoard
extends Control

# Tablero MAP41 en 2D a partir de la vista pública (M2.5): nivel por color,
# nombre de la loseta solo si está revelada, fichas de los participantes.

var cells: Array = []
var participants: Array = []
var viewer: String = ""


func set_view(view: Dictionary, p_viewer: String) -> void:
	cells = view.get("board", [])
	participants = view.get("participants", [])
	viewer = p_viewer
	queue_redraw()


func get_cell_count() -> int:
	return cells.size()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.09, 0.13, 0.22))
	if cells.is_empty():
		return
	var radius := minf(size.x / (9.0 * sqrt(3.0)), size.y / 14.0) * 0.98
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
		var points := PackedVector2Array()
		for i in range(6):
			var a := deg_to_rad(30.0 + 60.0 * i)
			points.append(pos + Vector2(cos(a), sin(a)) * radius * 0.94)
		draw_colored_polygon(points, color)
		points.append(points[0])
		draw_polyline(points, Color(0.78, 0.6, 0.33), 1.5)
		var label: String = str(row.get("display_name", "")) if revealed else ("N%d" % level if level >= 1 and level <= 3 else ("S" if level == 4 else ""))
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

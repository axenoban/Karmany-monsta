class_name KarmanyBoardCellState
extends RefCounted


var coord: Vector2i
var tile_data: KarmanyTileData
var revealed: bool
var structural_level: int = -1
var occupying_unit_id: StringName = &""
var beast_state: KarmanyBeastRuntimeState = null
var structural_level_public: bool = false


func _init(
	p_coord: Vector2i,
	p_tile_data: KarmanyTileData = null,
	p_revealed: bool = false,
	p_structural_level: int = -1
) -> void:
	coord = p_coord
	tile_data = p_tile_data
	revealed = p_revealed
	structural_level = p_structural_level
	# Solo un nivel dado por el layout es publico. El derivado del contenido de
	# la loseta lo es unicamente cuando la loseta esta revelada (M1.3).
	structural_level_public = p_structural_level >= 0
	if structural_level < 0 and tile_data != null:
		structural_level = int(tile_data.level)


func is_occupied() -> bool:
	return occupying_unit_id != &""


func has_beast() -> bool:
	return beast_state != null and beast_state.is_blocking()


func is_blocked_by_beast() -> bool:
	return has_beast()

class_name KarmanyEquipmentMarket
extends RefCounted


signal market_changed


const MARKET_SIZE: int = 4


var _visible: Array[KarmanyEquipmentData] = []
var _draw_pile: Array[KarmanyEquipmentData] = []
var _discard_pile: Array[KarmanyEquipmentData] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(
	deck: Array[KarmanyEquipmentData],
	shuffle_deck: bool = false,
	seed_value: int = 0
) -> bool:
	if deck.size() < MARKET_SIZE:
		return false

	var seen_ids: Dictionary = {}
	for equipment in deck:
		if equipment == null or not equipment.is_valid_definition():
			return false
		if seen_ids.has(equipment.equipment_id):
			return false
		seen_ids[equipment.equipment_id] = true

	_visible.clear()
	_draw_pile.clear()
	_discard_pile.clear()

	for equipment in deck:
		_draw_pile.append(equipment)

	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()

	if shuffle_deck:
		_shuffle_array(_draw_pile)

	_refill_visible()
	return _visible.size() == MARKET_SIZE


func get_visible() -> Array[KarmanyEquipmentData]:
	var result: Array[KarmanyEquipmentData] = []
	for equipment in _visible:
		result.append(equipment)
	return result


func get_visible_count() -> int:
	return _visible.size()


func get_visible_at(index: int) -> KarmanyEquipmentData:
	if index < 0 or index >= _visible.size():
		return null
	return _visible[index]


func get_draw_count() -> int:
	return _draw_pile.size()


func get_discard_count() -> int:
	return _discard_pile.size()


func contains_equipment_id(equipment_id: StringName) -> bool:
	for equipment in _visible:
		if equipment.equipment_id == equipment_id:
			return true
	for equipment in _draw_pile:
		if equipment.equipment_id == equipment_id:
			return true
	for equipment in _discard_pile:
		if equipment.equipment_id == equipment_id:
			return true
	return false


func can_accept_discard(equipment: KarmanyEquipmentData) -> bool:
	if equipment == null or not equipment.is_valid_definition():
		return false
	return not contains_equipment_id(equipment.equipment_id)


func add_to_discard(equipment: KarmanyEquipmentData) -> bool:
	if not can_accept_discard(equipment):
		return false
	_discard_pile.append(equipment)
	return true


func take_visible(index: int) -> KarmanyEquipmentData:
	if index < 0 or index >= _visible.size():
		return null

	var equipment: KarmanyEquipmentData = _visible[index]
	_visible.remove_at(index)
	_refill_visible()
	market_changed.emit()
	return equipment


func discard_visible(index: int) -> KarmanyEquipmentData:
	if index < 0 or index >= _visible.size():
		return null

	var equipment: KarmanyEquipmentData = _visible[index]
	_visible.remove_at(index)
	_discard_pile.append(equipment)
	_refill_visible()
	market_changed.emit()
	return equipment


# F48.13 · Losetas que miran el mazo de Equipo. Las cartas miradas son
# información privada del jugador activo; el mazo sigue oculto al resto.
func peek_draw(count: int) -> Array[KarmanyEquipmentData]:
	if _draw_pile.size() < count:
		_recycle_discard()
	var result: Array[KarmanyEquipmentData] = []
	for index in range(mini(count, _draw_pile.size())):
		result.append(_draw_pile[index])
	return result


# La carta mirada en la posición draw_index sustituye a la visible de
# visible_index; la que sale y las demás miradas se mezclan en el mazo.
func replace_visible_with_drawn(draw_index: int, visible_index: int) -> bool:
	if draw_index < 0 or draw_index >= _draw_pile.size():
		return false
	if visible_index < 0 or visible_index >= _visible.size():
		return false
	var drawn: KarmanyEquipmentData = _draw_pile[draw_index]
	_draw_pile.remove_at(draw_index)
	_draw_pile.append(_visible[visible_index])
	_visible[visible_index] = drawn
	_shuffle_array(_draw_pile)
	market_changed.emit()
	return true


func move_top_to_bottom() -> bool:
	if _draw_pile.size() < 2:
		return not _draw_pile.is_empty()
	_draw_pile.append(_draw_pile.pop_front())
	return true


func _refill_visible() -> void:
	while _visible.size() < MARKET_SIZE:
		var next_equipment := _draw_one()
		if next_equipment == null:
			break
		_visible.append(next_equipment)


func _draw_one() -> KarmanyEquipmentData:
	if _draw_pile.is_empty():
		_recycle_discard()

	if _draw_pile.is_empty():
		return null

	return _draw_pile.pop_front()


func _recycle_discard() -> void:
	if _discard_pile.is_empty():
		return

	for equipment in _discard_pile:
		_draw_pile.append(equipment)
	_discard_pile.clear()

	# v0.74: cuando se agota el mazo, el descarte se baraja.
	_shuffle_array(_draw_pile)


func _shuffle_array(items: Array[KarmanyEquipmentData]) -> void:
	for index in range(items.size() - 1, 0, -1):
		var swap_index: int = _rng.randi_range(0, index)
		var temp: KarmanyEquipmentData = items[index]
		items[index] = items[swap_index]
		items[swap_index] = temp

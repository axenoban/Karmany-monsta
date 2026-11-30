extends SceneTree

# F48.1 · Inventario por componente (solo lectura; no cambia reglas ni datos).
# Uso: godot --headless --path . -s res://tools/f48/component_inventory.gd
# Escribe docs/f48_component_inventory.md con, para cada uno de los 205
# componentes: familia, ID, nombre, ruta (directo o canonical_pending), estado
# actual, hook runtime, si está en el pool jugable, motivo del hueco que ya
# declara su contrato, texto canónico y nº de tests que lo citan.

const OUTPUT: String = "res://docs/f48_component_inventory.md"
const FAMILIES: Array[Dictionary] = [
	{"id": "tiles", "label": "Losetas", "dir": "res://data/tiles", "key": "tile_id"},
	{"id": "karmany", "label": "Karmany", "dir": "res://data/karmanys", "key": "karmany_id"},
	{"id": "beasts", "label": "Bestias", "dir": "res://data/beasts", "key": "beast_id"},
	{"id": "equipment", "label": "Equipos", "dir": "res://data/equipment", "key": "equipment_id"},
	{"id": "resonances", "label": "Resonancias", "dir": "res://data/resonances", "key": "resonance_id"},
	{"id": "objectives", "label": "Objetivos", "dir": "res://data/objectives", "key": "objective_id"},
	{"id": "missions", "label": "Misiones", "dir": "res://data/missions", "key": "mission_id"},
	{"id": "trainers", "label": "Entrenadores", "dir": "res://data/trainers", "key": "trainer_id"},
]
const TEXT_FIELDS: Array[String] = ["rules_text", "on_explore_text", "entry_bonus_text", "later_use_text", "limit_text",
	"condition_text", "passive_text", "active_text", "setup_bonus_text", "defeat_text", "reward_text", "acquisition_text"]

var _test_sources: Array[String] = []
var _runtime_ids: Dictionary = {}   # familia -> IDs que entran de verdad en los pools de partida


func _load_runtime_pools() -> void:
	var pools := {
		"karmany": KarmanyPhase37AlphaContentCatalog.get_runtime_karmanys(),
		"beasts": KarmanyPhase37AlphaContentCatalog.get_runtime_beasts(),
		"equipment": KarmanyPhase37AlphaContentCatalog.get_runtime_equipment(),
		"resonances": KarmanyPhase37AlphaContentCatalog.get_runtime_resonances(),
		"objectives": KarmanyPhase37AlphaContentCatalog.get_runtime_objectives(),
		"missions": KarmanyPhase37AlphaContentCatalog.get_runtime_missions(),
	}
	var keys := {"karmany": "karmany_id", "beasts": "beast_id", "equipment": "equipment_id", "resonances": "resonance_id", "objectives": "objective_id", "missions": "mission_id"}
	for family_id in pools.keys():
		var ids: Dictionary = {}
		for item in pools[family_id]:
			if item != null:
				ids[String(item.get(String(keys[family_id])))] = true
		_runtime_ids[family_id] = ids
	# Los Karmany iniciales se eligen en la preparación (no se invocan).
	for item in KarmanyPhase37AlphaContentCatalog.get_starting_karmanys():
		if item != null:
			(_runtime_ids["karmany"] as Dictionary)[String(item.karmany_id)] = true


func _initialize() -> void:
	_load_tests()
	_load_runtime_pools()
	var rows: Array[Dictionary] = []
	for family in FAMILIES:
		for path in _list_tres(String(family.dir)):
			var row := _row(family, path)
			if not row.is_empty():
				rows.append(row)
	var file := FileAccess.open(OUTPUT, FileAccess.WRITE)
	if file == null:
		push_error("F48 INVENTORY: no se pudo escribir %s" % OUTPUT)
		quit(1)
		return
	file.store_string(_render(rows))
	file.close()
	print("F48 INVENTORY OK | componentes=%d | %s" % [rows.size(), OUTPUT])
	quit(0)


func _row(family: Dictionary, path: String) -> Dictionary:
	var data: Resource = load(path)
	if data == null:
		return {}
	var id := String(data.get(String(family.key)))
	var pending := path.contains("/canonical_pending/")
	var contract := _contract(String(family.id), id, data)
	var status := String(contract.get("status", ""))
	if status.is_empty():
		status = _directory_status(String(family.id), id, pending)
	var texts := PackedStringArray()
	for field in TEXT_FIELDS:
		var value: Variant = data.get(field)
		if value is String and not String(value).strip_edges().is_empty() and String(value) != "-":
			texts.append(String(value).strip_edges())
	var display := String(data.get("display_name"))
	var card_id := String(data.get("card_id")) if data.get("card_id") != null else ""
	# Entrenadores: "excluded" lista las habilidades fuera de runtime; los 8 son
	# elegibles en la preparación, así que cuentan como jugables.
	var excluded_value: Variant = contract.get("excluded", pending)
	var excluded: bool = excluded_value == true if excluded_value is bool else (pending if String(family.id) != "trainers" else false)
	if String(family.id) == "tiles" and KarmanyPhase44FinalRuntimeAudit.APPROVED_TILE_PENDING_PARTIAL_IDS.has(id):
		excluded = false
	# Familias con pool de partida explícito: «Jugable» = está en ese pool
	# (el flag del contrato no basta: p. ej. no hay mazo de Bestias medias).
	if _runtime_ids.has(String(family.id)):
		excluded = not (_runtime_ids[String(family.id)] as Dictionary).has(id)
	return {
		"family": String(family.label),
		"id": card_id if not card_id.is_empty() else id,
		"name": display,
		"path": "canonical_pending" if pending else "directo",
		"status": status,
		"hook": String(contract.get("hook", "")),
		"playable": not excluded,
		"reason": String(contract.get("reason", "")),
		"text": " / ".join(texts),
		"tests": _test_mentions([id, card_id, display]),
	}


func _contract(family_id: String, id: String, data: Resource) -> Dictionary:
	match family_id:
		"karmany":
			return KarmanyAbilityRuntimeService.CONTRACTS.get(StringName(id), {})
		"beasts":
			return KarmanyBeastAbilityRuntimeService.CONTRACTS.get(StringName(id), {})
		"equipment":
			return KarmanyEquipmentAbilityRuntimeService.CONTRACTS.get(StringName(id), {})
		"resonances":
			return KarmanyResonanceAbilityRuntimeService.CONTRACTS.get(StringName(id), {})
		"trainers":
			return KarmanyTrainerAbilityRuntimeService.CONTRACTS.get(StringName(id), {})
	return {}


# Losetas, Objetivos y Misiones no tienen servicio de contratos: misma regla
# que la auditoría F44.8 (directo = PARTIAL; canonical_pending = DATA_ONLY,
# salvo las 8 losetas promovidas por F44.1A).
func _directory_status(family_id: String, id: String, pending: bool) -> String:
	var approved_tile := family_id == "tiles" and KarmanyPhase44FinalRuntimeAudit.APPROVED_TILE_PENDING_PARTIAL_IDS.has(id)
	if (not pending or approved_tile) and KarmanyPhase44FinalRuntimeAudit.is_certified_fully(family_id, id):
		return "FULLY_EXECUTABLE"
	if not pending:
		return "PARTIAL"
	if family_id == "tiles" and KarmanyPhase44FinalRuntimeAudit.APPROVED_TILE_PENDING_PARTIAL_IDS.has(id):
		return "PARTIAL"
	return "DATA_ONLY"


func _test_mentions(keys: Array) -> int:
	var count := 0
	for source in _test_sources:
		for key in keys:
			if String(key).length() >= 3 and source.contains(String(key)):
				count += 1
				break
	return count


func _load_tests() -> void:
	var dir := DirAccess.open("res://tests")
	if dir == null:
		return
	for entry in dir.get_files():
		if entry.ends_with(".gd"):
			_test_sources.append(FileAccess.get_file_as_string("res://tests".path_join(entry)))


func _list_tres(root: String) -> Array[String]:
	var result: Array[String] = []
	var dir := DirAccess.open(root)
	if dir == null:
		return result
	for entry in dir.get_files():
		if entry.ends_with(".tres"):
			result.append(root.path_join(entry))
	for sub in dir.get_directories():
		result.append_array(_list_tres(root.path_join(sub)))
	result.sort()
	return result


func _render(rows: Array[Dictionary]) -> String:
	var lines := PackedStringArray()
	lines.append("# F48.1 · Inventario de componentes")
	lines.append("")
	lines.append("Generado por `tools/f48/component_inventory.gd` (no editar a mano). Estado y motivo salen de los contratos runtime vigentes; «Jugable» indica si el componente entra hoy en los pools reales de una partida normal (catálogo runtime F37; Losetas y Entrenadores por su contrato); «Tests» cuenta archivos de `tests/` que citan su ID o nombre.")
	lines.append("")
	var summary: Dictionary = {}
	for row in rows:
		var key := "%s|%s" % [row.family, row.status]
		summary[key] = int(summary.get(key, 0)) + 1
	lines.append("| Familia | FULLY | PARTIAL | DATA_ONLY | Jugables no FULLY |")
	lines.append("|---|---:|---:|---:|---:|")
	var totals := [0, 0, 0, 0]
	for family in FAMILIES:
		var label := String(family.label)
		var playable_open := 0
		for row in rows:
			if row.family == label and row.status != "FULLY_EXECUTABLE" and bool(row.playable):
				playable_open += 1
		var counts := [int(summary.get(label + "|FULLY_EXECUTABLE", 0)), int(summary.get(label + "|PARTIAL", 0)), int(summary.get(label + "|DATA_ONLY", 0)), playable_open]
		for i in range(4):
			totals[i] += counts[i]
		lines.append("| %s | %d | %d | %d | %d |" % [label, counts[0], counts[1], counts[2], counts[3]])
	lines.append("| **Total** | **%d** | **%d** | **%d** | **%d** |" % totals)
	for family in FAMILIES:
		var label := String(family.label)
		lines.append("")
		lines.append("## %s" % label)
		lines.append("")
		lines.append("| ID | Nombre | Ruta | Estado | Jugable | Hook | Hueco declarado | Tests | Texto canónico |")
		lines.append("|---|---|---|---|---|---|---|---:|---|")
		for row in rows:
			if row.family != label:
				continue
			lines.append("| %s | %s | %s | %s | %s | %s | %s | %d | %s |" % [row.id, _cell(row.name), row.path, String(row.status).replace("_EXECUTABLE", ""), "sí" if bool(row.playable) else "no", _cell(row.hook), _cell(row.reason), int(row.tests), _cell(row.text)])
	lines.append("")
	return "\n".join(lines)


func _cell(value: Variant) -> String:
	return String(value).replace("|", "/").replace("\n", " ")

class_name KarmanyMap41TilePools
extends RefCounted

const TILE_DIRECTORY: String = "res://data/tiles"
const PENDING_DIRECTORY: String = "res://data/tiles/canonical_pending"

var _pools: Dictionary = {}
var loaded: bool = false

func load_from_project() -> bool:
	_pools = {
		KarmanyTileData.TileLevel.N1: [],
		KarmanyTileData.TileLevel.N2: [],
		KarmanyTileData.TileLevel.N3: []
	}
	loaded = false

	# ResourceLoader.list_directory devuelve los nombres originales tambien en
	# builds exportadas, donde los .tres quedan como .remap (DirAccess no los ve).
	var file_names: PackedStringArray = ResourceLoader.list_directory(TILE_DIRECTORY)
	if file_names.is_empty():
		push_error("FASE 32 ERROR: No se pudo abrir %s." % TILE_DIRECTORY)
		return false
	file_names.sort()
	var paths: Array[String] = []
	for file_name in file_names:
		if file_name.ends_with(".tres"):
			paths.append("%s/%s" % [TILE_DIRECTORY, file_name])
	# F48.13: las losetas aprobadas bajo canonical_pending (F44.1A) también
	# entran al mapa; las demás siguen fuera hasta su promoción.
	var pending_names: PackedStringArray = ResourceLoader.list_directory(PENDING_DIRECTORY)
	pending_names.sort()
	for file_name in pending_names:
		if file_name.ends_with(".tres"):
			paths.append("%s/%s" % [PENDING_DIRECTORY, file_name])
	for path in paths:
		var tile := ResourceLoader.load(path) as KarmanyTileData
		if tile == null:
			continue
		if path.begins_with(PENDING_DIRECTORY) and not KarmanyPhase44FinalRuntimeAudit.APPROVED_TILE_PENDING_PARTIAL_IDS.has(String(tile.tile_id)):
			continue
		if not _pools.has(tile.level):
			continue
		var pool: Array = _pools[tile.level]
		pool.append(tile)
		_pools[tile.level] = pool

	for level in [KarmanyTileData.TileLevel.N1, KarmanyTileData.TileLevel.N2, KarmanyTileData.TileLevel.N3]:
		if get_pool(level).is_empty():
			push_error("FASE 32 ERROR: Pool %s sin recursos .tres." % KarmanyCanonicalMap41Layout.get_level_short_name(level))
			return false

	loaded = true
	return true

func get_pool(level: int) -> Array[KarmanyTileData]:
	var result: Array[KarmanyTileData] = []
	var source: Array = _pools.get(level, [])
	for value in source:
		if value is KarmanyTileData:
			result.append(value as KarmanyTileData)
	return result

func get_pool_size(level: int) -> int:
	return get_pool(level).size()

func get_pool_counts() -> Dictionary:
	return {
		KarmanyTileData.TileLevel.N1: get_pool_size(KarmanyTileData.TileLevel.N1),
		KarmanyTileData.TileLevel.N2: get_pool_size(KarmanyTileData.TileLevel.N2),
		KarmanyTileData.TileLevel.N3: get_pool_size(KarmanyTileData.TileLevel.N3)
	}

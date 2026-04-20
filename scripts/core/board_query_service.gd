class_name BoardQueryService
extends RefCounted


const PLAYABLE_LOOKUP_KEY := "_playable_cell_lookup"


# 棋盘查询服务：集中网格边界、列表查询、脉冲判定等基础逻辑。
static func in_bounds(level: Dictionary, cell: Vector2i) -> bool:
	if has_playable_cells(level):
		ensure_playable_lookup(level)
		var lookup: Dictionary = level.get(PLAYABLE_LOOKUP_KEY, {})
		return lookup.has(_cell_key(cell))

	var width: int = int(level.get("width", 0))
	var height: int = int(level.get("height", 0))
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height


static func has_playable_cells(level: Dictionary) -> bool:
	var playable_cells: Array = level.get("playable_cells", [])
	return not playable_cells.is_empty()


static func ensure_playable_lookup(level: Dictionary) -> void:
	if level.has(PLAYABLE_LOOKUP_KEY):
		return

	var lookup: Dictionary = {}
	var playable_cells: Array = level.get("playable_cells", [])
	for raw_cell in playable_cells:
		var cell: Vector2i = Vector2i(raw_cell)
		lookup[_cell_key(cell)] = true
	level[PLAYABLE_LOOKUP_KEY] = lookup


static func get_playable_cells(level: Dictionary) -> Array[Vector2i]:
	var raw_cells: Array = level.get("playable_cells", [])
	if raw_cells.is_empty():
		var width: int = int(level.get("width", 0))
		var height: int = int(level.get("height", 0))
		var rect_cells: Array[Vector2i] = []
		for y in range(height):
			for x in range(width):
				rect_cells.append(Vector2i(x, y))
		return rect_cells

	var result: Array[Vector2i] = []
	for raw_cell in raw_cells:
		result.append(Vector2i(raw_cell))
	return result


static func get_playable_bounds_size(level: Dictionary) -> Vector2i:
	var cells: Array[Vector2i] = get_playable_cells(level)
	if cells.is_empty():
		return Vector2i(maxi(1, int(level.get("width", 1))), maxi(1, int(level.get("height", 1))))

	var max_x: int = 0
	var max_y: int = 0
	for cell in cells:
		max_x = maxi(max_x, cell.x)
		max_y = maxi(max_y, cell.y)
	return Vector2i(max_x + 1, max_y + 1)


static func contains_cell(cells: Array[Vector2i], target: Vector2i) -> bool:
	for cell in cells:
		if cell == target:
			return true
	return false


static func copy_cells(source: Array) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for cell in source:
		result.append(Vector2i(cell))
	return result


static func is_pulse_active(level: Dictionary, turn_value: int) -> bool:
	var period: int = int(level.get("pulse_period", 0))
	if period <= 0:
		return false
	var active_mod: int = int(level.get("pulse_active_turn_mod", 0))
	return turn_value % period == active_mod


static func _cell_key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]

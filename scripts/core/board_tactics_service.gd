class_name BoardTacticsService
extends RefCounted

const BoardQueryServiceScript = preload("res://scripts/core/board_query_service.gd")


# 战场八方向（十字 + 对角）常量，供组合技范围判定复用。
func all_dirs_8() -> Array[Vector2i]:
	return [
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.LEFT,
		Vector2i(1, 1),
		Vector2i(1, -1),
		Vector2i(-1, 1),
		Vector2i(-1, -1),
	]


# 只判断玩家四邻域是否存在箱子，不包含目标格可达性判定。
func get_adjacent_box_dirs(player_pos: Vector2i, boxes: Array[Vector2i]) -> Array[Vector2i]:
	var dirs: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	var result: Array[Vector2i] = []
	for dir in dirs:
		if _index_of_cell(boxes, player_pos + dir) != -1:
			result.append(dir)
	return result


# 判断箱体是否可移动到目标格（不额外判断敌人占位）。
func can_move_box_to_cell(
	target: Vector2i,
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	player_pos: Vector2i
) -> bool:
	if not _in_bounds(level, target):
		return false
	if _index_of_cell(walls, target) != -1:
		return false
	if _index_of_cell(boxes, target) != -1:
		return false
	if target == player_pos:
		return false
	return true


# A/B 共用选向：优先敌人方向；否则优先可落点方向；都不可用时随机空放。
func pick_axis_target_with_a_rule(
	player_pos: Vector2i,
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i],
	rng: RandomNumberGenerator
) -> Dictionary:
	var dirs: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	var enemy_dirs: Array[Vector2i] = []
	var legal_dirs: Array[Vector2i] = []

	for dir in dirs:
		var cell: Vector2i = player_pos + dir
		if _index_of_cell(enemies, cell) != -1:
			enemy_dirs.append(dir)
			continue
		if not _in_bounds(level, cell):
			continue
		if _index_of_cell(walls, cell) != -1:
			continue
		if _index_of_cell(boxes, cell) != -1:
			continue
		legal_dirs.append(dir)

	if not enemy_dirs.is_empty():
		var picked_enemy_dir: Vector2i = enemy_dirs[rng.randi_range(0, enemy_dirs.size() - 1)]
		return {
			"dir": picked_enemy_dir,
			"enemy_first": true,
			"fallback": false,
		}

	if not legal_dirs.is_empty():
		var picked_legal_dir: Vector2i = legal_dirs[rng.randi_range(0, legal_dirs.size() - 1)]
		return {
			"dir": picked_legal_dir,
			"enemy_first": false,
			"fallback": false,
		}

	var random_dir: Vector2i = dirs[rng.randi_range(0, dirs.size() - 1)]
	return {
		"dir": random_dir,
		"enemy_first": false,
		"fallback": true,
	}


# 给定位移方向，返回其左侧方向。
func left_of(dir: Vector2i) -> Vector2i:
	if dir == Vector2i.UP:
		return Vector2i.LEFT
	if dir == Vector2i.DOWN:
		return Vector2i.RIGHT
	if dir == Vector2i.LEFT:
		return Vector2i.DOWN
	if dir == Vector2i.RIGHT:
		return Vector2i.UP
	return Vector2i.ZERO


# 给定位移方向，返回其右侧方向。
func right_of(dir: Vector2i) -> Vector2i:
	if dir == Vector2i.UP:
		return Vector2i.RIGHT
	if dir == Vector2i.DOWN:
		return Vector2i.LEFT
	if dir == Vector2i.LEFT:
		return Vector2i.UP
	if dir == Vector2i.RIGHT:
		return Vector2i.DOWN
	return Vector2i.ZERO


func _in_bounds(level: Dictionary, cell: Vector2i) -> bool:
	return BoardQueryServiceScript.in_bounds(level, cell)


func _index_of_cell(cells: Array[Vector2i], target: Vector2i) -> int:
	for i in range(cells.size()):
		if cells[i] == target:
			return i
	return -1

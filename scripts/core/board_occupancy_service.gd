class_name BoardOccupancyService
extends RefCounted

const BoardQueryServiceScript = preload("res://scripts/core/board_query_service.gd")


# 查询箱体索引，不存在返回 -1。
func box_index_at(boxes: Array[Vector2i], cell: Vector2i) -> int:
	for i in range(boxes.size()):
		if boxes[i] == cell:
			return i
	return -1


# 玩家可行走判定：边界内、非墙、非箱、非敌人。
func is_walkable_for_player(
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i],
	cell: Vector2i
) -> bool:
	if not _in_bounds(level, cell):
		return false
	if _contains_cell(walls, cell):
		return false
	if box_index_at(boxes, cell) != -1:
		return false
	if _contains_cell(enemies, cell):
		return false
	return true


# 箱体可落位判定：在玩家判定基础上，额外禁止与玩家同格。
func is_walkable_for_box(
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i],
	player_pos: Vector2i,
	cell: Vector2i
) -> bool:
	if not is_walkable_for_player(level, walls, boxes, enemies, cell):
		return false
	if cell == player_pos:
		return false
	return true


# 返回当前回合“可被推动”的相邻箱子方向列表。
func get_push_candidate_dirs(
	player_pos: Vector2i,
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i]
) -> Array[Vector2i]:
	var dirs: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	var result: Array[Vector2i] = []
	for dir in dirs:
		var source: Vector2i = player_pos + dir
		var target: Vector2i = source + dir
		if box_index_at(boxes, source) == -1:
			continue
		if not is_walkable_for_box(level, walls, boxes, enemies, player_pos, target):
			continue
		result.append(dir)
	return result


func _in_bounds(level: Dictionary, cell: Vector2i) -> bool:
	return BoardQueryServiceScript.in_bounds(level, cell)


func _contains_cell(cells: Array[Vector2i], target: Vector2i) -> bool:
	for cell in cells:
		if cell == target:
			return true
	return false

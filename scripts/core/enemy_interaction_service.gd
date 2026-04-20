class_name EnemyInteractionService
extends RefCounted

const BoardQueryServiceScript = preload("res://scripts/core/board_query_service.gd")


# 查询敌人在数组中的索引，不存在返回 -1。
func enemy_index_at(enemies: Array[Vector2i], cell: Vector2i) -> int:
	for i in range(enemies.size()):
		if enemies[i] == cell:
			return i
	return -1


# 移除指定格子的敌人，返回是否成功移除。
func remove_enemy_at(enemies: Array[Vector2i], cell: Vector2i) -> bool:
	var idx: int = enemy_index_at(enemies, cell)
	if idx == -1:
		return false
	enemies.remove_at(idx)
	return true


# 尝试将 source 处敌人沿 dir 推一格。
func try_push_enemy_one_step(
	enemies: Array[Vector2i],
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	player_pos: Vector2i,
	source: Vector2i,
	dir: Vector2i
) -> bool:
	var enemy_idx: int = enemy_index_at(enemies, source)
	if enemy_idx == -1:
		return false
	var target: Vector2i = source + dir
	if not _is_enemy_move_target_free(enemies, level, walls, boxes, player_pos, target):
		return false
	enemies[enemy_idx] = target
	return true


# 侧向挤压：必要时递归链推，无法让路则击杀 enemy_cell 敌人。
func squeeze_enemy_for_box_path(
	enemies: Array[Vector2i],
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	player_pos: Vector2i,
	enemy_cell: Vector2i,
	move_dir: Vector2i,
	tactics_service: RefCounted,
	rng: RandomNumberGenerator,
	on_chain_enemy_push_damage_at: Callable = Callable(),
	on_displaced_enemy_damage_at: Callable = Callable(),
	force_kill_enemy_at: Callable = Callable()
) -> Dictionary:
	if move_dir == Vector2i.ZERO:
		return {"killed": false, "moved": false}

	if enemy_index_at(enemies, enemy_cell) == -1:
		return {"killed": false, "moved": false}

	var left_dir: Vector2i = Vector2i(tactics_service.call("left_of", move_dir))
	var right_dir: Vector2i = Vector2i(tactics_service.call("right_of", move_dir))
	var primary_dir: Vector2i = left_dir if rng.randi_range(0, 1) == 0 else right_dir
	var secondary_dir: Vector2i = right_dir if primary_dir == left_dir else left_dir

	var primary_cell: Vector2i = enemy_cell + primary_dir
	var secondary_cell: Vector2i = enemy_cell + secondary_dir
	var order: Array[Vector2i] = []

	if enemy_index_at(enemies, primary_cell) != -1 and enemy_index_at(enemies, secondary_cell) != -1:
		order = [left_dir, right_dir]
		if rng.randi_range(0, 1) == 1:
			order = [right_dir, left_dir]
	elif enemy_index_at(enemies, primary_cell) != -1:
		order = [secondary_dir, primary_dir]
	else:
		order = [primary_dir, secondary_dir]

	for side_dir in order:
		if _try_chain_push_enemy(
			enemies,
			level,
			walls,
			boxes,
			player_pos,
			enemy_cell,
			side_dir,
			on_chain_enemy_push_damage_at
		):
			var moved_cell: Vector2i = enemy_cell + side_dir
			if on_displaced_enemy_damage_at.is_valid():
				on_displaced_enemy_damage_at.call(moved_cell)
			return {
				"killed": false,
				"moved": true,
				"moved_cell": moved_cell,
			}

	var killed: bool = false
	if force_kill_enemy_at.is_valid():
		killed = bool(force_kill_enemy_at.call(enemy_cell))
	else:
		killed = remove_enemy_at(enemies, enemy_cell)
	if killed:
		return {
			"killed": true,
			"moved": false,
			"killed_cell": enemy_cell,
		}
	return {"killed": false, "moved": false}


# 直线推敌：用于 A+B 冲锋，期间复用侧向挤压规则处理阻挡敌人。
func drive_enemy_until_block(
	enemies: Array[Vector2i],
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	player_pos: Vector2i,
	source_cell: Vector2i,
	dir: Vector2i,
	tactics_service: RefCounted,
	rng: RandomNumberGenerator,
	on_chain_enemy_push_damage_at: Callable = Callable(),
	on_pair_squeeze_damage_at: Callable = Callable(),
	force_kill_enemy_at: Callable = Callable()
) -> Dictionary:
	if dir == Vector2i.ZERO:
		return {
			"moved": false,
			"steps": 0,
			"squeeze_kills": 0,
			"final_cell": source_cell,
			"killed_cells": [],
		}

	if enemy_index_at(enemies, source_cell) == -1:
		return {
			"moved": false,
			"steps": 0,
			"squeeze_kills": 0,
			"final_cell": source_cell,
			"killed_cells": [],
		}

	var current: Vector2i = source_cell
	var squeeze_kills: int = 0
	var killed_cells: Array[Vector2i] = []

	while true:
		var next: Vector2i = current + dir
		if not _in_bounds(level, next):
			break
		if _index_of_cell(walls, next) != -1:
			break
		if _index_of_cell(boxes, next) != -1:
			break
		if next == player_pos:
			break

		var squeezed_enemy_moved: bool = false
		var squeezed_enemy_cell: Vector2i = Vector2i.ZERO
		if enemy_index_at(enemies, next) != -1:
			var squeeze_result: Dictionary = squeeze_enemy_for_box_path(
				enemies,
				level,
				walls,
				boxes,
				player_pos,
				next,
				dir,
				tactics_service,
				rng,
				on_chain_enemy_push_damage_at,
				Callable(),
				force_kill_enemy_at
			)
			if bool(squeeze_result.get("killed", false)):
				squeeze_kills += 1
				killed_cells.append(Vector2i(squeeze_result.get("killed_cell", next)))
			squeezed_enemy_moved = bool(squeeze_result.get("moved", false))
			squeezed_enemy_cell = Vector2i(squeeze_result.get("moved_cell", next))
			if enemy_index_at(enemies, next) != -1:
				break

		var moving_idx: int = enemy_index_at(enemies, current)
		if moving_idx == -1:
			break
		enemies[moving_idx] = next
		if squeezed_enemy_moved and on_pair_squeeze_damage_at.is_valid():
			on_pair_squeeze_damage_at.call(next)
			on_pair_squeeze_damage_at.call(squeezed_enemy_cell)
		current = next

	var steps: int = int(abs(current.x - source_cell.x) + abs(current.y - source_cell.y))
	return {
		"moved": current != source_cell,
		"steps": steps,
		"squeeze_kills": squeeze_kills,
		"final_cell": current,
		"killed_cells": killed_cells,
	}


func _try_chain_push_enemy(
	enemies: Array[Vector2i],
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	player_pos: Vector2i,
	from_cell: Vector2i,
	side_dir: Vector2i,
	on_chain_enemy_push_damage_at: Callable = Callable()
) -> bool:
	if side_dir == Vector2i.ZERO:
		return false

	var idx: int = enemy_index_at(enemies, from_cell)
	if idx == -1:
		return true

	var target: Vector2i = from_cell + side_dir
	if not _in_bounds(level, target):
		return false
	if _index_of_cell(walls, target) != -1:
		return false
	if _index_of_cell(boxes, target) != -1:
		return false
	if target == player_pos:
		return false

	if enemy_index_at(enemies, target) != -1:
		if not _try_chain_push_enemy(
			enemies,
			level,
			walls,
			boxes,
			player_pos,
			target,
			side_dir,
			on_chain_enemy_push_damage_at
		):
			return false

	if enemy_index_at(enemies, target) != -1:
		return false

	var source_idx: int = enemy_index_at(enemies, from_cell)
	if source_idx == -1:
		return false
	enemies[source_idx] = target
	if on_chain_enemy_push_damage_at.is_valid():
		var pushed_cell: Vector2i = target + side_dir
		on_chain_enemy_push_damage_at.call(target)
		on_chain_enemy_push_damage_at.call(pushed_cell)
	return true


func _is_enemy_move_target_free(
	enemies: Array[Vector2i],
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	player_pos: Vector2i,
	target: Vector2i
) -> bool:
	if not _in_bounds(level, target):
		return false
	if _index_of_cell(walls, target) != -1:
		return false
	if _index_of_cell(boxes, target) != -1:
		return false
	if target == player_pos:
		return false
	if enemy_index_at(enemies, target) != -1:
		return false
	return true


func _in_bounds(level: Dictionary, cell: Vector2i) -> bool:
	return BoardQueryServiceScript.in_bounds(level, cell)


func _index_of_cell(cells: Array[Vector2i], target: Vector2i) -> int:
	for i in range(cells.size()):
		if cells[i] == target:
			return i
	return -1

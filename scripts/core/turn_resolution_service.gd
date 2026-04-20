class_name TurnResolutionService
extends RefCounted

const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")


# 处理脉冲机关结算：返回是否失败与对应失败文案。
func process_pulse_tiles(
	pulse_tiles: Array[Vector2i],
	pulse_active: bool,
	player_pos: Vector2i,
	boxes: Array[Vector2i]
) -> Dictionary:
	if pulse_tiles.is_empty():
		return {"failed": false}
	if not pulse_active:
		return {"failed": false}

	if _contains_cell(pulse_tiles, player_pos):
		return {
			"failed": true,
			"status_message": LocalizationServiceScript.pick(
				"你在脉冲激活格上被击中。按 R 重试。",
				"You Were Hit On An Active Pulse Tile. Press R To Retry."
			),
		}

	for box in boxes:
		if _contains_cell(pulse_tiles, box):
			return {
				"failed": true,
				"status_message": LocalizationServiceScript.pick(
					"箱子被脉冲摧毁。按 R 重试。",
					"A Box Was Destroyed By The Pulse. Press R To Retry."
				),
			}

	return {"failed": false}


# 根据关卡目标模式计算当前是否完成关卡。
func check_win_condition(
	goals: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i],
	objective_mode: String,
	initial_enemy_count: int = 0
) -> bool:
	var box_done: bool = false
	if not goals.is_empty():
		box_done = true
		for goal in goals:
			if _index_of_cell(boxes, goal) == -1:
				box_done = false
				break

	# 仅在“关卡初始确实存在敌人”时，清空敌人才算杀敌通关，避免初始无敌人直接判定完成。
	var enemy_done: bool = initial_enemy_count > 0 and enemies.is_empty()
	if objective_mode == "either":
		return box_done or enemy_done
	if objective_mode == "enemy":
		return enemy_done
	return box_done


# 计算关卡切换计划：返回下一关索引与可选状态文案。
func get_next_level_plan(level_index: int, level_count: int) -> Dictionary:
	if level_index < level_count - 1:
		return {
			"next_index": level_index + 1,
			"status_message": "",
		}

	return {
		"next_index": 0,
		"status_message": LocalizationServiceScript.pick(
			"已通关全部关卡，重新开始。",
			"All Levels Cleared. Restarting From The Beginning."
		),
	}


func _contains_cell(cells: Array[Vector2i], target: Vector2i) -> bool:
	for cell in cells:
		if cell == target:
			return true
	return false


func _index_of_cell(cells: Array[Vector2i], target: Vector2i) -> int:
	for i in range(cells.size()):
		if cells[i] == target:
			return i
	return -1

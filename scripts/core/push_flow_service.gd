class_name PushFlowService
extends RefCounted

const BoardQueryServiceScript = preload("res://scripts/core/board_query_service.gd")
const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")


# 推箱指令结算：统一单次与融合占位语义的状态文案。
func execute_push_stack(
	stack_count: int,
	is_merged: bool,
	try_push_adjacent_box_animated: Callable
) -> Dictionary:
	if not is_merged:
		if await try_push_adjacent_box_animated.call():
			return {
				"override_status": true,
				"status_message": LocalizationServiceScript.pick(
					"指令执行成功：推动箱子。",
					"Command Executed: Box Pushed."
				),
			}
		# 失败文案由下层函数按具体原因写入。
		return {"override_status": false}

	if await try_push_adjacent_box_animated.call(false):
		return {
			"override_status": true,
			"status_message": LocalizationServiceScript.pick(
				"融合触发：推箱 x%d，当前按单次推箱执行（融合技能待定义），本次推动成功。",
				"Merge Triggered: Push x%d, currently resolved as single push (merge logic pending), push succeeded.",
				[stack_count]
			),
		}

	return {
		"override_status": true,
		"status_message": LocalizationServiceScript.pick(
			"融合触发：推箱 x%d，执行失败（当前站位无可推动目标）。",
			"Merge Triggered: Push x%d failed (no adjacent pushable target at current position).",
			[stack_count]
		),
	}


# A+P：先尝试将一枚相邻箱子挪到目标格，再触发攻击段结算。
func execute_combo_attack_push(
	player_pos: Vector2i,
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i],
	rng: RandomNumberGenerator,
	board_tactics_service,
	enemy_interaction_service,
	hit_enemy_at: Callable,
	enemy_index_at: Callable,
	apply_squeeze_damage_at: Callable,
	force_kill_enemy_at: Callable,
	spawn_enemy_hit_fx: Callable,
	preview_selected_target: Callable,
	spawn_attack_slash_fx: Callable,
	spawn_attack_push_mark_fx: Callable,
	wait_action_gap: Callable,
	combo_attack_push_step_gap: float,
	start_push_animation: Callable,
	is_push_anim_active: Callable,
	wait_next_frame: Callable
) -> Dictionary:
	var pick: Dictionary = board_tactics_service.pick_axis_target_with_a_rule(
		player_pos,
		level,
		walls,
		boxes,
		enemies,
		rng
	)
	var dir: Vector2i = Vector2i(pick.get("dir", Vector2i.ZERO))
	var target: Vector2i = player_pos + dir
	if preview_selected_target.is_valid():
		await preview_selected_target.call("attack", target)
	var adjacent_box_dirs: Array[Vector2i] = board_tactics_service.get_adjacent_box_dirs(player_pos, boxes)
	if adjacent_box_dirs.is_empty():
		spawn_attack_slash_fx.call(target)
		spawn_attack_push_mark_fx.call(target)
		var fallback_hit: int = int(hit_enemy_at.call(target))
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：A+P（无可用箱子，退化为攻击A），命中 %d。",
				"Merge Triggered: A+P (no available box, fallback to Attack A), hits %d.",
				[fallback_hit]
			),
		}

	if not board_tactics_service.can_move_box_to_cell(target, level, walls, boxes, player_pos):
		spawn_attack_slash_fx.call(target)
		spawn_attack_push_mark_fx.call(target)
		var blocked_hit: int = int(hit_enemy_at.call(target))
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：A+P（目标格不可放箱），仅完成攻击，命中 %d。",
				"Merge Triggered: A+P (target tile cannot hold box), attack only, hits %d.",
				[blocked_hit]
			),
		}

	var box_dir: Vector2i = adjacent_box_dirs[rng.randi_range(0, adjacent_box_dirs.size() - 1)]
	var source: Vector2i = player_pos + box_dir
	var box_idx: int = _index_of_cell(boxes, source)
	if box_idx == -1:
		spawn_attack_slash_fx.call(target)
		spawn_attack_push_mark_fx.call(target)
		var stale_hit: int = int(hit_enemy_at.call(target))
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：A+P（箱子状态失效），仅完成攻击，命中 %d。",
				"Merge Triggered: A+P (box state invalid), attack only, hits %d.",
				[stale_hit]
			),
		}

	await wait_action_gap.call(combo_attack_push_step_gap)
	start_push_animation.call(box_idx, source, target)
	while bool(is_push_anim_active.call()):
		await wait_next_frame.call()

	spawn_attack_slash_fx.call(target)
	spawn_attack_push_mark_fx.call(target)
	var hit_count: int = int(hit_enemy_at.call(target))
	var enemy_still_on_target: bool = int(enemy_index_at.call(target)) != -1
	var squeezed_kill: bool = false
	var squeezed_move: bool = false

	# A+P：先结算攻击段伤害；若敌人未死，再尝试侧向挤压。
	if enemy_still_on_target:
		var squeeze_result: Dictionary = enemy_interaction_service.squeeze_enemy_for_box_path(
			enemies,
			level,
			walls,
			boxes,
			player_pos,
			target,
			dir,
			board_tactics_service,
			rng,
			apply_squeeze_damage_at,
			apply_squeeze_damage_at,
			force_kill_enemy_at
		)
		squeezed_kill = bool(squeeze_result.get("killed", false))
		squeezed_move = bool(squeeze_result.get("moved", false))
		if squeezed_kill and spawn_enemy_hit_fx.is_valid():
			spawn_enemy_hit_fx.call(Vector2i(squeeze_result.get("killed_cell", target)))
		enemy_still_on_target = int(enemy_index_at.call(target)) != -1

	if enemy_still_on_target and box_idx >= 0 and box_idx < boxes.size() and boxes[box_idx] == target:
		# 目标敌人未被击败时，回退箱体，避免敌人与箱子重合。
		boxes[box_idx] = source
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：A+P，先推箱后撞击，命中 %d；敌人仍卡位，箱子回位。",
				"Merge Triggered: A+P, push then impact, hits %d; enemy still blocks, box returns.",
				[hit_count]
			),
		}

	if squeezed_kill:
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：A+P，先推箱后撞击，命中 %d；敌人被挤压击败。",
				"Merge Triggered: A+P, push then impact, hits %d; enemy crushed and defeated.",
				[hit_count]
			),
		}

	if squeezed_move:
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：A+P，先推箱后撞击，命中 %d；敌人已被挤开。",
				"Merge Triggered: A+P, push then impact, hits %d; enemy displaced.",
				[hit_count]
			),
		}

	return {
		"status_message": LocalizationServiceScript.pick(
			"融合触发：A+P，先推箱后撞击，命中 %d，箱子已挪位。",
			"Merge Triggered: A+P, push then impact, hits %d, box repositioned.",
			[hit_count]
		),
	}


# B+P：随机选相邻箱子沿直线推进到阻挡；撞敌触发侧向挤压。
func execute_combo_bash_push(
	player_pos: Vector2i,
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i],
	rng: RandomNumberGenerator,
	board_tactics_service,
	enemy_interaction_service,
	execute_bash_b_once: Callable,
	apply_squeeze_damage_at: Callable,
	force_kill_enemy_at: Callable,
	spawn_enemy_hit_fx: Callable,
	spawn_bash_push_trail_fx: Callable,
	start_push_animation: Callable,
	is_push_anim_active: Callable,
	wait_next_frame: Callable
) -> Dictionary:
	var adjacent_box_dirs: Array[Vector2i] = board_tactics_service.get_adjacent_box_dirs(player_pos, boxes)
	if adjacent_box_dirs.is_empty():
		var fallback: Dictionary = await execute_bash_b_once.call()
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：B+P（无可用箱子，退化为击退B），击退%s。",
				"Merge Triggered: B+P (no available box, fallback to Bash B), bash %s.",
				[
					LocalizationServiceScript.pick("成功", "Success") if bool(fallback.get("pushed", false)) else LocalizationServiceScript.pick("失败", "Failed")
				]
			),
		}

	var dir: Vector2i = adjacent_box_dirs[rng.randi_range(0, adjacent_box_dirs.size() - 1)]
	var source: Vector2i = player_pos + dir
	var box_idx: int = _index_of_cell(boxes, source)
	if box_idx == -1:
		return {
			"status_message": LocalizationServiceScript.pick("融合触发：B+P（箱子状态失效）。", "Merge Triggered: B+P (box state invalid)."),
		}

	var current: Vector2i = source
	var hit_count: int = 0
	var kill_count: int = 0

	while true:
		var next: Vector2i = current + dir
		if not _in_bounds(level, next):
			break
		if _index_of_cell(walls, next) != -1:
			break
		if _index_of_cell(boxes, next) != -1:
			break

		if enemy_interaction_service.enemy_index_at(enemies, next) != -1:
			hit_count += 1
			var squeeze_result: Dictionary = enemy_interaction_service.squeeze_enemy_for_box_path(
				enemies,
				level,
				walls,
				boxes,
				player_pos,
				next,
				dir,
				board_tactics_service,
				rng,
				apply_squeeze_damage_at,
				apply_squeeze_damage_at,
				force_kill_enemy_at
			)
			if bool(squeeze_result.get("killed", false)):
				kill_count += 1
				spawn_enemy_hit_fx.call(Vector2i(squeeze_result.get("killed_cell", next)))
			if enemy_interaction_service.enemy_index_at(enemies, next) != -1:
				break

		current = next

	spawn_bash_push_trail_fx.call(source, current, dir)

	if current != source:
		start_push_animation.call(box_idx, source, current)
		while bool(is_push_anim_active.call()):
			await wait_next_frame.call()

	return {
		"status_message": LocalizationServiceScript.pick(
			"融合触发：B+P，推进命中 %d，挤压击败 %d。",
			"Merge Triggered: B+P, push hits %d, squeeze kills %d.",
			[hit_count, kill_count]
		),
	}


# P+P：对相邻箱体进行两段推进；若中途遇到墙，可穿过该墙并继续前进一段。
func execute_combo_push_push(
	player_pos: Vector2i,
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i],
	board_tactics_service,
	enemy_interaction_service,
	rng: RandomNumberGenerator,
	apply_squeeze_damage_at: Callable,
	force_kill_enemy_at: Callable,
	spawn_enemy_hit_fx: Callable,
	start_push_animation: Callable,
	is_push_anim_active: Callable,
	wait_next_frame: Callable
) -> Dictionary:
	var adjacent_box_dirs: Array[Vector2i] = board_tactics_service.get_adjacent_box_dirs(player_pos, boxes)
	if adjacent_box_dirs.is_empty():
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：P+P（无可用箱子），执行失败。",
				"Merge Triggered: P+P failed (no available box)."
			),
		}

	if adjacent_box_dirs.size() > 1:
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：P+P（相邻可推目标超过 1 个），无法自动判定。",
				"Merge Triggered: P+P cannot auto-decide (more than one adjacent pushable target)."
			),
		}

	var dir: Vector2i = adjacent_box_dirs[0]
	var source: Vector2i = player_pos + dir
	var box_idx: int = _index_of_cell(boxes, source)
	if box_idx == -1:
		return {
			"status_message": LocalizationServiceScript.pick("融合触发：P+P（箱子状态失效）。", "Merge Triggered: P+P (box state invalid)."),
		}

	var current: Vector2i = source
	var base_steps_used: int = 0
	var pierced_wall: bool = false
	var squeeze_hit_count: int = 0
	var squeeze_kill_count: int = 0

	while base_steps_used < 2:
		var front: Vector2i = current + dir
		if not _in_bounds(level, front):
			break

		if _index_of_cell(walls, front) != -1:
			if pierced_wall:
				break

			var after_wall: Vector2i = front + dir
			if not _in_bounds(level, after_wall):
				break
			if not _can_land_box(after_wall, player_pos, level, walls, boxes, board_tactics_service):
				break

			if enemy_interaction_service.enemy_index_at(enemies, after_wall) != -1:
				squeeze_hit_count += 1
				var pierce_squeeze_result: Dictionary = enemy_interaction_service.squeeze_enemy_for_box_path(
					enemies,
					level,
					walls,
					boxes,
					player_pos,
					after_wall,
					dir,
					board_tactics_service,
					rng,
					apply_squeeze_damage_at,
					apply_squeeze_damage_at,
					force_kill_enemy_at
				)
				if bool(pierce_squeeze_result.get("killed", false)):
					squeeze_kill_count += 1
					if spawn_enemy_hit_fx.is_valid():
						spawn_enemy_hit_fx.call(Vector2i(pierce_squeeze_result.get("killed_cell", after_wall)))
				if enemy_interaction_service.enemy_index_at(enemies, after_wall) != -1:
					break

			current = after_wall
			pierced_wall = true
			# 碰墙穿越会消耗完整的两段推进预算；若先走 1 格再碰墙则会出现“多推 1 格”。
			base_steps_used = 2
			break

		if not _can_land_box(front, player_pos, level, walls, boxes, board_tactics_service):
			break

		if enemy_interaction_service.enemy_index_at(enemies, front) != -1:
			squeeze_hit_count += 1
			var squeeze_result: Dictionary = enemy_interaction_service.squeeze_enemy_for_box_path(
				enemies,
				level,
				walls,
				boxes,
				player_pos,
				front,
				dir,
				board_tactics_service,
				rng,
				apply_squeeze_damage_at,
				apply_squeeze_damage_at,
				force_kill_enemy_at
			)
			if bool(squeeze_result.get("killed", false)):
				squeeze_kill_count += 1
				if spawn_enemy_hit_fx.is_valid():
					spawn_enemy_hit_fx.call(Vector2i(squeeze_result.get("killed_cell", front)))
			if enemy_interaction_service.enemy_index_at(enemies, front) != -1:
				break

		current = front
		base_steps_used += 1

	if current == source:
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：P+P，前方受阻，未推动箱子。",
				"Merge Triggered: P+P blocked ahead, box did not move."
			),
		}

	start_push_animation.call(box_idx, source, current)
	while bool(is_push_anim_active.call()):
		await wait_next_frame.call()

	var moved_distance: int = int(abs(current.x - source.x) + abs(current.y - source.y))

	if pierced_wall:
		if squeeze_hit_count > 0:
			return {
				"status_message": LocalizationServiceScript.pick(
					"融合触发：P+P，穿墙推进 %d 格，挤压命中 %d，击败 %d。",
					"Merge Triggered: P+P pierced wall and moved %d tiles, squeeze hits %d, kills %d.",
					[moved_distance, squeeze_hit_count, squeeze_kill_count]
				),
			}
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：P+P，穿墙推进 %d 格。",
				"Merge Triggered: P+P pierced wall and moved %d tiles.",
				[moved_distance]
			),
		}

	if squeeze_hit_count > 0:
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：P+P，直推 %d 格，挤压命中 %d，击败 %d。",
				"Merge Triggered: P+P moved straight %d tiles, squeeze hits %d, kills %d.",
				[moved_distance, squeeze_hit_count, squeeze_kill_count]
			),
		}

	return {
		"status_message": LocalizationServiceScript.pick(
			"融合触发：P+P，直推 %d 格。",
			"Merge Triggered: P+P moved straight %d tiles.",
			[moved_distance]
		),
	}


func _can_land_box(
	cell: Vector2i,
	player_pos: Vector2i,
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	board_tactics_service
) -> bool:
	return board_tactics_service.can_move_box_to_cell(cell, level, walls, boxes, player_pos)


func _in_bounds(level: Dictionary, cell: Vector2i) -> bool:
	return BoardQueryServiceScript.in_bounds(level, cell)


func _index_of_cell(cells: Array[Vector2i], target: Vector2i) -> int:
	for i in range(cells.size()):
		if cells[i] == target:
			return i
	return -1

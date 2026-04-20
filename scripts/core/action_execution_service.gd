class_name ActionExecutionService
extends RefCounted

const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")


# 执行攻击A堆叠，并返回统一状态文本。
func execute_attack_a_stack(
	stack_count: int,
	is_merged: bool,
	run_attack_once: Callable,
	wait_action_gap: Callable,
	stack_action_gap: float
) -> Dictionary:
	var hit_count: int = 0
	for i in range(stack_count):
		var result: Dictionary = await run_attack_once.call()
		hit_count += int(result.get("hits", 0))
		if i < stack_count - 1:
			await wait_action_gap.call(stack_action_gap)

	if not is_merged:
		if hit_count > 0:
			return {
				"status_message": LocalizationServiceScript.pick(
					"攻击A执行：命中 %d 个敌人。",
					"Attack A Executed: Hit %d Enemies.",
					[hit_count]
				),
				"hit_count": hit_count,
			}
		return {
			"status_message": LocalizationServiceScript.pick("攻击A执行：落空。", "Attack A Executed: Missed."),
			"hit_count": hit_count,
		}

	return {
		"status_message": LocalizationServiceScript.pick(
			"融合结算：攻击A x%d，累计命中 %d 个敌人。",
			"Merge Resolve: Attack A x%d, Total Hits %d Enemies.",
			[stack_count, hit_count]
		),
		"hit_count": hit_count,
	}


# 执行击退B堆叠，并返回统一状态文本。
func execute_bash_b_stack(
	stack_count: int,
	is_merged: bool,
	run_bash_once: Callable,
	wait_action_gap: Callable,
	stack_action_gap: float
) -> Dictionary:
	var push_count: int = 0
	for i in range(stack_count):
		var result: Dictionary = await run_bash_once.call()
		if bool(result.get("pushed", false)):
			push_count += 1
		if i < stack_count - 1:
			await wait_action_gap.call(stack_action_gap)

	if not is_merged:
		if push_count > 0:
			return {
				"status_message": LocalizationServiceScript.pick(
					"击退B执行：成功击退 %d 次。",
					"Bash B Executed: Successful Pushes %d.",
					[push_count]
				),
				"push_count": push_count,
			}
		return {
			"status_message": LocalizationServiceScript.pick("击退B执行：未击退目标。", "Bash B Executed: No Target Pushed."),
			"push_count": push_count,
		}

	return {
		"status_message": LocalizationServiceScript.pick(
			"融合结算：击退B x%d，成功击退 %d 次。",
			"Merge Resolve: Bash B x%d, Successful Pushes %d.",
			[stack_count, push_count]
		),
		"push_count": push_count,
	}


# A+A：对玩家周围八方向逐格命中判定。
func execute_combo_attack_ring(
	player_pos: Vector2i,
	board_tactics_service,
	spawn_attack_ring_fx: Callable,
	hit_enemy_at: Callable
) -> Dictionary:
	spawn_attack_ring_fx.call(player_pos)
	var hit_count: int = 0
	var dirs: Array[Vector2i] = board_tactics_service.all_dirs_8()
	for dir in dirs:
		hit_count += int(hit_enemy_at.call(player_pos + dir))

	if hit_count > 0:
		return {
			"status_message": LocalizationServiceScript.pick(
				"融合触发：A+A 环斩命中 %d 个敌人。",
				"Merge Triggered: A+A Ring Slash Hit %d Enemies.",
				[hit_count]
			),
			"hit_count": hit_count,
		}
	return {
		"status_message": LocalizationServiceScript.pick("融合触发：A+A 环斩落空。", "Merge Triggered: A+A Ring Slash Missed."),
		"hit_count": hit_count,
	}


# B+B：对玩家周围八方向逐格做敌人/箱子的1格击退。
func execute_combo_bash_ring(
	player_pos: Vector2i,
	board_tactics_service,
	enemy_index_at: Callable,
	try_push_enemy_one_step_from_cell: Callable,
	box_index_at: Callable,
	try_push_box_one_step_from_cell: Callable,
	spawn_bash_ring_fx: Callable
) -> Dictionary:
	spawn_bash_ring_fx.call(player_pos)
	var moved_enemy: int = 0
	var moved_box: int = 0
	var dirs: Array[Vector2i] = board_tactics_service.all_dirs_8()

	for dir in dirs:
		var source: Vector2i = player_pos + dir
		if int(enemy_index_at.call(source)) != -1:
			if bool(try_push_enemy_one_step_from_cell.call(source, dir)):
				moved_enemy += 1
			continue
		if int(box_index_at.call(source)) != -1:
			if bool(try_push_box_one_step_from_cell.call(source, dir)):
				moved_box += 1

	return {
		"status_message": LocalizationServiceScript.pick(
			"融合触发：B+B 8向击退，敌人位移 %d，箱子位移 %d。",
			"Merge Triggered: B+B 8-Direction Bash, Enemy Moves %d, Box Moves %d.",
			[moved_enemy, moved_box]
		),
		"moved_enemy": moved_enemy,
		"moved_box": moved_box,
	}


# A+B：先攻击，再按同方向冲锋击退。
func execute_combo_attack_bash(
	run_attack_once: Callable,
	wait_action_gap: Callable,
	combo_step_gap: float,
	run_bash_charge_in_dir: Callable
) -> Dictionary:
	var attack_result: Dictionary = await run_attack_once.call()
	var attack_dir: Vector2i = Vector2i(attack_result.get("dir", Vector2i.ZERO))
	await wait_action_gap.call(combo_step_gap)
	var bash_result: Dictionary = run_bash_charge_in_dir.call(attack_dir)
	var hit_count: int = int(attack_result.get("hits", 0))
	var pushed: bool = bool(bash_result.get("pushed", false))
	var pushed_steps: int = int(bash_result.get("steps", 0))
	var squeeze_kills: int = int(bash_result.get("squeeze_kills", 0))
	var charge_text: String = LocalizationServiceScript.pick("成功", "Success") if pushed else (
		LocalizationServiceScript.pick("失败", "Failed") if bool(bash_result.get("found", false)) else LocalizationServiceScript.pick("未找到目标", "No Target")
	)

	return {
		"status_message": LocalizationServiceScript.pick(
			"融合触发：A+B（先打后推），命中 %d，后推%s（连推 %d 格，挤压击败 %d）。",
			"Merge Triggered: A+B (Attack Then Bash), Hits %d, Bash %s (Chain Push %d Tiles, Squeeze Kills %d).",
			[
				hit_count,
				charge_text,
				pushed_steps,
				squeeze_kills,
			]
		),
		"hit_count": hit_count,
		"pushed": pushed,
		"steps": pushed_steps,
		"squeeze_kills": squeeze_kills,
	}


# 单次攻击A：按选向规则挑目标并执行命中。
func execute_attack_a_once(
	player_pos: Vector2i,
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i],
	rng: RandomNumberGenerator,
	board_tactics_service,
	hit_enemy_at: Callable,
	spawn_attack_slash_fx: Callable,
	preview_selected_target: Callable = Callable()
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
	spawn_attack_slash_fx.call(target)
	var hit_count: int = int(hit_enemy_at.call(target))
	return {
		"dir": dir,
		"target": target,
		"hits": hit_count,
	}


# 单次击退B：先按选向规则确定方向，再执行击退。
func execute_bash_b_once(
	player_pos: Vector2i,
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	enemies: Array[Vector2i],
	rng: RandomNumberGenerator,
	board_tactics_service,
	run_bash_b_in_dir: Callable,
	preview_selected_target: Callable = Callable()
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
	if preview_selected_target.is_valid():
		await preview_selected_target.call("bash", player_pos + dir)
	return run_bash_b_in_dir.call(dir)


# 按指定方向执行一次击退B。
func execute_bash_b_in_dir(
	player_pos: Vector2i,
	dir: Vector2i,
	enemy_interaction_service,
	enemies: Array[Vector2i],
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	spawn_bash_strike_fx: Callable
) -> Dictionary:
	var source: Vector2i = player_pos + dir
	var pushed: bool = false
	if enemy_interaction_service.enemy_index_at(enemies, source) != -1:
		pushed = enemy_interaction_service.try_push_enemy_one_step(
			enemies,
			level,
			walls,
			boxes,
			player_pos,
			source,
			dir
		)
	spawn_bash_strike_fx.call(source, dir, pushed)

	return {
		"dir": dir,
		"target": source,
		"pushed": pushed,
	}


# A+B 专用冲锋：命中后沿方向持续推，途中复用侧向挤压。
func execute_bash_charge_in_dir(
	player_pos: Vector2i,
	dir: Vector2i,
	enemy_interaction_service,
	enemies: Array[Vector2i],
	level: Dictionary,
	walls: Array[Vector2i],
	boxes: Array[Vector2i],
	board_tactics_service,
	rng: RandomNumberGenerator,
	on_chain_enemy_push_damage_at: Callable,
	on_pair_squeeze_damage_at: Callable,
	force_kill_enemy_at: Callable,
	spawn_enemy_hit_fx: Callable,
	spawn_bash_push_trail_fx: Callable,
	spawn_bash_strike_fx: Callable
) -> Dictionary:
	var source: Vector2i = player_pos + dir
	if enemy_interaction_service.enemy_index_at(enemies, source) == -1:
		spawn_bash_strike_fx.call(source, dir, false)
		return {
			"found": false,
			"pushed": false,
			"steps": 0,
			"squeeze_kills": 0,
		}

	var rush: Dictionary = enemy_interaction_service.drive_enemy_until_block(
		enemies,
		level,
		walls,
		boxes,
		player_pos,
		source,
		dir,
		board_tactics_service,
		rng,
		on_chain_enemy_push_damage_at,
		on_pair_squeeze_damage_at,
		force_kill_enemy_at
	)
	var killed_cells: Array = rush.get("killed_cells", [])
	for killed_cell in killed_cells:
		spawn_enemy_hit_fx.call(Vector2i(killed_cell))

	var final_cell: Vector2i = Vector2i(rush.get("final_cell", source))
	var moved: bool = bool(rush.get("moved", false))
	spawn_bash_push_trail_fx.call(source, final_cell, dir)
	spawn_bash_strike_fx.call(source, dir, moved)
	return {
		"found": true,
		"pushed": moved,
		"steps": int(rush.get("steps", 0)),
		"squeeze_kills": int(rush.get("squeeze_kills", 0)),
	}

class_name PlayerIndicatorService
extends RefCounted

const CommandMergeServiceScript = preload("res://scripts/core/command_merge_service.gd")
const BoardQueryServiceScript = preload("res://scripts/core/board_query_service.gd")


# 计算下回合触发区彩点标记：仅在下令阶段统计下一回合的 A/B/P。
func get_next_turn_trigger_command_flags(
	is_command_phase: bool,
	turn: int,
	snapshot: Array[Dictionary]
) -> Dictionary:
	var flags: Dictionary = {
		"has_attack": false,
		"has_bash": false,
		"has_push": false,
	}
	if not is_command_phase:
		return flags

	var target_turn: int = turn + 1
	for item in snapshot:
		if int(item.get("execute_turn", -1)) != target_turn:
			continue

		var action_type: String = String(item.get("type", ""))
		if action_type == "attack_a":
			flags["has_attack"] = true
		elif action_type == "bash_b":
			flags["has_bash"] = true
		elif action_type == "push":
			flags["has_push"] = true

	return flags


# 绘制“下回合判定区攻击范围”提示。
# 规则：AA/BB 显示 8 邻域，其他攻击技能统一按十字范围显示。
func draw_next_turn_attack_ranges(
	canvas: CanvasItem,
	is_command_phase: bool,
	turn: int,
	snapshot: Array[Dictionary],
	player_pos: Vector2i,
	level: Dictionary,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	if not is_command_phase:
		return

	var target_turn: int = turn + 1
	var due_entries: Array[Dictionary] = []
	for item in snapshot:
		if int(item.get("execute_turn", -1)) != target_turn:
			continue
		due_entries.append(item)

	if due_entries.is_empty():
		return

	var merged_entries: Array[Dictionary] = CommandMergeServiceScript.merge_due_commands(due_entries, target_turn)
	draw_attack_ranges_for_entries(canvas, merged_entries, player_pos, level, tile_size, grid_offset)


# 按动作条目直接绘制攻击范围（用于结算前预览）。
func draw_attack_ranges_for_entries(
	canvas: CanvasItem,
	entries: Array[Dictionary],
	player_pos: Vector2i,
	level: Dictionary,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	if entries.is_empty():
		return

	var attack_cells: Dictionary = {}
	var bash_cells: Dictionary = {}
	for entry in entries:
		_append_range_cells_by_action_type(
			attack_cells,
			bash_cells,
			String(entry.get("type", "")),
			player_pos,
			level
		)

	_draw_range_cells(
		canvas,
		attack_cells,
		tile_size,
		grid_offset,
		Color(1.00, 0.36, 0.36, 0.28),
		Color(1.00, 0.62, 0.62, 0.94)
	)
	_draw_range_cells(
		canvas,
		bash_cells,
		tile_size,
		grid_offset,
		Color(0.38, 0.66, 1.00, 0.24),
		Color(0.60, 0.82, 1.00, 0.92)
	)


# 绘制“已选定目标格”高亮，用于动作开始前的短暂确认。
func draw_selected_target_cell(
	canvas: CanvasItem,
	cell: Vector2i,
	kind: String,
	level: Dictionary,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	if not _in_bounds(level, cell):
		return

	var fill_color: Color = Color(0.95, 0.30, 0.30, 0.26)
	var border_color: Color = Color(1.00, 0.52, 0.52, 0.95)
	if kind == "bash":
		fill_color = Color(0.34, 0.62, 0.98, 0.24)
		border_color = Color(0.52, 0.78, 1.00, 0.95)

	var rect: Rect2 = Rect2(_grid_to_pixel(cell, tile_size, grid_offset), Vector2(tile_size, tile_size))
	canvas.draw_rect(rect, fill_color, true)
	canvas.draw_rect(rect, border_color, false, 3.0)


# 在玩家身上绘制“下回合触发区指令”彩色提示点。
func draw_player_trigger_indicator(
	canvas: CanvasItem,
	center: Vector2,
	trigger_flags: Dictionary,
	tile_size: float
) -> void:
	var has_attack: bool = bool(trigger_flags.get("has_attack", false))
	var has_bash: bool = bool(trigger_flags.get("has_bash", false))
	var has_push: bool = bool(trigger_flags.get("has_push", false))

	var active_count: int = 0
	if has_attack:
		active_count += 1
	if has_bash:
		active_count += 1
	if has_push:
		active_count += 1

	if active_count <= 0:
		return

	if active_count == 1:
		var single_color: Color = Color(1.00, 0.95, 0.42)
		var single_border: Color = Color(0.56, 0.44, 0.08)
		if has_attack:
			single_color = Color(1.00, 0.42, 0.42)
			single_border = Color(0.62, 0.18, 0.18)
		elif has_bash:
			single_color = Color(0.52, 0.78, 1.00)
			single_border = Color(0.16, 0.38, 0.58)

		canvas.draw_circle(center, tile_size * 0.115, single_color)
		canvas.draw_circle(center, tile_size * 0.115, single_border, false, 2.2)
		return

	var offset: float = tile_size * 0.115
	var radius: float = tile_size * 0.082
	if has_attack:
		var a_pos: Vector2 = center + Vector2(-offset, -offset * 0.70)
		canvas.draw_circle(a_pos, radius, Color(1.00, 0.42, 0.42))
		canvas.draw_circle(a_pos, radius, Color(0.62, 0.18, 0.18), false, 2.2)
	if has_bash:
		var b_pos: Vector2 = center + Vector2(offset, -offset * 0.70)
		canvas.draw_circle(b_pos, radius, Color(0.52, 0.78, 1.00))
		canvas.draw_circle(b_pos, radius, Color(0.16, 0.38, 0.58), false, 2.2)
	if has_push:
		var p_pos: Vector2 = center + Vector2(0.0, offset)
		canvas.draw_circle(p_pos, radius, Color(1.00, 0.95, 0.42))
		canvas.draw_circle(p_pos, radius, Color(0.56, 0.44, 0.08), false, 2.2)


func _append_range_cells_by_action_type(
	attack_cells: Dictionary,
	bash_cells: Dictionary,
	action_type: String,
	player_pos: Vector2i,
	level: Dictionary
) -> void:
	match action_type:
		"combo_attack_ring":
			_append_ring_cells(attack_cells, player_pos, level)
		"combo_bash_ring":
			_append_ring_cells(bash_cells, player_pos, level)
		"attack_a":
			_append_cross_cells(attack_cells, player_pos, level)
		"bash_b":
			_append_cross_cells(bash_cells, player_pos, level)
		"combo_attack_bash":
			_append_cross_cells(attack_cells, player_pos, level)
			_append_cross_cells(bash_cells, player_pos, level)
		"combo_attack_push":
			_append_cross_cells(attack_cells, player_pos, level)
		"combo_bash_push":
			_append_cross_cells(bash_cells, player_pos, level)
		_:
			pass


func _append_cross_cells(cells: Dictionary, player_pos: Vector2i, level: Dictionary) -> void:
	var dirs_4: Array[Vector2i] = [
		Vector2i.LEFT,
		Vector2i.RIGHT,
		Vector2i.UP,
		Vector2i.DOWN,
	]
	for dir in dirs_4:
		_register_range_cell(cells, player_pos + dir, level)


func _append_ring_cells(cells: Dictionary, player_pos: Vector2i, level: Dictionary) -> void:
	var dirs_8: Array[Vector2i] = [
		Vector2i.LEFT,
		Vector2i.RIGHT,
		Vector2i.UP,
		Vector2i.DOWN,
		Vector2i(-1, -1),
		Vector2i(1, -1),
		Vector2i(-1, 1),
		Vector2i(1, 1),
	]
	for dir in dirs_8:
		_register_range_cell(cells, player_pos + dir, level)


func _register_range_cell(cells: Dictionary, cell: Vector2i, level: Dictionary) -> void:
	if not _in_bounds(level, cell):
		return
	var key: String = "%d,%d" % [cell.x, cell.y]
	cells[key] = cell


func _draw_range_cells(
	canvas: CanvasItem,
	cells: Dictionary,
	tile_size: float,
	grid_offset: Vector2,
	fill_color: Color,
	border_color: Color
) -> void:
	for raw_cell in cells.values():
		var cell: Vector2i = Vector2i(raw_cell)
		var rect: Rect2 = Rect2(_grid_to_pixel(cell, tile_size, grid_offset), Vector2(tile_size, tile_size))
		canvas.draw_rect(rect, fill_color, true)
		canvas.draw_rect(rect, border_color, false, 2.0)


func _grid_to_pixel(cell: Vector2i, tile_size: float, grid_offset: Vector2) -> Vector2:
	return Vector2(cell.x * tile_size, cell.y * tile_size) + grid_offset


func _in_bounds(level: Dictionary, cell: Vector2i) -> bool:
	return BoardQueryServiceScript.in_bounds(level, cell)

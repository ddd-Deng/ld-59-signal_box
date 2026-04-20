class_name BoardRenderService
extends RefCounted

const DelayRuleServiceScript = preload("res://scripts/core/delay_rule_service.gd")
const BoardQueryServiceScript = preload("res://scripts/core/board_query_service.gd")
const SIGNAL_LAYER_COLORS: Array[Color] = [
	Color(0.99, 0.99, 0.99, 0.9),
	Color(0.99, 0.99, 0.99, 0.8),
	Color(0.99, 0.99, 0.99, 0.7),
	Color(0.99, 0.99, 0.99, 0.6),
]
const SIGNAL_BOUNDARY_COLOR := Color(0.90, 0.93, 0.97, 0.34)
const SIGNAL_LABEL_COLOR := Color(0.10, 0.18, 0.34, 0.95)
const SIGNAL_LABEL_SHADOW_COLOR := Color(0.92, 0.96, 1.00, 0.55)


# 绘制战场主层（地格/实体），并返回玩家中心点给上层继续叠加 UI 提示。
func draw_board(
	canvas: CanvasItem,
	level: Dictionary,
	tile_size: float,
	grid_offset: Vector2,
	walls: Array[Vector2i],
	goals: Array[Vector2i],
	pulse_tiles: Array[Vector2i],
	pulse_active: bool,
	enemies: Array[Vector2i],
	enemy_hps: Array[int],
	boxes: Array[Vector2i],
	push_anim: Dictionary,
	push_anim_progress: float,
	player_pos: Vector2i,
	draw_enemy_entities: bool = true
) -> Vector2:
	var width: int = int(level.get("width", 0))
	var height: int = int(level.get("height", 0))
	var playable_cells: Array[Vector2i] = BoardQueryServiceScript.get_playable_cells(level)

	for cell in playable_cells:
		var rect: Rect2 = Rect2(_grid_to_pixel(cell, tile_size, grid_offset), Vector2(tile_size, tile_size))
		canvas.draw_rect(rect, Color(0.12, 0.13, 0.15), true)
		canvas.draw_rect(rect, Color(0.25, 0.26, 0.30), false, 1.0)

	# 信号圈层：按延迟分区染色，并为每个连通区域做稀疏数字标注。
	var blocked_label_cells: Dictionary = _build_label_blocked_cell_set(
		level,
		walls,
		goals,
		pulse_tiles,
		enemies,
		boxes,
		player_pos
	)
	_draw_signal_delay_overlay(
		canvas,
		level,
		width,
		height,
		tile_size,
		grid_offset,
		blocked_label_cells
	)

	# 原点（信号站）
	_draw_cell_fill(canvas, Vector2i(level.get("origin", Vector2i.ZERO)), tile_size, grid_offset, Color(0.20, 0.35, 0.85))
	# 墙体
	for wall in walls:
		_draw_cell_fill(canvas, wall, tile_size, grid_offset, Color(0.21, 0.22, 0.25, 0.84))
	# 目标格
	for goal in goals:
		_draw_cell_fill(canvas, goal, tile_size, grid_offset, Color(0.20, 0.55, 0.25))
		_draw_cell_outline(canvas, goal, tile_size, grid_offset, Color(0.80, 1.00, 0.80), 3.0)
	# 脉冲机关格
	for pulse in pulse_tiles:
		if pulse_active:
			_draw_cell_fill(canvas, pulse, tile_size, grid_offset, Color(0.80, 0.15, 0.15))
		else:
			_draw_cell_fill(canvas, pulse, tile_size, grid_offset, Color(0.30, 0.10, 0.10))

	if draw_enemy_entities:
		# 敌人
		for i in range(enemies.size()):
			var enemy: Vector2i = enemies[i]
			var enemy_center: Vector2 = _grid_to_pixel(enemy, tile_size, grid_offset) + Vector2(tile_size * 0.5, tile_size * 0.5)
			canvas.draw_circle(enemy_center, tile_size * 0.24, Color(0.88, 0.22, 0.26))
			canvas.draw_circle(enemy_center, tile_size * 0.24, Color(0.35, 0.07, 0.09), false, 2.0)
			canvas.draw_line(enemy_center + Vector2(-tile_size * 0.10, -tile_size * 0.10), enemy_center + Vector2(tile_size * 0.10, tile_size * 0.10), Color(1.0, 0.85, 0.85), 2.0)
			canvas.draw_line(enemy_center + Vector2(tile_size * 0.10, -tile_size * 0.10), enemy_center + Vector2(-tile_size * 0.10, tile_size * 0.10), Color(1.0, 0.85, 0.85), 2.0)
			var hp_value: int = int(enemy_hps[i]) if i < enemy_hps.size() else 0
			_draw_enemy_hp_label(canvas, enemy_center, hp_value, tile_size)

	# 箱子
	var anim_active: bool = bool(push_anim.get("active", false))
	var anim_box_index: int = int(push_anim.get("box_index", -1))
	var anim_from_cell: Vector2i = Vector2i(push_anim.get("from_cell", Vector2i.ZERO))
	var anim_to_cell: Vector2i = Vector2i(push_anim.get("to_cell", Vector2i.ZERO))
	for i in range(boxes.size()):
		var box: Vector2i = boxes[i]
		if anim_active and i == anim_box_index:
			var from_pos: Vector2 = _grid_to_pixel(anim_from_cell, tile_size, grid_offset)
			var to_pos: Vector2 = _grid_to_pixel(anim_to_cell, tile_size, grid_offset)
			_draw_box_at_pixel(canvas, from_pos.lerp(to_pos, push_anim_progress), tile_size)
		else:
			_draw_box_at_pixel(canvas, _grid_to_pixel(box, tile_size, grid_offset), tile_size)

	# 玩家
	var player_center: Vector2 = _grid_to_pixel(player_pos, tile_size, grid_offset) + Vector2(tile_size * 0.5, tile_size * 0.5)
	canvas.draw_circle(player_center, tile_size * 0.28, Color(0.90, 0.90, 0.95))
	canvas.draw_circle(player_center, tile_size * 0.28, Color(0.15, 0.15, 0.20), false, 2.0)

	return player_center


func _grid_to_pixel(cell: Vector2i, tile_size: float, grid_offset: Vector2) -> Vector2:
	return grid_offset + Vector2(cell.x * tile_size, cell.y * tile_size)


func _draw_cell_fill(canvas: CanvasItem, cell: Vector2i, tile_size: float, grid_offset: Vector2, color: Color) -> void:
	var rect: Rect2 = Rect2(_grid_to_pixel(cell, tile_size, grid_offset), Vector2(tile_size, tile_size))
	canvas.draw_rect(rect, color, true)


func _draw_cell_outline(canvas: CanvasItem, cell: Vector2i, tile_size: float, grid_offset: Vector2, color: Color, width: float) -> void:
	var rect: Rect2 = Rect2(_grid_to_pixel(cell, tile_size, grid_offset), Vector2(tile_size, tile_size))
	canvas.draw_rect(rect, color, false, width)


func _draw_box_at_pixel(canvas: CanvasItem, pixel_pos: Vector2, tile_size: float) -> void:
	var rect: Rect2 = Rect2(pixel_pos, Vector2(tile_size, tile_size))
	canvas.draw_rect(rect, Color(0.93, 0.77, 0.24), true)
	canvas.draw_rect(rect, Color(1.00, 0.92, 0.58), false, 2.0)


func _draw_enemy_hp_label(canvas: CanvasItem, enemy_center: Vector2, hp_value: int, tile_size: float) -> void:
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	var hp_color: Color = Color(1.00, 0.94, 0.82)
	if hp_value <= 2:
		hp_color = Color(1.00, 0.62, 0.56)
	var text_pos: Vector2 = enemy_center + Vector2(-tile_size * 0.11, -tile_size * 0.33)
	canvas.draw_string(font, text_pos, str(hp_value), HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(clampf(tile_size * 0.22, 11.0, 18.0)), hp_color)


func _draw_signal_delay_overlay(
	canvas: CanvasItem,
	level: Dictionary,
	width: int,
	height: int,
	tile_size: float,
	grid_offset: Vector2,
	blocked_label_cells: Dictionary
) -> void:
	var delay_by_key: Dictionary = {}
	var unique_delays_seen: Dictionary = {}
	var unique_delays: Array[int] = []
	for y in range(height):
		for x in range(width):
			var cell: Vector2i = Vector2i(x, y)
			if not BoardQueryServiceScript.in_bounds(level, cell):
				continue
			var delay_value: int = DelayRuleServiceScript.compute_delay(level, cell)
			delay_by_key[_cell_key(cell)] = delay_value
			if not unique_delays_seen.has(delay_value):
				unique_delays_seen[delay_value] = true
				unique_delays.append(delay_value)

	unique_delays.sort()
	var boundary_width: float = clampf(tile_size * 0.04, 1.4, 2.2)

	# 先铺层：每个延迟区用离散颜色，避免渐变造成读数歧义。
	for y in range(height):
		for x in range(width):
			var cell: Vector2i = Vector2i(x, y)
			if not BoardQueryServiceScript.in_bounds(level, cell):
				continue
			var delay_value: int = int(delay_by_key.get(_cell_key(cell), 0))
			var color_index: int = _delay_palette_index(unique_delays, delay_value)
			var layer_color: Color = _delay_layer_color_by_index(color_index)
			var rect: Rect2 = Rect2(
				_grid_to_pixel(cell, tile_size, grid_offset),
				Vector2(tile_size, tile_size)
			)
			canvas.draw_rect(rect, layer_color, true)

	# 再描边：仅在圈层切换边界上画亮线，让分区边界更清楚但不刺眼。
	for y in range(height):
		for x in range(width):
			var cell: Vector2i = Vector2i(x, y)
			if not BoardQueryServiceScript.in_bounds(level, cell):
				continue
			var cell_key: String = _cell_key(cell)
			var base_delay: int = int(delay_by_key.get(cell_key, 0))
			var cell_pixel: Vector2 = _grid_to_pixel(cell, tile_size, grid_offset)

			if x + 1 < width:
				var right_cell: Vector2i = Vector2i(x + 1, y)
				if not BoardQueryServiceScript.in_bounds(level, right_cell):
					pass
				else:
					var right_delay: int = int(delay_by_key.get(_cell_key(right_cell), base_delay))
					if right_delay != base_delay:
						var edge_x: float = cell_pixel.x + tile_size
						canvas.draw_line(
							Vector2(edge_x, cell_pixel.y),
							Vector2(edge_x, cell_pixel.y + tile_size),
							SIGNAL_BOUNDARY_COLOR,
							boundary_width
						)

			if y + 1 < height:
				var down_cell: Vector2i = Vector2i(x, y + 1)
				if not BoardQueryServiceScript.in_bounds(level, down_cell):
					pass
				else:
					var down_delay: int = int(delay_by_key.get(_cell_key(down_cell), base_delay))
					if down_delay != base_delay:
						var edge_y: float = cell_pixel.y + tile_size
						canvas.draw_line(
							Vector2(cell_pixel.x, edge_y),
							Vector2(cell_pixel.x + tile_size, edge_y),
							SIGNAL_BOUNDARY_COLOR,
							boundary_width
						)

	# 最后标注：每个连通区域只放一个数字，减少屏幕噪声。
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	var label_entries: Array[Dictionary] = _pick_label_entries_by_region(delay_by_key, width, height, blocked_label_cells)
	var font_size: int = int(clampf(tile_size * 0.23, 12.0, 18.0))
	for label_entry in label_entries:
		var label_cell: Vector2i = Vector2i(label_entry.get("cell", Vector2i.ZERO))
		var rect: Rect2 = Rect2(
			_grid_to_pixel(label_cell, tile_size, grid_offset),
			Vector2(tile_size, tile_size)
		)
		var label_text: String = str(int(label_entry.get("delay", 0)))
		var label_pos: Vector2 = rect.position + Vector2(tile_size * 0.40, tile_size * 0.60)
		canvas.draw_string(
			font,
			label_pos + Vector2(1.0, 1.0),
			label_text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1.0,
			font_size,
			SIGNAL_LABEL_SHADOW_COLOR
		)
		canvas.draw_string(
			font,
			label_pos,
			label_text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1.0,
			font_size,
			SIGNAL_LABEL_COLOR
		)


func _delay_palette_index(unique_delays: Array[int], delay_value: int) -> int:
	for i in range(unique_delays.size()):
		if int(unique_delays[i]) == delay_value:
			return i
	return 0


func _delay_layer_color_by_index(index: int) -> Color:
	if SIGNAL_LAYER_COLORS.is_empty():
		return Color(0.45, 0.55, 0.75, 0.22)
	return SIGNAL_LAYER_COLORS[posmod(index, SIGNAL_LAYER_COLORS.size())]


func _pick_label_entries_by_region(
	delay_by_key: Dictionary,
	width: int,
	height: int,
	blocked_label_cells: Dictionary
) -> Array[Dictionary]:
	var visited: Dictionary = {}
	var entries: Array[Dictionary] = []
	var dirs: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	var board_center: Vector2 = Vector2((float(width) - 1.0) * 0.5, (float(height) - 1.0) * 0.5)
	for y in range(height):
		for x in range(width):
			var start_cell: Vector2i = Vector2i(x, y)
			var start_key: String = _cell_key(start_cell)
			if not delay_by_key.has(start_key):
				continue
			if visited.has(start_key):
				continue
			visited[start_key] = true

			var region_delay: int = int(delay_by_key.get(start_key, 0))
			var queue: Array[Vector2i] = [start_cell]
			var region_cells: Array[Vector2i] = []
			while not queue.is_empty():
				var current: Vector2i = queue.pop_front()
				region_cells.append(current)
				for dir in dirs:
					var next: Vector2i = current + dir
					if next.x < 0 or next.y < 0 or next.x >= width or next.y >= height:
						continue
					var next_key: String = _cell_key(next)
					if not delay_by_key.has(next_key):
						continue
					if visited.has(next_key):
						continue
					if int(delay_by_key.get(next_key, -1)) != region_delay:
						continue
					visited[next_key] = true
					queue.append(next)

			var label_cell: Vector2i = _pick_best_label_cell_in_region(
				region_cells,
				delay_by_key,
				region_delay,
				width,
				height,
				board_center,
				blocked_label_cells
			)
			entries.append({
				"delay": region_delay,
				"cell": label_cell,
			})
	return entries


func _pick_best_label_cell_in_region(
	region_cells: Array[Vector2i],
	delay_by_key: Dictionary,
	delay_value: int,
	width: int,
	height: int,
	board_center: Vector2,
	blocked_label_cells: Dictionary
) -> Vector2i:
	var candidates: Array[Vector2i] = []
	for cell in region_cells:
		if not blocked_label_cells.has(_cell_key(cell)):
			candidates.append(cell)
	if candidates.is_empty():
		candidates = region_cells

	var best_cell: Vector2i = candidates[0] if not candidates.is_empty() else Vector2i.ZERO
	var best_score: int = -1
	var best_dist: float = 99999.0
	for cell in candidates:
		var same_neighbor_count: int = _same_delay_neighbor_count(delay_by_key, cell, delay_value, width, height)
		var center_dist: float = Vector2(float(cell.x), float(cell.y)).distance_to(board_center)
		if same_neighbor_count > best_score or (same_neighbor_count == best_score and center_dist < best_dist):
			best_cell = cell
			best_score = same_neighbor_count
			best_dist = center_dist
	return best_cell


# 标签选点避开会盖住数字的格子（原点/墙/目标/机关/实体）。
func _build_label_blocked_cell_set(
	level: Dictionary,
	walls: Array[Vector2i],
	goals: Array[Vector2i],
	pulse_tiles: Array[Vector2i],
	enemies: Array[Vector2i],
	boxes: Array[Vector2i],
	player_pos: Vector2i
) -> Dictionary:
	var blocked: Dictionary = {}
	blocked[_cell_key(Vector2i(level.get("origin", Vector2i.ZERO)))] = true
	blocked[_cell_key(player_pos)] = true
	_register_blocked_cells(blocked, walls)
	_register_blocked_cells(blocked, goals)
	_register_blocked_cells(blocked, pulse_tiles)
	_register_blocked_cells(blocked, enemies)
	_register_blocked_cells(blocked, boxes)
	return blocked


func _register_blocked_cells(blocked: Dictionary, cells: Array[Vector2i]) -> void:
	for cell in cells:
		blocked[_cell_key(cell)] = true


func _same_delay_neighbor_count(
	delay_by_key: Dictionary,
	cell: Vector2i,
	delay_value: int,
	width: int,
	height: int
) -> int:
	var count: int = 0
	var dirs: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	for dir in dirs:
		var next: Vector2i = cell + dir
		if next.x < 0 or next.y < 0 or next.x >= width or next.y >= height:
			continue
		if not delay_by_key.has(_cell_key(next)):
			continue
		if int(delay_by_key.get(_cell_key(next), -1)) == delay_value:
			count += 1
	return count


func _cell_key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]

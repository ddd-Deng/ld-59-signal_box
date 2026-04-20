class_name ActionFxService
extends RefCounted

const DIRS_8 = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
	Vector2i(1, 1),
	Vector2i(1, -1),
	Vector2i(-1, 1),
	Vector2i(-1, -1),
]


# 更新行动特效寿命：删除过期特效并推进计时。
func update_effects(action_fx: Array[Dictionary], delta: float) -> bool:
	var changed: bool = false
	for i in range(action_fx.size() - 1, -1, -1):
		var fx: Dictionary = action_fx[i]
		var elapsed: float = float(fx.get("elapsed", 0.0)) + delta
		var duration: float = maxf(0.01, float(fx.get("duration", 0.01)))
		if elapsed >= duration:
			action_fx.remove_at(i)
			changed = true
			continue
		fx["elapsed"] = elapsed
		action_fx[i] = fx
		changed = true
	return changed


# 通用特效注册入口：由 game_state 在动作执行点调用。
func append_effect(action_fx: Array[Dictionary], kind: String, duration: float, payload: Dictionary = {}) -> void:
	var fx: Dictionary = payload.duplicate(true)
	fx["kind"] = kind
	fx["elapsed"] = 0.0
	fx["duration"] = maxf(0.01, duration)
	action_fx.append(fx)


# 绘制行动特效入口：统一处理 kind 分发与进度计算。
func draw_effects(canvas: CanvasItem, action_fx: Array[Dictionary], tile_size: float, grid_offset: Vector2) -> void:
	for fx in action_fx:
		var kind: String = String(fx.get("kind", ""))
		var t: float = _fx_progress(fx)
		match kind:
			"attack_slash":
				_draw_attack_slash(canvas, fx, t, tile_size, grid_offset)
			"enemy_hit":
				_draw_enemy_hit(canvas, fx, t, tile_size, grid_offset)
			"bash_strike":
				_draw_bash_strike(canvas, fx, t, tile_size, grid_offset)
			"attack_ring":
				_draw_attack_ring(canvas, fx, t, tile_size, grid_offset)
			"bash_ring":
				_draw_bash_ring(canvas, fx, t, tile_size, grid_offset)
			"attack_push_mark":
				_draw_attack_push_mark(canvas, fx, t, tile_size, grid_offset)
			"bash_push_trail":
				_draw_bash_push_trail(canvas, fx, t, tile_size, grid_offset)


func _grid_to_pixel(cell: Vector2i, tile_size: float, grid_offset: Vector2) -> Vector2:
	return grid_offset + Vector2(cell.x * tile_size, cell.y * tile_size)


func _cell_center(cell: Vector2i, tile_size: float, grid_offset: Vector2) -> Vector2:
	return _grid_to_pixel(cell, tile_size, grid_offset) + Vector2(tile_size * 0.5, tile_size * 0.5)


func _fx_progress(fx: Dictionary) -> float:
	var duration: float = maxf(0.01, float(fx.get("duration", 0.01)))
	var elapsed: float = float(fx.get("elapsed", 0.0))
	return clampf(elapsed / duration, 0.0, 1.0)


func _draw_attack_slash(
	canvas: CanvasItem,
	fx: Dictionary,
	t: float,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	var cell: Vector2i = Vector2i(fx.get("cell", Vector2i.ZERO))
	var center: Vector2 = _cell_center(cell, tile_size, grid_offset)
	var alpha: float = 1.0 - t
	var slash_len: float = tile_size * (0.16 + 0.24 * t)
	var slash_w: float = clampf(tile_size * (0.07 - 0.02 * t), 1.6, 5.2)
	var slash_color: Color = Color(1.00, 0.44, 0.40, 0.95 * alpha)

	canvas.draw_line(center + Vector2(-slash_len, -slash_len), center + Vector2(slash_len, slash_len), slash_color, slash_w)
	canvas.draw_line(center + Vector2(slash_len, -slash_len), center + Vector2(-slash_len, slash_len), slash_color, slash_w)
	canvas.draw_circle(center, tile_size * (0.06 + 0.14 * t), Color(1.00, 0.72, 0.66, 0.22 * alpha))


func _draw_enemy_hit(
	canvas: CanvasItem,
	fx: Dictionary,
	t: float,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	var cell: Vector2i = Vector2i(fx.get("cell", Vector2i.ZERO))
	var center: Vector2 = _cell_center(cell, tile_size, grid_offset)
	var alpha: float = 1.0 - t
	var burst_radius: float = tile_size * (0.10 + 0.22 * t)
	var color: Color = Color(1.00, 0.84, 0.54, 0.86 * alpha)

	canvas.draw_circle(center, burst_radius, Color(1.00, 0.80, 0.50, 0.14 * alpha))
	var spike_len: float = tile_size * (0.06 + 0.12 * t)
	var spike_w: float = clampf(tile_size * 0.042, 1.3, 3.2)
	var dirs: Array[Vector2] = [
		Vector2.RIGHT,
		Vector2.LEFT,
		Vector2.UP,
		Vector2.DOWN,
	]
	for dir_vec in dirs:
		canvas.draw_line(center - dir_vec * spike_len * 0.20, center + dir_vec * spike_len, color, spike_w)


func _draw_bash_strike(
	canvas: CanvasItem,
	fx: Dictionary,
	t: float,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	var cell: Vector2i = Vector2i(fx.get("cell", Vector2i.ZERO))
	var dir: Vector2i = Vector2i(fx.get("dir", Vector2i.RIGHT))
	if dir == Vector2i.ZERO:
		return

	var axis: Vector2 = Vector2(dir).normalized()
	var perp: Vector2 = Vector2(-axis.y, axis.x)
	var center: Vector2 = _cell_center(cell, tile_size, grid_offset)
	var alpha: float = 1.0 - t
	var success: bool = bool(fx.get("success", false))
	var color: Color = Color(0.78, 0.93, 1.00, 0.92 * alpha) if success else Color(0.56, 0.74, 0.90, 0.78 * alpha)

	var reach: float = tile_size * (0.12 + 0.22 * t)
	var tail: Vector2 = center - axis * (tile_size * 0.10)
	var tip: Vector2 = center + axis * reach
	var line_w: float = clampf(tile_size * (0.062 - 0.016 * t), 1.6, 4.6)
	canvas.draw_line(tail, tip, color, line_w)
	canvas.draw_line(center - perp * (tile_size * 0.12), center + perp * (tile_size * 0.12), color, line_w * 0.86)

	var head_len: float = tile_size * 0.13
	var head_half: float = tile_size * 0.08
	canvas.draw_line(tip, tip - axis * head_len + perp * head_half, color, maxf(1.4, line_w * 0.85))
	canvas.draw_line(tip, tip - axis * head_len - perp * head_half, color, maxf(1.4, line_w * 0.85))
	canvas.draw_circle(center, tile_size * (0.07 + 0.12 * t), Color(0.72, 0.89, 1.00, 0.16 * alpha))


func _draw_attack_ring(
	canvas: CanvasItem,
	fx: Dictionary,
	t: float,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	var cell: Vector2i = Vector2i(fx.get("cell", Vector2i.ZERO))
	var center: Vector2 = _cell_center(cell, tile_size, grid_offset)
	var alpha: float = 1.0 - t
	var radius: float = tile_size * (0.30 + 0.22 * t)
	var color: Color = Color(1.00, 0.50, 0.46, 0.92 * alpha)
	var width: float = clampf(tile_size * (0.060 - 0.020 * t), 1.5, 4.0)

	canvas.draw_circle(center, radius, color, false, width)
	for dir in DIRS_8:
		var vec: Vector2 = Vector2(dir).normalized()
		var start: Vector2 = center + vec * (radius - tile_size * 0.08)
		var stop: Vector2 = center + vec * (radius + tile_size * 0.06)
		canvas.draw_line(start, stop, color, maxf(1.2, width * 0.75))


func _draw_bash_ring(
	canvas: CanvasItem,
	fx: Dictionary,
	t: float,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	var cell: Vector2i = Vector2i(fx.get("cell", Vector2i.ZERO))
	var center: Vector2 = _cell_center(cell, tile_size, grid_offset)
	var alpha: float = 1.0 - t
	var radius: float = tile_size * (0.28 + 0.24 * t)
	var color: Color = Color(0.72, 0.90, 1.00, 0.92 * alpha)
	var width: float = clampf(tile_size * (0.056 - 0.018 * t), 1.4, 3.8)

	canvas.draw_circle(center, radius, color, false, width)
	for dir in DIRS_8:
		var vec: Vector2 = Vector2(dir).normalized()
		var start: Vector2 = center + vec * (tile_size * 0.06)
		var stop: Vector2 = center + vec * (radius + tile_size * 0.05)
		canvas.draw_line(start, stop, color, maxf(1.1, width * 0.72))


func _draw_attack_push_mark(
	canvas: CanvasItem,
	fx: Dictionary,
	t: float,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	var cell: Vector2i = Vector2i(fx.get("cell", Vector2i.ZERO))
	var center: Vector2 = _cell_center(cell, tile_size, grid_offset)
	var alpha: float = 1.0 - t
	var radius: float = tile_size * (0.10 + 0.15 * t)
	var color: Color = Color(1.00, 0.78, 0.30, 0.86 * alpha)

	canvas.draw_circle(center, radius, color, false, maxf(1.2, tile_size * 0.025))
	canvas.draw_circle(center, radius * 0.55, Color(1.00, 0.88, 0.60, 0.22 * alpha))


func _draw_bash_push_trail(
	canvas: CanvasItem,
	fx: Dictionary,
	t: float,
	tile_size: float,
	grid_offset: Vector2
) -> void:
	var from_cell: Vector2i = Vector2i(fx.get("from_cell", Vector2i.ZERO))
	var to_cell: Vector2i = Vector2i(fx.get("to_cell", from_cell))
	var start: Vector2 = _cell_center(from_cell, tile_size, grid_offset)
	var stop: Vector2 = _cell_center(to_cell, tile_size, grid_offset)
	var alpha: float = 1.0 - t

	if from_cell == to_cell:
		canvas.draw_circle(start, tile_size * (0.10 + 0.06 * t), Color(0.66, 0.90, 1.00, 0.44 * alpha))
		return

	var trail_w: float = clampf(tile_size * 0.046, 1.4, 3.8)
	var trail_color: Color = Color(0.66, 0.90, 1.00, 0.62 * alpha)
	canvas.draw_line(start, stop, trail_color, trail_w)

	var mover: Vector2 = start.lerp(stop, t)
	canvas.draw_circle(mover, tile_size * 0.07, Color(0.92, 0.98, 1.00, 0.92 * alpha))

	var axis: Vector2 = (stop - start).normalized()
	var perp: Vector2 = Vector2(-axis.y, axis.x)
	var head_len: float = tile_size * 0.14
	var head_half: float = tile_size * 0.09
	canvas.draw_line(stop, stop - axis * head_len + perp * head_half, trail_color, maxf(1.2, trail_w * 0.82))
	canvas.draw_line(stop, stop - axis * head_len - perp * head_half, trail_color, maxf(1.2, trail_w * 0.82))

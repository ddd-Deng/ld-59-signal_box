@tool
class_name LevelSceneDefinition
extends Node2D


const LevelMarkerScript = preload("res://scripts/levels/level_marker.gd")


@export var level_name: String = "NewLevel"
@export var level_order: int = 0
@export var grid_cell_size: float = 64.0
@export var grid_origin: Vector2 = Vector2.ZERO
@export var board_hint_size: Vector2i = Vector2i(8, 6)
@export_enum("box", "enemy", "either") var objective_mode: String = "either"
@export var max_turns: int = 0
@export var quick_channel_uses: int = 3
@export_enum("stair", "distance_table", "fixed") var delay_mode: String = "stair"
@export var fixed_delay_turns: int = 1
@export var stair_distance_edges: PackedInt32Array = PackedInt32Array([2, 5, 8])
@export var stair_delay_values: PackedInt32Array = PackedInt32Array([1, 2, 3, 4])
@export var stair_delay_fallback: int = 4
@export var distance_delay_table: PackedInt32Array = PackedInt32Array([0, 1, 1, 2, 2, 3])
@export var distance_delay_fallback: int = 3
@export var timeline_cells: int = 4
@export var show_editor_grid: bool = true
@export var show_playable_preview: bool = true
@export var editor_grid_half_span: Vector2i = Vector2i(36, 24)
@export var editor_grid_color: Color = Color(0.66, 0.70, 0.76, 0.36)
@export var editor_axis_color: Color = Color(0.84, 0.89, 0.98, 0.70)
@export var editor_playable_fill_color: Color = Color(0.30, 0.52, 0.88, 0.17)
@export var editor_playable_border_color: Color = Color(0.55, 0.74, 0.98, 0.52)
@export var editor_board_hint_border_color: Color = Color(0.95, 0.86, 0.34, 0.85)


func _ready() -> void:
	if Engine.is_editor_hint():
		set_process(true)
	queue_redraw()


func _process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		return
	queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return

	var safe_cell_size: float = maxf(1.0, grid_cell_size)
	if show_editor_grid:
		_draw_editor_grid(safe_cell_size)
	if show_playable_preview:
		_draw_playable_preview(safe_cell_size)


func _draw_editor_grid(cell_size: float) -> void:
	var half_x: int = maxi(4, editor_grid_half_span.x)
	var half_y: int = maxi(4, editor_grid_half_span.y)
	var min_cell: Vector2i = Vector2i(-half_x, -half_y)
	var max_cell: Vector2i = Vector2i(half_x, half_y)

	for x in range(min_cell.x, max_cell.x + 2):
		var top: Vector2 = _cell_to_pixel(Vector2i(x, min_cell.y), cell_size)
		var bottom: Vector2 = _cell_to_pixel(Vector2i(x, max_cell.y + 1), cell_size)
		var is_axis: bool = x == 0
		draw_line(top, bottom, editor_axis_color if is_axis else editor_grid_color, 2.0 if is_axis else 1.0)

	for y in range(min_cell.y, max_cell.y + 2):
		var left: Vector2 = _cell_to_pixel(Vector2i(min_cell.x, y), cell_size)
		var right: Vector2 = _cell_to_pixel(Vector2i(max_cell.x + 1, y), cell_size)
		var is_axis: bool = y == 0
		draw_line(left, right, editor_axis_color if is_axis else editor_grid_color, 2.0 if is_axis else 1.0)

	var hint_rect: Rect2 = Rect2(
		_cell_to_pixel(Vector2i.ZERO, cell_size),
		Vector2(maxi(1, board_hint_size.x) * cell_size, maxi(1, board_hint_size.y) * cell_size)
	)
	draw_rect(hint_rect, editor_board_hint_border_color, false, 2.0)


func _draw_playable_preview(cell_size: float) -> void:
	var playable_cells: Array[Vector2i] = _collect_playable_cells(cell_size)
	if playable_cells.is_empty():
		playable_cells = _build_hint_rect_cells()

	var marker_cells: Array[Vector2i] = _collect_non_playable_marker_cells(cell_size)
	for cell in marker_cells:
		if not _contains_cell(playable_cells, cell):
			playable_cells.append(cell)

	for cell in playable_cells:
		var rect: Rect2 = Rect2(_cell_to_pixel(cell, cell_size), Vector2(cell_size, cell_size))
		draw_rect(rect, editor_playable_fill_color, true)
		draw_rect(rect, editor_playable_border_color, false, 1.0)


func _collect_playable_cells(cell_size: float) -> Array[Vector2i]:
	var markers: Array[Node] = []
	_collect_markers_recursive(self, markers)

	var cells: Array[Vector2i] = []
	for marker in markers:
		if String(marker.get("marker_kind")) != "playable_cell":
			continue
		cells.append(Vector2i(marker.call("to_cell", grid_origin, cell_size)))
	return _unique_cells(cells)


func _collect_non_playable_marker_cells(cell_size: float) -> Array[Vector2i]:
	var markers: Array[Node] = []
	_collect_markers_recursive(self, markers)

	var cells: Array[Vector2i] = []
	for marker in markers:
		var marker_kind: String = String(marker.get("marker_kind"))
		if marker_kind == "playable_cell":
			continue
		cells.append(Vector2i(marker.call("to_cell", grid_origin, cell_size)))
	return _unique_cells(cells)


func _collect_markers_recursive(node: Node, out_markers: Array[Node]) -> void:
	if node != self and node.get_script() == LevelMarkerScript:
		out_markers.append(node)
	for child in node.get_children():
		_collect_markers_recursive(child, out_markers)


func _build_hint_rect_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var width: int = maxi(1, board_hint_size.x)
	var height: int = maxi(1, board_hint_size.y)
	for y in range(height):
		for x in range(width):
			cells.append(Vector2i(x, y))
	return cells


func _unique_cells(cells: Array[Vector2i]) -> Array[Vector2i]:
	var lookup: Dictionary = {}
	var result: Array[Vector2i] = []
	for cell in cells:
		var key: String = _cell_key(cell)
		if lookup.has(key):
			continue
		lookup[key] = true
		result.append(cell)
	return result


func _contains_cell(cells: Array[Vector2i], target: Vector2i) -> bool:
	for cell in cells:
		if cell == target:
			return true
	return false


func _cell_to_pixel(cell: Vector2i, cell_size: float) -> Vector2:
	return grid_origin + Vector2(cell.x * cell_size, cell.y * cell_size)


func _cell_key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]


func build_runtime_defaults() -> Dictionary:
	return {
		"name": level_name,
		"level_order": level_order,
		"width": maxi(1, board_hint_size.x),
		"height": maxi(1, board_hint_size.y),
		"origin": Vector2i.ZERO,
		"player_start": Vector2i.ZERO,
		"boxes": [],
		"goals": [],
		"enemies": [],
		"enemy_spawns": [],
		"objective_mode": objective_mode,
		"walls": [],
		"playable_cells": [],
		"pulse_tiles": [],
		"pulse_period": 0,
		"pulse_active_turn_mod": 0,
		"max_turns": maxi(0, max_turns),
		"quick_channel_uses": maxi(0, quick_channel_uses),
		"delay_mode": delay_mode,
		"fixed_delay_turns": maxi(1, fixed_delay_turns),
		"stair_distance_edges": Array(stair_distance_edges),
		"stair_delay_values": Array(stair_delay_values),
		"stair_delay_fallback": maxi(1, stair_delay_fallback),
		"distance_delay_table": Array(distance_delay_table),
		"distance_delay_fallback": maxi(1, distance_delay_fallback),
		"timeline_cells": maxi(1, timeline_cells),
	}

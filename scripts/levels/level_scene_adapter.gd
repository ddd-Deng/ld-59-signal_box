class_name LevelSceneAdapter
extends RefCounted

const LevelSceneDefinitionScript = preload("res://scripts/levels/level_scene_definition.gd")
const LevelMarkerScript = preload("res://scripts/levels/level_marker.gd")


static func build_level_dictionary_from_scene_path(scene_path: String) -> Dictionary:
	var packed_scene: PackedScene = load(scene_path)
	if packed_scene == null:
		return {}

	var root_node: Node = packed_scene.instantiate()
	if root_node == null:
		return {}

	var level: Dictionary = _build_level_dictionary_from_root(root_node, scene_path)
	root_node.free()
	return level


static func _build_level_dictionary_from_root(root_node: Node, scene_path: String) -> Dictionary:
	var defaults: Dictionary = _default_runtime_defaults(scene_path)
	var grid_origin: Vector2 = Vector2.ZERO
	var cell_size: float = 64.0
	var board_hint_size: Vector2i = Vector2i(8, 6)

	if _is_level_definition(root_node):
		defaults = root_node.call("build_runtime_defaults")
		grid_origin = Vector2(root_node.get("grid_origin"))
		cell_size = maxf(1.0, float(root_node.get("grid_cell_size")))
		var hint_size: Vector2i = Vector2i(root_node.get("board_hint_size"))
		board_hint_size = Vector2i(maxi(1, hint_size.x), maxi(1, hint_size.y))
		if String(defaults.get("name", "")).strip_edges() == "":
			defaults["name"] = String(root_node.name)

	var markers: Array[Node] = []
	_collect_markers_recursive(root_node, markers)

	var playable_cells: Array[Vector2i] = []
	var playable_lookup: Dictionary = {}
	var boxes: Array[Vector2i] = []
	var box_lookup: Dictionary = {}
	var goals: Array[Vector2i] = []
	var goal_lookup: Dictionary = {}
	var walls: Array[Vector2i] = []
	var wall_lookup: Dictionary = {}
	var enemies: Array[Vector2i] = []
	var enemy_lookup: Dictionary = {}
	var enemy_spawns: Array[Dictionary] = []
	var player_start: Vector2i = Vector2i.ZERO
	var has_player: bool = false
	var origin: Vector2i = Vector2i.ZERO
	var has_origin: bool = false

	for marker in markers:
		var cell: Vector2i = marker.call("to_cell", grid_origin, cell_size)
		var marker_kind: String = String(marker.get("marker_kind"))
		match marker_kind:
			"playable_cell":
				_append_unique_cell(playable_cells, playable_lookup, cell)
			"player":
				player_start = cell
				has_player = true
			"origin":
				origin = cell
				has_origin = true
			"box":
				_append_unique_cell(boxes, box_lookup, cell)
			"goal":
				_append_unique_cell(goals, goal_lookup, cell)
			"wall":
				_append_unique_cell(walls, wall_lookup, cell)
			"enemy":
				if not enemy_lookup.has(_cell_key(cell)):
					enemy_lookup[_cell_key(cell)] = true
					enemies.append(cell)
					var normalized_enemy_type: String = _normalize_enemy_type(String(marker.get("enemy_type")))
					var configured_hp: int = int(marker.get("enemy_hp"))
					if configured_hp <= 0:
						configured_hp = _default_enemy_hp_by_type(normalized_enemy_type)
					enemy_spawns.append({
						"cell": cell,
						"type": normalized_enemy_type,
						"hp": configured_hp,
					})
			_:
				pass

	if not has_origin:
		origin = player_start if has_player else Vector2i.ZERO

	if not has_player:
		player_start = origin

	if playable_cells.is_empty():
		playable_cells = _build_rect_cells(board_hint_size)
		for cell in playable_cells:
			playable_lookup[_cell_key(cell)] = true

	_append_unique_cell(playable_cells, playable_lookup, player_start)
	_append_unique_cell(playable_cells, playable_lookup, origin)
	for cell in boxes:
		_append_unique_cell(playable_cells, playable_lookup, cell)
	for cell in goals:
		_append_unique_cell(playable_cells, playable_lookup, cell)
	for cell in walls:
		_append_unique_cell(playable_cells, playable_lookup, cell)
	for cell in enemies:
		_append_unique_cell(playable_cells, playable_lookup, cell)

	var normalized: Dictionary = _normalize_level_cells(
		playable_cells,
		boxes,
		goals,
		walls,
		enemies,
		enemy_spawns,
		player_start,
		origin
	)
	playable_cells = normalized.get("playable_cells", playable_cells)
	boxes = normalized.get("boxes", boxes)
	goals = normalized.get("goals", goals)
	walls = normalized.get("walls", walls)
	enemies = normalized.get("enemies", enemies)
	enemy_spawns = normalized.get("enemy_spawns", enemy_spawns)
	player_start = Vector2i(normalized.get("player_start", player_start))
	origin = Vector2i(normalized.get("origin", origin))

	_sort_cells(playable_cells)
	_sort_cells(boxes)
	_sort_cells(goals)
	_sort_cells(walls)
	_sort_cells(enemies)

	var width_height: Vector2i = _infer_board_size(playable_cells)
	var level: Dictionary = defaults.duplicate(true)
	level["name"] = String(level.get("name", String(root_node.name))).strip_edges()
	if String(level["name"]) == "":
		level["name"] = String(root_node.name)
	level["width"] = width_height.x
	level["height"] = width_height.y
	level["origin"] = origin
	level["player_start"] = player_start
	level["boxes"] = boxes
	level["goals"] = goals
	level["enemies"] = enemies
	level["enemy_spawns"] = enemy_spawns
	level["walls"] = walls
	level["playable_cells"] = playable_cells
	level["source_scene_path"] = scene_path
	return level


static func _collect_markers_recursive(node: Node, out_markers: Array[Node]) -> void:
	if _is_level_marker(node):
		out_markers.append(node)
	for child in node.get_children():
		_collect_markers_recursive(child, out_markers)


static func _is_level_definition(node: Node) -> bool:
	return node != null and node.get_script() == LevelSceneDefinitionScript


static func _is_level_marker(node: Node) -> bool:
	return node != null and node.get_script() == LevelMarkerScript


static func _append_unique_cell(cells: Array[Vector2i], lookup: Dictionary, cell: Vector2i) -> void:
	var key: String = _cell_key(cell)
	if lookup.has(key):
		return
	lookup[key] = true
	cells.append(cell)


static func _build_rect_cells(size_hint: Vector2i) -> Array[Vector2i]:
	var width: int = maxi(1, size_hint.x)
	var height: int = maxi(1, size_hint.y)
	var cells: Array[Vector2i] = []
	for y in range(height):
		for x in range(width):
			cells.append(Vector2i(x, y))
	return cells


static func _infer_board_size(playable_cells: Array[Vector2i]) -> Vector2i:
	var max_x: int = -1
	var max_y: int = -1
	for cell in playable_cells:
		max_x = maxi(max_x, cell.x)
		max_y = maxi(max_y, cell.y)

	var width: int = maxi(1, max_x + 1)
	var height: int = maxi(1, max_y + 1)
	return Vector2i(width, height)


static func _normalize_level_cells(
	playable_cells: Array[Vector2i],
	boxes: Array[Vector2i],
	goals: Array[Vector2i],
	walls: Array[Vector2i],
	enemies: Array[Vector2i],
	enemy_spawns: Array[Dictionary],
	player_start: Vector2i,
	origin: Vector2i
) -> Dictionary:
	var min_x: int = player_start.x
	var min_y: int = player_start.y
	min_x = mini(min_x, origin.x)
	min_y = mini(min_y, origin.y)

	for cell in playable_cells:
		min_x = mini(min_x, cell.x)
		min_y = mini(min_y, cell.y)
	for cell in boxes:
		min_x = mini(min_x, cell.x)
		min_y = mini(min_y, cell.y)
	for cell in goals:
		min_x = mini(min_x, cell.x)
		min_y = mini(min_y, cell.y)
	for cell in walls:
		min_x = mini(min_x, cell.x)
		min_y = mini(min_y, cell.y)
	for cell in enemies:
		min_x = mini(min_x, cell.x)
		min_y = mini(min_y, cell.y)

	if min_x == 0 and min_y == 0:
		return {
			"playable_cells": playable_cells,
			"boxes": boxes,
			"goals": goals,
			"walls": walls,
			"enemies": enemies,
			"enemy_spawns": enemy_spawns,
			"player_start": player_start,
			"origin": origin,
		}

	var offset: Vector2i = Vector2i(-min_x, -min_y)
	var shifted_enemy_spawns: Array[Dictionary] = []
	for spawn in enemy_spawns:
		var shifted_spawn: Dictionary = spawn.duplicate(true)
		shifted_spawn["cell"] = Vector2i(spawn.get("cell", Vector2i.ZERO)) + offset
		shifted_enemy_spawns.append(shifted_spawn)

	return {
		"playable_cells": _offset_cells(playable_cells, offset),
		"boxes": _offset_cells(boxes, offset),
		"goals": _offset_cells(goals, offset),
		"walls": _offset_cells(walls, offset),
		"enemies": _offset_cells(enemies, offset),
		"enemy_spawns": shifted_enemy_spawns,
		"player_start": player_start + offset,
		"origin": origin + offset,
	}


static func _offset_cells(cells: Array[Vector2i], offset: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for cell in cells:
		result.append(cell + offset)
	return result


static func _normalize_enemy_type(enemy_type: String) -> String:
	var normalized: String = enemy_type.strip_edges().to_lower()
	if normalized == "pusher":
		return "pusher"
	return "melee"


static func _default_enemy_hp_by_type(enemy_type: String) -> int:
	if enemy_type == "pusher":
		return 2
	return 5


static func _sort_cells(cells: Array[Vector2i]) -> void:
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if a.y == b.y:
			return a.x < b.x
		return a.y < b.y
	)


static func _cell_key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]


static func _default_runtime_defaults(scene_path: String) -> Dictionary:
	var fallback_name: String = scene_path.get_file().trim_suffix(".tscn")
	return {
		"name": fallback_name,
		"width": 8,
		"height": 6,
		"origin": Vector2i.ZERO,
		"player_start": Vector2i.ZERO,
		"boxes": [],
		"goals": [],
		"enemies": [],
		"enemy_spawns": [],
		"objective_mode": "either",
		"walls": [],
		"playable_cells": [],
		"pulse_tiles": [],
		"pulse_period": 0,
		"pulse_active_turn_mod": 0,
		"max_turns": 0,
		"quick_channel_uses": 3,
		"delay_mode": "stair",
		"fixed_delay_turns": 1,
		"stair_distance_edges": [2, 5, 8],
		"stair_delay_values": [1, 2, 3, 4],
		"stair_delay_fallback": 4,
		"distance_delay_table": [0, 1, 1, 2, 2, 3],
		"distance_delay_fallback": 3,
		"timeline_cells": 4,
	}

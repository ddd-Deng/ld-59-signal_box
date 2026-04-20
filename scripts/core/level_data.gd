class_name LevelData
extends RefCounted


static func build_levels() -> Array[Dictionary]:
	return [
		_level_01(),
		_level_02(),
		_level_03(),
	]


static func _level_01() -> Dictionary:
	return {
		"name": "Level1",
		"width": 8,
		"height": 6,
		"origin": Vector2i(0, 0),
		"player_start": Vector2i(1, 1),
		"boxes": [Vector2i(3, 2)],
		"goals": [Vector2i(6, 4)],
		"enemies": [Vector2i(4, 2), Vector2i(6, 2)],
		"enemy_spawns": [
			{"cell": Vector2i(4, 2), "type": "pusher"},
			{"cell": Vector2i(6, 2), "type": "melee"},
		],
		"objective_mode": "either",
		"walls": [
			Vector2i(2, 3),
			Vector2i(5, 1),
		],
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


static func _level_02() -> Dictionary:
	return {
		"name": "Level2",
		"width": 9,
		"height": 7,
		"origin": Vector2i(0, 0),
		"player_start": Vector2i(1, 1),
		"boxes": [Vector2i(4, 2)],
		"goals": [Vector2i(7, 5)],
		"enemies": [Vector2i(3, 2), Vector2i(6, 3)],
		"enemy_spawns": [
			{"cell": Vector2i(3, 2), "type": "melee"},
			{"cell": Vector2i(6, 3), "type": "melee"},
		],
		"objective_mode": "either",
		"walls": [
			Vector2i(5, 2),
			Vector2i(2, 4),
			Vector2i(5, 4),
		],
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


static func _level_03() -> Dictionary:
	return {
		"name": "Level3",
		"width": 10,
		"height": 8,
		"origin": Vector2i(0, 0),
		"player_start": Vector2i(1, 1),
		"boxes": [Vector2i(5, 2)],
		"goals": [Vector2i(8, 6)],
		"enemies": [Vector2i(4, 2), Vector2i(6, 4), Vector2i(7, 2)],
		"enemy_spawns": [
			{"cell": Vector2i(4, 2), "type": "melee"},
			{"cell": Vector2i(6, 4), "type": "melee"},
			{"cell": Vector2i(7, 2), "type": "melee"},
		],
		"objective_mode": "either",
		"walls": [
			Vector2i(3, 3),
			Vector2i(4, 3),
			Vector2i(7, 4),
			Vector2i(5, 5),
		],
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

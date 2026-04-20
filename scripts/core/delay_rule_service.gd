class_name DelayRuleService
extends RefCounted


# 延迟规则服务：封装固定/阶梯/距离表三种模式，避免在状态机脚本内散落细节。
static func compute_delay(level: Dictionary, source_cell: Vector2i) -> int:
	var mode: String = String(level.get("delay_mode", "fixed"))
	if mode == "stair":
		return _compute_delay_by_stair(level, source_cell)
	if mode == "distance_table":
		return _compute_delay_by_distance_table(level, source_cell)

	var fixed_delay: int = int(level.get("fixed_delay_turns", 1))
	return int(maxi(0, fixed_delay))


# 阶梯函数：距离区间映射到离散延迟值，便于玩家预判。
static func _compute_delay_by_stair(level: Dictionary, source_cell: Vector2i) -> int:
	var origin: Vector2i = Vector2i(level.get("origin", Vector2i.ZERO))
	var distance: int = int(abs(source_cell.x - origin.x) + abs(source_cell.y - origin.y))
	var edges: Array = level.get("stair_distance_edges", [2, 5, 8])
	var values: Array = level.get("stair_delay_values", [1, 2, 3, 4])
	var pair_count: int = int(mini(edges.size(), values.size()))

	for i in range(pair_count):
		if distance <= int(edges[i]):
			return int(maxi(0, int(values[i])))

	if values.size() > pair_count:
		return int(maxi(0, int(values[pair_count])))

	var fallback: int = int(level.get("stair_delay_fallback", 4))
	return int(maxi(0, fallback))


# 距离映射模式：通过数组定义每个距离对应的延迟，超出后用 fallback。
static func _compute_delay_by_distance_table(level: Dictionary, source_cell: Vector2i) -> int:
	var origin: Vector2i = Vector2i(level.get("origin", Vector2i.ZERO))
	var distance: int = int(abs(source_cell.x - origin.x) + abs(source_cell.y - origin.y))
	var delay_table: Array = level.get("distance_delay_table", [])
	if distance >= 0 and distance < delay_table.size():
		return int(maxi(0, int(delay_table[distance])))
	var fallback: int = int(level.get("distance_delay_fallback", 1))
	return int(maxi(0, fallback))

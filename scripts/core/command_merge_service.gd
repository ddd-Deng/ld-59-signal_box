class_name CommandMergeService
extends RefCounted


# 触发区融合服务：同回合到达后按输入顺序两两尝试配方融合；跨回合不融合。
static func merge_due_commands(due: Array[Dictionary], current_turn: int) -> Array[Dictionary]:
	var ordered: Array[Dictionary] = []
	for item in due:
		ordered.append(item)

	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_turn: int = int(a.get("execute_turn", 0))
		var b_turn: int = int(b.get("execute_turn", 0))
		if a_turn == b_turn:
			return int(a.get("id", 0)) < int(b.get("id", 0))
		return a_turn < b_turn
	)

	var grouped_by_turn: Dictionary = {}
	for item in ordered:
		var execute_turn: int = int(item.get("execute_turn", current_turn))
		if not grouped_by_turn.has(execute_turn):
			grouped_by_turn[execute_turn] = []
		var bucket: Array = grouped_by_turn[execute_turn]
		bucket.append(item)
		grouped_by_turn[execute_turn] = bucket

	var turn_keys: Array[int] = []
	for turn_key in grouped_by_turn.keys():
		turn_keys.append(int(turn_key))
	turn_keys.sort()

	var merged_entries: Array[Dictionary] = []
	for turn_value in turn_keys:
		var raw_bucket: Array = grouped_by_turn[turn_value]
		var bucket: Array[Dictionary] = []
		for raw_item in raw_bucket:
			bucket.append(raw_item)

		bucket.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("id", 0)) < int(b.get("id", 0))
		)

		var turn_entries: Array[Dictionary] = _merge_turn_bucket_by_input_order(bucket, turn_value)
		for entry in turn_entries:
			merged_entries.append(entry)

	return merged_entries


static func predict_combo_group_map(snapshot: Array[Dictionary], current_turn: int) -> Dictionary:
	var grouped_by_turn: Dictionary = {}
	for item in snapshot:
		var execute_turn: int = int(item.get("execute_turn", current_turn))
		if not grouped_by_turn.has(execute_turn):
			grouped_by_turn[execute_turn] = []
		var bucket: Array = grouped_by_turn[execute_turn]
		bucket.append(item)
		grouped_by_turn[execute_turn] = bucket

	var turn_keys: Array[int] = []
	for turn_key in grouped_by_turn.keys():
		turn_keys.append(int(turn_key))
	turn_keys.sort()

	var combo_group_by_id: Dictionary = {}
	var next_group_id: int = 1
	for turn_value in turn_keys:
		var raw_bucket: Array = grouped_by_turn[turn_value]
		var bucket: Array[Dictionary] = []
		for raw_item in raw_bucket:
			bucket.append(raw_item)

		bucket.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("id", 0)) < int(b.get("id", 0))
		)

		var i: int = 0
		while i + 1 < bucket.size():
			var first: Dictionary = bucket[i]
			var second: Dictionary = bucket[i + 1]
			var combo_type: String = _combo_type_for_pair(
				String(first.get("type", "")),
				String(second.get("type", ""))
			)
			if combo_type != "":
				combo_group_by_id[int(first.get("id", 0))] = next_group_id
				combo_group_by_id[int(second.get("id", 0))] = next_group_id
				next_group_id += 1
				i += 2
			else:
				i += 1

	return combo_group_by_id


static func _merge_turn_bucket_by_input_order(bucket: Array[Dictionary], execute_turn: int) -> Array[Dictionary]:
	var turn_entries: Array[Dictionary] = []
	var i: int = 0
	while i < bucket.size():
		var current: Dictionary = bucket[i]
		if i + 1 < bucket.size():
			var next: Dictionary = bucket[i + 1]
			var combo_type: String = _combo_type_for_pair(
				String(current.get("type", "")),
				String(next.get("type", ""))
			)
			if combo_type != "":
				turn_entries.append(_build_combo_entry(combo_type, execute_turn, [current, next]))
				i += 2
				continue

		_append_or_stack_single_entry(turn_entries, current, execute_turn)
		i += 1

	return turn_entries


static func _append_or_stack_single_entry(turn_entries: Array[Dictionary], item: Dictionary, execute_turn: int) -> void:
	var action_type: String = String(item.get("type", ""))
	if turn_entries.is_empty():
		turn_entries.append(_build_single_entry(action_type, execute_turn, item))
		return

	var last_idx: int = turn_entries.size() - 1
	var last_entry: Dictionary = turn_entries[last_idx]
	var last_type: String = String(last_entry.get("type", ""))
	if last_type != action_type:
		turn_entries.append(_build_single_entry(action_type, execute_turn, item))
		return

	if action_type.begins_with("combo_"):
		turn_entries.append(_build_single_entry(action_type, execute_turn, item))
		return

	var source_ids: Array = last_entry.get("source_ids", [])
	source_ids.append(int(item.get("id", 0)))
	last_entry["source_ids"] = source_ids
	last_entry["stack_count"] = int(last_entry.get("stack_count", 1)) + 1
	last_entry["used_fast_channel"] = bool(last_entry.get("used_fast_channel", false)) or bool(item.get("used_fast_channel", false))
	turn_entries[last_idx] = last_entry


static func _build_single_entry(action_type: String, execute_turn: int, item: Dictionary) -> Dictionary:
	return {
		"type": action_type,
		"execute_turn": execute_turn,
		"stack_count": 1,
		"source_ids": [int(item.get("id", 0))],
		"used_fast_channel": bool(item.get("used_fast_channel", false)),
	}


static func _combo_type_for_pair(type_a: String, type_b: String) -> String:
	if type_a == "attack_a" and type_b == "attack_a":
		return "combo_attack_ring"
	if type_a == "bash_b" and type_b == "bash_b":
		return "combo_bash_ring"
	if (type_a == "attack_a" and type_b == "bash_b") or (type_a == "bash_b" and type_b == "attack_a"):
		return "combo_attack_bash"
	if (type_a == "attack_a" and type_b == "push") or (type_a == "push" and type_b == "attack_a"):
		return "combo_attack_push"
	if (type_a == "bash_b" and type_b == "push") or (type_a == "push" and type_b == "bash_b"):
		return "combo_bash_push"
	if type_a == "push" and type_b == "push":
		return "combo_push_push"
	return ""


static func _build_combo_entry(combo_type: String, execute_turn: int, parts: Array[Dictionary]) -> Dictionary:
	var source_ids: Array[int] = []
	var used_fast: bool = false
	for part in parts:
		source_ids.append(int(part.get("id", 0)))
		used_fast = used_fast or bool(part.get("used_fast_channel", false))
	source_ids.sort()

	return {
		"type": combo_type,
		"execute_turn": execute_turn,
		"stack_count": 1,
		"source_ids": source_ids,
		"used_fast_channel": used_fast,
	}

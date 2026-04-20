class_name SignalQueue
extends RefCounted

# 信号队列，负责管理行动指令的到达顺序与执行时机。
var _items: Array[Dictionary] = []
var _next_id: int = 1


func clear() -> void:
	_items.clear()
	_next_id = 1


func enqueue_command(
	action_type: String,
	payload: Dictionary,
	issue_turn: int,
	execute_turn: int,
	used_fast_channel: bool
) -> int:
	var item: Dictionary = {
		"id": _next_id,
		"type": action_type,
		"payload": payload.duplicate(true),
		"issue_turn": issue_turn,
		"execute_turn": execute_turn,
		"used_fast_channel": used_fast_channel,
	}
	_next_id += 1
	_items.append(item)
	_sort_items()
	return int(item["id"])


func pop_due_commands(current_turn: int) -> Array[Dictionary]:
	var due: Array[Dictionary] = []
	var remain: Array[Dictionary] = []

	for item in _items:
		if int(item["execute_turn"]) <= current_turn:
			due.append(item)
		else:
			remain.append(item)

	_items = remain
	_sort_items()
	return due


func delete_oldest_future_command(current_turn: int) -> Dictionary:
	# 删除最早到达、但仍未执行的一条非删除指令。
	for i in range(_items.size()):
		var item: Dictionary = _items[i]
		if int(item["execute_turn"]) > current_turn and String(item["type"]) != "delete_oldest":
			_items.remove_at(i)
			return item
	return {}


func delete_latest_issued_signal(issue_turn: int) -> Dictionary:
	# 删除“本回合刚发送”的最后一条信号指令（attack/bash/push）。
	for i in range(_items.size() - 1, -1, -1):
		var item: Dictionary = _items[i]
		if int(item.get("issue_turn", -1)) != issue_turn:
			continue
		var action_type: String = String(item.get("type", ""))
		if action_type not in ["attack_a", "bash_b", "push"]:
			continue
		_items.remove_at(i)
		return item
	return {}


func snapshot() -> Array[Dictionary]:
	var copy: Array[Dictionary] = []
	for item in _items:
		copy.append(item.duplicate(true))
	return copy


func is_empty() -> bool:
	return _items.is_empty()


func _sort_items() -> void:
	_items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_turn: int = int(a["execute_turn"])
		var b_turn: int = int(b["execute_turn"])
		if a_turn == b_turn:
			return int(a["id"]) < int(b["id"])
		return a_turn < b_turn
	)

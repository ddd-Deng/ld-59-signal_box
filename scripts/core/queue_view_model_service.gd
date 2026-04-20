class_name QueueViewModelService
extends RefCounted

const UiTextServiceScript = preload("res://scripts/core/ui_text_service.gd")
const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")


# 组装轨道绘制数据：将快照转换为 timeline entries。
func build_timeline_entries(
	snapshot: Array[Dictionary],
	timeline_base_turn: int,
	combo_group_by_id: Dictionary
) -> Array[Dictionary]:
	var timeline_entries: Array[Dictionary] = []
	for item in snapshot:
		var cmd_id: int = int(item.get("id", 0))
		var eta: int = int(maxi(0, int(item.get("execute_turn", timeline_base_turn)) - timeline_base_turn))
		timeline_entries.append({
			"id": cmd_id,
			"type": String(item.get("type", "")),
			"eta": eta,
			"combo_group": int(combo_group_by_id.get(cmd_id, -1)),
		})
	return timeline_entries


# 组装队列明细文本：保证展示格式在重构期间稳定。
func build_queue_details_text(
	snapshot: Array[Dictionary],
	timeline_base_turn: int,
	planning_mode: bool
) -> String:
	var queue_text: String = LocalizationServiceScript.pick("待执行明细:\n", "Pending Execution:\n")
	if snapshot.is_empty():
		queue_text += LocalizationServiceScript.pick("(空)\n", "(Empty)\n")
		return queue_text

	for item in snapshot:
		var cmd_type: String = String(item.get("type", ""))
		var payload: Dictionary = item.get("payload", {})
		var label: String = UiTextServiceScript.action_to_text(cmd_type, payload)
		var fast_tag: String = "⚡" if bool(item.get("used_fast_channel", false)) else ""
		var arrive_turn: int = int(item.get("execute_turn", timeline_base_turn))
		var eta: int = int(maxi(0, arrive_turn - timeline_base_turn))
		var eta_text: String = UiTextServiceScript.eta_to_text(eta, planning_mode)
		queue_text += "#%d | %s | %s%s\n" % [
			int(item.get("id", 0)),
			label,
			eta_text,
			fast_tag,
		]

	return queue_text

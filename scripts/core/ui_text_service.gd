class_name UiTextService
extends RefCounted

const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")


# UI 文案服务：集中维护提示文本，避免状态机脚本承载大量展示细节。
static func action_to_text(action_type: String, _payload: Dictionary = {}) -> String:
	if action_type == "attack_a":
		return LocalizationServiceScript.pick("攻击A", "Attack A")
	if action_type == "bash_b":
		return LocalizationServiceScript.pick("击退B", "Bash B")
	if action_type == "push":
		return LocalizationServiceScript.pick("推箱", "Push")
	if action_type == "delete_oldest":
		return LocalizationServiceScript.pick("删除最早", "Delete Oldest")
	return action_type


static func phase_to_text(
	phase_value: int,
	phase_move: int,
	phase_command: int,
	phase_resolve: int,
	phase_level_end: int
) -> String:
	if phase_value == phase_move:
		return LocalizationServiceScript.pick("等待首步移动", "Wait For First Move")
	if phase_value == phase_command:
		return LocalizationServiceScript.pick("下令", "Command")
	if phase_value == phase_resolve:
		return LocalizationServiceScript.pick("结算", "Resolve")
	if phase_value == phase_level_end:
		return LocalizationServiceScript.pick("关卡结束", "Level End")
	return LocalizationServiceScript.pick("未知", "Unknown")


# 将延迟值转成玩家可直接理解的说明文本。
static func delay_hint_text(delay: int) -> String:
	if delay <= 1:
		return LocalizationServiceScript.pick(
			"1 回合（最快下一回合触发）",
			"1 Turn (Fastest: triggers next turn)"
		)
	return LocalizationServiceScript.pick(
		"%d 回合（再推进 %d 回合后执行）",
		"%d Turns (Executes after %d more turn advances)",
		[delay, delay]
	)


static func eta_to_text(eta: int, planning_mode: bool = false) -> String:
	if eta <= 0:
		if planning_mode:
			return LocalizationServiceScript.pick("下一次移动后触发", "Triggers After Your Next Move")
		return LocalizationServiceScript.pick("本回合结算触发", "Triggers In This Turn's Resolve")
	if eta == 1:
		return LocalizationServiceScript.pick("再经过 1 次回合推进后触发", "Triggers After 1 More Turn Advance")
	return LocalizationServiceScript.pick(
		"再经过 %d 次回合推进后触发",
		"Triggers After %d More Turn Advances",
		[eta]
	)

class_name HudLayer
extends CanvasLayer

const MENU_FONT_ZH: Font = preload("res://font/NotoSansSC-Bold.ttf")
const MENU_FONT_EN: Font = preload("res://font/English/NotoSans_Condensed-Bold.ttf")
const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")

signal menu_level_selected(level_index: int)
signal level_complete_next_requested
signal level_complete_menu_requested
signal level_objective_confirmed
signal hint_history_requested

@onready var _turn_label: Label = $InfoPanel/RootMargin/InfoVBox/StatsRow/TurnLabel
@onready var _phase_label: Label = $InfoPanel/RootMargin/InfoVBox/StatsRow/PhaseLabel
@onready var _hint_history_button: Button = $InfoPanel/RootMargin/InfoVBox/HintHistoryRow/HintHistoryButton
@onready var _hp_text_label: Label = $InfoPanel/RootMargin/InfoVBox/ResourceRow/HpTextLabel
@onready var _hp_bar: ProgressBar = $InfoPanel/RootMargin/InfoVBox/ResourceRow/HpBar
@onready var _hp_value_label: Label = $InfoPanel/RootMargin/InfoVBox/ResourceRow/HpValueLabel
@onready var _turns_label: Label = $InfoPanel/RootMargin/InfoVBox/ResourceRow/TurnsLabel
@onready var _status_label: Label = $InfoPanel/RootMargin/InfoVBox/StatusLabel
@onready var _hint_label: Label = $InfoPanel/RootMargin/InfoVBox/HintLabel
@onready var _send_hint_label: Label = $CommandPanel/VBoxContainer/SendHintLabel
@onready var _abbr_hint_label: Label = $CommandPanel/VBoxContainer/AbbrHintLabel
@onready var _attack_button: Button = $CommandPanel/VBoxContainer/ButtonsRow/AttackButton
@onready var _bash_button: Button = $CommandPanel/VBoxContainer/ButtonsRow/BashButton
@onready var _push_button: Button = $CommandPanel/VBoxContainer/ButtonsRow/PushButton
@onready var _mode_title_label: Label = $ModePanel/ModeMargin/ModeVBox/ModeTitleLabel
@onready var _mode_value_label: Label = $ModePanel/ModeMargin/ModeVBox/ModeValueLabel
@onready var _mode_toggle_label: Label = $ModePanel/ModeMargin/ModeVBox/ModeToggleLabel
@onready var _mode_explain_label: Label = $ModePanel/ModeMargin/ModeVBox/ModeExplainLabel
@onready var _order_title_label: Label = $ModePanel/ModeMargin/ModeVBox/OrderTitleLabel
@onready var _order_value_label: Label = $ModePanel/ModeMargin/ModeVBox/OrderValueLabel
@onready var _combo_guide_title: Label = $ComboGuidePanel/ComboGuideMargin/ComboGuideVBox/ComboGuideTitle
@onready var _combo_guide_legend: Label = $ComboGuidePanel/ComboGuideMargin/ComboGuideVBox/ComboGuideLegend
@onready var _combo_guide_body: Label = $ComboGuidePanel/ComboGuideMargin/ComboGuideVBox/ComboGuideBody
@onready var _main_menu_overlay: PanelContainer = $MainMenuOverlay
@onready var _main_menu_title: Label = $MainMenuOverlay/MenuMargin/MenuCenter/MenuCard/MenuCardMargin/MenuContentRow/MenuVBox/MenuTitle
@onready var _main_menu_subtitle: Label = $MainMenuOverlay/MenuMargin/MenuCenter/MenuCard/MenuCardMargin/MenuContentRow/MenuVBox/MenuSubtitle
@onready var _main_menu_language_button: Button = $MainMenuOverlay/MenuMargin/MenuCenter/MenuCard/MenuCardMargin/MenuContentRow/LanguageSwitchButton
@onready var _main_menu_level_buttons: VBoxContainer = $MainMenuOverlay/MenuMargin/MenuCenter/MenuCard/MenuCardMargin/MenuContentRow/MenuVBox/LevelListScroll/LevelButtons
@onready var _main_menu_bottom_hint: Label = $MainMenuOverlay/MenuMargin/MenuCenter/MenuCard/MenuCardMargin/MenuContentRow/MenuVBox/MenuBottomHint
@onready var _level_complete_overlay: PanelContainer = $LevelCompleteOverlay
@onready var _level_complete_subtitle: Label = $LevelCompleteOverlay/CompleteMargin/CompleteCenter/CompleteCard/CompleteCardMargin/CompleteVBox/CompleteSubtitle
@onready var _level_complete_next_button: Button = $LevelCompleteOverlay/CompleteMargin/CompleteCenter/CompleteCard/CompleteCardMargin/CompleteVBox/CompleteButtonsRow/NextLevelButton
@onready var _level_complete_menu_button: Button = $LevelCompleteOverlay/CompleteMargin/CompleteCenter/CompleteCard/CompleteCardMargin/CompleteVBox/CompleteButtonsRow/MenuButton
@onready var _level_objective_overlay: PanelContainer = $LevelObjectiveOverlay
@onready var _level_objective_card: PanelContainer = $LevelObjectiveOverlay/ObjectiveMargin/ObjectiveCenter/ObjectiveCard
@onready var _level_objective_title: Label = $LevelObjectiveOverlay/ObjectiveMargin/ObjectiveCenter/ObjectiveCard/ObjectiveCardMargin/ObjectiveVBox/ObjectiveTitle
@onready var _level_objective_subtitle: Label = $LevelObjectiveOverlay/ObjectiveMargin/ObjectiveCenter/ObjectiveCard/ObjectiveCardMargin/ObjectiveVBox/ObjectiveSubtitle
@onready var _level_objective_detail: Label = $LevelObjectiveOverlay/ObjectiveMargin/ObjectiveCenter/ObjectiveCard/ObjectiveCardMargin/ObjectiveVBox/ObjectiveDetail
@onready var _level_objective_confirm_button: Button = $LevelObjectiveOverlay/ObjectiveMargin/ObjectiveCenter/ObjectiveCard/ObjectiveCardMargin/ObjectiveVBox/ObjectiveConfirmButton
@onready var _level_complete_title: Label = $LevelCompleteOverlay/CompleteMargin/CompleteCenter/CompleteCard/CompleteCardMargin/CompleteVBox/CompleteTitle

var _main_menu_levels: Array[Dictionary] = []
var _main_menu_can_resume: bool = false
var _use_english: bool = false
var _current_fast_mode: bool = false


func _ready() -> void:
	_level_complete_next_button.pressed.connect(_on_next_level_button_pressed)
	_level_complete_menu_button.pressed.connect(_on_level_complete_menu_button_pressed)
	_level_objective_confirm_button.pressed.connect(_on_level_objective_confirm_button_pressed)
	_hint_history_button.pressed.connect(_on_hint_history_button_pressed)
	_main_menu_language_button.pressed.connect(_on_main_menu_language_button_pressed)
	_use_english = LocalizationServiceScript.is_english()
	_apply_localized_static_copy()
	_apply_objective_layout(_level_objective_detail.text)
	_apply_main_menu_language()


func update_info(text: String) -> void:
	# 兼容旧调用，避免重构期间因接口切换导致空引用。
	_status_label.text = _fit_status_text(text)


func update_compact(
	turn_value: int,
	phase_name: String,
	hp_current: int,
	hp_max: int,
	turns_text: String,
	status_text: String
) -> void:
	_turn_label.text = _loc("回合: T%d", "Turn: T%d", [turn_value])
	_phase_label.text = _loc("阶段: %s", "Phase: %s", [phase_name])

	_hp_bar.max_value = max(1, hp_max)
	_hp_bar.value = clampi(hp_current, 0, hp_max)
	_hp_value_label.text = "%d/%d" % [hp_current, hp_max]
	var has_turn_limit: bool = turns_text.strip_edges() != ""
	_turns_label.visible = has_turn_limit
	if has_turn_limit:
		_turns_label.text = _loc("剩余: %s", "Turns Left: %s", [turns_text])
	_status_label.text = _fit_status_text(status_text)


func update_channel_mode(is_fast_mode: bool) -> void:
	_current_fast_mode = is_fast_mode
	if is_fast_mode:
		_mode_value_label.text = _loc("快速通道（辅助模式）", "Fast Lane (Assist)")
		_mode_value_label.modulate = Color(1.00, 0.92, 0.52, 1.0)
		_mode_toggle_label.text = _loc("Q：切换正常通道", "Q: Switch To Normal")
		_mode_explain_label.text = _loc(
			"辅助模式：每种信号每回合可发送 2 次，且都会在下一回合执行。",
			"Assist: each signal can be sent twice per turn, and all execute next turn."
		)
		return

	_mode_value_label.text = _loc("正常通道", "Normal Lane")
	_mode_value_label.modulate = Color(0.86, 0.92, 1.00, 1.0)
	_mode_toggle_label.text = _loc("Q：切换快速通道", "Q: Switch To Fast")
	_mode_explain_label.text = _loc(
		"正常通道：每种信号每回合可发送 1 次。若你想降低延迟压力，可按 Q 切换到快速通道。",
		"Normal: each signal can be sent once per turn. Press Q to reduce delay pressure."
	)


func setup_main_menu(levels: Array[Dictionary]) -> void:
	_main_menu_levels.clear()
	for level_data in levels:
		_main_menu_levels.append(level_data.duplicate(true))
	_rebuild_main_menu_level_buttons()


func _rebuild_main_menu_level_buttons() -> void:
	for child in _main_menu_level_buttons.get_children():
		child.queue_free()

	var level_count: int = _main_menu_levels.size()
	var button_height: float = 52.0
	var button_font_size: int = 20
	if level_count >= 12:
		button_height = 42.0
		button_font_size = 17
	elif level_count >= 9:
		button_height = 46.0
		button_font_size = 18

	for i in range(_main_menu_levels.size()):
		var level_button: Button = Button.new()
		level_button.custom_minimum_size = Vector2(0, button_height)
		level_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		level_button.text = _main_menu_level_button_text(_main_menu_levels[i], i)
		level_button.add_theme_font_override("font", _main_menu_font())
		level_button.add_theme_font_size_override("font_size", button_font_size)
		level_button.pressed.connect(_on_main_menu_level_button_pressed.bind(i))
		_main_menu_level_buttons.add_child(level_button)


func show_main_menu(menu_visible: bool) -> void:
	_main_menu_overlay.visible = menu_visible
	if menu_visible:
		_apply_main_menu_language()


func set_main_menu_resume_hint(can_resume_to_previous_level: bool) -> void:
	_main_menu_can_resume = can_resume_to_previous_level
	if can_resume_to_previous_level:
		_main_menu_bottom_hint.text = _loc(
			"Esc：返回刚才关卡    或选择任意关卡重新开始",
			"Esc: Resume Last Level, Or Pick Any Level To Restart"
		)
		return

	_main_menu_bottom_hint.text = _loc(
		"请选择关卡开始挑战（游戏中按 Esc 打开主菜单）",
		"Pick A Level To Start. Press Esc In Game For Menu."
	)


func show_level_complete_overlay(level_name: String, has_next_level: bool, completion_note: String = "") -> void:
	var title_name: String = level_name.strip_edges()
	if title_name == "":
		title_name = _loc("当前关卡", "Current Level")
	var subtitle: String = _loc("%s 通关完成", "%s Cleared", [title_name])
	var note: String = completion_note.strip_edges()
	if note != "":
		subtitle = "%s\n%s" % [subtitle, note]
	_level_complete_subtitle.text = subtitle
	_level_complete_next_button.visible = has_next_level
	_level_complete_overlay.visible = true


func hide_level_complete_overlay() -> void:
	_level_complete_overlay.visible = false


func show_level_objective_overlay(level_name: String, objective_text: String) -> void:
	var title_name: String = level_name.strip_edges()
	if title_name == "":
		title_name = _loc("当前关卡", "Current Level")
	_level_objective_subtitle.text = _loc("%s 开局目标", "%s Objectives", [title_name])
	_level_objective_detail.text = objective_text.strip_edges()
	_apply_objective_layout(_level_objective_detail.text)
	_level_objective_overlay.visible = true
	_level_objective_confirm_button.grab_focus()


func hide_level_objective_overlay() -> void:
	_level_objective_overlay.visible = false


func confirm_level_objective_overlay() -> void:
	if not _level_objective_overlay.visible:
		return
	_on_level_objective_confirm_button_pressed()


func is_level_objective_overlay_visible() -> bool:
	return _level_objective_overlay.visible


func _on_main_menu_level_button_pressed(level_index: int) -> void:
	emit_signal("menu_level_selected", level_index)


func _on_next_level_button_pressed() -> void:
	emit_signal("level_complete_next_requested")


func _on_level_complete_menu_button_pressed() -> void:
	emit_signal("level_complete_menu_requested")


func _on_level_objective_confirm_button_pressed() -> void:
	hide_level_objective_overlay()
	emit_signal("level_objective_confirmed")


func _on_hint_history_button_pressed() -> void:
	emit_signal("hint_history_requested")


func _on_main_menu_language_button_pressed() -> void:
	LocalizationServiceScript.toggle_language()
	_use_english = LocalizationServiceScript.is_english()
	_apply_localized_static_copy()
	update_channel_mode(_current_fast_mode)
	_apply_main_menu_language()


func _apply_main_menu_language() -> void:
	var menu_font: Font = _main_menu_font()
	_main_menu_title.add_theme_font_override("font", menu_font)
	_main_menu_subtitle.add_theme_font_override("font", menu_font)
	_main_menu_bottom_hint.add_theme_font_override("font", menu_font)
	_main_menu_language_button.add_theme_font_override("font", menu_font)

	if _use_english:
		_main_menu_subtitle.text = _loc("选择关卡开始挑战", "Select A Level To Start")
		_main_menu_language_button.text = "中文/English"
		_main_menu_language_button.modulate = Color(0.90, 0.96, 1.00, 1.0)
	else:
		_main_menu_subtitle.text = _loc("选择关卡开始挑战", "Select A Level To Start")
		_main_menu_language_button.text = "中文/English"
		_main_menu_language_button.modulate = Color(1.00, 0.97, 0.86, 1.0)

	set_main_menu_resume_hint(_main_menu_can_resume)
	_rebuild_main_menu_level_buttons()


func _main_menu_font() -> Font:
	return MENU_FONT_EN if _use_english else MENU_FONT_ZH


func _main_menu_level_button_text(level_data: Dictionary, index: int) -> String:
	if _use_english:
		return "LEVEL %d" % [index + 1]

	var level_name: String = String(level_data.get("name", "")).strip_edges()
	if level_name == "":
		return "第%d关" % [index + 1]
	return level_name


func _fit_status_text(text: String) -> String:
	var trimmed: String = text.strip_edges()
	var max_len: int = 96 if _use_english else 84
	if trimmed.length() <= max_len:
		return trimmed
	return "%s..." % trimmed.substr(0, max_len)


func update_hint(text: String) -> void:
	var trimmed: String = text.strip_edges()
	if trimmed == "":
		_hint_label.visible = false
		_hint_label.text = ""
		return
	_hint_label.visible = true
	_hint_label.text = _fit_status_text(trimmed)


func _apply_localized_static_copy() -> void:
	_main_menu_title.text = _loc("信号方块", "SIGNAL BOX")
	_hp_text_label.text = "HP"
	_hint_history_button.text = _loc("提示回看", "Hint Replay")
	_send_hint_label.text = _loc("点击图标发送信号", "Click An Icon To Send A Signal")
	_abbr_hint_label.text = _loc(
		"Z：撤销信号    R：重开本关    Esc：主菜单    WASD：移动",
		"Z: Undo Signal    R: Restart Level    Esc: Main Menu    WASD: Move"
	)
	_mode_title_label.text = _loc("通道模式", "Channel Mode")
	_order_title_label.text = _loc("每回合行动顺序", "Turn Order")
	_order_value_label.text = _loc(
		"1) 你先移动 1 格\n2) 到时信号会自动执行\n3) 敌人随后移动，并进行攻击/推箱\n4) 你再发送下一轮信号",
		"1) Move 1 tile\n2) Due signals auto-resolve\n3) Enemies move, then attack/push\n4) Send signals for the next turn"
	)
	_combo_guide_title.text = _loc("第六关起：组合技说明", "From Level 6: Combo Guide")
	_combo_guide_legend.text = _loc("A=攻击(红)  B=击退(蓝)  P=推箱(黄)", "A=Attack(Red)  B=Bash(Blue)  P=Push(Yellow)")
	_combo_guide_body.text = _loc(
		"A+A：攻击周围 8 格\nB+B：把周围目标向外推 1 格\nA+B：先攻击，再击退\nA+P：把箱子挪到自身十字区域\nB+P：强力直线推箱，撞敌不停\nP+P：双段推箱，可穿墙继续推进",
		"A+A: Hit all 8 nearby tiles\nB+B: Push nearby targets outward by 1\nA+B: Attack first, then bash\nA+P: Move a box into your cross area\nB+P: Powerful straight push, keeps hitting enemies\nP+P: Two-step push, can continue through walls"
	)
	_level_objective_title.text = _loc("关卡目标", "Level Objective")
	_level_objective_confirm_button.text = _loc("我知道了，开始挑战", "Got It, Start")
	_apply_objective_layout(_level_objective_detail.text)
	_level_complete_title.text = _loc("通关！", "Level Clear!")
	_level_complete_next_button.text = _loc("下一关", "Next Level")
	_level_complete_menu_button.text = _loc("主菜单", "Main Menu")
	if _turn_label.text.strip_edges() == "" or _turn_label.text == "回合: T0" or _turn_label.text == "Turn: T0":
		_turn_label.text = _loc("回合: T0", "Turn: T0")
	if _phase_label.text.strip_edges() == "" or _phase_label.text == "阶段: -" or _phase_label.text == "Phase: -":
		_phase_label.text = _loc("阶段: -", "Phase: -")
	if _turns_label.text.strip_edges() == "" or _turns_label.text == "剩余: -" or _turns_label.text == "Turns Left: -":
		_turns_label.text = _loc("剩余: -", "Turns Left: -")
	if _status_label.text.strip_edges() == "" or _status_label.text == "状态: -" or _status_label.text == "Status: -":
		_status_label.text = _loc("状态: -", "Status: -")
	if _use_english:
		_mode_explain_label.add_theme_font_size_override("font_size", 12)
		_order_value_label.add_theme_font_size_override("font_size", 12)
		_combo_guide_body.add_theme_font_size_override("font_size", 12)
	else:
		_mode_explain_label.add_theme_font_size_override("font_size", 13)
		_order_value_label.add_theme_font_size_override("font_size", 13)
		_combo_guide_body.add_theme_font_size_override("font_size", 13)

	if _attack_button != null and _attack_button.has_method("refresh_localized_text"):
		_attack_button.call("refresh_localized_text")
	if _bash_button != null and _bash_button.has_method("refresh_localized_text"):
		_bash_button.call("refresh_localized_text")
	if _push_button != null and _push_button.has_method("refresh_localized_text"):
		_push_button.call("refresh_localized_text")


func _apply_objective_layout(objective_text: String) -> void:
	var detail_text: String = objective_text.strip_edges()
	var detail_len: int = detail_text.length()
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size

	var card_size: Vector2 = Vector2(760, 420)
	var title_font_size: int = 34
	var subtitle_font_size: int = 18
	var detail_font_size: int = 21

	if _use_english:
		card_size = Vector2(790, 440)
		title_font_size = 33
		subtitle_font_size = 17
		detail_font_size = 19
		if detail_len > 320:
			detail_font_size = 18
		if detail_len > 460:
			detail_font_size = 17
	else:
		if detail_len > 220:
			detail_font_size = 20
		if detail_len > 320:
			detail_font_size = 19

	var manual_lines: int = detail_text.count("\n") + 1
	var chars_per_line: int = 62 if _use_english else 34
	var wrapped_lines: int = int(ceil(float(maxi(0, detail_len - manual_lines)) / float(chars_per_line)))
	var estimated_lines: int = maxi(2, manual_lines + wrapped_lines)
	var detail_min_height: float = clampf(float(estimated_lines) * float(detail_font_size + 6), 96.0, 250.0)

	var content_height: float = 150.0 + detail_min_height
	card_size.y = maxf(card_size.y, content_height)

	# 保证目标弹窗不会超过当前可视区域，避免确认按钮被挡住。
	var max_card_width: float = maxf(560.0, viewport_size.x - 96.0)
	var max_card_height: float = maxf(380.0, viewport_size.y - 180.0)
	card_size.x = clampf(card_size.x, 560.0, max_card_width)
	card_size.y = clampf(card_size.y, 360.0, max_card_height)

	_level_objective_card.custom_minimum_size = card_size
	_level_objective_title.add_theme_font_size_override("font_size", title_font_size)
	_level_objective_subtitle.add_theme_font_size_override("font_size", subtitle_font_size)
	_level_objective_detail.add_theme_font_size_override("font_size", detail_font_size)
	_level_objective_detail.size_flags_vertical = 0
	_level_objective_detail.custom_minimum_size = Vector2(1, detail_min_height)
	_level_objective_confirm_button.custom_minimum_size = Vector2(300, 50)


func _loc(zh_text: String, en_text: String, args: Array = []) -> String:
	return LocalizationServiceScript.pick(zh_text, en_text, args)

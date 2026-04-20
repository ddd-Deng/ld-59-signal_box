class_name QueueTimelineView
extends Control

const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")

const TRACK_BG: Color = Color(1.00, 1.00, 1.00, 0.96)
const SLOT_BG: Color = Color(0.15, 0.16, 0.20)
const SLOT_BORDER: Color = Color(0.28, 0.30, 0.36)
const TRIGGER_BG: Color = Color(0.22, 0.26, 0.12)
const TRIGGER_BORDER: Color = Color(0.62, 0.78, 0.25)
const PREVIEW_BG: Color = Color(0.08, 0.34, 0.40, 0.48)
const PREVIEW_BORDER: Color = Color(0.42, 0.88, 0.92)
const CHANNEL_TEXT_COLOR: Color = Color(0.08, 0.09, 0.11, 0.98)
const ATTACK_COLOR: Color = Color(0.84, 0.33, 0.30)
const BASH_COLOR: Color = Color(0.32, 0.60, 0.86)
const PUSH_COLOR: Color = Color(0.93, 0.76, 0.22)
const DELAY_ZONE_SLOT_COLORS: Array[Color] = [
	Color(0.92, 0.92, 0.93, 1.0),
	Color(0.82, 0.82, 0.83, 1.0),
	Color(0.73, 0.73, 0.73, 1.0),
	Color(0.64, 0.64, 0.64, 1.0)
]

var _entries: Array[Dictionary] = []
var _lane_cells: int = 4
var _trigger_cell: int = 0
var _max_visible_icons: int = 8
var _preview_eta: int = -1


# 更新信号轨道状态。entries 中每条需包含: id, type, eta；可选 combo_group。
func update_timeline(
	entries: Array[Dictionary],
	lane_cells: int,
	trigger_cell: int = 0,
	preview_eta: int = -1
) -> void:
	_entries.clear()
	for item in entries:
		_entries.append(item.duplicate(true))

	_lane_cells = maxi(1, lane_cells)
	_trigger_cell = clampi(trigger_cell, 0, _lane_cells - 1)
	_preview_eta = preview_eta
	queue_redraw()


# 单独设置“当前下令落点”预览，供外层做兼容调用。
func set_preview_eta(preview_eta: int) -> void:
	_preview_eta = preview_eta
	queue_redraw()


func _draw() -> void:
	var root: Rect2 = Rect2(Vector2.ZERO, size)
	if root.size.x < 40.0 or root.size.y < 40.0:
		return

	draw_rect(root, TRACK_BG, true)

	var margin_x: float = 14.0
	var margin_y: float = 12.0
	var header_h: float = 22.0
	var footer_h: float = 24.0
	var lane_rect: Rect2 = Rect2(
		Vector2(margin_x, margin_y + header_h),
		Vector2(maxf(1.0, root.size.x - margin_x * 2.0), maxf(1.0, root.size.y - margin_y * 2.0 - header_h - footer_h))
	)

	var slot_gap: float = 8.0
	var slot_width: float = (lane_rect.size.x - slot_gap * float(_lane_cells - 1)) / float(_lane_cells)
	if slot_width < 10.0:
		return

	var grouped: Dictionary = _group_entries_by_slot()
	var preview_slot: int = -1
	if _preview_eta >= 0:
		preview_slot = clampi(_trigger_cell + _preview_eta, 0, _lane_cells - 1)

	for i in range(_lane_cells):
		var slot_rect: Rect2 = Rect2(
			Vector2(lane_rect.position.x + float(i) * (slot_width + slot_gap), lane_rect.position.y),
			Vector2(slot_width, lane_rect.size.y)
		)
		var is_trigger: bool = i == _trigger_cell
		var slot_bg: Color = _slot_background_color(i, is_trigger)
		draw_rect(slot_rect, slot_bg, true)
		draw_rect(slot_rect, TRIGGER_BORDER if is_trigger else SLOT_BORDER, false, 2.0)
		_draw_slot_eta_badge(slot_rect, _slot_turns_left(i), is_trigger)

		if i == preview_slot:
			var preview_rect: Rect2 = slot_rect.grow(-3.0)
			draw_rect(preview_rect, PREVIEW_BG, true)
			draw_rect(preview_rect, PREVIEW_BORDER, false, 3.0)

		if not grouped.has(i):
			continue
		var bucket: Array = grouped[i]
		_draw_bucket_icons(slot_rect, bucket)

	var lane_desc_font_size: int = 12 if LocalizationServiceScript.is_english() else 14
	_draw_label(
		LocalizationServiceScript.pick(
			"信号轨道：每次你移动后，信号向左推进 1 格；顶部数字表示还需几回合执行。",
			"Each move shifts signals left by 1. Top numbers show turns to trigger."
		),
		Vector2(margin_x, margin_y + 16.0),
		CHANNEL_TEXT_COLOR,
		lane_desc_font_size
	)
	_draw_action_color_legend(root, margin_y + 4.0)
	var lane_tag_font_size: int = 12 if LocalizationServiceScript.is_english() else 13
	_draw_label(
		LocalizationServiceScript.pick("触发区", "Trigger Zone"),
		Vector2(lane_rect.position.x + float(_trigger_cell) * (slot_width + slot_gap) + 6.0, lane_rect.position.y + lane_rect.size.y + 18.0),
		CHANNEL_TEXT_COLOR,
		lane_tag_font_size
	)
	if preview_slot >= 0:
		var preview_tag_font_size: int = 11 if LocalizationServiceScript.is_english() else 12
		_draw_label(
			LocalizationServiceScript.pick("当前下令落点", "Current Landing"),
			Vector2(lane_rect.position.x + float(preview_slot) * (slot_width + slot_gap) + 6.0, lane_rect.position.y + lane_rect.size.y + 34.0),
			CHANNEL_TEXT_COLOR,
			preview_tag_font_size
		)


func _draw_action_color_legend(root: Rect2, top_y: float) -> void:
	var swatch_size: Vector2 = Vector2(13.0, 13.0)
	var item_gap: float = 96.0
	var start_x: float = maxf(14.0, root.size.x - item_gap * 3.0 - 24.0)
	var labels: Array[String] = [
		LocalizationServiceScript.pick("攻击", "Attack"),
		LocalizationServiceScript.pick("击退", "Bash"),
		LocalizationServiceScript.pick("推箱", "Push")
	]
	var colors: Array[Color] = [ATTACK_COLOR, BASH_COLOR, PUSH_COLOR]

	for i in range(labels.size()):
		var pos: Vector2 = Vector2(start_x + float(i) * item_gap, top_y)
		var rect: Rect2 = Rect2(pos, swatch_size)
		draw_rect(rect, colors[i], true)
		draw_rect(rect, Color(0.12, 0.14, 0.18), false, 1.0)
		_draw_label(labels[i], pos + Vector2(18.0, 11.0), CHANNEL_TEXT_COLOR, 12)


# 将队列按 ETA 分桶到轨道格子，保持 id 顺序。
func _group_entries_by_slot() -> Dictionary:
	var grouped: Dictionary = {}
	var ordered: Array[Dictionary] = []
	for item in _entries:
		ordered.append(item)

	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("id", 0)) < int(b.get("id", 0))
	)

	for item in ordered:
		var eta: int = int(maxi(0, int(item.get("eta", 0))))
		var slot: int = clampi(_trigger_cell + eta, 0, _lane_cells - 1)
		if not grouped.has(slot):
			grouped[slot] = []
		var bucket: Array = grouped[slot]
		bucket.append(item)
		grouped[slot] = bucket

	return grouped


# 在单个轨道格内绘制多个图标，超过可见上限时显示溢出计数。
func _draw_bucket_icons(slot_rect: Rect2, bucket: Array) -> void:
	if bucket.is_empty():
		return

	var eta_badge_h: float = 20.0
	var icon_area: Rect2 = Rect2(
		slot_rect.position + Vector2(6.0, 6.0 + eta_badge_h),
		Vector2(maxf(1.0, slot_rect.size.x - 12.0), maxf(1.0, slot_rect.size.y - 12.0 - eta_badge_h))
	)
	if icon_area.size.y < 12.0:
		icon_area = slot_rect.grow(-6.0)
	var show_count: int = int(mini(_max_visible_icons, bucket.size()))
	if show_count <= 0:
		return

	var columns: int = 1
	if show_count <= 4:
		columns = 2
	else:
		columns = 3
	var rows: int = int(ceil(float(show_count) / float(columns)))
	var gap: float = 3.0
	var icon_w: float = (icon_area.size.x - gap * float(columns - 1)) / float(columns)
	var icon_h: float = (icon_area.size.y - gap * float(rows - 1)) / float(rows)
	var icon_rects: Array = []
	var combo_groups: Array[int] = []

	for i in range(show_count):
		var row: int = int(floor(float(i) / float(columns)))
		var col: int = i % columns
		var icon_rect: Rect2 = Rect2(
			Vector2(
				icon_area.position.x + float(col) * (icon_w + gap),
				icon_area.position.y + float(row) * (icon_h + gap)
			),
			Vector2(icon_w, icon_h)
		)
		icon_rects.append(icon_rect)
		combo_groups.append(int(bucket[i].get("combo_group", -1)))
		_draw_command_icon(icon_rect, bucket[i], i + 1)

	_draw_combo_links(icon_rects, combo_groups)

	var overflow: int = bucket.size() - show_count
	if overflow > 0:
		_draw_overflow_badge(slot_rect, overflow)


func _draw_combo_links(icon_rects: Array, combo_groups: Array[int]) -> void:
	if icon_rects.size() < 2 or combo_groups.is_empty():
		return

	var first_index_by_group: Dictionary = {}
	for i in range(combo_groups.size()):
		var group_id: int = combo_groups[i]
		if group_id < 0:
			continue
		if not first_index_by_group.has(group_id):
			first_index_by_group[group_id] = i
			continue

		var first_idx: int = int(first_index_by_group[group_id])
		if first_idx < 0 or first_idx >= icon_rects.size() or i >= icon_rects.size():
			continue

		var a_rect: Rect2 = icon_rects[first_idx]
		var b_rect: Rect2 = icon_rects[i]
		var a_center: Vector2 = a_rect.position + a_rect.size * 0.5
		var b_center: Vector2 = b_rect.position + b_rect.size * 0.5
		var link_color: Color = Color(0.96, 0.97, 1.0, 0.88)
		draw_line(a_center, b_center, link_color, 2.0)
		draw_circle((a_center + b_center) * 0.5, 2.2, Color(0.98, 0.90, 0.55, 0.95))


# 绘制单个指令图标，当前支持 push/delete 两类。
func _draw_command_icon(icon_rect: Rect2, item: Dictionary, order_idx: int) -> void:
	var action_type: String = String(item.get("type", ""))

	match action_type:
		"attack_a":
			_draw_attack_icon(icon_rect)
		"bash_b":
			_draw_bash_icon(icon_rect)
		"push":
			_draw_push_icon(icon_rect)
		"delete_oldest":
			_draw_delete_icon(icon_rect)
		_:
			_draw_unknown_icon(icon_rect)

	_draw_order_badge(icon_rect, order_idx)


func _draw_attack_icon(icon_rect: Rect2) -> void:
	draw_rect(icon_rect, ATTACK_COLOR, true)
	draw_rect(icon_rect, Color(0.35, 0.10, 0.09), false, 2.0)

	var c: Vector2 = icon_rect.position + icon_rect.size * 0.5
	var r: float = minf(icon_rect.size.x, icon_rect.size.y) * 0.30
	draw_line(c + Vector2(-r, -r), c + Vector2(r, r), Color(1.0, 0.88, 0.86), 3.2)
	draw_line(c + Vector2(r, -r), c + Vector2(-r, r), Color(1.0, 0.88, 0.86), 3.2)


func _draw_bash_icon(icon_rect: Rect2) -> void:
	draw_rect(icon_rect, BASH_COLOR, true)
	draw_rect(icon_rect, Color(0.08, 0.24, 0.38), false, 2.0)

	var c: Vector2 = icon_rect.position + icon_rect.size * 0.5
	var axis_len: float = minf(icon_rect.size.x, icon_rect.size.y) * 0.28
	var stroke_w: float = clampf(axis_len * 0.22, 1.6, 3.2)
	var head_len: float = maxf(2.2, axis_len * 0.84)
	var head_half: float = maxf(1.8, axis_len * 0.54)
	var color: Color = Color(0.90, 0.97, 1.0)
	var tip: Vector2 = c + Vector2(axis_len, 0.0)
	draw_line(c + Vector2(-axis_len, 0.0), tip, color, stroke_w)
	draw_line(c + Vector2(0.0, -axis_len), c + Vector2(0.0, axis_len), color, stroke_w)
	draw_line(tip, tip + Vector2(-head_len, -head_half), color, maxf(1.3, stroke_w * 0.88))
	draw_line(tip, tip + Vector2(-head_len, head_half), color, maxf(1.3, stroke_w * 0.88))


func _draw_push_icon(icon_rect: Rect2) -> void:
	draw_rect(icon_rect, PUSH_COLOR, true)
	draw_rect(icon_rect, Color(0.30, 0.22, 0.07), false, 2.0)

	var crate: Rect2 = Rect2(
		icon_rect.position + Vector2(icon_rect.size.x * 0.14, icon_rect.size.y * 0.25),
		Vector2(icon_rect.size.x * 0.36, icon_rect.size.y * 0.50)
	)
	draw_rect(crate, Color(0.78, 0.58, 0.16), true)
	draw_rect(crate, Color(0.38, 0.26, 0.08), false, 2.0)

	var y: float = icon_rect.position.y + icon_rect.size.y * 0.50
	var x1: float = icon_rect.position.x + icon_rect.size.x * 0.56
	var x2: float = icon_rect.position.x + icon_rect.size.x * 0.86
	var arrow_color: Color = Color(0.20, 0.15, 0.05)
	draw_line(Vector2(x1, y), Vector2(x2, y), arrow_color, 3.0)
	draw_line(Vector2(x2, y), Vector2(x2 - 10.0, y - 7.0), arrow_color, 3.0)
	draw_line(Vector2(x2, y), Vector2(x2 - 10.0, y + 7.0), arrow_color, 3.0)


func _draw_delete_icon(icon_rect: Rect2) -> void:
	draw_rect(icon_rect, Color(0.78, 0.26, 0.24), true)
	draw_rect(icon_rect, Color(0.32, 0.10, 0.10), false, 2.0)
	var pad: float = 10.0
	var p1: Vector2 = icon_rect.position + Vector2(pad, pad)
	var p2: Vector2 = icon_rect.position + icon_rect.size - Vector2(pad, pad)
	var p3: Vector2 = Vector2(icon_rect.position.x + icon_rect.size.x - pad, icon_rect.position.y + pad)
	var p4: Vector2 = Vector2(icon_rect.position.x + pad, icon_rect.position.y + icon_rect.size.y - pad)
	var c: Color = Color(1.0, 0.92, 0.92)
	draw_line(p1, p2, c, 3.5)
	draw_line(p3, p4, c, 3.5)


func _draw_unknown_icon(icon_rect: Rect2) -> void:
	draw_rect(icon_rect, Color(0.35, 0.38, 0.44), true)
	draw_rect(icon_rect, Color(0.18, 0.20, 0.24), false, 2.0)
	_draw_label("?", icon_rect.position + Vector2(icon_rect.size.x * 0.36, icon_rect.size.y * 0.66), Color(0.95, 0.97, 1.0), 26)


func _draw_order_badge(icon_rect: Rect2, order_idx: int) -> void:
	var radius: float = 11.0
	var center: Vector2 = icon_rect.position + Vector2(icon_rect.size.x - radius - 4.0, radius + 4.0)
	draw_circle(center, radius, Color(0.08, 0.08, 0.10, 0.9))
	_draw_label(str(order_idx), center + Vector2(-4.0, 5.0), Color(0.96, 0.96, 0.96), 14)


func _slot_background_color(slot_index: int, is_trigger: bool) -> Color:
	if _lane_cells <= 1:
		return SLOT_BG
	var turns_left: int = _slot_turns_left(slot_index)
	var color_index: int = clampi(turns_left - 1, 0, DELAY_ZONE_SLOT_COLORS.size() - 1)
	var zone_color: Color = DELAY_ZONE_SLOT_COLORS[color_index]
	if is_trigger:
		# 触发格保持同色系，仅轻微加深，主要靠边框突出。
		return zone_color.darkened(0.08)
	return zone_color


func _slot_turns_left(slot_index: int) -> int:
	return maxi(1, slot_index - _trigger_cell + 1)


func _draw_slot_eta_badge(slot_rect: Rect2, turns_left: int, is_trigger: bool) -> void:
	var badge_w: float = clampf(slot_rect.size.x * 0.44, 20.0, 38.0)
	var badge_h: float = 16.0
	var badge_rect: Rect2 = Rect2(
		Vector2(slot_rect.position.x + (slot_rect.size.x - badge_w) * 0.5, slot_rect.position.y + 4.0),
		Vector2(badge_w, badge_h)
	)
	var fill: Color = Color(0.17, 0.20, 0.27, 0.92)
	var border: Color = Color(0.52, 0.60, 0.74, 0.95)
	if is_trigger:
		fill = Color(0.88, 0.94, 0.78, 0.98)
		border = Color(0.40, 0.53, 0.22, 0.98)
	else:
		fill = Color(0.96, 0.97, 0.99, 0.95)
		border = Color(0.42, 0.46, 0.53, 0.95)
	draw_rect(badge_rect, fill, true)
	draw_rect(badge_rect, border, false, 1.4)
	_draw_label(str(turns_left), badge_rect.position + Vector2(badge_rect.size.x * 0.36, badge_rect.size.y * 0.74), CHANNEL_TEXT_COLOR, 12)


func _draw_overflow_badge(slot_rect: Rect2, overflow: int) -> void:
	var r: float = 12.0
	var center: Vector2 = slot_rect.position + Vector2(slot_rect.size.x - r - 2.0, slot_rect.size.y - r - 2.0)
	draw_circle(center, r, Color(0.86, 0.22, 0.24))
	_draw_label("+%d" % overflow, center + Vector2(-9.0, 5.0), Color(1.0, 1.0, 1.0), 12)


func _draw_label(text: String, pos: Vector2, color: Color, font_size: int) -> void:
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)

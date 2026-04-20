class_name BashIconButton
extends Button

const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")

const ICON_PADDING := 4.0


func _ready() -> void:
	text = ""
	flat = true
	refresh_localized_text()
	queue_redraw()


func refresh_localized_text() -> void:
	tooltip_text = LocalizationServiceScript.pick("击退", "Bash")


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var icon_rect: Rect2 = Rect2(
		Vector2(ICON_PADDING, ICON_PADDING),
		size - Vector2(ICON_PADDING * 2.0, ICON_PADDING * 2.0)
	)
	if icon_rect.size.x < 18.0 or icon_rect.size.y < 18.0:
		return

	var fill_alpha: float = 0.68 if disabled else 1.0
	var border_color: Color = Color(0.35, 0.47, 0.56, 0.92) if disabled else Color(0.56, 0.84, 1.00, 1.0)
	_draw_bash_icon(icon_rect, fill_alpha, border_color)


# 绘制击退B图标：十字冲击与外推箭头。
func _draw_bash_icon(icon_rect: Rect2, alpha: float, border_color: Color) -> void:
	draw_rect(icon_rect, Color(0.42, 0.70, 0.97, alpha), true)
	draw_rect(icon_rect, border_color, false, 2.8)

	var c: Vector2 = icon_rect.position + icon_rect.size * 0.5
	var axis_len: float = minf(icon_rect.size.x, icon_rect.size.y) * 0.28
	var stroke_w: float = clampf(axis_len * 0.22, 2.2, 3.8)
	var head_len: float = maxf(3.0, axis_len * 0.84)
	var head_half: float = maxf(2.4, axis_len * 0.54)
	var stroke: Color = Color(0.90, 0.97, 1.0, alpha)
	var tip: Vector2 = c + Vector2(axis_len, 0.0)
	draw_line(c + Vector2(-axis_len, 0.0), tip, stroke, stroke_w)
	draw_line(c + Vector2(0.0, -axis_len), c + Vector2(0.0, axis_len), stroke, stroke_w)
	draw_line(tip, tip + Vector2(-head_len, -head_half), stroke, maxf(1.6, stroke_w * 0.88))
	draw_line(tip, tip + Vector2(-head_len, head_half), stroke, maxf(1.6, stroke_w * 0.88))

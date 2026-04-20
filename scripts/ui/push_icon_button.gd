class_name PushIconButton
extends Button

const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")

const ICON_PADDING := 4.0

var _guide_highlight: bool = false


func _ready() -> void:
	text = ""
	flat = true
	refresh_localized_text()
	queue_redraw()


func refresh_localized_text() -> void:
	tooltip_text = LocalizationServiceScript.pick("推箱", "Push")


func set_guide_highlight(active: bool) -> void:
	if _guide_highlight == active:
		return
	_guide_highlight = active
	queue_redraw()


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
	var border_color: Color = Color(0.60, 0.53, 0.34, 0.94) if disabled else Color(1.00, 0.93, 0.47, 1.0)
	_draw_push_icon(icon_rect, fill_alpha, border_color)
	if _guide_highlight:
		_draw_guide_highlight(icon_rect)


# 绘制推箱图标：箱体 + 推动箭头。
func _draw_push_icon(icon_rect: Rect2, alpha: float, border_color: Color) -> void:
	draw_rect(icon_rect, Color(1.00, 0.86, 0.30, alpha), true)
	draw_rect(icon_rect, border_color, false, 2.8)

	var crate: Rect2 = Rect2(
		icon_rect.position + Vector2(icon_rect.size.x * 0.14, icon_rect.size.y * 0.25),
		Vector2(icon_rect.size.x * 0.36, icon_rect.size.y * 0.50)
	)
	draw_rect(crate, Color(0.86, 0.66, 0.22, alpha), true)
	draw_rect(crate, Color(0.49, 0.34, 0.11, alpha), false, 2.0)

	var y: float = icon_rect.position.y + icon_rect.size.y * 0.50
	var x1: float = icon_rect.position.x + icon_rect.size.x * 0.56
	var x2: float = icon_rect.position.x + icon_rect.size.x * 0.86
	var arrow_color: Color = Color(0.30, 0.22, 0.07, alpha)
	draw_line(Vector2(x1, y), Vector2(x2, y), arrow_color, 3.0)
	draw_line(Vector2(x2, y), Vector2(x2 - 10.0, y - 7.0), arrow_color, 3.0)
	draw_line(Vector2(x2, y), Vector2(x2 - 10.0, y + 7.0), arrow_color, 3.0)


func _draw_guide_highlight(icon_rect: Rect2) -> void:
	var glow_rect: Rect2 = icon_rect.grow(6.0)
	draw_rect(glow_rect, Color(1.0, 0.94, 0.34, 0.30), true)
	draw_rect(glow_rect, Color(1.0, 0.97, 0.55, 0.92), false, 3.0)
	draw_rect(glow_rect.grow(3.0), Color(1.0, 0.95, 0.46, 0.46), false, 2.0)

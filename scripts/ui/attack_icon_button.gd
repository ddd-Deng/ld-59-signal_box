class_name AttackIconButton
extends Button

const LocalizationServiceScript = preload("res://scripts/core/localization_service.gd")

const ICON_PADDING := 4.0


func _ready() -> void:
	text = ""
	flat = true
	refresh_localized_text()
	queue_redraw()


func refresh_localized_text() -> void:
	tooltip_text = LocalizationServiceScript.pick("攻击", "Attack")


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
	var border_color: Color = Color(0.56, 0.34, 0.33, 0.90) if disabled else Color(0.98, 0.56, 0.52, 1.0)
	_draw_attack_icon(icon_rect, fill_alpha, border_color)


# 绘制攻击A图标：交叉斩击。
func _draw_attack_icon(icon_rect: Rect2, alpha: float, border_color: Color) -> void:
	draw_rect(icon_rect, Color(0.94, 0.41, 0.38, alpha), true)
	draw_rect(icon_rect, border_color, false, 2.8)

	var c: Vector2 = icon_rect.position + icon_rect.size * 0.5
	var r: float = minf(icon_rect.size.x, icon_rect.size.y) * 0.30
	var slash_color: Color = Color(1.0, 0.95, 0.93, alpha)
	draw_line(c + Vector2(-r, -r), c + Vector2(r, r), slash_color, 3.2)
	draw_line(c + Vector2(r, -r), c + Vector2(-r, r), slash_color, 3.2)

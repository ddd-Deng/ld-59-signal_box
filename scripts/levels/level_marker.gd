@tool
class_name LevelMarker
extends Node2D


@export_enum("player", "enemy", "box", "goal", "origin", "wall", "playable_cell") var marker_kind: String = "playable_cell"
@export_enum("melee", "pusher") var enemy_type: String = "melee"
@export var enemy_hp: int = 0
@export var grid_size: int = 64
@export var snap_to_grid_in_editor: bool = true
@export var render_centered_in_cell: bool = true


func _ready() -> void:
	set_notify_transform(true)
	queue_redraw()


func _notification(what: int) -> void:
	if what != NOTIFICATION_TRANSFORM_CHANGED:
		return
	if not Engine.is_editor_hint():
		return
	if not snap_to_grid_in_editor:
		queue_redraw()
		return
	if grid_size <= 0:
		queue_redraw()
		return

	var snapped_pos: Vector2 = position.snapped(Vector2(grid_size, grid_size))
	if snapped_pos != position:
		position = snapped_pos
		return
	queue_redraw()


func to_cell(grid_origin: Vector2 = Vector2.ZERO, cell_size: float = 64.0) -> Vector2i:
	var safe_size: float = maxf(1.0, cell_size)
	var local_pos: Vector2 = position - grid_origin
	return Vector2i(
		roundi(local_pos.x / safe_size),
		roundi(local_pos.y / safe_size)
	)


func _draw() -> void:
	var style: Dictionary = _style_for_kind()
	var fill: Color = Color(style.get("fill", Color(0.6, 0.6, 0.6, 0.85)))
	var border: Color = Color(style.get("border", Color(0.2, 0.2, 0.2, 1.0)))
	var label: String = String(style.get("label", "?"))
	var radius: float = float(style.get("radius", 18.0))
	var draw_circle_shape: bool = bool(style.get("circle", false))
	var draw_center: Vector2 = _draw_center_offset()

	if marker_kind == "enemy":
		label = "E-%s" % enemy_type.to_upper().substr(0, 1)

	if draw_circle_shape:
		draw_circle(draw_center, radius, fill)
		draw_arc(draw_center, radius, 0.0, TAU, 28, border, 2.0)
	else:
		var rect: Rect2 = Rect2(draw_center + Vector2(-radius, -radius), Vector2(radius * 2.0, radius * 2.0))
		draw_rect(rect, fill, true)
		draw_rect(rect, border, false, 2.0)

	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	if label.strip_edges() == "":
		return

	var font_size: int = int(clampf(radius * 0.95, 11.0, 18.0))
	var text_size: Vector2 = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size)
	var text_pos: Vector2 = draw_center + Vector2(-text_size.x * 0.5, text_size.y * 0.35)
	draw_string(
		font,
		text_pos,
		label,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1.0,
		font_size,
		Color(1.0, 1.0, 1.0, 0.95)
	)


func _draw_center_offset() -> Vector2:
	if not render_centered_in_cell:
		return Vector2.ZERO
	var safe_grid_size: float = maxf(1.0, float(grid_size))
	return Vector2(safe_grid_size * 0.5, safe_grid_size * 0.5)


func _style_for_kind() -> Dictionary:
	match marker_kind:
		"player":
			return {
				"fill": Color(0.82, 0.87, 1.0, 0.92),
				"border": Color(0.20, 0.28, 0.45, 1.0),
				"label": "P",
				"radius": 20.0,
				"circle": true,
			}
		"enemy":
			return {
				"fill": Color(0.92, 0.32, 0.34, 0.92),
				"border": Color(0.44, 0.08, 0.11, 1.0),
				"label": "E",
				"radius": 20.0,
				"circle": true,
			}
		"box":
			return {
				"fill": Color(0.83, 0.67, 0.25, 0.95),
				"border": Color(0.50, 0.38, 0.10, 1.0),
				"label": "B",
				"radius": 18.0,
				"circle": false,
			}
		"goal":
			return {
				"fill": Color(0.31, 0.68, 0.35, 0.88),
				"border": Color(0.10, 0.35, 0.14, 1.0),
				"label": "G",
				"radius": 18.0,
				"circle": false,
			}
		"origin":
			return {
				"fill": Color(0.28, 0.44, 0.93, 0.90),
				"border": Color(0.12, 0.21, 0.52, 1.0),
				"label": "O",
				"radius": 18.0,
				"circle": false,
			}
		"wall":
			return {
				"fill": Color(0.48, 0.49, 0.54, 0.95),
				"border": Color(0.24, 0.24, 0.27, 1.0),
				"label": "W",
				"radius": 18.0,
				"circle": false,
			}
		"playable_cell":
			return {
				"fill": Color(0.22, 0.30, 0.40, 0.55),
				"border": Color(0.45, 0.63, 0.82, 0.85),
				"label": "",
				"radius": 31.0,
				"circle": false,
			}
		_:
			return {}

class_name QueuePanelLayer
extends CanvasLayer

@onready var _timeline: QueueTimelineView = $QueueContainer/QueueVBox/Timeline
@onready var _queue_details: RichTextLabel = $QueueContainer/QueueVBox/QueueDetails

var _details_visible: bool = false


func _ready() -> void:
	set_details_visible(false)


func update_queue(text: String) -> void:
	_queue_details.text = text


func update_timeline(
	entries: Array[Dictionary],
	lane_cells: int,
	trigger_cell: int = 0,
	preview_eta: int = -1
) -> void:
	_timeline.update_timeline(entries, lane_cells, trigger_cell)
	_timeline.set_preview_eta(preview_eta)


func set_details_visible(details_on: bool) -> void:
	_details_visible = details_on
	if _timeline != null:
		# 明细隐藏时让轨道填满容器，避免底部露出背景色。
		_timeline.size_flags_vertical = 1 if _details_visible else 3
	if _queue_details == null:
		return
	_queue_details.visible = _details_visible
	_queue_details.custom_minimum_size = Vector2(1, 84 if _details_visible else 0)
	_queue_details.size_flags_vertical = 3 if _details_visible else 0

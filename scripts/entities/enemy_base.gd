class_name EnemyBase
extends Node2D

@export var enemy_type: String = "base"
@export var max_hp: int = 1
@export var base_damage: int = 1
@export var streak_bonus_step: int = 1
@export var show_debug_label: bool = true
@export var visual_tile_coverage: float = 0.60
@export var visual_base_diameter: float = 24.0
@export var min_visual_diameter: float = 14.0

@onready var _visual_root: Node2D = $Visual
@onready var _debug_label: Label = $DebugLabel

var _runtime_state: Dictionary = {}
var _last_applied_tile_size: float = -1.0


func _ready() -> void:
	# 基础敌人节点统一加入 enemies 组，方便编辑器与运行时筛选。
	add_to_group("enemies")
	apply_visual_scale_by_tile(64.0)
	_refresh_debug_label()


# 用运行时状态初始化节点调试信息。
func setup_from_runtime_state(state: Dictionary) -> void:
	_runtime_state = state.duplicate(true)
	_refresh_debug_label()


# 运行时刷新节点状态，供调试标签显示。
func update_runtime_state(state: Dictionary) -> void:
	_runtime_state = state.duplicate(true)
	_refresh_debug_label()


func get_runtime_state() -> Dictionary:
	return _runtime_state.duplicate(true)


func apply_visual_scale_by_tile(tile_size: float) -> void:
	if _visual_root == null:
		return
	if is_equal_approx(tile_size, _last_applied_tile_size):
		return

	_last_applied_tile_size = tile_size
	var safe_base: float = maxf(1.0, visual_base_diameter)
	var target_coverage: float = clampf(visual_tile_coverage, 0.10, 1.20)
	var target_diameter: float = maxf(min_visual_diameter, tile_size * target_coverage)
	var uniform_scale: float = target_diameter / safe_base
	_visual_root.scale = Vector2.ONE * uniform_scale


# 默认移动规划：基础类不做决策，保持原地。
func plan_move_cell(
	source_cell: Vector2i,
	_player_pos: Vector2i,
	_move_candidates: Array[Vector2i],
	_rng: RandomNumberGenerator,
	_runtime_context: Dictionary = {}
) -> Dictionary:
	return {
		"mode": "hold",
		"target": source_cell,
	}


func _refresh_debug_label() -> void:
	if _debug_label == null:
		return
	_debug_label.visible = show_debug_label
	if not show_debug_label:
		_debug_label.text = ""
		return
	var hp_value: int = int(_runtime_state.get("hp", max_hp))
	_debug_label.text = "HP:%d" % hp_value

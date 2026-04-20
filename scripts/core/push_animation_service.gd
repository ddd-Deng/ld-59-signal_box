class_name PushAnimationService
extends RefCounted


# 构建空闲推箱动画状态。
func make_idle_state() -> Dictionary:
	return {
		"active": false,
		"elapsed": 0.0,
		"box_index": -1,
		"from_cell": Vector2i.ZERO,
		"to_cell": Vector2i.ZERO,
	}


# 启动一次推箱动画状态。
func start_push_animation(box_index: int, from_cell: Vector2i, to_cell: Vector2i) -> Dictionary:
	return {
		"active": true,
		"elapsed": 0.0,
		"box_index": box_index,
		"from_cell": from_cell,
		"to_cell": to_cell,
	}


# 推进动画状态：到时后提交箱体坐标并回到空闲状态。
func update_push_animation(
	push_anim: Dictionary,
	boxes: Array[Vector2i],
	delta: float,
	pre_delay: float,
	move_duration: float
) -> Dictionary:
	var next_state: Dictionary = push_anim.duplicate(true)
	if not bool(next_state.get("active", false)):
		return next_state

	var elapsed: float = float(next_state.get("elapsed", 0.0)) + delta
	next_state["elapsed"] = elapsed
	if elapsed < pre_delay + move_duration:
		return next_state

	var box_index: int = int(next_state.get("box_index", -1))
	var to_cell: Vector2i = Vector2i(next_state.get("to_cell", Vector2i.ZERO))
	if box_index >= 0 and box_index < boxes.size():
		boxes[box_index] = to_cell

	return make_idle_state()


# 计算当前推箱动画插值进度。
func push_anim_progress(push_anim: Dictionary, pre_delay: float, move_duration: float) -> float:
	if not bool(push_anim.get("active", false)):
		return 1.0

	var elapsed: float = float(push_anim.get("elapsed", 0.0))
	if elapsed <= pre_delay:
		return 0.0

	var move_elapsed: float = elapsed - pre_delay
	var safe_duration: float = maxf(0.001, move_duration)
	return clampf(move_elapsed / safe_duration, 0.0, 1.0)

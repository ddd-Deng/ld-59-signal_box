class_name InputMappingService
extends RefCounted


# 输入映射服务：维护方向键与向量的统一映射。
static func keycode_to_dir(keycode: int) -> Vector2i:
	match keycode:
		KEY_W:
			return Vector2i.UP
		KEY_S:
			return Vector2i.DOWN
		KEY_A:
			return Vector2i.LEFT
		KEY_D:
			return Vector2i.RIGHT
		_:
			return Vector2i.ZERO

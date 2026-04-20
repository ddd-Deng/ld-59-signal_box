class_name LevelRepository
extends RefCounted

const LevelDataScript = preload("res://scripts/core/level_data.gd")
const LevelSceneAdapterScript = preload("res://scripts/levels/level_scene_adapter.gd")
const LEVEL_SCENE_ROOT := "res://scenes/levels"


static func build_levels() -> Array[Dictionary]:
	var scene_levels: Array[Dictionary] = _load_scene_levels()
	if not scene_levels.is_empty():
		return scene_levels
	return LevelDataScript.build_levels()


static func _load_scene_levels() -> Array[Dictionary]:
	var scene_paths: Array[String] = _collect_level_scene_paths(LEVEL_SCENE_ROOT)
	scene_paths.sort()

	var levels: Array[Dictionary] = []
	for scene_path in scene_paths:
		var level: Dictionary = LevelSceneAdapterScript.build_level_dictionary_from_scene_path(scene_path)
		if level.is_empty():
			continue
		levels.append(level)

	if levels.is_empty() and not scene_paths.is_empty():
		push_warning(
			"LevelRepository: Found %d scene level entries under %s, but none could be loaded. Falling back to legacy level_data.gd." % [
				scene_paths.size(),
				LEVEL_SCENE_ROOT,
			]
		)

	levels.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var order_a: int = int(a.get("level_order", 0))
		var order_b: int = int(b.get("level_order", 0))
		if order_a == order_b:
			return String(a.get("source_scene_path", "")) < String(b.get("source_scene_path", ""))
		return order_a < order_b
	)
	return levels


static func _collect_level_scene_paths(root_path: String) -> Array[String]:
	var result: Array[String] = []
	var root_dir: DirAccess = DirAccess.open(root_path)
	if root_dir == null:
		return result

	_collect_paths_recursive(root_path, result)
	return result


static func _collect_paths_recursive(current_path: String, out_paths: Array[String]) -> void:
	var dir: DirAccess = DirAccess.open(current_path)
	if dir == null:
		return

	dir.list_dir_begin()
	while true:
		var name: String = dir.get_next()
		if name == "":
			break
		if name.begins_with("."):
			continue

		var full_path: String = "%s/%s" % [current_path, name]
		if dir.current_is_dir():
			_collect_paths_recursive(full_path, out_paths)
			continue

		# Export builds often expose scene entries as .tscn.remap.
		# Normalize remap entries back to .tscn so load() works in both editor and export.
		if full_path.ends_with(".tscn"):
			_append_unique_path(out_paths, full_path)
		elif full_path.ends_with(".tscn.remap"):
			_append_unique_path(out_paths, full_path.trim_suffix(".remap"))
	dir.list_dir_end()


static func _append_unique_path(paths: Array[String], path: String) -> void:
	if paths.has(path):
		return
	paths.append(path)

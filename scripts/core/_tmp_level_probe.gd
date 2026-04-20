extends SceneTree


func _initialize() -> void:
	var output_path: String = "user://level_probe.txt"
	var lines: PackedStringArray = PackedStringArray()
	lines.append("TMP_PROBE_STARTED")

	var repo_script: GDScript = load("res://scripts/levels/level_repository.gd")
	if repo_script == null:
		lines.append("ERROR: failed to load level_repository.gd")
		_write_lines(output_path, lines)
		quit()
		return

	var levels: Array = repo_script.build_levels()
	lines.append("LEVEL_COUNT=%d" % levels.size())
	for level in levels:
		lines.append("- %s | %s" % [
			String(level.get("name", "<noname>")),
			String(level.get("source_scene_path", "legacy_level_data")),
		])

	_write_lines(output_path, lines)
	quit()


func _write_lines(path: String, lines: PackedStringArray) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	for line in lines:
		file.store_line(line)
	file.close()

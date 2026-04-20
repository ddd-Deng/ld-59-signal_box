extends SceneTree


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var localization = load("res://scripts/core/localization_service.gd")
	if localization == null:
		push_error("LANG_AUDIT: failed to load localization service")
		quit(1)
		return
	localization.set_language("en")

	var packed: PackedScene = load("res://scenes/main.tscn")
	if packed == null:
		push_error("LANG_AUDIT: failed to load main scene")
		quit(1)
		return

	var main_node: Node = packed.instantiate()
	root.add_child(main_node)
	await process_frame
	await process_frame

	var hud: Node = main_node.get_node("HUD")
	if hud == null:
		push_error("LANG_AUDIT: HUD node missing")
		quit(1)
		return

	var offenders: Array[String] = []
	_collect_offenders(hud, offenders)

	if offenders.is_empty():
		print("LANG_AUDIT:PASS")
		quit(0)
		return

	print("LANG_AUDIT:FAIL")
	for line in offenders:
		print(line)
	quit(1)


func _collect_offenders(node: Node, offenders: Array[String]) -> void:
	if node is Label:
		var label: Label = node
		_record_if_chinese(label.text, str(label.get_path()), offenders)
	elif node is Button:
		var button: Button = node
		var path_text: String = str(button.get_path())
		if not path_text.contains("LanguageSwitchButton"):
			_record_if_chinese(button.text, path_text, offenders)
			_record_if_chinese(button.tooltip_text, path_text + " [tooltip]", offenders)

	for child in node.get_children():
		_collect_offenders(child, offenders)


func _record_if_chinese(text: String, path_text: String, offenders: Array[String]) -> void:
	if text.strip_edges() == "":
		return
	for i in text.length():
		var codepoint: int = text.unicode_at(i)
		if codepoint >= 0x4E00 and codepoint <= 0x9FFF:
			offenders.append("%s => %s" % [path_text, text])
			return

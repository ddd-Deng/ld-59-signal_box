extends SceneTree


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	if packed == null:
		push_error("LANG_TOGGLE_TEST: main scene load failed")
		quit(1)
		return

	var main_node: Node = packed.instantiate()
	root.add_child(main_node)
	await process_frame

	var hud: CanvasLayer = main_node.get_node("HUD")
	var menu_subtitle: Label = hud.get_node("MainMenuOverlay/MenuMargin/MenuCenter/MenuCard/MenuCardMargin/MenuContentRow/MenuVBox/MenuSubtitle")
	var send_hint: Label = hud.get_node("CommandPanel/VBoxContainer/SendHintLabel")
	var attack_button: Button = hud.get_node("CommandPanel/VBoxContainer/ButtonsRow/AttackButton")

	var initial_menu: String = menu_subtitle.text
	var initial_hint: String = send_hint.text
	var initial_tooltip: String = attack_button.tooltip_text

	hud.call("_on_main_menu_language_button_pressed")
	await process_frame

	var english_ok: bool = (
		menu_subtitle.text == "Select A Level To Start"
		and send_hint.text == "Click An Icon To Send A Signal"
		and attack_button.tooltip_text == "Attack"
	)

	hud.call("_on_main_menu_language_button_pressed")
	await process_frame

	var restore_ok: bool = (
		menu_subtitle.text == initial_menu
		and send_hint.text == initial_hint
		and attack_button.tooltip_text == initial_tooltip
	)

	if english_ok and restore_ok:
		print("LANG_TOGGLE_TEST:PASS")
		quit(0)
		return

	push_error("LANG_TOGGLE_TEST:FAIL")
	push_error("Current menu subtitle: %s" % menu_subtitle.text)
	push_error("Current send hint: %s" % send_hint.text)
	push_error("Current attack tooltip: %s" % attack_button.tooltip_text)
	quit(1)

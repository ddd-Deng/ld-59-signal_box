class_name LocalizationService
extends RefCounted

const LANG_ZH := "zh"
const LANG_EN := "en"

static var _language_code: String = LANG_ZH


static func set_language(language_code: String) -> void:
	var normalized: String = language_code.strip_edges().to_lower()
	_language_code = LANG_EN if normalized.begins_with("en") else LANG_ZH


static func get_language() -> String:
	return _language_code


static func toggle_language() -> String:
	if _language_code == LANG_EN:
		_language_code = LANG_ZH
	else:
		_language_code = LANG_EN
	return _language_code


static func is_english() -> bool:
	return _language_code == LANG_EN


static func pick(zh_text: String, en_text: String, args: Array = []) -> String:
	var template: String = en_text if is_english() else zh_text
	if args.is_empty():
		return template
	return template % args

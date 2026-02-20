extends RichTextLabel

@export var TranslationKey: String
@export var preffix: String
@export var suffix: String

@export var _translations: Dictionary = {}

func _ready() -> void:
	auto_translate_mode = AutoTranslateMode.AUTO_TRANSLATE_MODE_DISABLED
	
	if TranslationKey.is_empty():
		text = preffix + TranslationKey + suffix
		return
	
	var translated_text = tr(TranslationKey)
	if translated_text == null:
		push_error("No translation found for key: " + TranslationKey)
		return
	
	for key in _translations.keys():
		translated_text = translated_text.replace(key, _translations[key])
	
	text = preffix + translated_text + suffix

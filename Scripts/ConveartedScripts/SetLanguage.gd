extends Node

func set_language(value: String) -> void:
	value = value.to_lower()
	
	match value:
		"en":
			TranslationServer.set_locale("en")
		"es":
			TranslationServer.set_locale("es")
		"pt_br":
			TranslationServer.set_locale("pt_BR")

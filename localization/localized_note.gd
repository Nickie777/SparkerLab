extends Label3D

var original_text: String
var original_font: Font
var original_size: int

func _ready() -> void:
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	original_text = text
	original_font = font
	original_size = font_size
	LocalizationManager.language_changed.connect(_refresh_language)
	_refresh_language(LocalizationManager.current_language)

func _refresh_language(locale: String) -> void:
	text = TranslationServer.translate(original_text)
	font = ThemeDB.fallback_font if locale == "ru" else original_font
	font_size = 22 if locale == "ru" else original_size

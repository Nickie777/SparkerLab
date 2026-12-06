extends Label

var active_prompts: Array[String] = []


func _ready() -> void:
    horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    set_anchors_and_offsets_preset(
        Control.PRESET_CENTER_LEFT
    )

    theme = preload("res://theme_prompts.tres")

    LocalizationManager.language_changed.connect(
        _on_language_changed
    )

    hide()


func set_active_prompts(prompts: Array[String]) -> void:
    active_prompts = prompts.duplicate()
    refresh_text()
    show()


func refresh_text() -> void:
    var translated: PackedStringArray = []

    for prompt in active_prompts:
        translated.append(
            TranslationServer.translate(prompt)
        )

    translated.append(
        TranslationServer.translate("Language: F9")
    )

    text = "\n".join(translated)


func _on_language_changed(_locale: String) -> void:
    refresh_text()

extends Node

signal language_changed(locale: String)

const SETTINGS_PATH = "user://sparkerlab_settings.cfg"
const TRANSLATIONS_PATH = "res://localization/translations.json"

var current_language: String = "ru"


func _enter_tree() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    load_translations()
    load_settings()
    TranslationServer.set_locale(current_language)


func load_translations() -> void:
    var file = FileAccess.open(
        TRANSLATIONS_PATH,
        FileAccess.READ
    )

    if file == null:
        push_error("SparkerLab: translation file not found")
        return

    var data = JSON.parse_string(file.get_as_text())

    if not data is Dictionary:
        push_error("SparkerLab: invalid translation dictionary")
        return

    var russian = Translation.new()
    russian.locale = "ru"

    var english = Translation.new()
    english.locale = "en"

    for key in data:
        russian.add_message(
            StringName(key),
            StringName(data[key])
        )

        english.add_message(
            StringName(key),
            StringName(key)
        )

    TranslationServer.add_translation(russian)
    TranslationServer.add_translation(english)


func set_language(locale: String) -> void:
    if locale not in ["ru", "en"]:
        return

    current_language = locale
    TranslationServer.set_locale(locale)

    save_settings()
    language_changed.emit(locale)

    print("SparkerLab language: ", locale)


func toggle_language() -> void:
    if current_language == "ru":
        set_language("en")
    else:
        set_language("ru")


func load_settings() -> void:
    var config = ConfigFile.new()

    if config.load(SETTINGS_PATH) == OK:
        current_language = str(
            config.get_value(
                "localization",
                "language",
                "ru"
            )
        )

    if current_language not in ["ru", "en"]:
        current_language = "ru"


func save_settings() -> void:
    var config = ConfigFile.new()
    config.load(SETTINGS_PATH)

    config.set_value(
        "localization",
        "language",
        current_language
    )

    var result = config.save(SETTINGS_PATH)

    if result != OK:
        push_warning("SparkerLab: cannot save settings")


func _input(event: InputEvent) -> void:
    if event is InputEventKey:
        if event.pressed and not event.echo:
            if event.keycode == KEY_F9:
                toggle_language()
                get_viewport().set_input_as_handled()

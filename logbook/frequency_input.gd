extends PanelContainer

class_name FrequencyInput

@onready var text_edit: TextEdit = $HBoxContainer / TextEdit
@onready var confirm_button: Button = $HBoxContainer / ConfirmButton
@onready var name_label: Label = $HBoxContainer / NameLabel

signal value_returned(value: float)

func _ready() -> void :
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	text_edit.grab_focus()
	LocalizationManager.language_changed.connect(_refresh_language)

func _on_confirm_button_pressed() -> void :
	if text_edit.text.is_valid_float():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		value_returned.emit(float(text_edit.text))
		queue_free()

func _on_text_edit_text_changed() -> void :
	if text_edit.text.contains("\n"):
		text_edit.text = text_edit.text.replace("\n", "")
		_on_confirm_button_pressed()
	confirm_button.disabled = !text_edit.text.is_valid_float()

var station_name_for_display: String = ""

func set_station_name(value: String) -> void:
	station_name_for_display = value
	_refresh_language(TranslationServer.get_locale())

func _refresh_language(_locale: String) -> void:
	if not station_name_for_display.is_empty():
		name_label.text = tr("Frequency For {0}").format([station_name_for_display])

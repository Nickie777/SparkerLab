extends PanelContainer

class_name FrequencyInput

@onready var text_edit: TextEdit = $HBoxContainer / TextEdit
@onready var confirm_button: Button = $HBoxContainer / ConfirmButton
@onready var name_label: Label = $HBoxContainer / NameLabel

signal value_returned(value: float)

func _ready() -> void :
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	text_edit.grab_focus()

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

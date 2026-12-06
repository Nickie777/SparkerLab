extends Area3D

class_name FocusArea
@onready var camera_3d: Camera3D = $Camera3D

var focused: bool = false
var prompts: Array[String]
signal exit_focus

func _input(event):
	if event.is_action_pressed("back") or event.is_action_pressed("cancel"):
		exit()

func enter():
	focused = true
	set_prompts()

func exit():
	focused = false
	ButtonPrompts.hide()
	exit_focus.emit()

func set_prompts():
	if prompts:
		ButtonPrompts.set_active_prompts(prompts)
	else:
		ButtonPrompts.set_active_prompts(["Exit: S or Right-Click"])

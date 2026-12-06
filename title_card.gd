extends Control

signal exited

func _input(event: InputEvent) -> void :
	if (event.is_action_pressed("cancel") or 
		event.is_action_pressed("interact")):
			exited.emit()
			hide()

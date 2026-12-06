extends FocusArea
class_name FocusAreaExit
const EXIT_UI = preload("res://exit_ui.tscn")
var exit_ui

func enter():
	focused = true
	exit_ui = EXIT_UI.instantiate()
	add_child(exit_ui)
	exit_ui.exited.connect(exit)
	exit_ui.exited.connect(exit_ui.queue_free)

func exit():
	if exit_ui:
		exit_ui.queue_free()
	focused = false
	ButtonPrompts.hide()
	exit_focus.emit()

func _input(event):
	if event.is_action_pressed("back") or event.is_action_pressed("cancel"):
		if exit_ui and !exit_ui.ending_started:
			exit()
		exit()

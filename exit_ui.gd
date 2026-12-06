extends Control

signal exited
@onready var exit_prompt: VBoxContainer = $ExitPrompt
@onready var grid_prompt: VBoxContainer = $GridPrompt
@onready var map_grid: GridContainer = $GridPrompt / AspectRatioContainer / MapGrid
@onready var no: Button = $ExitPrompt / ExitOptions / No
@onready var ending_started: bool = false
const GAME_ENDING = preload("res://game_ending/game_ending.tscn")

func _ready() -> void :
	ButtonPrompts.set_active_prompts(["Select options: Arrow keys", "Confirm: Enter", "Exit: S or Right Click"])
	no.grab_focus()
	exit_prompt.show()
	grid_prompt.hide()

	for number in range(8, 0, -1):
		for letter in "ABCDEFGH":
			var button = Button.new()
			button.text = "{0}{1}".format([letter, number])
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.size_flags_vertical = Control.SIZE_EXPAND_FILL
			map_grid.add_child(button)
			button.pressed.connect(end_game.bind(button.text))

func _on_no_pressed() -> void :
	exited.emit()

func _on_yes_pressed() -> void :
	exit_prompt.hide()
	grid_prompt.show()
	map_grid.get_child(0).grab_focus()

func _on_cancel_button_pressed() -> void :
	exited.emit()

func end_game(ending_square: String):
	grid_prompt.hide()
	ending_started = true
	var ending = GAME_ENDING.instantiate()
	get_parent().add_child(ending)
	ending.set_ending(ending_square)
	ending.start()

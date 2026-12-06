extends Control

@onready var label: Label = %Label

func _ready() -> void :
	clear()
	RadioManager.station_updated.connect(clear.unbind(1))
	Clock.time_updated.connect(clear)

func add_letter(letter: String):
	if letter == "\n":
		clear()
	elif letter != "\\":
		label.text += letter

func clear():
	label.text = ""

extends FocusArea

@onready var logbook_interface: LogbookInterface = $Sprite3D / SubViewport / LogbookInterface
@onready var sub_viewport: SubViewport = $Sprite3D / SubViewport


func _ready() -> void :
	prompts = ["Up: Up Arrow", "Down: Down Arrow", "Enter: Input Frequency", "Exit: S or Right-Click"]

func enter():
	super ()
	logbook_interface.enter()

func _unhandled_input(event: InputEvent) -> void :
	if !logbook_interface.frequency_input and focused:
		sub_viewport.push_input(event)

func _input(event: InputEvent) -> void :
	if !logbook_interface.frequency_input:
		super (event)

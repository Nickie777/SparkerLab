extends FocusArea
@onready var docs: Docs = $Sprite3D / SubViewport / Docs
@onready var page_flip_sfx: AudioStreamPlayer = $PageFlipSFX


func _ready():
	prompts = ["Previous Page: A", "Next Page: D", "Exit: S or Right-Click"]

func enter():
	focused = true
	set_prompts()
	ButtonPrompts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ButtonPrompts.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)


func exit():
	super ()
	ButtonPrompts.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	ButtonPrompts.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

func _input(event: InputEvent) -> void :
	if focused:
		if event.is_action_pressed("right"):
			docs.next()
			page_flip_sfx.play()
		elif event.is_action_pressed("left"):
			docs.previous()
			page_flip_sfx.play()

	super (event)

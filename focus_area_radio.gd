extends FocusArea
class_name FocusAreaRadio

const TUNING_SPEED: float = 8
const BULB_SPEED: float = 10
const RANGE_MIN: float = 125
const RANGE_MAX: float = 175
const FLICKER_CHANCE = 0.02

@onready var frequency: float = 125
signal frequency_updated
@onready var frequency_label: Label3D = %FrequencyLabel
@onready var radio_dial: Node3D = %RadioDial

@onready var bulb_amount: float = 0
@onready var bulb_1: OmniLight3D = %Bulb1
@onready var bulb_2: OmniLight3D = %Bulb2
@onready var bulb_3: OmniLight3D = %Bulb3


func _ready():
	prompts = ["Lower Frequency: A", "Raise Frequency: D", "Exit: S or Right-Click"]
	RadioManager.set_frequency.call_deferred(frequency)

func _input(event):
	super (event)

func _process(delta: float) -> void :
	if focused:
		if Input.is_action_pressed("left"):
			frequency = move_toward(frequency, RANGE_MIN, delta * TUNING_SPEED)
			RadioManager.set_frequency(frequency)
			frequency_updated.emit(frequency)

		if Input.is_action_pressed("right"):
			frequency = move_toward(frequency, RANGE_MAX, delta * TUNING_SPEED)
			RadioManager.set_frequency(frequency)
			frequency_updated.emit(frequency)


	if RadioManager.current_station and RadioManager.current_station.is_playing():
		if ( !Input.is_action_pressed("right") and ( !Input.is_action_pressed("left"))):
			frequency = move_toward(frequency, RadioManager.current_station.frequency, delta * TUNING_SPEED)
			RadioManager.set_frequency(frequency)
			frequency_updated.emit(frequency)
		bulb_amount = move_toward(bulb_amount, RadioManager.current_station.strength, delta * BULB_SPEED)
	else:
		bulb_amount = move_toward(bulb_amount, 0, delta * BULB_SPEED)

	update_bulbs()

	frequency_label.text = str(snappedf(frequency, 0.1))
	if randf_range(0, 1) < FLICKER_CHANCE:
		frequency_label.hide()
	else:
		frequency_label.show()

	var frequency_to_rotation = (frequency - (RANGE_MIN + RANGE_MAX) / 2) * 5
	radio_dial.rotation_degrees = Vector3(0, 0, frequency_to_rotation)

func update_bulbs():
	var bulb_count = roundi(bulb_amount)
	var bulbs = [bulb_1, bulb_2, bulb_3]
	for bulb in bulbs:
		bulb.hide()
	for i in bulb_count:
		bulbs[i].show()

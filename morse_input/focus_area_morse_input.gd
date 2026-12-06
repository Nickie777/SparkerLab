extends FocusArea

var number_queue: Array[int] = []
var current_message: MorseMessage
@onready var audio_stream_player_3d: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var rotate_morse: MeshInstance3D = $"../RotateMorse"

const MORSE_ROTATE_TARGET = Vector3(0, 0, 6)
const MORSE_ROTATE_SPEED = 0.05

const DIT = preload("res://assets/audio/dit.wav")
const DAH = preload("res://assets/audio/dah.wav")

func _ready():
	prompts = ["Input Number: 0-9", "Exit: S or Right-Click"]


func _input(event: InputEvent) -> void :
	super (event)
	if focused:
		if event is InputEventKey and event.pressed:
			if event.keycode == KEY_0:
				input_number(0)
			elif event.keycode == KEY_1:
				input_number(1)
			elif event.keycode == KEY_2:
				input_number(2)
			elif event.keycode == KEY_3:
				input_number(3)
			elif event.keycode == KEY_4:
				input_number(4)
			elif event.keycode == KEY_5:
				input_number(5)
			elif event.keycode == KEY_6:
				input_number(6)
			elif event.keycode == KEY_7:
				input_number(7)
			elif event.keycode == KEY_8:
				input_number(8)
			elif event.keycode == KEY_9:
				input_number(9)

func input_number(number: int):
	number_queue.append(number)

func _process(delta: float) -> void :
	if !current_message and number_queue:
		var next_number = number_queue.pop_front()
		current_message = MorseMessage.new()
		current_message.end_padding = 0
		current_message.speed = 10
		current_message.text = str(next_number)
		current_message.morse_played.connect(play_morse)
		current_message.play()

		await current_message.completed
		MorseInputCode.add_number(next_number)
		current_message = null


func play_morse(symbol: String):
	var tween = create_tween()
	tween.tween_property(rotate_morse, "rotation_degrees", MORSE_ROTATE_TARGET, MORSE_ROTATE_SPEED)

	if symbol == "_":
		audio_stream_player_3d.stream = DAH
		audio_stream_player_3d.play()
		tween.tween_interval(MORSE_ROTATE_SPEED * 2)
	elif symbol == ".":
		audio_stream_player_3d.stream = DIT
		audio_stream_player_3d.play()


	tween.tween_property(rotate_morse, "rotation_degrees", Vector3.ZERO, MORSE_ROTATE_SPEED)

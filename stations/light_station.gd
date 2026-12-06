extends Station
class_name LightStation

@export var red_message: Message
@export var green_message: Message

func _ready() -> void :
	super ()
	for message: Message in [red_message, green_message]:
		message.letter_played.connect(play_letter)
		message.morse_played.connect(play_morse)
		message.audio_played.connect(play_audio)

	RedLightGreenLight.light_activated.connect(play_message)

func stop():
	super ()
	for message: Message in [red_message, green_message]:
		message.stop()

func is_playing():
	return true

func play_message(is_red: bool):
	if is_red:
		red_message.play()
	else:
		green_message.play()

extends LoopingStation
class_name PasswordStation

@export var password: String
@export var password_message: Message

func _ready() -> void :
	super ()
	password_message.letter_played.connect(play_letter)
	password_message.morse_played.connect(play_morse)
	password_message.audio_played.connect(play_audio)
	password_message.completed.connect(message.play)

	MorseInputCode.number_updated.connect(recieve_morse_input)

func stop():
	super ()
	password_message.stop()

func recieve_morse_input(code: String):
	if !password_message.is_playing() and code.ends_with(password):
		message.stop()
		RadioSubtitles.clear()
		password_message.play()

extends Station
class_name LoopingStation

@export var message: Message

func _ready() -> void :
	super ()
	message.letter_played.connect(play_letter)
	message.morse_played.connect(play_morse)
	message.audio_played.connect(play_audio)
	message.completed.connect(message.play)
	start.call_deferred()

func start() -> void :
	super ()
	var message_offset = fmod(Clock.get_current_time(), message.get_duration())
	message.play(message_offset)

func stop():
	super ()
	message.stop()

func is_playing():
	return true

extends LoopingStation
class_name IDStation

@export var id_length: int = 4
@export var id_messages: Dictionary[String, Message]
@export var is_frequency: bool = false
var failure_message: MorseMessage

var current_string: String

func _ready() -> void :
	super ()
	failure_message = MorseMessage.new()
	for id_message in id_messages.values() + [failure_message]:
		id_message.letter_played.connect(play_letter)
		id_message.morse_played.connect(play_morse)
		id_message.audio_played.connect(play_audio)
		id_message.completed.connect(message.play)

	MorseInputCode.number_updated.connect(recieve_morse_input)

func stop():
	super ()
	for id_message in id_messages.values() + [failure_message]:
		id_message.stop()

func id_message_is_playing() -> bool:
	for id_message: Message in id_messages.values() + [failure_message]:
		if id_message.is_playing():
			return true
	return false

func update_failure_message():
	if is_frequency:
		failure_message.text = tr("No recent distress calls received from {0}.{1}").format([current_string.left(-1), current_string[-1]])
	else:
		failure_message.text = tr("{0} is not a recognised ID code").format([current_string])

func recieve_morse_input(code: String):
	if len(current_string) < id_length:
		current_string += code[-1]

func _process(delta: float) -> void :
	if len(current_string) == id_length:
		stop()
		start()
		message.stop()

		RadioSubtitles.clear()

		update_failure_message()

		var id_message = failure_message
		if current_string in id_messages:
			id_message = id_messages[current_string]

		id_message.play()

		current_string = ""

		await id_message.completed

extends Station
class_name TimedStation

@export var messages: Array[TimedMessage]

var tween: Tween

func _ready() -> void :
	super ()
	for timed_message in messages:
		timed_message.message.letter_played.connect(play_letter)
		timed_message.message.morse_played.connect(play_morse)
		timed_message.message.audio_played.connect(play_audio)
		timed_message.message.completed.connect(queue_next_message)
	start()

func start() -> void :
	super ()
	var current_message = get_current_message()
	if current_message:
		var offset = Clock.seconds_after_last(current_message.hour, current_message.minute)
		current_message.message.play(offset)
	else:
		queue_next_message()

func queue_next_message():
	var next_message = get_next_message()
	var delay = Clock.seconds_until_next(next_message.hour, next_message.minute)

	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_callback(next_message.message.play).set_delay(delay)

func stop():
	super ()
	for timed_message: TimedMessage in messages:
		timed_message.message.stop()

	if tween:
		tween.kill()

func is_playing():
	return get_current_message() != null

func get_current_message() -> TimedMessage:
	for timed_message: TimedMessage in messages:
		var time_since_last = Clock.seconds_after_last(timed_message.hour, timed_message.minute)
		if time_since_last < timed_message.message.get_duration():
			return timed_message
	return null

func get_next_message() -> TimedMessage:
	return messages.reduce(
			func(a: TimedMessage, b: TimedMessage): return a if Clock.seconds_until_next(a.hour, a.minute) < Clock.seconds_until_next(b.hour, b.minute) else b
		)

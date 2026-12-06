extends Message
class_name AudioMessage

@export var stream: AudioStream

var tween: Tween

func get_duration() -> float:
	return stream.get_length()

func play(offset: float = 0):
	audio_played.emit(stream, offset)
	if tween:
		tween.kill()

	tween = RadioManager.create_tween()
	tween.tween_interval(get_duration() - offset)

	await tween.finished

	completed.emit()

func stop():
	audio_played.emit(null, 0)
	if tween:
		tween.kill()

func is_playing() -> bool:
	return tween and tween.is_running()

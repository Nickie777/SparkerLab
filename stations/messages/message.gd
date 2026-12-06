extends Resource
class_name Message

signal completed
signal letter_played(letter: String)
signal morse_played(symbol: String)
signal audio_played(audio: AudioStream, offset: float)

func get_duration() -> float:
	return 1.0

func play(_offset: float = 0):
	pass

func stop():
	pass

func is_playing() -> bool:
	return false

extends Node
class_name Station

@export var frequency: float
@export var strength: int = 2

@export var my_name: String
@export_multiline var description: String

enum STATION_TYPE{
	HMS, 
	RRS, 
	BEACON, 
	DOCKYARD, 
	TOWER, 
	UNREGISTERED, 
}

@export var station_type: STATION_TYPE

var guessed_frequency: float = -1.0

var is_active: bool = true

signal morse_played(symbol: String)
signal audio_played(stream: AudioStream, offset: float)

func _ready() -> void :
	add_to_group("stations")
	start()

func start():
	is_active = true

func stop():
	is_active = false

func is_current_station() -> bool:
	return RadioManager.current_station == self

func is_playing():
	return false

func play_letter(letter: String):
	if is_current_station():
		RadioSubtitles.add_letter(letter)

func play_morse(symbol: String):
	morse_played.emit(symbol)

func play_audio(stream: AudioStream, offset: float):
	audio_played.emit(stream, offset)

func is_guessed_correctly() -> bool:
	return is_equal_approx(guessed_frequency, frequency)

func guess_string() -> String:
	if guessed_frequency < 0:
		return "NOT GUESSED"
	elif is_guessed_correctly():
		return "CORRECT"
	else:
		return "INCORRECT"

extends Message
class_name MorseMessage

@export_multiline var text: String
@export var speed: float = 24

var tween: Tween
var current_index: int = -1
@export var end_padding: int = 8

const MORSE_ENCODINGS = {

	"A": "._", 
	"B": "_...", 
	"C": "_._.", 
	"D": "_..", 
	"E": ".", 
	"F": ".._.", 
	"G": "__.", 
	"H": "....", 
	"I": "..", 
	"J": ".___", 
	"K": "_._", 
	"L": "._..", 
	"M": "__", 
	"N": "_.", 
	"O": "___", 
	"P": ".__.", 
	"Q": "__._", 
	"R": "._.", 
	"S": "...", 
	"T": "_", 
	"U": ".._", 
	"V": "..._", 
	"W": ".__", 
	"X": "_.._", 
	"Y": "_.__", 
	"Z": "__..", 


	"0": "_____", 
	"1": ".____", 
	"2": "..___", 
	"3": "...__", 
	"4": "...._", 
	"5": ".....", 
	"6": "_....", 
	"7": "__...", 
	"8": "___..", 
	"9": "____.", 


	".": "._._._", 
	",": "__..__", 
	"?": "..__..", 
	"'": ".____.", 
	"!": "_._.__", 
	"/": "_.._.", 
	"(": "_.__.", 
	")": "_.__._", 
	"&": "._...", 
	":": "___...", 
	";": "_._._.", 
	"=": "_..._", 
	"+": "._._.", 
	"-": "_...._", 
	"\"": "._.._.", 
	"$": "..._.._", 
	"@": ".__._.", 
}

const MORSE_LENGTHS = {
	".": "*|", 
	"_": "_|||", 
}

func get_duration() -> float:
	return len(get_encoded_message()) / speed

func get_encoded_character(character: String):
	var encoded = ""
	for c in MORSE_ENCODINGS[character]:
		encoded += MORSE_LENGTHS[c]
	encoded += character + "|"
	return encoded

func get_encoded_message():
	var encoded = ""
	for character in text.to_upper():
		if character in MORSE_ENCODINGS:
			encoded += get_encoded_character(character)
		elif character == " ":
			encoded += " " + "|".repeat(6)
		elif character == "\n":
			encoded += "|".repeat(14) + "\n"

	if end_padding:
		encoded += "|".repeat(end_padding * 7 - 1) + "\n"

	return encoded

func play(offset: float = 0):
	if tween:
		tween.kill()

	var char_offset = int(len(get_encoded_message()) * (offset / get_duration()))

	tween = RadioManager.create_tween()
	tween.tween_method(play_letter, char_offset - 1, len(get_encoded_message()) - 1, get_duration() - offset)

	await tween.finished

	completed.emit()

func play_letter(i: int):
	if i >= 0 and i != current_index:
		current_index = i
		var symbol = get_encoded_message()[i]

		if symbol == "_":
			morse_played.emit("_")
		elif symbol == "*":
			morse_played.emit(".")
		elif symbol != "|":
			letter_played.emit(symbol)

func stop():
	if tween:
		tween.kill()

func is_playing() -> bool:
	return tween and tween.is_running()

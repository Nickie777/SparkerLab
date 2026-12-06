extends Node

signal number_updated(code: String)

var input_code: String = ""

func add_number(number: int):
	input_code += str(number)
	number_updated.emit(input_code)

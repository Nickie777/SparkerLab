extends Control

@onready var color_rect: ColorRect = $ColorRect
@onready var ending_text: Label = $MarginContainer / EndingText
@onready var ocean_sounds: AudioStreamPlayer = $OceanSounds

var stations: Array[Station]

const SCROLL_SPEED = 0.1
const FADE_TIME = 1

signal any_key_pressed

func set_ending(grid_square: String):
	if grid_square == "__":
		ending_text.text = "RND Taranis:\nYou arrive at the dockyard.\nThere is no one here.\nYou are no closer to reaching an understanding about the incident. What were they? Why did they have take so many?\nYou are alone, but there are at least provision, and another radio.\n\nThe sparker's life continues."
	elif grid_square == "D8":
		ending_text.text = "RRS Cerridwen:\nYou have found the Cerridwen. There is one other aboard.\nIt's been so long since you saw a human smile.\nYou embrace. A brief moment of hope. Then, it's back to work.\n\nThere is lots to be done."
	else:
		ending_text.text = "You row towards desolation.\nThere is nothing for you here. You are alone.\nAnother journey will finish off your supplies.\n\nThis is it."

func set_sfx_volume(volume: float):
	var bus_index = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_linear(bus_index, volume)

func start() -> void :
	ocean_sounds.play()

	var tween = create_tween()
	AudioServer.get_bus_index("SFX")

	tween.tween_method(set_sfx_volume, 1.0, 0.0, FADE_TIME)
	tween.parallel().tween_property(color_rect, "color:a", 1, FADE_TIME).from(0)
	tween.tween_property(ending_text, "visible_ratio", 1, len(ending_text.text) * SCROLL_SPEED).from(0)



	await tween.finished

	ending_text.text += "\n\n" + tr("Press Any Key")

	await any_key_pressed

	ending_text.text = get_results()

	tween = create_tween()
	tween.tween_property(ending_text, "visible_ratio", 1, len(ending_text.text) * SCROLL_SPEED).from(0)

	await tween.finished
	await any_key_pressed

	ending_text.text = "\n\n" + tr("The End")

	tween = create_tween()
	tween.tween_property(ending_text, "visible_ratio", 1, len(ending_text.text) * SCROLL_SPEED).from(0)

	await tween.finished
	await any_key_pressed

	get_tree().quit()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode != KEY_F9:
		any_key_pressed.emit()

func get_results():
	var correct_count = 0
	var results_string = ""
	var stations = get_tree().get_nodes_in_group("stations")
	stations.sort_custom( func(a: Station, b: Station): return a.my_name < b.my_name)


	for station: Station in stations:
		results_string += "{0}: {1}\n".format([station.my_name, tr(station.guess_string())])
		if station.is_guessed_correctly():
			correct_count += 1

	results_string += ("\n" + tr("{0}/{1} Correct")).format([correct_count, len(stations)])

	return results_string

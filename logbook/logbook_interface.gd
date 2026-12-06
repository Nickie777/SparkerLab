extends Control
class_name LogbookInterface

const FREQUENCY_INPUT = preload("res://logbook/FrequencyInput.tscn")
@onready var ship_list: VBoxContainer = $ShipList

var frequency_input: FrequencyInput

func _ready() -> void :
	init_stations.call_deferred()

func init_stations():
	var stations = get_tree().get_nodes_in_group("stations")
	stations.sort_custom( func(a: Station, b: Station): return a.my_name < b.my_name)
	for station: Station in stations:
		var hbox = HBoxContainer.new()
		ship_list.add_child(hbox)

		var station_name = Label.new()
		station_name.text = station.my_name
		station_name.custom_minimum_size.x = 185
		hbox.add_child(station_name)
		var station_frequency = Button.new()
		station_frequency.text = "Enter Frequency"
		station_frequency.custom_minimum_size.x = 130
		hbox.add_child(station_frequency)

		station_frequency.pressed.connect(enter_station_frequency.bind(station, station_frequency))

	update_minimum_size()

func enter():
	ship_list.get_child(0).get_child(1).grab_focus()

func enter_station_frequency(station: Station, button: Button):
	frequency_input = FREQUENCY_INPUT.instantiate()
	get_tree().get_root().add_child(frequency_input)
	frequency_input.name_label.text = "Frequency For " + station.my_name

	frequency_input.text_edit.text = str(snappedf(RadioManager.current_frequency, 0.1))
	frequency_input.text_edit.set_caret_column(5)
	var return_frequency = await frequency_input.value_returned

	frequency_input = null

	button.text = str(return_frequency)
	station.guessed_frequency = return_frequency
	button.grab_focus()

extends Control
class_name Docs

@onready var title: Label = $VBoxContainer / Title
@onready var body: Label = $VBoxContainer / Body

var station_list: Array[Station]
var station_index = 0

func _ready() -> void :
	init_stations.call_deferred()

func init_stations():
	for station: Station in get_tree().get_nodes_in_group("stations"):
		if station.description:
			station_list.append(station)
	station_list.sort_custom( func(a: Station, b: Station): return a.my_name < b.my_name)

	update_text()

func update_text():
	var station = station_list[station_index]
	title.text = station.my_name
	body.text = station.description

func next():
	station_index = (station_index + 1) % len(station_list)
	update_text()

func previous():
	station_index = (station_index - 1) % len(station_list)
	update_text()

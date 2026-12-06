extends Node

signal frequency_updated(frequency: float)
signal station_updated(station: Station)

var current_frequency: float
var current_station: Station

const BAND_WIDTH: float = 1.0

func set_frequency(new_frequency: float):
	current_frequency = new_frequency
	frequency_updated.emit(current_frequency)

	for station: Station in get_tree().get_nodes_in_group("stations"):
		if abs(station.frequency - current_frequency) < BAND_WIDTH:
			if station == current_station:
				return

			current_station = station
			station_updated.emit(current_station)
			if current_station.is_playing():
				RadioSubtitles.add_letter("...")
			return

	if current_station:
		current_station = null
		station_updated.emit(null)


func get_tuning_amount() -> float:
	if current_station and current_station.is_playing():
		return 1 - abs(current_station.frequency - current_frequency) / BAND_WIDTH
	return 0.0

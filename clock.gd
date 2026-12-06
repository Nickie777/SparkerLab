extends Node

signal time_updated

var current_time: float = (9 * 60 * 60) + (2 * 60)

const seconds_in_day = 60 * 60 * 24

func _process(delta: float) -> void :
	current_time += delta

func get_current_time():
	return current_time

func get_current_hour():
	return int(current_time / (60 * 60)) % 24

func get_current_minute():
	return int(current_time / 60) % 60

func seconds_until_next(hour: int, minute: int) -> float:
	var time_of_day = fmod(current_time, seconds_in_day)
	var target_seconds = hour * 3600 + minute * 60
	var diff = target_seconds - time_of_day
	if diff <= 0:
		diff += seconds_in_day
	return diff

func seconds_after_last(hour: int, minute: int) -> float:
	return seconds_in_day - seconds_until_next(hour, minute)

func set_time(hour: int, minute: int):
	current_time = hour * 3600 + minute * 60
	get_tree().call_group("stations", "stop")
	time_updated.emit()
	get_tree().call_group("stations", "start")

extends IDStation
class_name MovingStation

@export var loop_length: int = 10

func _process(delta: float) -> void :
	super (delta)
	strength = int(round((pingpong(Clock.current_time, loop_length) / loop_length) * 2 + 1))

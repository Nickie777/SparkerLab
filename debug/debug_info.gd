extends Control
@onready var current_time: Label = $CurrentTime
@onready var current_frequency: Label = $CurrentFrequency

func _process(delta: float) -> void :
	current_time.text = "{0}:{1}".format([Clock.get_current_hour(), Clock.get_current_minute()])
	current_frequency.text = str(RadioManager.current_frequency)

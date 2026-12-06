extends Timer


signal light_activated(is_red: bool)

const WAIT_TIME = 2

func _ready() -> void :
	start(WAIT_TIME)
	timeout.connect(show_light)

func show_light():
	light_activated.emit([true, false].pick_random())

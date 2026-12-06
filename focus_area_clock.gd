extends FocusArea
class_name FocusAreaClock

const WAITING_SPEED: float = 8
const SCROBBLING_SPEED: float = 600
const FADE_TIME = 1
@onready var intended_time = Clock.get_current_time()
@onready var wait_time_label: Label = $WaitTimeLabel
@onready var hour_hand_pivot: Node3D = %HourHandPivot
@onready var minute_hand_pivot: Node3D = %MinuteHandPivot
@onready var wait_fade: ColorRect = %WaitFade


func _ready():
	prompts = ["Set time (forwards, fast): W", "Set Minute (backwards): A", "Set Minute (forwards): D", "Wait until set time: Left Click", "Exit: S or Right-Click"]

func enter():
	super ()
	intended_time = Clock.get_current_time()
	wait_time_label.show()

func exit():
	super ()
	wait_time_label.hide()

func _process(delta: float) -> void :
	hour_hand_pivot.rotation_degrees = Vector3(0, 0, (Clock.get_current_hour() % 12) * 30)
	minute_hand_pivot.rotation_degrees = Vector3(0, 0, Clock.get_current_minute() * 6)

	if focused:
		if Input.is_action_pressed("forward"):
			intended_time += delta * SCROBBLING_SPEED * 10
			intended_time = fmod(intended_time, Clock.seconds_in_day)

		if Input.is_action_pressed("left"):
			intended_time -= delta * SCROBBLING_SPEED
			intended_time = fmod(intended_time, Clock.seconds_in_day)

		if Input.is_action_pressed("right"):
			intended_time += delta * SCROBBLING_SPEED
			intended_time = fmod(intended_time, Clock.seconds_in_day)

		var intended_time_hour = int(intended_time / (60 * 60)) % 24
		var intended_time_minute = int(intended_time / 60) % 60
		var wait_time_seconds = Clock.seconds_until_next(intended_time_hour, intended_time_minute) + 60
		var wait_time_hour = int(wait_time_seconds / (60 * 60)) % 24
		var wait_time_minute = (int(wait_time_seconds / 60)) % 60
		var wait_time = ""
		if wait_time_hour:
			wait_time += str(wait_time_hour) + " Hour"
			if wait_time_hour > 1:
				wait_time += "s"
			if wait_time_minute:
				wait_time += " and " + str(wait_time_minute) + " minute"
		else:
			wait_time += str(wait_time_minute) + " minute"
		if not (wait_time_hour or wait_time_minute) or wait_time_minute > 1:
			wait_time += "s"

		if TranslationServer.get_locale() == "ru":
			var parts: PackedStringArray = []
			if wait_time_hour:
				parts.append(_ru_duration(wait_time_hour, ["час", "часа", "часов"]))
			if wait_time_minute or not wait_time_hour:
				parts.append(_ru_duration(wait_time_minute, ["минуту", "минуты", "минут"]))
			wait_time = " ".join(parts)
		wait_time_label.text = tr("Wait for {0} until {1}").format([wait_time, "{0}:{1}".format([intended_time_hour, "%0*d" % [2, intended_time_minute]])])

func _input(event):
	super (event)
	if event.is_action_pressed("interact") and focused and intended_time != Clock.current_time:
		wait_fade.show()
		var tween = create_tween()
		tween.set_ease(Tween.EASE_IN)
		tween.tween_property(wait_fade, "color:a", 1, FADE_TIME).from(0)
		await tween.finished
		var intended_time_hour = int(intended_time / (60 * 60)) % 24
		var intended_time_minute = int(intended_time / 60) % 60
		Clock.set_time(intended_time_hour, intended_time_minute)
		intended_time = Clock.current_time + 60
		tween = create_tween()
		tween.set_ease(Tween.EASE_IN)
		tween.tween_property(wait_fade, "color:a", 0, FADE_TIME).from(1)
		await tween.finished

func _ru_duration(value: int, forms: Array) -> String:
	var index = 2
	if value % 100 < 11 or value % 100 > 14:
		if value % 10 == 1:
			index = 0
		elif value % 10 >= 2 and value % 10 <= 4:
			index = 1
	return str(value) + " " + forms[index]

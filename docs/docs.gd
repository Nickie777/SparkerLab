extends Control
class_name Docs

@onready var title: Label = $VBoxContainer / Title
@onready var body: Label = $VBoxContainer / Body

var station_list: Array[Station]
var station_index = 0
var original_body_font: Font
var original_body_size: int

func _ready() -> void :
	original_body_font = body.get_theme_font("font")
	original_body_size = body.get_theme_font_size("font_size")
	title.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	body.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	LocalizationManager.language_changed.connect(_on_language_changed)
	init_stations.call_deferred()

func init_stations():
	for station: Station in get_tree().get_nodes_in_group("stations"):
		if station.description:
			station_list.append(station)
	station_list.sort_custom( func(a: Station, b: Station): return a.my_name < b.my_name)

	update_text()

func update_text():
	if station_list.is_empty():
		return
	var station = station_list[station_index]
	title.text = station.my_name
	body.text = TranslationServer.translate(station.description)
	if LocalizationManager.current_language == "ru":
		body.add_theme_font_override("font", ThemeDB.fallback_font)
		body.add_theme_font_size_override("font_size", 24)
	else:
		body.add_theme_font_override("font", original_body_font)
		body.add_theme_font_size_override("font_size", original_body_size)

func _on_language_changed(_locale: String) -> void:
	update_text()

func next():
	if station_list.is_empty():
		return
	station_index = (station_index + 1) % len(station_list)
	update_text()

func previous():
	if station_list.is_empty():
		return
	station_index = (station_index - 1) % len(station_list)
	update_text()

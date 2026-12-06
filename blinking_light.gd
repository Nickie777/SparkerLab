extends OmniLight3D
@onready var light_mesh: MeshInstance3D = $LightMesh

@export var blink_time: float = 0.5
@export var delay_time: float = 0.5

@export var red_color: Color = Color.RED
@export var green_color: Color = Color.GREEN

func _ready() -> void :
	RedLightGreenLight.light_activated.connect(show_light)
	hide()

func show_light(is_red: bool):
	await get_tree().create_timer(delay_time).timeout
	light_color = red_color if is_red else green_color
	light_mesh.get_active_material(0).emission = light_color
	show()
	await get_tree().create_timer(blink_time).timeout
	hide()

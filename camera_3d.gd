extends Camera3D

var time = 0

const BOB_FACTOR = 0.05
const BOB_SPEED = 1.5

func _process(delta: float) -> void :
	time += delta * BOB_SPEED
	rotation.x = - BOB_FACTOR * sin(0.77 * time / PI) / PI
	rotation.z = - BOB_FACTOR * sin(0.67 * time / PI) / PI
	rotation.y = - BOB_FACTOR * sin(0.34 * time / PI) / PI

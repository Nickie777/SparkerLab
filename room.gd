extends Node3D

var time = 0

const BOB_FACTOR = 0.07
const BOB_SPEED = 1.5

func _physics_process(delta: float) -> void :
	time += delta * BOB_SPEED
	rotation.x = BOB_FACTOR * sin(time / PI) / PI
	rotation.z = BOB_FACTOR * sin(0.7 * time / PI) / PI
	rotation.y = BOB_FACTOR * sin(0.5 * time / PI) / PI

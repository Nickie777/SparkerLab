extends CharacterBody3D

const SPEED = 3.0
const MOUSE_SENSITIVITY = 0.5
const CAM_TWEEN_TIME = 0.5

@onready var head: Node3D = %Head
@onready var reticle: TextureRect = %Reticle
@onready var ray_cast_3d: RayCast3D = %RayCast3D
@onready var camera_3d: Camera3D = %Camera3D
@onready var step_timer: Timer = $StepTimer
@onready var camera_holder: Node3D = %CameraHolder


const ARROW = preload("res://reticles/eye.png")
const RETICLE = preload("res://reticles/reticle.png")

var current_focus_area: FocusArea

var is_on_title = true

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func can_input():
	return !current_focus_area and !is_on_title

func _input(event):
	if can_input():
		mouse_look(event)

		if event.is_action_pressed("interact"):
			var collider = ray_cast_3d.get_collider()

			if collider is FocusArea:
				enter_focus(collider)


func mouse_look(event):
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		head.rotate_x(deg_to_rad(event.relative.y * - MOUSE_SENSITIVITY))
		self.rotate_y(deg_to_rad(event.relative.x * - MOUSE_SENSITIVITY))

		var camera_rot = head.rotation_degrees
		camera_rot.x = clamp(camera_rot.x, -90, 90)
		head.rotation_degrees = camera_rot

func _physics_process(delta):
	if can_input():

		var input_dir = Input.get_vector("left", "right", "forward", "back")
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
			if step_timer.is_stopped():
				step_timer.start()
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
			step_timer.stop()
	else:
		velocity = Vector3.ZERO

	move_and_slide()

func _process(delta: float) -> void :
	var collider = ray_cast_3d.get_collider()
	if collider is FocusArea:
		reticle.texture = ARROW
	else:
		reticle.texture = RETICLE

func enter_focus(focus_area: FocusArea):
	step_timer.stop()
	reticle.hide()
	current_focus_area = focus_area

	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(camera_holder, "global_transform", focus_area.camera_3d.global_transform, CAM_TWEEN_TIME)

	await tween.finished

	focus_area.enter()

	await focus_area.exit_focus

	tween.kill()
	tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(camera_holder, "transform", Transform3D.IDENTITY, CAM_TWEEN_TIME)

	await tween.finished

	reticle.show()
	current_focus_area = null


func _on_title_card_exited() -> void :
	is_on_title = false

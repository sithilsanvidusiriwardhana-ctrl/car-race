extends VehicleBody3D

@export var acceleration := 12.0
@export var brake_deceleration := 24.0
@export var max_speed := 35.0
@export var reverse_speed := 12.0
@export var max_yaw_speed := 1.2

@onready var camera_one: Camera3D = $Camera3D
@onready var camera_two: Camera3D = $Camera3D2

var using_second_camera := false

func _ready() -> void:
	camera_one.make_current()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
		using_second_camera = not using_second_camera
		if using_second_camera:
			camera_two.make_current()
		else:
			camera_one.make_current()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var braking := Input.get_action_strength("brake")
	var steering_input := Input.get_axis("steer_left", "steer_right")

	# This car model faces the VehicleBody3D node's local +Z direction.
	var forward := global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var forward_speed := linear_velocity.dot(forward)

	engine_force = 0.0
	brake = 0.0
	steering = 0.0

	if throttle > 0.0:
		sleeping = false
		forward_speed = minf(forward_speed + throttle * acceleration * delta, max_speed)
	elif braking > 0.0:
		if forward_speed > 0.0:
			forward_speed = move_toward(forward_speed, 0.0, braking * brake_deceleration * delta)
		else:
			forward_speed = maxf(forward_speed - braking * acceleration * delta, -reverse_speed)

	var speed_factor := clampf(absf(forward_speed) / 3.0, 0.0, 1.0)
	var turn_rate := -steering_input * signf(forward_speed) * max_yaw_speed * speed_factor
	global_rotation.y += turn_rate * delta

	forward = global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	linear_velocity = Vector3(forward.x * forward_speed, linear_velocity.y, forward.z * forward_speed)
	angular_velocity = Vector3.ZERO

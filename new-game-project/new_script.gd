extends VehicleBody3D

const ENGINE_SILENT_DB := -60.0
const ENGINE_VOLUME_FADE_SPEED := 75.0
const OUT_OF_BOUNDS_Y := -10.0

@export var acceleration := 12.0
@export var brake_deceleration := 24.0
@export var max_speed := 35.0
@export var reverse_speed := 12.0
@export var max_yaw_speed := 1.2
@export var collision_sound_min_speed := 8.0

@onready var camera_one: Camera3D = $Camera3D
@onready var camera_two: Camera3D = $Camera3D2
@onready var engine_audio: AudioStreamPlayer = $EngineAudio
@onready var crash_audio: AudioStreamPlayer3D = $CrashAudio

var using_second_camera := false
var collision_sound_cooldown := 0.0
var reset_requested := false

func _ready() -> void:
	camera_one.make_current()
	engine_audio.volume_db = ENGINE_SILENT_DB
	body_entered.connect(_on_body_entered)

func _process(_delta: float) -> void:
	if not reset_requested and global_position.y < OUT_OF_BOUNDS_Y:
		reset_requested = true
		call_deferred("_reload_race_scene")

func _reload_race_scene() -> void:
	var error := get_tree().reload_current_scene()
	if error != OK:
		push_error("Could not reset the race scene. Error code: " + str(error))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
		using_second_camera = not using_second_camera
		if using_second_camera:
			camera_two.make_current()
		else:
			camera_one.make_current()

func _physics_process(delta: float) -> void:
	collision_sound_cooldown = maxf(collision_sound_cooldown - delta, 0.0)
	var throttle := Input.get_action_strength("accelerate")
	var braking := Input.get_action_strength("brake")
	var steering_input := Input.get_axis("steer_left", "steer_right")

	var forward := global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var forward_speed := linear_velocity.dot(forward)
	var vertical_speed := linear_velocity.y
	engine_force = 0.0
	brake = 0.0
	steering = 0.0

	var lateral_velocity := linear_velocity - forward * forward_speed
	lateral_velocity.y = 0.0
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
	linear_velocity = (
		forward * forward_speed
		+ lateral_velocity.move_toward(Vector3.ZERO, 3.0 * delta)
		+ Vector3.UP * vertical_speed
	)
	var engine_speed_factor := clampf(absf(forward_speed) / max_speed, 0.0, 1.0)
	var is_moving := absf(forward_speed) > 0.25
	if is_moving:
		if not engine_audio.playing:
			engine_audio.play()
		var target_pitch := lerpf(0.8, 1.65, engine_speed_factor)
		engine_audio.pitch_scale = move_toward(engine_audio.pitch_scale, target_pitch, 2.0 * delta)
	var target_volume_db := ENGINE_SILENT_DB
	if is_moving:
		target_volume_db = lerpf(-15.0, -2.0, engine_speed_factor)
	engine_audio.volume_db = move_toward(
		engine_audio.volume_db,
		target_volume_db,
		ENGINE_VOLUME_FADE_SPEED * delta
	)
	if not is_moving and engine_audio.playing and engine_audio.volume_db <= ENGINE_SILENT_DB:
		engine_audio.stop()

func _on_body_entered(_body: Node) -> void:
	if collision_sound_cooldown > 0.0 or linear_velocity.length() < collision_sound_min_speed:
		return
	crash_audio.play()
	collision_sound_cooldown = 0.7

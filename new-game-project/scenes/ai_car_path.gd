extends PathFollow3D

@export var speed := 14.0

enum RaceState { WAITING, COUNTDOWN, RACING, FINISHED }

@onready var player_car: VehicleBody3D = $"../../VehicleBody3D"
@onready var countdown_label: Label = $"../../RaceUI/CountdownCenter/CountdownLabel"

var race_state := RaceState.WAITING
var lap_length := 0.0
var distance_travelled := 0.0
var countdown_remaining := 0.0
var go_message_remaining := 0.0
var race_configured := false

func _ready() -> void:
	var track_path := get_parent() as Path3D
	if track_path == null or track_path.curve == null:
		push_error("AI car must be a PathFollow3D under a Path3D with a curve.")
		return

	lap_length = track_path.curve.get_baked_length()
	if lap_length <= 0.0:
		push_error("AI car path must have a non-empty closed curve.")
		return

	progress = track_path.curve.get_closest_offset(track_path.to_local(player_car.global_position))
	var player_side_offset := (player_car.global_position - global_position).dot(global_transform.basis.x)
	if absf(player_side_offset) < 0.1:
		h_offset = 2.2
	else:
		h_offset = player_side_offset - signf(player_side_offset) * 2.2
	player_car.set_physics_process(false)
	countdown_label.text = "Press Enter to start"
	race_configured = true

func _unhandled_input(event: InputEvent) -> void:
	if not race_configured or race_state != RaceState.WAITING:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			race_state = RaceState.COUNTDOWN
			countdown_remaining = 3.0
			countdown_label.text = "3"
			get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	match race_state:
		RaceState.COUNTDOWN:
			countdown_remaining -= delta
			if countdown_remaining <= 0.0:
				race_state = RaceState.RACING
				go_message_remaining = 0.75
				countdown_label.text = "GO!"
				player_car.set_physics_process(true)
			else:
				countdown_label.text = str(ceili(countdown_remaining))
		RaceState.RACING:
			go_message_remaining -= delta
			if go_message_remaining <= 0.0:
				countdown_label.text = ""

			var distance_left := lap_length - distance_travelled
			var distance_this_frame := speed * delta
			if distance_this_frame >= distance_left:
				progress += distance_left
				distance_travelled = lap_length
				race_state = RaceState.FINISHED
				countdown_label.text = "FINISH!"
			else:
				progress += distance_this_frame
				distance_travelled += distance_this_frame

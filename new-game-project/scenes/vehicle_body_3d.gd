extends VehicleBody3D

@export var engine_power := 1200.0
@export var brake_power := 60.0
@export var steering_limit := 0.45

func _physics_process(_delta: float) -> void:
	engine_force = Input.get_action_strength("accelerate") * engine_power
	brake = Input.get_action_strength("brake") * brake_power
	steering = Input.get_axis("steer_left", "steer_right") * steering_limit

extends Node2D

const GAS_TEXTURE: Texture2D = preload("res://gas.png")
const BRAKE_TEXTURE: Texture2D = preload("res://brake.png")

var active_touches: Dictionary = {}
var steering_value := 0.0

func _ready() -> void:
	get_viewport().size_changed.connect(queue_redraw)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if active_touches.has(event.index):
				return

			var control := _control_at(event.position)
			if control.is_empty() or (control == "wheel" and _has_touch_for("wheel")):
				return

			active_touches[event.index] = control
			if control == "wheel":
				_update_steering(event.position)
			_update_pedal_actions()
			get_viewport().set_input_as_handled()
		elif active_touches.has(event.index):
			var released_control: String = active_touches[event.index]
			active_touches.erase(event.index)
			if released_control == "wheel":
				_set_steering(0.0)
			_update_pedal_actions()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and active_touches.get(event.index, "") == "wheel":
		_update_steering(event.position)
		get_viewport().set_input_as_handled()

func _draw() -> void:
	var layout := _get_layout()
	var brake_tint := Color(1.0, 0.7, 0.7) if _has_touch_for("brake") else Color.WHITE
	var gas_tint := Color(0.7, 1.0, 0.7) if _has_touch_for("gas") else Color.WHITE
	draw_texture_rect(BRAKE_TEXTURE, layout["brake_rect"], false, brake_tint)
	draw_texture_rect(GAS_TEXTURE, layout["gas_rect"], false, gas_tint)

	var center: Vector2 = layout["wheel_center"]
	var radius: float = layout["wheel_radius"]
	var wheel_angle := steering_value * deg_to_rad(55.0)
	draw_circle(center + Vector2(0.0, 5.0), radius + 5.0, Color(0.0, 0.0, 0.0, 0.25))
	draw_arc(center, radius, 0.0, TAU, 64, Color("#17191d"), radius * 0.2, true)
	draw_arc(center, radius * 0.9, 0.0, TAU, 64, Color("#858b92"), 3.0, true)

	for base_angle in [-PI / 2.0, PI / 6.0, 5.0 * PI / 6.0]:
		var direction := Vector2(cos(base_angle + wheel_angle), sin(base_angle + wheel_angle))
		draw_line(center, center + direction * radius * 0.76, Color("#727981"), radius * 0.12, true)

	var marker_direction := Vector2(cos(-PI / 2.0 + wheel_angle), sin(-PI / 2.0 + wheel_angle))
	draw_line(center + marker_direction * radius * 0.82, center + marker_direction * radius * 1.03, Color("#ec2525"), 8.0, true)
	draw_circle(center, radius * 0.25, Color("#343940"))
	draw_circle(center, radius * 0.16, Color("#555c64"))

func _get_layout() -> Dictionary:
	var viewport_size := get_viewport_rect().size
	var pedal_height := minf(viewport_size.y * 0.30, 210.0)
	var gas_size := GAS_TEXTURE.get_size()
	var pedal_width := pedal_height * float(gas_size.x) / float(gas_size.y)
	var edge_margin := maxf(viewport_size.x * 0.04, 16.0)
	var bottom_margin := maxf(viewport_size.y * 0.06, 16.0)
	var pedal_y := viewport_size.y - bottom_margin - pedal_height
	var brake_rect := Rect2(Vector2(edge_margin, pedal_y), Vector2(pedal_width, pedal_height))
	var gas_rect := Rect2(
		Vector2(edge_margin + pedal_width + edge_margin, pedal_y),
		Vector2(pedal_width, pedal_height)
	)
	var wheel_radius := minf(viewport_size.y * 0.15, 120.0)
	var wheel_margin := maxf(viewport_size.x * 0.08, 16.0)
	var wheel_center := Vector2(
		viewport_size.x - wheel_margin - wheel_radius,
		viewport_size.y - bottom_margin - wheel_radius
	)
	return {
		"brake_rect": brake_rect,
		"gas_rect": gas_rect,
		"wheel_center": wheel_center,
		"wheel_radius": wheel_radius,
	}

func _control_at(position: Vector2) -> String:
	var layout := _get_layout()
	if layout["brake_rect"].has_point(position):
		return "brake"
	if layout["gas_rect"].has_point(position):
		return "gas"
	if position.distance_to(layout["wheel_center"]) <= layout["wheel_radius"] * 1.12:
		return "wheel"
	return ""

func _update_steering(position: Vector2) -> void:
	var layout := _get_layout()
	var center: Vector2 = layout["wheel_center"]
	var radius: float = layout["wheel_radius"]
	_set_steering(clampf((position.x - center.x) / (radius * 0.72), -1.0, 1.0))

func _set_steering(value: float) -> void:
	steering_value = value
	Input.action_release("steer_left")
	Input.action_release("steer_right")
	if value < -0.02:
		Input.action_press("steer_left", -value)
	elif value > 0.02:
		Input.action_press("steer_right", value)
	queue_redraw()

func _update_pedal_actions() -> void:
	if _has_touch_for("gas"):
		Input.action_press("accelerate")
	else:
		Input.action_release("accelerate")
	if _has_touch_for("brake"):
		Input.action_press("brake")
	else:
		Input.action_release("brake")
	queue_redraw()

func _has_touch_for(control: String) -> bool:
	return active_touches.values().has(control)

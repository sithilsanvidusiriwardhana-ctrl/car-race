extends Node

@export var camera_1: Camera3D
@export var camera_2: Camera3D

func _ready():
	camera_1.make_current()

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C:
			if camera_1.current:
				camera_2.make_current()
			else:
				camera_1.make_current()

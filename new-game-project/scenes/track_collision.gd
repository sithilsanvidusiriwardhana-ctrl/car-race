extends Node3D

const COLLISION_MESH_NAMES := [
	"Road",
	"Curb_Left",
	"Curb_Right",
	"Wall_Inner",
	"Wall_Outer",
]

func _ready() -> void:
	for mesh_name in COLLISION_MESH_NAMES:
		var mesh_instance := find_child(mesh_name, true, false) as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			push_error("Track collision mesh not found: " + mesh_name)
			continue

		var body := StaticBody3D.new()
		body.name = mesh_name + "_StaticBody3D"
		add_child(body)
		body.global_transform = mesh_instance.global_transform

		var collision := CollisionShape3D.new()
		var mesh_shape := mesh_instance.mesh.create_trimesh_shape()
		mesh_shape.backface_collision = true
		collision.shape = mesh_shape
		body.add_child(collision)

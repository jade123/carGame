extends Node3D

var target
var follow_distance := 9.0
var follow_height := 5.2
var camera

func _ready():
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.fov = 62.0
	camera.current = true
	add_child(camera)

func _process(delta):
	if not target:
		return
	var desired = target.global_position + target.global_transform.basis.z * follow_distance + Vector3.UP * follow_height
	global_position = global_position.lerp(desired, 1.0 - exp(-delta * 7.0))
	look_at(target.global_position + Vector3.UP * 1.1, Vector3.UP)

extends Node3D

const Checkpoint = preload("res://scripts/Checkpoint.gd")

const ROAD_WIDTH := 10.0
const ROAD_THICKNESS := 0.18
const WALL_HEIGHT := 1.1
const WALL_WIDTH := 0.35

var waypoints = []
var spawn_points = []
var spawn_rotations = []
var item_spawn_points = []
var checkpoints = []

func build_track():
	waypoints = _make_oval_points(34.0, 22.0, 24)
	_build_ground()
	_build_road()
	_build_walls()
	_build_checkpoints()
	_build_spawn_points()
	_build_item_points()
	_build_decorations()

func _make_oval_points(radius_x: float, radius_z: float, count: int) -> Array:
	var points := []
	for i in range(count):
		var angle := TAU * float(i) / float(count)
		points.append(Vector3(sin(angle) * radius_x, 0.08, cos(angle) * radius_z))
	return points

func _build_ground():
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(95, 70)
	var ground := MeshInstance3D.new()
	ground.name = "Grass"
	ground.mesh = mesh
	ground.material_override = _material(Color(0.18, 0.62, 0.26))
	add_child(ground)

	var body := StaticBody3D.new()
	body.name = "GroundCollision"
	add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(95, 0.2, 70)
	shape.shape = box
	shape.position.y = -0.11
	body.add_child(shape)

func _build_road():
	for i in range(waypoints.size()):
		var a = waypoints[i]
		var b = waypoints[(i + 1) % waypoints.size()]
		_add_segment("Road%02d" % i, a, b, ROAD_WIDTH, ROAD_THICKNESS, Color(0.18, 0.19, 0.22), 0.0)

func _build_walls():
	for i in range(waypoints.size()):
		var a = waypoints[i]
		var b = waypoints[(i + 1) % waypoints.size()]
		var forward = (b - a).normalized()
		var side = Vector3(forward.z, 0.0, -forward.x)
		_add_segment("OuterRail%02d" % i, a + side * (ROAD_WIDTH * 0.58), b + side * (ROAD_WIDTH * 0.58), WALL_WIDTH, WALL_HEIGHT, Color(0.95, 0.95, 1.0), WALL_HEIGHT * 0.5)
		_add_segment("InnerRail%02d" % i, a - side * (ROAD_WIDTH * 0.58), b - side * (ROAD_WIDTH * 0.58), WALL_WIDTH, WALL_HEIGHT, Color(0.95, 0.95, 1.0), WALL_HEIGHT * 0.5)

func _build_checkpoints():
	var checkpoint_waypoints = [0, 6, 12, 18]
	for i in range(checkpoint_waypoints.size()):
		var point_index = checkpoint_waypoints[i]
		var marker = Checkpoint.new()
		marker.name = "Checkpoint%02d" % i
		marker.checkpoint_index = i
		add_child(marker)
		marker.global_position = waypoints[point_index] + Vector3.UP * 1.0
		var next_point = waypoints[(point_index + 1) % waypoints.size()]
		var delta = next_point - waypoints[point_index]
		marker.global_rotation.y = atan2(delta.x, delta.z)
		marker.build(ROAD_WIDTH + 1.5)
		checkpoints.append(marker)

func _build_spawn_points():
	var base = waypoints[23]
	var next_point = waypoints[0]
	var forward = (next_point - base).normalized()
	var side = Vector3(forward.z, 0.0, -forward.x)
	var lane_offsets = [-3.0, -1.0, 1.0, 3.0]
	for i in range(4):
		spawn_points.append(base - forward * (2.0 + i * 2.3) + side * lane_offsets[i] + Vector3.UP * 0.55)
		spawn_rotations.append(atan2(-forward.x, -forward.z))

func _build_item_points():
	var indices = [3, 8, 15, 20]
	for idx in indices:
		item_spawn_points.append(waypoints[idx] + Vector3.UP * 0.65)

func _build_decorations():
	_add_finish_gate()
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := Vector3(sin(angle) * 44.0, 0.0, cos(angle) * 31.0)
		_add_box("Banner%02d" % i, pos + Vector3.UP * 1.5, Vector3(3.0, 2.0, 0.2), Color(0.95, 0.72, 0.18))

func _add_finish_gate():
	var pos = waypoints[0]
	_add_box("FinishLine", pos + Vector3.UP * 0.02, Vector3(ROAD_WIDTH, 0.06, 1.2), Color(1.0, 1.0, 1.0))
	_add_box("FinishArchLeft", pos + Vector3(-ROAD_WIDTH * 0.58, 2.0, 0.0), Vector3(0.35, 4.0, 0.35), Color(0.14, 0.32, 0.8))
	_add_box("FinishArchRight", pos + Vector3(ROAD_WIDTH * 0.58, 2.0, 0.0), Vector3(0.35, 4.0, 0.35), Color(0.14, 0.32, 0.8))
	_add_box("FinishArchTop", pos + Vector3(0.0, 4.0, 0.0), Vector3(ROAD_WIDTH + 1.5, 0.35, 0.35), Color(0.14, 0.32, 0.8))

func _add_segment(node_name: String, a: Vector3, b: Vector3, width: float, height: float, color: Color, y_offset: float):
	var delta = b - a
	var length = delta.length()
	var body := StaticBody3D.new()
	body.name = node_name
	add_child(body)
	body.global_position = (a + b) * 0.5 + Vector3.UP * y_offset
	body.global_rotation.y = atan2(delta.x, delta.z)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, height, length + 0.7)
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(color)
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collision.shape = shape
	body.add_child(collision)

func _add_box(node_name: String, pos: Vector3, size: Vector3, color: Color):
	var body := StaticBody3D.new()
	body.name = node_name
	add_child(body)
	body.global_position = pos

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(color)
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.82
	return mat

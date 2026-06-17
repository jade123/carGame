extends Area3D

var manager
var mesh_instance
var available := true

func setup(item_manager, position: Vector3):
	manager = item_manager
	global_position = position
	collision_layer = 0
	collision_mask = 2
	monitoring = true

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.5, 1.5, 1.5)
	shape.shape = box
	add_child(shape)

	mesh_instance = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.1, 1.1, 1.1)
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(Color(0.1, 0.55, 1.0))
	add_child(mesh_instance)

	body_entered.connect(_on_body_entered)

func _process(delta):
	if available and mesh_instance:
		mesh_instance.rotation.y += delta * 2.8
		mesh_instance.rotation.x += delta * 1.3

func set_available(value: bool):
	available = value
	monitoring = value
	visible = value

func _on_body_entered(body):
	if available and body.has_method("is_race_vehicle") and body.is_race_vehicle():
		manager.collect_item(body, self)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.35
	return mat

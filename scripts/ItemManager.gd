extends Node3D

const ItemPickup = preload("res://scripts/ItemPickup.gd")

var item_types = ["boost", "shield", "rocket", "oil"]
var vehicles = []
var pickups = []

func setup(spawn_points: Array, race_vehicles: Array):
	vehicles = race_vehicles
	for point in spawn_points:
		var pickup = ItemPickup.new()
		add_child(pickup)
		pickup.setup(self, point)
		pickups.append(pickup)

func collect_item(vehicle, pickup):
	if vehicle.inventory_item != "":
		return
	var item_id = item_types.pick_random()
	if vehicle.give_item(item_id):
		pickup.set_available(false)
		await get_tree().create_timer(4.0).timeout
		if is_instance_valid(pickup):
			pickup.set_available(true)

func use_item(vehicle):
	if vehicle.inventory_item == "":
		return
	var item_id = vehicle.consume_item()
	match item_id:
		"boost":
			vehicle.apply_boost(2.0)
		"shield":
			vehicle.apply_shield(5.0)
		"rocket":
			_fire_rocket(vehicle)
		"oil":
			_drop_oil(vehicle)

func _fire_rocket(source):
	var target = _find_target_ahead(source)
	if target:
		target.spin_out()

func _find_target_ahead(source):
	var best = null
	var best_distance := 9999.0
	for vehicle in vehicles:
		if vehicle == source:
			continue
		var to_vehicle = vehicle.global_position - source.global_position
		var forward = -source.global_transform.basis.z
		var ahead = forward.dot(to_vehicle.normalized())
		var distance = to_vehicle.length()
		if ahead > 0.35 and distance < best_distance and distance < 36.0:
			best = vehicle
			best_distance = distance
	return best

func _drop_oil(source):
	var trap := Area3D.new()
	trap.name = "OilTrap"
	trap.collision_layer = 0
	trap.collision_mask = 2
	add_child(trap)
	trap.global_position = source.global_position + source.global_transform.basis.z * 2.5 + Vector3.UP * 0.1

	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 1.2
	cylinder.height = 0.25
	shape.shape = cylinder
	trap.add_child(shape)

	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.2
	mesh.bottom_radius = 1.2
	mesh.height = 0.06
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(Color(0.03, 0.025, 0.02, 0.85))
	trap.add_child(mesh_instance)

	trap.body_entered.connect(func(body):
		if body != source and body.has_method("spin_out"):
			body.spin_out()
			trap.queue_free()
	)
	await get_tree().create_timer(8.0).timeout
	if is_instance_valid(trap):
		trap.queue_free()

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	return mat

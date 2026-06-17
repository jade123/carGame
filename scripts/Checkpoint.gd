extends Area3D

signal vehicle_entered(vehicle, checkpoint_index)

var checkpoint_index := 0

func build(width: float):
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width, 3.0, 1.2)
	shape.shape = box
	add_child(shape)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.has_method("is_race_vehicle") and body.is_race_vehicle():
		vehicle_entered.emit(body, checkpoint_index)

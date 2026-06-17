extends "res://scripts/VehicleController.gd"
class_name AIController

var waypoints = []
var target_index := 0
var item_think_timer := 0.0

func setup_ai(color: Color, label: String, race_waypoints: Array):
	super.setup_ai(color, label, race_waypoints)
	waypoints = race_waypoints

func get_drive_input(delta) -> Dictionary:
	if waypoints.is_empty():
		return {"steer": 0.0, "throttle": 1.0, "brake": false, "drift": false, "boost": false}

	var target = waypoints[target_index]
	var distance = global_position.distance_to(target)
	if distance < 5.5:
		target_index = (target_index + 1) % waypoints.size()
		target = waypoints[target_index]

	var local_target = global_transform.affine_inverse() * target
	var steer = clamp(local_target.x / 7.0, -1.0, 1.0)
	var brake = abs(steer) > 0.8 and speed > 22.0
	var drifting = abs(steer) > 0.55 and speed > 13.0

	item_think_timer -= delta
	if item_think_timer <= 0.0:
		item_think_timer = randf_range(1.4, 3.4)
		if inventory_item != "":
			request_use_item()

	return {
		"steer": steer,
		"throttle": 1.0,
		"brake": brake,
		"drift": drifting,
		"boost": drift_charge > 60.0
	}

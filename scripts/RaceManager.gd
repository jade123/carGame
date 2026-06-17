extends Node

signal countdown_changed(value)
signal race_finished(winner)

var vehicles = []
var player
var checkpoints = []
var total_laps := 2
var hud
var state := "waiting"
var countdown := 3.0
var elapsed := 0.0
var progress = {}
var finish_order = []

func setup(race_vehicles: Array, player_vehicle, race_checkpoints: Array, laps: int):
	vehicles = race_vehicles
	player = player_vehicle
	checkpoints = race_checkpoints
	total_laps = laps
	for vehicle in vehicles:
		progress[vehicle] = {
			"score": 0,
			"next": 1,
			"finished": false,
			"finish_time": 0.0
		}
	for checkpoint in checkpoints:
		checkpoint.vehicle_entered.connect(_on_checkpoint_entered)

func start_countdown():
	state = "countdown"
	countdown = 3.0
	for vehicle in vehicles:
		vehicle.controls_enabled = false

func _process(delta):
	if state == "countdown":
		countdown -= delta
		countdown_changed.emit(ceil(countdown))
		if hud:
			hud.update_race_info()
		if countdown <= 0.0:
			_start_race()
	elif state == "running":
		elapsed += delta
		if hud:
			hud.update_race_info()

func _start_race():
	state = "running"
	elapsed = 0.0
	for vehicle in vehicles:
		vehicle.controls_enabled = true
	if hud:
		hud.show_go()

func _on_checkpoint_entered(vehicle, checkpoint_index: int):
	if state != "running" or not progress.has(vehicle):
		return
	var data = progress[vehicle]
	if data["finished"]:
		return
	if checkpoint_index != data["next"]:
		return

	data["score"] += 1
	data["next"] = (data["next"] + 1) % checkpoints.size()
	vehicle.lap = int(data["score"] / checkpoints.size())

	if data["score"] >= total_laps * checkpoints.size():
		_finish_vehicle(vehicle)

func _finish_vehicle(vehicle):
	var data = progress[vehicle]
	data["finished"] = true
	data["finish_time"] = elapsed
	vehicle.controls_enabled = false
	finish_order.append(vehicle)
	if finish_order.size() == 1:
		race_finished.emit(vehicle)
	if vehicle == player:
		state = "finished"
		if hud:
			hud.show_result(get_vehicle_place(player), elapsed)

func get_player_lap() -> int:
	if not progress.has(player):
		return 1
	return clamp(int(progress[player]["score"] / checkpoints.size()) + 1, 1, total_laps)

func get_vehicle_place(vehicle) -> int:
	var sorted = vehicles.duplicate()
	sorted.sort_custom(func(a, b): return _is_ahead(a, b))
	return sorted.find(vehicle) + 1

func _is_ahead(a, b) -> bool:
	var pa = progress[a]
	var pb = progress[b]
	if pa["finished"] != pb["finished"]:
		return pa["finished"]
	if pa["score"] != pb["score"]:
		return pa["score"] > pb["score"]
	var next_a = checkpoints[pa["next"]].global_position
	var next_b = checkpoints[pb["next"]].global_position
	return a.global_position.distance_to(next_a) < b.global_position.distance_to(next_b)

func get_time_text() -> String:
	var minutes := int(floor(elapsed / 60.0))
	var seconds := int(elapsed) % 60
	var centiseconds := int((elapsed - floor(elapsed)) * 100.0)
	return "%02d:%02d.%02d" % [minutes, seconds, centiseconds]

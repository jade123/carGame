extends Node3D

const TrackBuilder = preload("res://scripts/TrackBuilder.gd")
const VehicleController = preload("res://scripts/VehicleController.gd")
const AIController = preload("res://scripts/AIController.gd")
const RaceManager = preload("res://scripts/RaceManager.gd")
const ItemManager = preload("res://scripts/ItemManager.gd")
const HUDController = preload("res://scripts/HUDController.gd")
const CameraRig = preload("res://scripts/CameraRig.gd")

var track
var player
var ai_vehicles = []
var race_manager
var item_manager
var hud

func _ready():
	_build_world()
	_build_race_systems()

func _build_world():
	var world := Node3D.new()
	world.name = "World"
	add_child(world)

	track = TrackBuilder.new()
	track.name = "Track"
	world.add_child(track)
	track.build_track()

	var entities := Node3D.new()
	entities.name = "Entities"
	world.add_child(entities)

	player = VehicleController.new()
	player.name = "Player"
	player.setup_player(Color(1.0, 0.36, 0.12), "You")
	entities.add_child(player)
	player.global_position = track.spawn_points[0]
	player.global_rotation.y = track.spawn_rotations[0]

	var ai_colors = [
		Color(0.22, 0.58, 1.0),
		Color(0.95, 0.82, 0.15),
		Color(0.28, 0.85, 0.34)
	]
	for i in range(3):
		var ai = AIController.new()
		ai.name = "Rival%02d" % (i + 1)
		ai.setup_ai(ai_colors[i], "AI %d" % (i + 1), track.waypoints)
		entities.add_child(ai)
		ai.global_position = track.spawn_points[i + 1]
		ai.global_rotation.y = track.spawn_rotations[i + 1]
		ai_vehicles.append(ai)

	var camera_rig = CameraRig.new()
	camera_rig.name = "CameraRig"
	camera_rig.target = player
	add_child(camera_rig)

func _build_race_systems():
	race_manager = RaceManager.new()
	race_manager.name = "RaceManager"
	add_child(race_manager)

	item_manager = ItemManager.new()
	item_manager.name = "ItemManager"
	add_child(item_manager)

	hud = HUDController.new()
	hud.name = "UI"
	add_child(hud)

	var vehicles = [player]
	vehicles.append_array(ai_vehicles)

	for vehicle in vehicles:
		vehicle.controls_enabled = false
		vehicle.item_use_requested.connect(item_manager.use_item)

	item_manager.setup(track.item_spawn_points, vehicles)
	race_manager.setup(vehicles, player, track.checkpoints, 2)
	hud.setup(player, race_manager, item_manager)
	race_manager.hud = hud
	player.item_changed.connect(hud.set_item)
	race_manager.start_countdown()

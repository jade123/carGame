extends CharacterBody3D
class_name VehicleController

signal item_changed(item_id)
signal item_use_requested(vehicle)

const GRAVITY := 24.0
const ACCELERATION := 26.0
const BRAKE_POWER := 36.0
const DRAG := 5.5
const BASE_TOP_SPEED := 31.0
const BOOST_TOP_SPEED := 43.0
const TURN_SPEED := 2.25
const DRIFT_TURN_BONUS := 1.45

var display_name := "Kart"
var controls_enabled := true
var is_player := false
var body_color := Color(1.0, 0.35, 0.1)
var speed := 0.0
var boost_timer := 0.0
var shield_timer := 0.0
var spin_timer := 0.0
var drift_charge := 0.0
var inventory_item := ""
var ui_steer := 0.0
var ui_drift := false
var ui_boost := false
var lap := 0

func setup_player(color: Color, label: String):
	is_player = true
	body_color = color
	display_name = label

func setup_ai(color: Color, label: String, _waypoints: Array):
	is_player = false
	body_color = color
	display_name = label

func _ready():
	collision_layer = 2
	collision_mask = 1
	_build_placeholder_kart()

func is_race_vehicle() -> bool:
	return true

func _physics_process(delta):
	_update_timers(delta)
	if not controls_enabled:
		_apply_idle(delta)
		return

	var drive = get_drive_input(delta)
	_apply_drive(delta, drive)

func get_drive_input(_delta) -> Dictionary:
	var steer = ui_steer
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		steer -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		steer += 1.0

	var throttle := 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		throttle = 0.0

	var brake := Input.is_key_pressed(KEY_SPACE)
	var drifting := ui_drift or Input.is_key_pressed(KEY_SHIFT)
	var boosting := ui_boost or Input.is_key_pressed(KEY_E)
	return {
		"steer": clamp(steer, -1.0, 1.0),
		"throttle": throttle,
		"brake": brake,
		"drift": drifting,
		"boost": boosting
	}

func _apply_drive(delta: float, drive: Dictionary):
	var top_speed = BOOST_TOP_SPEED if boost_timer > 0.0 else BASE_TOP_SPEED
	if drive["boost"] and boost_timer <= 0.0 and drift_charge >= 35.0:
		boost_timer = 1.25
		drift_charge = 0.0

	if drive["throttle"] > 0.1:
		speed += ACCELERATION * drive["throttle"] * delta
	elif abs(speed) > 0.1:
		speed = move_toward(speed, 0.0, DRAG * delta)

	if drive["brake"]:
		speed -= BRAKE_POWER * delta

	speed = clamp(speed, -9.0, top_speed)

	var moving_factor = clamp(abs(speed) / BASE_TOP_SPEED, 0.0, 1.0)
	var drift_multiplier = DRIFT_TURN_BONUS if drive["drift"] and abs(speed) > 8.0 else 1.0
	rotation.y -= drive["steer"] * TURN_SPEED * drift_multiplier * moving_factor * delta

	if drive["drift"] and abs(speed) > 10.0 and abs(drive["steer"]) > 0.2:
		drift_charge = clamp(drift_charge + 30.0 * delta, 0.0, 100.0)

	if spin_timer > 0.0:
		rotation.y += 9.0 * delta
		speed = min(speed, 8.0)

	velocity.x = -global_transform.basis.z.x * speed
	velocity.z = -global_transform.basis.z.z * speed
	velocity.y -= GRAVITY * delta
	move_and_slide()

	if is_on_floor():
		velocity.y = 0.0

func _apply_idle(delta: float):
	speed = move_toward(speed, 0.0, DRAG * delta)
	velocity.x = -global_transform.basis.z.x * speed
	velocity.z = -global_transform.basis.z.z * speed
	velocity.y -= GRAVITY * delta
	move_and_slide()

func _update_timers(delta: float):
	boost_timer = max(boost_timer - delta, 0.0)
	shield_timer = max(shield_timer - delta, 0.0)
	spin_timer = max(spin_timer - delta, 0.0)

func set_ui_steer(value: float):
	ui_steer = value

func set_ui_drift(value: bool):
	ui_drift = value

func set_ui_boost(value: bool):
	ui_boost = value

func request_use_item():
	item_use_requested.emit(self)

func give_item(item_id: String) -> bool:
	if inventory_item != "":
		return false
	inventory_item = item_id
	item_changed.emit(inventory_item)
	return true

func consume_item() -> String:
	var item_id = inventory_item
	inventory_item = ""
	item_changed.emit(inventory_item)
	return item_id

func apply_boost(duration := 1.7):
	boost_timer = max(boost_timer, duration)
	speed = max(speed, BASE_TOP_SPEED * 0.7)

func apply_shield(duration := 4.0):
	shield_timer = max(shield_timer, duration)

func spin_out():
	if shield_timer > 0.0:
		shield_timer = 0.0
		return
	spin_timer = 1.2
	speed *= 0.35

func _build_placeholder_kart():
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.4, 0.8, 2.1)
	collision.shape = box
	collision.position.y = 0.45
	add_child(collision)

	var body_mesh := MeshInstance3D.new()
	body_mesh.name = "Body"
	var body_box := BoxMesh.new()
	body_box.size = Vector3(1.45, 0.55, 2.0)
	body_mesh.mesh = body_box
	body_mesh.position.y = 0.55
	body_mesh.material_override = _material(body_color)
	add_child(body_mesh)

	var nose := MeshInstance3D.new()
	nose.name = "Nose"
	var nose_box := BoxMesh.new()
	nose_box.size = Vector3(1.15, 0.28, 0.75)
	nose.mesh = nose_box
	nose.position = Vector3(0, 0.65, -1.05)
	nose.material_override = _material(body_color.lightened(0.18))
	add_child(nose)

	for x in [-0.82, 0.82]:
		for z in [-0.72, 0.72]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.28
			wheel_mesh.bottom_radius = 0.28
			wheel_mesh.height = 0.25
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(x, 0.28, z)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = _material(Color(0.04, 0.045, 0.05))
			add_child(wheel)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.7
	return mat

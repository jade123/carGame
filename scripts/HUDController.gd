extends CanvasLayer

var player
var race_manager
var item_manager
var speed_label
var lap_label
var place_label
var timer_label
var countdown_label
var item_label
var result_panel
var root

func setup(player_vehicle, manager, items):
	player = player_vehicle
	race_manager = manager
	item_manager = items
	_build_ui()
	update_race_info()

func _process(_delta):
	if player and speed_label:
		speed_label.text = "%03d km/h" % int(abs(player.speed) * 3.6)

func update_race_info():
	if not race_manager:
		return
	lap_label.text = "LAP %d/%d" % [race_manager.get_player_lap(), race_manager.total_laps]
	place_label.text = "POS %d/%d" % [race_manager.get_vehicle_place(player), race_manager.vehicles.size()]
	timer_label.text = race_manager.get_time_text()
	if race_manager.state == "countdown":
		countdown_label.visible = true
		countdown_label.text = str(max(1, int(ceil(race_manager.countdown))))

func show_go():
	countdown_label.visible = true
	countdown_label.text = "GO"
	await get_tree().create_timer(0.8).timeout
	if is_instance_valid(countdown_label):
		countdown_label.visible = false

func show_result(place: int, _time_value: float):
	result_panel.visible = true
	var label = result_panel.get_node("ResultText")
	label.text = "FINISH\nPLACE %d\nTIME %s" % [place, race_manager.get_time_text()]

func set_item(item_id: String):
	if item_id == "":
		item_label.text = "ITEM"
	else:
		item_label.text = item_id.to_upper()

func _build_ui():
	root = Control.new()
	root.name = "HUDRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var top_bar := Panel.new()
	top_bar.position = Vector2(18, 14)
	top_bar.size = Vector2(420, 96)
	root.add_child(top_bar)

	speed_label = _label("000 km/h", Vector2(20, 18), 28)
	top_bar.add_child(speed_label)
	lap_label = _label("LAP 1/2", Vector2(190, 16), 22)
	top_bar.add_child(lap_label)
	place_label = _label("POS 1/4", Vector2(190, 50), 22)
	top_bar.add_child(place_label)
	timer_label = _label("00:00.00", Vector2(20, 54), 22)
	top_bar.add_child(timer_label)

	var minimap := Panel.new()
	minimap.position = Vector2(1080, 18)
	minimap.size = Vector2(170, 116)
	root.add_child(minimap)
	var mini_text = _label("MAP", Vector2(56, 42), 24)
	minimap.add_child(mini_text)

	countdown_label = _label("3", Vector2(0, 0), 86)
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	countdown_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(countdown_label)

	_build_left_controls()
	_build_right_controls()
	_build_result_panel()

func _build_left_controls():
	var left := Button.new()
	left.text = "<"
	left.position = Vector2(36, 548)
	left.size = Vector2(118, 118)
	root.add_child(left)
	left.button_down.connect(func(): player.set_ui_steer(-1.0))
	left.button_up.connect(func(): player.set_ui_steer(0.0))

	var right := Button.new()
	right.text = ">"
	right.position = Vector2(166, 548)
	right.size = Vector2(118, 118)
	root.add_child(right)
	right.button_down.connect(func(): player.set_ui_steer(1.0))
	right.button_up.connect(func(): player.set_ui_steer(0.0))

func _build_right_controls():
	var drift := Button.new()
	drift.text = "DRIFT"
	drift.position = Vector2(1040, 520)
	drift.size = Vector2(120, 72)
	root.add_child(drift)
	drift.button_down.connect(func(): player.set_ui_drift(true))
	drift.button_up.connect(func(): player.set_ui_drift(false))

	var boost := Button.new()
	boost.text = "BOOST"
	boost.position = Vector2(1168, 520)
	boost.size = Vector2(92, 72)
	root.add_child(boost)
	boost.button_down.connect(func(): player.set_ui_boost(true))
	boost.button_up.connect(func(): player.set_ui_boost(false))

	var item := Button.new()
	item.position = Vector2(1080, 604)
	item.size = Vector2(180, 76)
	item_label = Label.new()
	item_label.text = "ITEM"
	item_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	item.add_child(item_label)
	root.add_child(item)
	item.pressed.connect(func(): item_manager.use_item(player))

func _build_result_panel():
	result_panel = Panel.new()
	result_panel.position = Vector2(450, 210)
	result_panel.size = Vector2(380, 260)
	result_panel.visible = false
	root.add_child(result_panel)
	var label = _label("", Vector2(0, 0), 36)
	label.name = "ResultText"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_panel.add_child(label)

func _label(text: String, pos: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	return label

extends Node

const Body := preload("res://mods/hilux/body.gd")
const Truck := preload("res://mods/hilux/truck.gd")
const Bed := preload("res://mods/hilux/bed.gd")
const SCENE := "res://mods/hilux/vehicles/hilux.tscn"
const TITLE := "Toyota Hilux"


func _mod_init(hood, mod: Dictionary) -> void:
	var controls := {&"hilux_lift": KEY_U, &"hilux_front": KEY_J, &"hilux_rear": KEY_K,
		&"hilux_front_up": KEY_UP, &"hilux_front_down": KEY_DOWN,
		&"hilux_rear_up": KEY_RIGHT, &"hilux_rear_down": KEY_LEFT}
	for action in controls:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = controls[action]
			InputMap.action_add_event(action, key)

	# Keep the game's vehicle controller, inventory and network synchronizers.
	var truck = load("res://scenes/vehicles/base_van.tscn").instantiate()
	# Replacing a script resets its exported values. Retain the van tuning.
	var tuning := {}
	for prop in truck.get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.usage & PROPERTY_USAGE_STORAGE:
			tuning[prop.name] = truck.get(prop.name)
	truck.set_script(Truck)
	for field in tuning:
		truck.set(field, tuning[field])
	truck.name = "Hilux"
	# Our own copy: the van's is shared by every van.
	var sync = truck.get_node("Sync")
	sync.replication_config = sync.replication_config.duplicate()
	sync.replication_config.add_property(^".:net_stance")
	sync.replication_config.property_set_replication_mode(^".:net_stance",
		SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
	truck.display_name = TITLE
	truck.paint_path = ""
	truck.trunk_slots = 12
	truck.max_speed = 22.5
	truck.max_occupants = 4
	truck.all_wheel_drive = true
	truck.cabin_offset = Vector3(0, 1, 0.33) * Body.SIZE
	truck.cabin_size = Vector3(2, 1.4, 2.2) * Body.SIZE
	truck.seat_offset = Vector3(0.42, 0.74, 0.68) * Body.SIZE

	truck.get_node("Model").free()
	var model: Node3D = Body.new().build()
	model.name = "Model"
	truck.add_child(model)
	# The controller adopts Col_Chassis shapes and Wheel_* meshes on spawn.
	_hull(model, "Col_Chassis", Vector3(1.88, 0.72, 5.24), Vector3(0, 0.78, 0))
	_hull(model, "Col_ChassisCab", Vector3(1.72, 0.69, 2.15), Vector3(0, 1.47, 0.23))
	model.owner = truck
	for part in model.find_children("*", "", true, false):
		part.owner = truck

	var cargo = truck.get_node("CargoBay")
	cargo.set_script(Bed)
	cargo.position = Vector3(0, 1.30, -1.76) * Body.SIZE
	cargo.size = Vector3(1.4, 0.65, 1.54) * Body.SIZE
	cargo.open_faces = Bed.Face.TOP | Bed.Face.BACK
	cargo.entry_margin = 0.65
	truck.get_node("SpotLight3D4").position = Vector3(-0.69, 1.04, 2.67) * Body.SIZE
	truck.get_node("SpotLight3D5").position = Vector3(0.69, 1.04, 2.67) * Body.SIZE

	var packed := PackedScene.new()
	var result := packed.pack(truck)
	truck.free()
	if result != OK:
		hood.log_error("Could not pack Hilux scene", mod.id)
		return
	hood.replace_resource(SCENE, packed, mod.id)
	hood.vehicles.add_to_dealer({
		"id": &"hilux", "scene": SCENE, "name": TITLE, "price": 7200,
		"glyph": &"truck", "picture": hood.assets.texture("preview.png", mod.dir),
		"blurb": "GR Sport in Super White II (040). Hydraulics, 12 slots and an open cargo bed.",
	}, mod.id)


func _hull(model: Node3D, label: String, size: Vector3, center: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size * Body.SIZE
	var collider := CollisionShape3D.new()
	collider.name = label
	collider.shape = shape
	collider.position = center * Body.SIZE
	model.add_child(collider)

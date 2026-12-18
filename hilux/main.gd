extends Node

const Body := preload("res://mods/hilux/body.gd")
const Bed := preload("res://mods/hilux/bed.gd")
const SCENE := "res://mods/hilux/vehicles/hilux.tscn"
const TITLE := "Toyota Hilux"


func _mod_init(hood, mod: Dictionary) -> void:
	# Keep the game's vehicle controller, inventory and network synchronizers.
	var truck = load("res://scenes/vehicles/base_van.tscn").instantiate()
	truck.name = "Hilux"
	truck.display_name = TITLE
	truck.paint_path = ""
	truck.max_speed = 22.5
	truck.max_occupants = 4
	truck.all_wheel_drive = true
	truck.cabin_offset = Vector3(0, 1, 0.33)
	truck.cabin_size = Vector3(2, 1.4, 2.2)
	truck.seat_offset = Vector3(0.42, 0.74, 0.68)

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
	cargo.position = Vector3(0, 1.30, -1.76)
	cargo.size = Vector3(1.4, 0.65, 1.54)
	cargo.open_faces = 1 # Top
	truck.get_node("SpotLight3D4").position = Vector3(-0.69, 1.04, 2.67)
	truck.get_node("SpotLight3D5").position = Vector3(0.69, 1.04, 2.67)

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
		"blurb": "GR Sport in Super White II (040). Open bed counts as a van for cargo.",
	}, mod.id)


func _hull(model: Node3D, label: String, size: Vector3, center: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.name = label
	collider.shape = shape
	collider.position = center
	model.add_child(collider)

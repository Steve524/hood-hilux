extends "res://scripts/vehicles/vehicle.gd"

const Locker := preload("res://mods/hilux/locker.gd")
const SIZE := preload("res://mods/hilux/body.gd").SIZE
const HINTS := &"hilux"
const KEY_ROWS := [["↑ / ↓", "Front height"], ["← / →", "Rear height"],
	["hilux_front", "Hop front"], ["hilux_rear", "Hop rear"], ["hilux_lift", "Lift all"]]
const LIFT := 0.30 # Metres.

## Height the driver set, front (x) and rear (y). The driver's pose Sync sends it.
var net_stance := Vector2.ZERO

var _lift := 0.0
var _cooldown := 0.0
var _hints_shown := false


func _bind_trunk() -> void:
	super()
	# Add after the chassis pass, which removes imported physics bodies.
	var locker := Locker.new()
	locker.name = "Locker"
	locker.position = Vector3(0, 1.02, -2.65) * SIZE
	inventory.reparent(locker)
	var handle := Interactable.new()
	handle.name = "Interactable"
	var box := BoxShape3D.new()
	box.size = Vector3(1.62, 0.65, 0.36) * SIZE
	var hit := CollisionShape3D.new()
	hit.shape = box
	handle.add_child(hit)
	locker.add_child(handle)
	add_child(locker)
	inventory.changed.connect(_locker_changed)


func _locker_changed() -> void:
	if NetUtil.is_server(self):
		SaveGame.mark_dirty(self)


func to_save_state() -> Dictionary:
	var state := super()
	state["hilux_locker"] = inventory.to_save_array()
	state["hilux_stance"] = [net_stance.x, net_stance.y]
	return state


func apply_save_state(data: Variant) -> void:
	super(data)
	if data is Dictionary and data.get("hilux_locker") is Array:
		inventory.from_save_array(data["hilux_locker"])
	if data is Dictionary and data.get("hilux_stance") is Array and data["hilux_stance"].size() == 2:
		net_stance = Vector2(data["hilux_stance"][0], data["hilux_stance"][1]).clampf(0.0, LIFT)
		# The game loads cars level and asleep, which would leave one axle hanging.
		rotation.x = -atan2(net_stance.x - net_stance.y, 3.09 * SIZE)


func _exit_tree() -> void:
	super()
	_show_keys(false)
	# A wheel takes its mount from its position when it enters the tree again.
	for row in _wheels:
		if is_instance_valid(row.node):
			row.node.position = row.hub


## The hint box shows one source at a time: repeat the game's driving rows
## under ours, at a higher priority. Only the driven truck clears them.
func _show_keys(on: bool) -> void:
	var game: Dictionary = InputHints._sources.get(&"hud", {})
	if on and not game.is_empty():
		InputHints.publish(HINTS, KEY_ROWS + game.rows, game.title, game.tone, 1)
		_hints_shown = true
	elif _hints_shown:
		InputHints.clear(HINTS)
		_hints_shown = false


func _apply_height() -> void:
	for row in _wheels:
		var height := maxf(net_stance.x if row.steer else net_stance.y, _lift)
		row.node.wheel_rest_length = 0.06 + height
		# The engine only draws the wheels where the truck is simulated.
		if not _engine_wheels:
			row.node.position.y = row.hub.y - height


func _physics_process(delta: float) -> void:
	super(delta)
	var active := not net_wrecked and _is_local_driver() \
		and UIManager.movement_has_focus() and _planar_speed() < 3.0
	_show_keys(active)
	if not is_node_ready() or net_wrecked:
		return
	# Use the van's replicated left rear door channel for the single gate.
	if NetUtil.is_server(self) and net_trunk_l > 0.0 and net_driver != 0:
		net_trunk_l = 0.0
	var gate := $Model/Tailgate as Node3D
	var angle := -net_trunk_l * PI / 2.0
	if not is_equal_approx(gate.rotation.x, angle):
		gate.rotation.x = move_toward(gate.rotation.x, angle, delta * 4.5)
		$CargoBay.wake()
	if active:
		var move := Vector2(Input.get_axis(&"hilux_front_down", &"hilux_front_up"),
			Input.get_axis(&"hilux_rear_down", &"hilux_rear_up"))
		net_stance = (net_stance + move * delta * LIFT).clampf(0.0, LIFT)
	_apply_height()
	if not is_multiplayer_authority():
		return
	var target := LIFT if active and Input.is_action_pressed(&"hilux_lift") else 0.0
	_lift = move_toward(_lift, target, delta * 0.75)
	_cooldown = maxf(0.0, _cooldown - delta)
	if not active or _cooldown > 0.0:
		return
	var front := Input.is_action_pressed(&"hilux_front")
	var rear := Input.is_action_pressed(&"hilux_rear")
	if not (front or rear) or global_basis.y.y < 0.85 or linear_velocity.y > 0.6:
		return
	# One kick per landing. Never stack impulses in midair.
	for row in _wheels:
		if row.node.is_in_contact() and (front if row.steer else rear):
			var arm := 0.0 if front and rear else (1.6 if front else -1.6)
			var kick := 3.65 if front and rear else 2.75
			apply_impulse(Vector3.UP * mass * kick, global_basis.z * arm)
			_cooldown = 0.63
			break

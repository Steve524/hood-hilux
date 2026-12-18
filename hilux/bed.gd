extends "res://scripts/vehicles/vehicle_cargo.gd"


# Keep the game's cargo sockets without adding van doors or their access checks.
func setup(vehicle: Vehicle) -> void:
	_vehicle = vehicle

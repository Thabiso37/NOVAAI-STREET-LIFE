extends VehicleBody3D
class_name StreetLifeVehicle

@export var engine_power := 900.0
@export var brake_power := 35.0
@export var steering_limit := 0.42
@export var steering_response := 3.0
@export_file("*.glb") var vehicle_model := "res://assets/vehicles/south_african_sedan.glb"
var driver_active := false

func _ready() -> void:
	if ResourceLoader.exists(vehicle_model):
		var packed := load(vehicle_model) as PackedScene
		if packed:
			add_child(packed.instantiate())
	else:
		push_warning("Detailed vehicle model not installed: " + vehicle_model)

func set_driver_active(active: bool) -> void:
	driver_active = active
	if not active:
		engine_force = 0.0
		brake = brake_power

func _physics_process(delta: float) -> void:
	if not driver_active:
		return
	var throttle := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	var steer_input := Input.get_action_strength("move_left") - Input.get_action_strength("move_right")
	engine_force = throttle * engine_power
	steering = move_toward(steering, steer_input * steering_limit, steering_response * delta)
	brake = brake_power if absf(throttle) < 0.05 else 0.0

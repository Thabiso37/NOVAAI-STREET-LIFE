extends VehicleBody3D
class_name StreetLifeVehicle

@export var engine_power := 900.0
@export var brake_power := 35.0
@export var steering_limit := 0.42
@export var steering_response := 3.0
@export var vehicle_model_url := "https://cdn.mint.gg/owned-artifacts/f25096fa940b1ece067017b70fff6d9dff65aa610aabb08c3015b545d4a9c379"
@export var vehicle_model_scale := 2.1
var driver_active := false
var model_request: HTTPRequest

func _ready() -> void:
	model_request = HTTPRequest.new()
	model_request.timeout = 45.0
	model_request.use_threads = true
	add_child(model_request)
	model_request.request_completed.connect(_on_model_download_completed)
	var cache_path := "user://assets/novaai_sedan.glb"
	if FileAccess.file_exists(cache_path):
		_load_model(FileAccess.get_file_as_bytes(cache_path))
	else:
		var error := model_request.request(vehicle_model_url)
		if error != OK:
			push_warning("Could not start vehicle model download. Check internet connection.")

func _on_model_download_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200 or body.is_empty():
		push_warning("Vehicle model download failed (HTTP %s). The car model is not available offline yet." % response_code)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://assets"))
	var file := FileAccess.open("user://assets/novaai_sedan.glb", FileAccess.WRITE)
	if file:
		file.store_buffer(body)
		file.close()
	_load_model(body)

func _load_model(data: PackedByteArray) -> void:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	var error := document.append_from_buffer(data, "user://assets", state)
	if error != OK:
		push_warning("The downloaded sedan GLB could not be imported by Godot.")
		return
	var visual := document.generate_scene(state)
	if visual:
		visual.name = "LicensedCC0SedanVisual"
		visual.scale = Vector3.ONE * vehicle_model_scale
		add_child(visual)
		print("Loaded CC0 sedan model into NOVAAI STREET LIFE.")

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

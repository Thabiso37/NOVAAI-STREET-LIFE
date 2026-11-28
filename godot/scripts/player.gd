extends CharacterBody3D
class_name StreetLifePlayer

@export var walk_speed := 4.2
@export var sprint_speed := 6.4
@export var acceleration := 18.0
@export var turn_speed := 9.0
@export var character_model_url := "https://www.innerscene.com/api/library/locomotion-collection-sam-3d-person-animated-dc23800f/download"
@onready var camera_pivot: Node3D = $CameraPivot
var mobile_move := Vector2.ZERO
var model_request: HTTPRequest
var animation_player: AnimationPlayer
var active_animation := ""

func _ready() -> void:
	model_request = HTTPRequest.new()
	model_request.timeout = 90.0
	model_request.use_threads = true
	add_child(model_request)
	model_request.request_completed.connect(_on_character_download_completed)
	var cache_path := "user://assets/novaai_player.glb"
	if FileAccess.file_exists(cache_path):
		_load_character(FileAccess.get_file_as_bytes(cache_path))
	else:
		var error := model_request.request(character_model_url)
		if error != OK:
			push_warning("Could not start character download. Check internet connection.")

func _on_character_download_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200 or body.is_empty():
		push_warning("Character download failed (HTTP %s). Player model is not cached yet." % response_code)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://assets"))
	var file := FileAccess.open("user://assets/novaai_player.glb", FileAccess.WRITE)
	if file:
		file.store_buffer(body)
		file.close()
	_load_character(body)

func _load_character(data: PackedByteArray) -> void:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	var error := document.append_from_buffer(data, "user://assets", state)
	if error != OK:
		push_warning("The character GLB could not be imported by Godot.")
		return
	var imported := document.generate_scene(state)
	if imported:
		imported.name = "LicensedCC0PlayerCharacter"
		add_child(imported)
		animation_player = _find_animation_player(imported)
		if animation_player:
			_play_animation_containing("idle")
		print("Loaded CC0 rigged character and locomotion animations.")

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null

func _play_animation_containing(term: String) -> void:
	if not animation_player:
		return
	for animation_name in animation_player.get_animation_list():
		if term in animation_name.to_lower() and active_animation != animation_name:
			active_animation = animation_name
			animation_player.play(animation_name)
			return

func _physics_process(delta: float) -> void:
	var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if mobile_move.length() > 0.08:
		input_2d = mobile_move
	var direction := Vector3(input_2d.x, 0.0, input_2d.y)
	if direction.length() > 1.0:
		direction = direction.normalized()
	var moving := direction.length() > 0.08
	var speed := sprint_speed if Input.is_action_pressed("run") else walk_speed
	var world_direction := camera_pivot.global_basis * direction
	world_direction.y = 0.0
	world_direction = world_direction.normalized()
	velocity.x = move_toward(velocity.x, world_direction.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, world_direction.z * speed, acceleration * delta)
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	else:
		velocity.y = -0.1
	if world_direction.length() > 0.1:
		var target_angle := atan2(-world_direction.x, -world_direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
	move_and_slide()
	if moving:
		_play_animation_containing("run" if Input.is_action_pressed("run") else "walk")
	else:
		_play_animation_containing("idle")

extends CharacterBody3D
class_name StreetLifePlayer

@export var walk_speed := 4.2
@export var sprint_speed := 6.4
@export var acceleration := 18.0
@export var turn_speed := 9.0
@export_file("*.glb") var character_model := "res://assets/characters/player.glb"
@onready var camera_pivot: Node3D = $CameraPivot
var mobile_move := Vector2.ZERO

func _ready() -> void:
	if ResourceLoader.exists(character_model):
		var packed := load(character_model) as PackedScene
		if packed:
			add_child(packed.instantiate())
	else:
		push_warning("Rigged player model not installed: " + character_model)

func _physics_process(delta: float) -> void:
	var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if mobile_move.length() > 0.08:
		input_2d = mobile_move
	var direction := Vector3(input_2d.x, 0.0, input_2d.y)
	if direction.length() > 1.0:
		direction = direction.normalized()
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

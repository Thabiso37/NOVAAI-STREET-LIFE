extends Node3D
## Coordinates the first playable Android prototype.
## Detailed licensed GLB assets are loaded by world.gd when supplied.

@export var player_scene: PackedScene
@export var vehicle_scene: PackedScene
var player: CharacterBody3D
var vehicle: VehicleBody3D
var driving := false

func _ready() -> void:
	if player_scene:
		player = player_scene.instantiate() as CharacterBody3D
		add_child(player)
		player.global_position = $PlayerSpawn.global_position
	if vehicle_scene:
		vehicle = vehicle_scene.instantiate() as VehicleBody3D
		add_child(vehicle)
		vehicle.global_position = $VehicleSpawn.global_position

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		toggle_vehicle()

func toggle_vehicle() -> void:
	if not is_instance_valid(player) or not is_instance_valid(vehicle):
		return
	if not driving and player.global_position.distance_to(vehicle.global_position) < 3.5:
		driving = true
		player.set_physics_process(false)
		player.visible = false
		vehicle.set_driver_active(true)
	elif driving:
		driving = false
		vehicle.set_driver_active(false)
		player.global_position = vehicle.global_position + vehicle.global_basis.x * 2.0
		player.visible = true
		player.set_physics_process(true)

func _process(_delta: float) -> void:
	if driving and is_instance_valid(player) and is_instance_valid(vehicle):
		var camera := player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
		if camera:
			camera.global_position = vehicle.global_position + Vector3(0.0, 3.2, 7.5)
			camera.look_at(vehicle.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)

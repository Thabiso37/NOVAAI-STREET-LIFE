extends Node3D
## Coordinates the first playable Android prototype.
## Detailed licensed GLB assets are loaded by world.gd when supplied.

@export var player_scene: PackedScene
@export var vehicle_scene: PackedScene
var player: CharacterBody3D
var vehicle: StreetLifeVehicle
var driving := false

func _ready() -> void:
	if player_scene:
		player = player_scene.instantiate() as CharacterBody3D
		add_child(player)
		player.global_position = $PlayerSpawn.global_position
	if vehicle_scene:
		vehicle = vehicle_scene.instantiate() as StreetLifeVehicle
		add_child(vehicle)
		vehicle.global_position = $VehicleSpawn.global_position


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
		var pivot := player.get_node_or_null("CameraPivot") as Node3D
		if pivot:
			pivot.position = Vector3(0.0, 1.5, 0.0)
			pivot.rotation = Vector3.ZERO
		player.visible = true
		player.set_physics_process(true)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		toggle_vehicle()
	if driving and is_instance_valid(player) and is_instance_valid(vehicle):
		var pivot := player.get_node_or_null("CameraPivot") as Node3D
		if pivot:
			pivot.global_position = vehicle.global_position + Vector3(0.0, 1.5, 0.0)
			pivot.global_rotation.y = vehicle.global_rotation.y

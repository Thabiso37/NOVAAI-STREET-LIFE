extends Node3D

@export var direction := 1.0
@export var cruise_speed := 8.0
@export var lane_x := 4.5
var player_ref: Node3D
var sedan_ref: Node3D
var road_half_length := 145.0
var braking := false

func _ready() -> void:
	position.x = lane_x
	_build_quantum_style_taxi()

func _process(delta: float) -> void:
	braking = _vehicle_ahead(player_ref, 8.0) or _vehicle_ahead(sedan_ref, 10.0)
	if not braking:
		position.z += direction * cruise_speed * delta
	if position.z > road_half_length:
		position.z = -road_half_length
	elif position.z < -road_half_length:
		position.z = road_half_length

func _vehicle_ahead(target: Node3D, braking_distance: float) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	var dz := (target.global_position.z - global_position.z) * direction
	var dx := absf(target.global_position.x - global_position.x)
	return dz > 0.0 and dz < braking_distance and dx < 3.4

func _build_quantum_style_taxi() -> void:
	var white := _mat(Color(0.91, 0.93, 0.94))
	var glass := _mat(Color(0.07, 0.13, 0.17))
	var black := _mat(Color(0.025, 0.028, 0.032))
	var trim := _mat(Color(0.72, 0.75, 0.77))

	_box("VanBody", Vector3(2.05, 1.55, 4.65), Vector3(0, 1.15, 0), white)
	_box("Roof", Vector3(1.9, 0.65, 2.65), Vector3(0, 2.22, -0.12), white)
	_box("FrontWindscreen", Vector3(1.72, 0.56, 0.06), Vector3(0, 1.83, -2.34), glass)
	_box("RearWindow", Vector3(1.72, 0.55, 0.06), Vector3(0, 1.83, 2.34), glass)
	for side in [-1.0, 1.0]:
		_box("SideWindow", Vector3(0.05, 0.55, 2.75), Vector3(side * 1.035, 1.85, -0.1), glass)
		_box("LowerSideTrim", Vector3(0.05, 0.12, 3.8), Vector3(side * 1.04, 0.78, 0), trim)
		for z in [-1.55, 1.55]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Wheel"
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.43
			cylinder.bottom_radius = 0.43
			cylinder.height = 0.22
			wheel.mesh = cylinder
			wheel.material_override = black
			wheel.position = Vector3(side * 1.06, 0.48, z)
			wheel.rotation.z = PI / 2.0
			add_child(wheel)
	_box("FrontBumper", Vector3(2.0, 0.18, 0.16), Vector3(0, 0.58, -2.38), black)
	_box("RearBumper", Vector3(2.0, 0.18, 0.16), Vector3(0, 0.58, 2.38), black)
	_box("TaxiRouteBoard", Vector3(1.25, 0.18, 0.28), Vector3(0, 2.62, -0.15), trim)
	rotation.y = PI if direction > 0.0 else 0.0

func _box(node_name: String, dimensions: Vector3, at: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	mesh_instance.position = at
	add_child(mesh_instance)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material

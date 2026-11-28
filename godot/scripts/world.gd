extends Node3D
## Loads detailed, licensed GLB world assets. No box-building substitutes are generated.

@export_file("*.glb") var golden_highway_scene := "res://assets/world/golden_highway_district.glb"
@export_file("*.glb") var evaton_mall_scene := "res://assets/world/evaton_mall_exterior.glb"
@export var load_reference_environment := true

func _ready() -> void:
	_add_ground_collision()
	_load_asset(golden_highway_scene, "Golden Highway district")
	_load_asset(evaton_mall_scene, "Evaton Mall exterior")
	if load_reference_environment:
		_add_sun_and_sky()

func _add_ground_collision() -> void:
	var ground := StaticBody3D.new()
	ground.name = "TemporaryTerrainCollision"
	var shape := CollisionShape3D.new()
	var plane := WorldBoundaryShape3D.new()
	shape.shape = plane
	ground.add_child(shape)
	add_child(ground)
	push_warning("Only a temporary flat collision surface is active; the detailed Gauteng map asset is still required.")

func _load_asset(path: String, label: String) -> void:
	if not ResourceLoader.exists(path):
		push_warning("%s asset is not installed yet: %s" % [label, path])
		return
	var packed := load(path) as PackedScene
	if packed:
		add_child(packed.instantiate())
		print("Loaded world asset: ", label)

func _add_sun_and_sky() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.18, 0.34, 0.55)
	sky_material.sky_horizon_color = Color(0.72, 0.78, 0.82)
	sky.sky_material = sky_material
	env.sky = sky
	var world_environment := WorldEnvironment.new()
	world_environment.environment = env
	add_child(world_environment)

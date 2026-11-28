extends Node3D
## Asset-driven world loader. No fake box buildings are generated.
## Put original/licensed GLB models in res://assets/world/ and assign paths below.

@export_file("*.glb", "*.gltf") var golden_highway_scene := "res://assets/world/golden_highway_district.glb"
@export_file("*.glb", "*.gltf") var evaton_mall_scene := "res://assets/world/evaton_mall_exterior.glb"
@export var load_reference_environment := true

func _ready() -> void:
	_load_asset(golden_highway_scene, "Golden Highway district")
	_load_asset(evaton_mall_scene, "Evaton Mall exterior")
	if load_reference_environment:
		_add_sun_and_sky()

func _load_asset(path: String, label: String) -> void:
	if not ResourceLoader.exists(path):
		push_warning("%s asset is not installed yet: %s" % [label, path])
		return
	var packed := load(path) as PackedScene
	if packed:
		var instance := packed.instantiate()
		add_child(instance)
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

extends Node3D
## Builds a real street-layout foundation around Easton Road and Golden Highway,
## Evaton, using OpenStreetMap road and building geometry.
## OSM data is downloaded on first launch; this is map geometry, not photorealistic imagery.

const MAP_LAT := -26.53143
const MAP_LON := 27.82680
const MAP_RADIUS_METRES := 650.0
const METRES_PER_DEGREE_LAT := 111320.0

@export var load_reference_environment := true
@export var request_timeout_seconds := 35.0

var _http: HTTPRequest
var _road_material: StandardMaterial3D
var _sidewalk_material: StandardMaterial3D
var _ground_material: StandardMaterial3D
var _building_materials: Array[StandardMaterial3D] = []

func _ready() -> void:
	_add_sun_and_sky()
	_create_ground()
	_create_materials()
	_start_map_download()

func _create_materials() -> void:
	_road_material = StandardMaterial3D.new()
	_road_material.albedo_color = Color(0.19, 0.19, 0.18)
	_road_material.roughness = 0.96
	_sidewalk_material = StandardMaterial3D.new()
	_sidewalk_material.albedo_color = Color(0.55, 0.50, 0.40)
	_sidewalk_material.roughness = 1.0
	_ground_material = StandardMaterial3D.new()
	_ground_material.albedo_color = Color(0.48, 0.38, 0.25)
	_ground_material.roughness = 1.0
	for colour in [Color(0.63, 0.48, 0.34), Color(0.72, 0.66, 0.54), Color(0.54, 0.49, 0.41), Color(0.75, 0.72, 0.64)]:
		var material := StandardMaterial3D.new()
		material.albedo_color = colour
		material.roughness = 0.92
		_building_materials.append(material)

func _create_ground() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "EvatonDryGround"
	var plane := PlaneMesh.new()
	plane.size = Vector2(1800.0, 1800.0)
	ground.mesh = plane
	ground.position.y = -0.18
	ground.material_override = _ground_material
	add_child(ground)
	var body := StaticBody3D.new()
	body.name = "GroundCollision"
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1800.0, 0.3, 1800.0)
	collision.shape = shape
	collision.position.y = -0.15
	body.add_child(collision)
	add_child(body)

func _start_map_download() -> void:
	_http = HTTPRequest.new()
	_http.timeout = request_timeout_seconds
	_http.request_completed.connect(_on_map_download_completed)
	add_child(_http)
	var query := "[out:json][timeout:30];(way[highway](around:650,-26.53143,27.82680);way[building](around:650,-26.53143,27.82680););out body geom;"
	var encoded_query := query.uri_encode()
	var url := "https://overpass-api.de/api/interpreter?data=" + encoded_query
	var error := _http.request(url)
	if error != OK:
		push_warning("Evaton map request could not start. Check internet access.")

func _on_map_download_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		push_warning("OpenStreetMap data could not be loaded. The game needs internet for the first map download.")
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("The Evaton map response was not valid JSON.")
		return
	var elements: Array = parsed.get("elements", [])
	var road_count := 0
	var building_count := 0
	for element in elements:
		if typeof(element) != TYPE_DICTIONARY or not element.has("geometry"):
			continue
		var tags: Dictionary = element.get("tags", {})
		var points: Array = element.get("geometry", [])
		if tags.has("highway"):
			if _add_road(points, tags):
				road_count += 1
		elif tags.has("building"):
			if _add_building(points, tags):
				building_count += 1
	print("Evaton OSM map loaded: ", road_count, " road segments and ", building_count, " building footprints.")
	if road_count == 0:
		push_warning("No Evaton roads were returned. Check the Overpass connection.")

func _to_local(lat: float, lon: float) -> Vector2:
	var x := (lon - MAP_LON) * METRES_PER_DEGREE_LAT * cos(deg_to_rad(MAP_LAT))
	var z := -(lat - MAP_LAT) * METRES_PER_DEGREE_LAT
	return Vector2(x, z)

func _add_road(points: Array, tags: Dictionary) -> bool:
	if points.size() < 2:
		return false
	var highway := str(tags.get("highway", ""))
	if highway in ["footway", "path", "cycleway", "steps", "track", "service"]:
		return false
	var width := 6.5
	if highway in ["primary", "trunk"]:
		width = 14.0
	elif highway in ["secondary"]:
		width = 10.0
	elif highway in ["tertiary"]:
		width = 8.0
	elif highway in ["residential", "unclassified"]:
		width = 6.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(points.size() - 1):
		var a: Dictionary = points[i]
		var b: Dictionary = points[i + 1]
		var p1 := _to_local(float(a.get("lat", MAP_LAT)), float(a.get("lon", MAP_LON)))
		var p2 := _to_local(float(b.get("lat", MAP_LAT)), float(b.get("lon", MAP_LON)))
		var direction := (p2 - p1).normalized()
		if direction.length_squared() < 0.001:
			continue
		var side := Vector2(-direction.y, direction.x) * width * 0.5
		var left_a := Vector3(p1.x + side.x, 0.015, p1.y + side.y)
		var right_a := Vector3(p1.x - side.x, 0.015, p1.y - side.y)
		var left_b := Vector3(p2.x + side.x, 0.015, p2.y + side.y)
		var right_b := Vector3(p2.x - side.x, 0.015, p2.y - side.y)
		st.add_vertex(left_a)
		st.add_vertex(right_a)
		st.add_vertex(left_b)
		st.add_vertex(right_a)
		st.add_vertex(right_b)
		st.add_vertex(left_b)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Road_" + highway
	mesh_instance.mesh = st.commit()
	mesh_instance.material_override = _road_material
	add_child(mesh_instance)
	return true

func _add_building(points: Array, tags: Dictionary) -> bool:
	if points.size() < 4:
		return false
	var polygon := PackedVector2Array()
	for point in points:
		var p: Dictionary = point
		polygon.append(_to_local(float(p.get("lat", MAP_LAT)), float(p.get("lon", MAP_LON))))
	if polygon.size() > 2 and polygon[0].distance_to(polygon[polygon.size() - 1]) < 0.2:
		polygon.remove_at(polygon.size() - 1)
	if polygon.size() < 3:
		return false
	var area := abs(Geometry2D.triangulate_polygon(polygon).size())
	if area < 3:
		return false
	var levels := int(tags.get("building:levels", 1))
	var height := clampf(float(tags.get("height", levels * 3.0)), 2.8, 18.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var roof_indices := Geometry2D.triangulate_polygon(polygon)
	for i in range(0, roof_indices.size(), 3):
		var a := polygon[roof_indices[i]]
		var b := polygon[roof_indices[i + 1]]
		var c := polygon[roof_indices[i + 2]]
		st.add_vertex(Vector3(a.x, height, a.y))
		st.add_vertex(Vector3(b.x, height, b.y))
		st.add_vertex(Vector3(c.x, height, c.y))
	for i in range(polygon.size()):
		var a := polygon[i]
		var b := polygon[(i + 1) % polygon.size()]
		var a0 := Vector3(a.x, 0.0, a.y)
		var b0 := Vector3(b.x, 0.0, b.y)
		var a1 := Vector3(a.x, height, a.y)
		var b1 := Vector3(b.x, height, b.y)
		st.add_vertex(a0)
		st.add_vertex(b0)
		st.add_vertex(a1)
		st.add_vertex(b0)
		st.add_vertex(b1)
		st.add_vertex(a1)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "OSMBuilding"
	mesh_instance.mesh = st.commit()
	mesh_instance.material_override = _building_materials[randi() % _building_materials.size()]
	add_child(mesh_instance)
	return true

func _add_sun_and_sky() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.67, 0.72, 0.78)
	env.ambient_light_energy = 0.65
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.20, 0.39, 0.62)
	sky_material.sky_horizon_color = Color(0.78, 0.81, 0.82)
	sky_material.ground_bottom_color = Color(0.34, 0.30, 0.24)
	sky_material.ground_horizon_color = Color(0.72, 0.69, 0.61)
	sky.sky_material = sky_material
	env.sky = sky
	var world_environment := WorldEnvironment.new()
	world_environment.environment = env
	add_child(world_environment)

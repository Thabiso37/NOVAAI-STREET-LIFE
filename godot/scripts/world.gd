extends Node3D
## Evaton world built from OpenStreetMap geometry around Evaton Mall.
## This creates a detailed game environment, not a photogrammetry scan.
## OSM attribution must remain visible in the game: © OpenStreetMap contributors.

const MAP_LAT := -26.53143
const MAP_LON := 27.82680
const MAP_RADIUS_METRES := 650.0
const METRES_PER_DEGREE_LAT := 111320.0

@export var request_timeout_seconds := 40.0
@export var show_map_labels := true

var _http: HTTPRequest
var _road_material: StandardMaterial3D
var _marking_material: StandardMaterial3D
var _sidewalk_material: StandardMaterial3D
var _glass_material: StandardMaterial3D
var _ground_material: StandardMaterial3D
var _building_materials: Array[StandardMaterial3D] = []
var _label_material: StandardMaterial3D

func _ready() -> void:
	_add_sun_and_sky()
	_create_materials()
	_create_ground()
	_add_location_and_attribution()
	_start_map_download()

func _make_noise_texture(base_colour: Color, frequency: float, contrast: float) -> NoiseTexture2D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = frequency
	noise.fractal_octaves = 4
	noise.fractal_gain = 0.52
	var gradient := Gradient.new()
	gradient.set_color(0, base_colour.darkened(contrast))
	gradient.set_color(1, base_colour.lightened(contrast))
	var colour_ramp := GradientTexture1D.new()
	colour_ramp.gradient = gradient
	colour_ramp.width = 256
	var texture := NoiseTexture2D.new()
	texture.noise = noise
	texture.color_ramp = colour_ramp
	texture.width = 256
	texture.height = 256
	texture.seamless = true
	return texture

func _apply_world_texture(material: StandardMaterial3D, base_colour: Color, frequency: float, contrast: float, scale: float) -> void:
	material.albedo_color = Color.WHITE
	material.albedo_texture = _make_noise_texture(base_colour, frequency, contrast)
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE * scale

func _create_materials() -> void:
	_road_material = StandardMaterial3D.new()
	_apply_world_texture(_road_material, Color(0.22, 0.22, 0.21), 0.075, 0.12, 0.32)
	_road_material.roughness = 1.0
	_road_material.metallic = 0.0

	_marking_material = StandardMaterial3D.new()
	_marking_material.albedo_color = Color(0.88, 0.84, 0.68)
	_marking_material.roughness = 1.0
	_marking_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_sidewalk_material = StandardMaterial3D.new()
	_apply_world_texture(_sidewalk_material, Color(0.48, 0.45, 0.39), 0.11, 0.09, 0.24)
	_sidewalk_material.roughness = 1.0

	_glass_material = StandardMaterial3D.new()
	_glass_material.albedo_color = Color(0.12, 0.20, 0.24)
	_glass_material.metallic = 0.18
	_glass_material.roughness = 0.22

	_ground_material = StandardMaterial3D.new()
	_apply_world_texture(_ground_material, Color(0.53, 0.43, 0.31), 0.045, 0.10, 0.12)
	_ground_material.roughness = 1.0

	_label_material = StandardMaterial3D.new()
	_label_material.albedo_color = Color(1.0, 0.91, 0.58)
	_label_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var facade_colours := [
		Color(0.67, 0.56, 0.43),
		Color(0.76, 0.70, 0.58),
		Color(0.56, 0.53, 0.47),
		Color(0.72, 0.68, 0.60),
		Color(0.62, 0.57, 0.49),
		Color(0.78, 0.75, 0.68)
	]
	for colour in facade_colours:
		var material := StandardMaterial3D.new()
		_apply_world_texture(material, colour, 0.12, 0.075, 0.20)
		material.roughness = 0.94
		_building_materials.append(material)

func _create_ground() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "EvatonTerrainBase"
	var plane := PlaneMesh.new()
	plane.size = Vector2(1800.0, 1800.0)
	ground.mesh = plane
	ground.position.y = -0.22
	ground.material_override = _ground_material
	add_child(ground)

	var body := StaticBody3D.new()
	body.name = "TerrainCollision"
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1800.0, 0.4, 1800.0)
	collision.shape = shape
	collision.position.y = -0.2
	body.add_child(collision)
	add_child(body)

func _start_map_download() -> void:
	_http = HTTPRequest.new()
	_http.timeout = request_timeout_seconds
	_http.request_completed.connect(_on_map_download_completed)
	add_child(_http)
	var query := "[out:json][timeout:35];(way[highway](around:650,-26.53143,27.82680);way[building](around:650,-26.53143,27.82680);node[shop](around:650,-26.53143,27.82680);node[amenity](around:650,-26.53143,27.82680);node[leisure](around:650,-26.53143,27.82680););out body geom;"
	var url := "https://overpass-api.de/api/interpreter?data=" + query.uri_encode()
	var error := _http.request(url)
	if error != OK:
		push_warning("Evaton map request could not start. Check internet access.")

func _on_map_download_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		push_warning("OpenStreetMap download failed. The map needs internet on first launch.")
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("The Evaton map response was not valid JSON.")
		return

	var roads := 0
	var buildings := 0
	var places := 0
	for element in parsed.get("elements", []):
		if typeof(element) != TYPE_DICTIONARY:
			continue
		var tags: Dictionary = element.get("tags", {})
		if tags.has("highway") and element.has("geometry"):
			if _add_road(element.geometry, tags):
				roads += 1
		elif tags.has("building") and element.has("geometry"):
			if _add_building(element.geometry, tags):
				buildings += 1
		elif show_map_labels and (tags.has("shop") or tags.has("amenity") or tags.has("leisure")):
			if _add_place_label(element, tags):
				places += 1
	print("Evaton world generated: ", roads, " mapped roads, ", buildings, " building footprints, ", places, " named places.")
	if roads == 0:
		push_warning("No Evaton roads were returned by OpenStreetMap.")

func _to_local(lat: float, lon: float) -> Vector2:
	var x := (lon - MAP_LON) * METRES_PER_DEGREE_LAT * cos(deg_to_rad(MAP_LAT))
	var z := -(lat - MAP_LAT) * METRES_PER_DEGREE_LAT
	return Vector2(x, z)

func _road_width(highway: String) -> float:
	match highway:
		"motorway", "trunk", "primary":
			return 13.0
		"secondary":
			return 10.0
		"tertiary":
			return 8.0
		"residential", "unclassified":
			return 6.2
		"living_street":
			return 5.0
		_:
			return 4.5

func _add_road(points: Array, tags: Dictionary) -> bool:
	if points.size() < 2:
		return false
	var highway := str(tags.get("highway", ""))
	if highway in ["footway", "path", "cycleway", "steps", "track", "service", "bridleway"]:
		return false
	var width := _road_width(highway)
	var road_mesh := SurfaceTool.new()
	road_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var marking_mesh := SurfaceTool.new()
	marking_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sidewalk_mesh := SurfaceTool.new()
	sidewalk_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var valid_segments := 0

	for i in range(points.size() - 1):
		var a: Dictionary = points[i]
		var b: Dictionary = points[i + 1]
		var p1 := _to_local(float(a.get("lat", MAP_LAT)), float(a.get("lon", MAP_LON)))
		var p2 := _to_local(float(b.get("lat", MAP_LAT)), float(b.get("lon", MAP_LON)))
		var delta := p2 - p1
		var segment_length := delta.length()
		if segment_length < 0.5:
			continue
		var direction := delta / segment_length
		var side := Vector2(-direction.y, direction.x)
		var left_a := Vector3(p1.x + side.x * width * 0.5, 0.025, p1.y + side.y * width * 0.5)
		var right_a := Vector3(p1.x - side.x * width * 0.5, 0.025, p1.y - side.y * width * 0.5)
		var left_b := Vector3(p2.x + side.x * width * 0.5, 0.025, p2.y + side.y * width * 0.5)
		var right_b := Vector3(p2.x - side.x * width * 0.5, 0.025, p2.y - side.y * width * 0.5)
		_add_quad(road_mesh, left_a, left_b, right_b, right_a, Vector3.UP)
		valid_segments += 1

		# Narrow shoulder/pavement strips beside mapped roads.
		var outer_left_a := Vector3(p1.x + side.x * (width * 0.5 + 1.5), 0.012, p1.y + side.y * (width * 0.5 + 1.5))
		var outer_right_a := Vector3(p1.x - side.x * (width * 0.5 + 1.5), 0.012, p1.y - side.y * (width * 0.5 + 1.5))
		var outer_left_b := Vector3(p2.x + side.x * (width * 0.5 + 1.5), 0.012, p2.y + side.y * (width * 0.5 + 1.5))
		var outer_right_b := Vector3(p2.x - side.x * (width * 0.5 + 1.5), 0.012, p2.y - side.y * (width * 0.5 + 1.5))
		_add_quad(sidewalk_mesh, outer_left_a, outer_left_b, left_b, left_a, Vector3.UP)
		_add_quad(sidewalk_mesh, right_a, right_b, outer_right_b, outer_right_a, Vector3.UP)

		# Dashed centre line on the larger public roads.
		if highway in ["primary", "trunk", "secondary", "tertiary"]:
			var dash_count := maxi(1, int(segment_length / 10.0))
			for dash in range(dash_count):
				if dash % 2 == 0:
					var start_t := float(dash) / float(dash_count)
					var end_t := minf(1.0, start_t + 0.45 / maxf(segment_length, 1.0))
					var centre_a := p1.lerp(p2, start_t)
					var centre_b := p1.lerp(p2, end_t)
					var mark_side := side * 0.075
					var ma := Vector3(centre_a.x + mark_side.x, 0.045, centre_a.y + mark_side.y)
					var mb := Vector3(centre_b.x + mark_side.x, 0.045, centre_b.y + mark_side.y)
					var mc := Vector3(centre_b.x - mark_side.x, 0.045, centre_b.y - mark_side.y)
					var md := Vector3(centre_a.x - mark_side.x, 0.045, centre_a.y - mark_side.y)
					_add_quad(marking_mesh, ma, mb, mc, md, Vector3.UP)

	if valid_segments == 0:
		return false
	var road_instance := MeshInstance3D.new()
	road_instance.name = "Road_" + highway
	road_instance.mesh = road_mesh.commit()
	road_instance.material_override = _road_material
	add_child(road_instance)

	var pavement_instance := MeshInstance3D.new()
	pavement_instance.name = "RoadsidePavements"
	pavement_instance.mesh = sidewalk_mesh.commit()
	pavement_instance.material_override = _sidewalk_material
	add_child(pavement_instance)

	if highway in ["primary", "trunk", "secondary", "tertiary"]:
		var markings := MeshInstance3D.new()
		markings.name = "RoadCentreMarkings"
		markings.mesh = marking_mesh.commit()
		markings.material_override = _marking_material
		add_child(markings)
	return true

func _add_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
	st.set_normal(normal)
	st.add_vertex(a)
	st.set_normal(normal)
	st.add_vertex(b)
	st.set_normal(normal)
	st.add_vertex(c)
	st.set_normal(normal)
	st.add_vertex(a)
	st.set_normal(normal)
	st.add_vertex(c)
	st.set_normal(normal)
	st.add_vertex(d)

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
	var triangles := Geometry2D.triangulate_polygon(polygon)
	if triangles.size() < 3:
		return false

	var building_name := str(tags.get("name", ""))
	var building_type := str(tags.get("building", "yes"))
	var levels := int(tags.get("building:levels", 1))
	var height := clampf(float(tags.get("height", levels * 3.0)), 3.0, 20.0)
	if building_name.to_lower().contains("evaton mall") or building_type in ["retail", "commercial"]:
		height = maxf(height, 7.5)
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)

	for i in range(0, triangles.size(), 3):
		var p0 := polygon[triangles[i]]
		var p1 := polygon[triangles[i + 1]]
		var p2 := polygon[triangles[i + 2]]
		_add_quad_triangle(mesh, Vector3(p0.x, height, p0.y), Vector3(p1.x, height, p1.y), Vector3(p2.x, height, p2.y), Vector3.UP)

	for i in range(polygon.size()):
		var a := polygon[i]
		var b := polygon[(i + 1) % polygon.size()]
		var edge := b - a
		var edge_length := edge.length()
		if edge_length < 0.8:
			continue
		var outward := Vector3(edge.y, 0.0, -edge.x).normalized()
		var a0 := Vector3(a.x, 0.0, a.y)
		var b0 := Vector3(b.x, 0.0, b.y)
		var a1 := Vector3(a.x, height, a.y)
		var b1 := Vector3(b.x, height, b.y)
		_add_quad(mesh, a0, b0, b1, a1, outward)

	var building := MeshInstance3D.new()
	building.name = "Building_" + (building_name if building_name != "" else building_type)
	building.mesh = mesh.commit()
	if building_name.to_lower().contains("evaton mall"):
		building.material_override = _building_materials[3]
	else:
		building.material_override = _building_materials[randi() % _building_materials.size()]
	add_child(building)

	_add_windows(polygon, height, building_name.to_lower().contains("evaton mall"))
	if building_name != "" and show_map_labels:
		_add_world_label(building_name, _polygon_centre(polygon), height + 2.0, 1.0)
	return true

func _add_quad_triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, normal: Vector3) -> void:
	st.set_normal(normal)
	st.add_vertex(a)
	st.set_normal(normal)
	st.add_vertex(b)
	st.set_normal(normal)
	st.add_vertex(c)

func _add_windows(polygon: PackedVector2Array, height: float, is_mall: bool) -> void:
	var windows := SurfaceTool.new()
	windows.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 0
	for i in range(polygon.size()):
		var a := polygon[i]
		var b := polygon[(i + 1) % polygon.size()]
		var edge := b - a
		var length := edge.length()
		if length < 4.0:
			continue
		var direction := edge.normalized()
		var normal := Vector3(direction.y, 0.0, -direction.x).normalized()
		var window_width := 1.1 if not is_mall else 1.7
		var spacing := 3.4 if not is_mall else 5.0
		var columns := mini(12, int(length / spacing))
		var floors := mini(4, maxi(1, int(height / 3.2)))
		for floor_index in range(floors):
			for column in range(columns):
				var t := (float(column) + 0.5) / float(columns)
				var centre := a.lerp(b, t)
				var bottom := 0.85 + float(floor_index) * 2.65
				if bottom + 1.15 > height - 0.3:
					continue
				var half_width := minf(window_width * 0.5, length / float(columns) * 0.25)
				var offset := normal * 0.035
				var left_bottom := Vector3(centre.x - direction.x * half_width + offset.x, bottom, centre.y - direction.y * half_width + offset.z)
				var right_bottom := Vector3(centre.x + direction.x * half_width + offset.x, bottom, centre.y + direction.y * half_width + offset.z)
				var left_top := left_bottom + Vector3(0.0, 1.15, 0.0)
				var right_top := right_bottom + Vector3(0.0, 1.15, 0.0)
				_add_quad(windows, left_bottom, right_bottom, right_top, left_top, normal)
				count += 1
				if count >= 220:
					break
			if count >= 220:
				break
		if count >= 220:
			break
	if count > 0:
		var glass := MeshInstance3D.new()
		glass.name = "FacadeWindows"
		glass.mesh = windows.commit()
		glass.material_override = _glass_material
		add_child(glass)

func _add_place_label(element: Dictionary, tags: Dictionary) -> bool:
	var place_name := str(tags.get("name", ""))
	if place_name == "":
		return false
	var position := Vector2.ZERO
	if element.has("lat") and element.has("lon"):
		position = _to_local(float(element.lat), float(element.lon))
	elif element.has("center"):
		position = _to_local(float(element.center.lat), float(element.center.lon))
	else:
		return false
	_add_world_label(place_name, position, 2.0, 0.8)
	return true

func _polygon_centre(polygon: PackedVector2Array) -> Vector2:
	var centre := Vector2.ZERO
	for point in polygon:
		centre += point
	return centre / float(maxi(1, polygon.size()))

func _add_world_label(label_text: String, position: Vector2, height: float, scale_factor: float) -> void:
	var label := Label3D.new()
	label.text = label_text
	label.font_size = 36
	label.pixel_size = 0.012
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = false
	label.modulate = Color(1.0, 0.93, 0.72)
	label.position = Vector3(position.x, height, position.y)
	label.scale = Vector3.ONE * scale_factor
	add_child(label)

func _add_sun_and_sky() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.68, 0.73, 0.80)
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.16, 0.34, 0.57)
	sky_material.sky_horizon_color = Color(0.76, 0.79, 0.82)
	sky_material.ground_bottom_color = Color(0.32, 0.29, 0.24)
	sky_material.ground_horizon_color = Color(0.68, 0.65, 0.58)
	sky.sky_material = sky_material
	env.sky = sky
	var world_environment := WorldEnvironment.new()
	world_environment.environment = env
	add_child(world_environment)

func _add_location_and_attribution() -> void:
	# Verified map anchor: Evaton Mall at Easton Road and Golden Highway.
	_add_world_label("EVATON MALL  |  EASTON ROAD × GOLDEN HIGHWAY", Vector2.ZERO, 13.0, 1.35)
	var overlay := CanvasLayer.new()
	overlay.name = "MapDataAttribution"
	var attribution := Label.new()
	attribution.text = "Map data © OpenStreetMap contributors"
	attribution.position = Vector2(12.0, 10.0)
	attribution.add_theme_font_size_override("font_size", 12)
	attribution.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.88))
	attribution.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	attribution.add_theme_constant_override("shadow_offset_x", 1)
	attribution.add_theme_constant_override("shadow_offset_y", 1)
	overlay.add_child(attribution)
	add_child(overlay)

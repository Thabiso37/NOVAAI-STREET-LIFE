extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const TAXI_SCRIPT = preload("res://scripts/taxi.gd")
const JOYSTICK_SCRIPT = preload("res://scripts/touch_joystick.gd")

var player: CharacterBody3D
var sedan: Node3D
var follow_camera: Camera3D
var minimap_camera: Camera3D
var joystick: Control
var sprint_button: Button
var map_arrow: Label
var map_viewport: SubViewport

func _ready() -> void:
	_build_environment()
	_build_ground_and_road()
	_build_town_streets()
	_build_neighbourhood()
	_build_mall_blockout()
	_build_player()
	_build_sedan_blockout()
	_spawn_traffic()
	_build_hud()
	_build_minimap()

func _process(delta: float) -> void:
	if player == null:
		return
	var target := player.global_position + Vector3(0, 4.0, 8.5)
	follow_camera.global_position = follow_camera.global_position.lerp(target, minf(delta * 5.0, 1.0))
	follow_camera.look_at(player.global_position + Vector3(0, 1.2, 0), Vector3.UP)
	minimap_camera.global_position = player.global_position + Vector3(0, 75, 0)
	map_arrow.rotation = PI - player.rotation.y

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.18, 0.42, 0.72)
	sky_material.sky_horizon_color = Color(0.68, 0.82, 0.94)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.76, 0.82)
	environment.ambient_light_energy = 0.7
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _build_ground_and_road() -> void:
	var ground_body := StaticBody3D.new()
	ground_body.name = "GroundCollision"
	var ground_shape := CollisionShape3D.new()
	var ground_box := BoxShape3D.new()
	ground_box.size = Vector3(400, 1, 400)
	ground_shape.shape = ground_box
	ground_shape.position.y = -0.5
	ground_body.add_child(ground_shape)
	add_child(ground_body)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(400, 400)
	ground.mesh = ground_mesh
	ground.material_override = _material(Color(0.24, 0.34, 0.22))
	add_child(ground)

	_add_box("R553_Golden_Highway", Vector3(24, 0.12, 300), Vector3(0, 0.03, 0), Color(0.12, 0.13, 0.14))
	_add_box("Centre_Yellow_Line", Vector3(0.22, 0.025, 300), Vector3(0, 0.105, 0), Color(0.98, 0.77, 0.08))
	for x in [-8.0, 8.0]:
		_add_box("Lane_Edge_Line", Vector3(0.12, 0.025, 300), Vector3(x, 0.105, 0), Color(0.9, 0.9, 0.82))
	for x in [-17.0, 17.0]:
		_add_box("Roadside_Footpath", Vector3(10, 0.28, 300), Vector3(x, 0.14, 0), Color(0.48, 0.49, 0.48))

func _build_town_streets() -> void:
	# Local streets branching off the R553 to begin the surrounding Evaton-style town grid.
	for x in [-58.0, 58.0]:
		_add_box("Town_Parallel_Street", Vector3(10, 0.14, 220), Vector3(x, 0.04, 0), Color(0.16, 0.17, 0.18))
		for edge_x in [x - 4.6, x + 4.6]:
			_add_box("Town_Street_Edge_Line", Vector3(0.12, 0.025, 220), Vector3(edge_x, 0.12, 0), Color(0.88, 0.88, 0.82))
		for z in [-82.0, -22.0, 38.0, 98.0]:
			_add_box("Side_Street_Connection", Vector3(126, 0.14, 9), Vector3(0, 0.045, z), Color(0.16, 0.17, 0.18))
			_add_box("Side_Street_Centre_Marking", Vector3(126, 0.025, 0.12), Vector3(0, 0.13, z), Color(0.86, 0.78, 0.48))
	# Small road markings at the junctions make the connections readable from street level.
	for z in [-82.0, -22.0, 38.0, 98.0]:
		for x in [-12.8, 12.8]:
			_add_box("Junction_Stop_Line", Vector3(0.35, 0.03, 7.5), Vector3(x, 0.14, z), Color(0.92, 0.92, 0.86))
	# Sidewalk strips along the new local streets.
	for x in [-65.0, -51.0, 51.0, 65.0]:
		_add_box("Town_Street_Sidewalk", Vector3(3, 0.24, 220), Vector3(x, 0.12, 0), Color(0.48, 0.49, 0.48))
	for z in [-88.0, -76.0, -28.0, -16.0, 32.0, 44.0, 92.0, 104.0]:
		_add_box("Side_Street_Sidewalk", Vector3(126, 0.24, 2), Vector3(0, 0.12, z), Color(0.48, 0.49, 0.48))

func _build_neighbourhood() -> void:
	# Low-rise South African-style homes beside the local street grid.
	var house_positions := [
		Vector3(-76, 0, -66), Vector3(-76, 0, -6), Vector3(-76, 0, 54), Vector3(-76, 0, 114),
		Vector3(76, 0, -66), Vector3(76, 0, -6), Vector3(76, 0, 54), Vector3(76, 0, 114),
		Vector3(-39, 0, -103), Vector3(39, 0, -103), Vector3(-39, 0, 119), Vector3(39, 0, 119)
	]
	var house_colors := [Color(0.72, 0.62, 0.49), Color(0.66, 0.70, 0.68), Color(0.76, 0.72, 0.60), Color(0.61, 0.64, 0.72)]
	for i in range(house_positions.size()):
		var p: Vector3 = house_positions[i]
		var wall_color: Color = house_colors[i % house_colors.size()]
		_add_box("Neighbourhood_House", Vector3(15, 5.2, 12), p + Vector3(0, 2.6, 0), wall_color)
		_add_box("House_Flat_Roof", Vector3(16, 0.55, 13), p + Vector3(0, 5.45, 0), Color(0.24, 0.25, 0.27))
		_add_box("House_Front_Door", Vector3(0.12, 2.1, 1.15), p + Vector3(7.58, 1.1, 1.2), Color(0.25, 0.16, 0.10))
		_add_box("House_Window", Vector3(0.14, 1.25, 2.1), p + Vector3(7.6, 2.7, -3.0), Color(0.12, 0.28, 0.36))
		_add_box("House_Yard_Wall", Vector3(17, 1.0, 0.35), p + Vector3(0, 0.5, 7.0), Color(0.56, 0.55, 0.51))
		_add_box("House_Gate", Vector3(3.2, 1.35, 0.18), p + Vector3(0, 0.68, 7.2), Color(0.20, 0.22, 0.23))
	# Small corner shops near the side-road junctions.
	for shop_data in [
		[Vector3(-43, 0, -22), Color(0.78, 0.68, 0.42), "SPAZA SHOP"],
		[Vector3(43, 0, 38), Color(0.62, 0.70, 0.62), "GENERAL DEALER"]
	]:
		var shop_pos: Vector3 = shop_data[0]
		var shop_color: Color = shop_data[1]
		_add_box("Local_Shop_Building", Vector3(13, 5.5, 11), shop_pos + Vector3(0, 2.75, 0), shop_color)
		_add_box("Shop_Front_Window", Vector3(0.15, 1.8, 4.0), shop_pos + Vector3(6.6, 2.5, 0), Color(0.10, 0.25, 0.32))
		_add_box("Shop_Signboard", Vector3(0.25, 1.0, 7.0), shop_pos + Vector3(6.8, 5.0, 0), Color(0.10, 0.24, 0.18))
	# Streetlights at regular intervals along the main local roads.
	for x in [-50.0, 50.0]:
		for z in [-90.0, -30.0, 30.0, 90.0]:
			_add_box("Streetlight_Pole", Vector3(0.18, 6.0, 0.18), Vector3(x, 3.0, z), Color(0.20, 0.21, 0.22))
			_add_box("Streetlight_Arm", Vector3(1.5, 0.16, 0.16), Vector3(x + 0.65, 5.85, z), Color(0.20, 0.21, 0.22))
			_add_box("Streetlight_Lamp", Vector3(0.75, 0.18, 0.42), Vector3(x + 1.3, 5.75, z), Color(0.95, 0.86, 0.55))
	# Road signs: simple South African-style green direction boards and stop signs.
	_add_box("Street_Sign_Pole", Vector3(0.16, 3.4, 0.16), Vector3(-12, 1.7, -78), Color(0.22, 0.23, 0.23))
	_add_box("Street_Sign_Board", Vector3(0.18, 1.1, 4.2), Vector3(-12, 3.0, -78), Color(0.04, 0.30, 0.16))
	_add_box("Stop_Sign_Pole", Vector3(0.14, 2.5, 0.14), Vector3(13, 1.25, 40), Color(0.22, 0.23, 0.23))
	_add_box("Stop_Sign_Board", Vector3(0.2, 1.0, 1.0), Vector3(13, 2.35, 40), Color(0.78, 0.08, 0.06))
	# Parked cars and simple pedestrian blockout figures.
	_add_parked_car(Vector3(-43, 0, -48), Color(0.72, 0.12, 0.08))
	_add_parked_car(Vector3(43, 0, 78), Color(0.12, 0.20, 0.62))
	for person_data in [
		[Vector3(-28, 0, -18), Color(0.20, 0.25, 0.65)],
		[Vector3(28, 0, 43), Color(0.62, 0.22, 0.14)],
		[Vector3(-31, 0, 88), Color(0.16, 0.42, 0.26)],
		[Vector3(31, 0, -73), Color(0.55, 0.38, 0.18)]
	]:
		var person_pos: Vector3 = person_data[0]
		var clothing: Color = person_data[1]
		_add_box("Pedestrian_Torso_Blockout", Vector3(0.65, 1.0, 0.38), person_pos + Vector3(0, 1.05, 0), clothing)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.25
		head_mesh.height = 0.5
		head.mesh = head_mesh
		head.material_override = _material(Color(0.48, 0.32, 0.23))
		head.position = person_pos + Vector3(0, 1.75, 0)
		add_child(head)

func _add_parked_car(at: Vector3, paint: Color) -> void:
	_add_box("Parked_Car_Body", Vector3(2.0, 0.8, 4.0), at + Vector3(0, 0.7, 0), paint)
	_add_box("Parked_Car_Cabin", Vector3(1.65, 0.75, 2.0), at + Vector3(0, 1.42, -0.1), Color(0.10, 0.15, 0.18))
	for wheel_x in [-0.95, 0.95]:
		for wheel_z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.34
			wheel_mesh.bottom_radius = 0.34
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.material_override = _material(Color(0.035, 0.035, 0.04))
			wheel.position = at + Vector3(wheel_x, 0.38, wheel_z)
			wheel.rotation_degrees.z = 90
			add_child(wheel)

func _build_mall_blockout() -> void:
	_add_box("EVATON_MALL_BLOCKOUT", Vector3(35, 12, 50), Vector3(32, 6, -30), Color(0.72, 0.69, 0.62))
	_add_box("Mall_Front_Glass", Vector3(0.12, 5.0, 24), Vector3(14.4, 4.0, -30), Color(0.12, 0.24, 0.29))
	_add_box("Mall_Roof_Sign_Blockout", Vector3(20, 1.0, 0.5), Vector3(32, 12.5, -4.8), Color(0.85, 0.82, 0.72))

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(-8, 1.05, 0)

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)

	# Temporary visible blockout only; replace with a licensed animated human GLB.
	var body := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.38
	capsule_mesh.height = 1.8
	body.mesh = capsule_mesh
	body.material_override = _material(Color(0.16, 0.18, 0.22))
	player.add_child(body)
	add_child(player)

	follow_camera = Camera3D.new()
	follow_camera.name = "ThirdPersonCamera"
	follow_camera.position = Vector3(0, 4, 8.5)
	follow_camera.current = true
	add_child(follow_camera)
	follow_camera.look_at(player.global_position + Vector3(0, 1, 0), Vector3.UP)

func _build_sedan_blockout() -> void:
	sedan = Node3D.new()
	sedan.name = "Red_Sedan_Blockout"
	sedan.position = Vector3(-8, 0, -7)
	add_child(sedan)
	_add_box_to(sedan, "Sedan_Body", Vector3(2.0, 0.85, 4.1), Vector3(0, 0.75, 0), Color(0.68, 0.055, 0.045))
	_add_box_to(sedan, "Sedan_Cabin", Vector3(1.65, 0.75, 2.0), Vector3(0, 1.48, -0.1), Color(0.08, 0.13, 0.17))

func _spawn_traffic() -> void:
	var configurations := [
		[-4.5, -105.0, 1.0, 9.0],
		[-4.5, -25.0, 1.0, 8.0],
		[-4.5, 65.0, 1.0, 8.5],
		[4.5, 105.0, -1.0, 9.0],
		[4.5, 25.0, -1.0, 8.0],
		[4.5, -65.0, -1.0, 8.5]
	]
	for config in configurations:
		var taxi := Node3D.new()
		taxi.set_script(TAXI_SCRIPT)
		taxi.set("lane_x", config[0])
		taxi.position.z = config[1]
		taxi.set("direction", config[2])
		taxi.set("cruise_speed", config[3])
		taxi.set("player_ref", player)
		taxi.set("sedan_ref", sedan)
		add_child(taxi)

func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	add_child(hud)

	var title := Label.new()
	title.text = "NOVAAI STREET LIFE\nEVATON MALL  •  GOLDEN HIGHWAY R553"
	title.position = Vector2(18, 16)
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.12))
	hud.add_child(title)

	var cash := Label.new()
	cash.text = "R 2500\n★★★★★"
	cash.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cash.position = Vector2(0, 18)
	cash.anchor_left = 1.0
	cash.anchor_right = 1.0
	cash.offset_left = -235
	cash.offset_right = -125
	cash.add_theme_font_size_override("font_size", 17)
	cash.add_theme_color_override("font_color", Color(0.36, 0.95, 0.52))
	hud.add_child(cash)

	joystick = Control.new()
	joystick.name = "TouchJoystick"
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_right = 0.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 22
	joystick.offset_top = -150
	joystick.offset_right = 150
	joystick.offset_bottom = -22
	hud.add_child(joystick)
	player.set("joystick", joystick)

	sprint_button = Button.new()
	sprint_button.text = "RUN"
	sprint_button.anchor_left = 1.0
	sprint_button.anchor_top = 1.0
	sprint_button.anchor_right = 1.0
	sprint_button.anchor_bottom = 1.0
	sprint_button.offset_left = -105
	sprint_button.offset_top = -95
	sprint_button.offset_right = -25
	sprint_button.offset_bottom = -20
	sprint_button.button_down.connect(func(): player.set("sprinting", true))
	sprint_button.button_up.connect(func(): player.set("sprinting", false))
	hud.add_child(sprint_button)

func _build_minimap() -> void:
	var hud := get_node("HUD") as CanvasLayer
	map_viewport = SubViewport.new()
	map_viewport.name = "MinimapViewport"
	map_viewport.size = Vector2i(256, 256)
	map_viewport.transparent_bg = false
	map_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	map_viewport.world_3d = get_viewport().world_3d
	hud.add_child(map_viewport)

	minimap_camera = Camera3D.new()
	minimap_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	minimap_camera.size = 48.0
	minimap_camera.position = Vector3(0, 75, 0)
	minimap_camera.rotation_degrees = Vector3(-90, 0, 0)
	minimap_camera.current = true
	map_viewport.add_child(minimap_camera)

	var ring := Panel.new()
	ring.name = "MinimapRing"
	ring.anchor_left = 1.0
	ring.anchor_right = 1.0
	ring.offset_left = -112
	ring.offset_top = 14
	ring.offset_right = -14
	ring.offset_bottom = 112
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02, 0.035, 0.045, 1)
	style.border_color = Color(0.95, 0.96, 0.98, 0.95)
	style.set_border_width_all(3)
	style.set_corner_radius_all(50)
	ring.add_theme_stylebox_override("panel", style)
	hud.add_child(ring)

	var map_texture := TextureRect.new()
	map_texture.name = "CircularMap"
	map_texture.texture = map_viewport.get_texture()
	map_texture.position = Vector2(4, 4)
	map_texture.size = Vector2(90, 90)
	map_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_texture.stretch_mode = TextureRect.STRETCH_SCALE
	var circle_shader := Shader.new()
	circle_shader.code = "shader_type canvas_item;\nvoid fragment() { vec2 p = UV - vec2(0.5); if (length(p) > 0.49) { discard; } COLOR = texture(TEXTURE, UV); }"
	var shader_material := ShaderMaterial.new()
	shader_material.shader = circle_shader
	map_texture.material = shader_material
	ring.add_child(map_texture)

	map_arrow = Label.new()
	map_arrow.text = "▲"
	map_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	map_arrow.position = Vector2(34, 30)
	map_arrow.size = Vector2(30, 34)
	map_arrow.add_theme_font_size_override("font_size", 25)
	map_arrow.add_theme_color_override("font_color", Color.WHITE)
	ring.add_child(map_arrow)

func _add_box(node_name: String, dimensions: Vector3, at: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.material_override = _material(color)
	instance.position = at
	add_child(instance)

func _add_box_to(parent: Node3D, node_name: String, dimensions: Vector3, at: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.material_override = _material(color)
	instance.position = at
	parent.add_child(instance)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material

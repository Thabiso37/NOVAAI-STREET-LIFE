extends Node3D

func _ready() -> void:
    _create_test_ground()
    _create_test_road()
    _create_test_blocks()
    _create_mobile_controls()

func _material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

func _create_box(parent: Node3D, size: Vector3, position: Vector3, color: Color) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    mesh_instance.position = position
    mesh_instance.material_override = _material(color)
    parent.add_child(mesh_instance)
    var body := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    body.position = position
    parent.add_child(body)
    return mesh_instance

func _create_test_ground() -> void:
    var ground := _create_box(self, Vector3(180, 1, 180), Vector3(0, -0.55, 0), Color(0.24, 0.34, 0.22))
    ground.name = "TemporaryTestGround"

func _create_test_road() -> void:
    _create_box(self, Vector3(18, 0.12, 180), Vector3(0, 0.02, 0), Color(0.12, 0.13, 0.14))
    for z in range(-85, 90, 12):
        _create_box(self, Vector3(0.22, 0.035, 5.5), Vector3(0, 0.095, z), Color(0.92, 0.86, 0.62))
    _create_box(self, Vector3(1.1, 0.18, 180), Vector3(-9.5, 0.04, 0), Color(0.48, 0.47, 0.42))
    _create_box(self, Vector3(1.1, 0.18, 180), Vector3(9.5, 0.04, 0), Color(0.48, 0.47, 0.42))

func _create_test_blocks() -> void:
    var palette: Array[Color] = [
        Color(0.62, 0.48, 0.34), Color(0.72, 0.68, 0.56),
        Color(0.47, 0.52, 0.55), Color(0.67, 0.58, 0.46)
    ]
    for i in range(8):
        var side := -1.0 if i % 2 == 0 else 1.0
        var z := -65.0 + float(i) * 18.0
        var height := 4.0 + float(i % 3) * 1.2
        _create_box(self, Vector3(8, height, 9), Vector3(side * 20.0, height * 0.5, z), palette[i % palette.size()])

func _create_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    layer.name = "MobileControls"
    add_child(layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(root)

    var help := Label.new()
    help.text = "WASD / arrows: move  •  Shift: run  •  drag right side: look"
    help.position = Vector2(18, 16)
    help.add_theme_font_size_override("font_size", 16)
    root.add_child(help)

    var pad := Control.new()
    pad.name = "TouchPad"
    pad.position = Vector2(24, 0)
    pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    pad.position.y = -190
    pad.custom_minimum_size = Vector2(170, 170)
    root.add_child(pad)

    var base := ColorRect.new()
    base.size = Vector2(150, 150)
    base.position = Vector2(0, 0)
    base.color = Color(0.05, 0.08, 0.1, 0.28)
    base.mouse_filter = Control.MOUSE_FILTER_STOP
    pad.add_child(base)

    var knob := ColorRect.new()
    knob.name = "Knob"
    knob.size = Vector2(62, 62)
    knob.position = Vector2(44, 44)
    knob.color = Color(0.25, 0.78, 0.88, 0.65)
    knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    pad.add_child(knob)

    base.gui_input.connect(_on_pad_input.bind(knob))
    pad.set_meta("knob", knob)

func _on_pad_input(event: InputEvent, knob: ColorRect) -> void:
    var player := get_node_or_null("Player")
    if player == null:
        return
    if event is InputEventScreenTouch:
        if event.pressed:
            _update_pad(event.position, knob, player)
        else:
            player.mobile_move = Vector2.ZERO
            knob.position = Vector2(44, 44)
    elif event is InputEventScreenDrag:
        _update_pad(event.position, knob, player)
    elif event is InputEventMouseButton:
        if not event.pressed:
            player.mobile_move = Vector2.ZERO
            knob.position = Vector2(44, 44)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        _update_pad(event.position, knob, player)

func _update_pad(screen_position: Vector2, knob: ColorRect, player: CharacterBody3D) -> void:
    var center := Vector2(75, 75)
    var local := screen_position - Vector2(24, get_viewport().size.y - 190)
    var offset := (local - center).limit_length(48.0)
    knob.position = center + offset - knob.size * 0.5
    player.mobile_move = Vector2(offset.x / 48.0, offset.y / 48.0)

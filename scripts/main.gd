extends Node3D

const CarController = preload("res://scripts/rally_car.gd")

func _ready() -> void:
    _setup_input()
    _create_environment()
    _create_stage()
    _create_car()
    _create_hud()

func _setup_input() -> void:
    for action in ["accelerate", "brake", "steer_left", "steer_right"]:
        if not InputMap.has_action(action):
            InputMap.add_action(action)

func _create_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.20, 0.34, 0.48)
    sky_mat.sky_horizon_color = Color(0.78, 0.72, 0.60)
    sky_mat.ground_bottom_color = Color(0.24, 0.22, 0.18)
    sky_mat.ground_horizon_color = Color(0.65, 0.57, 0.44)
    env.sky.sky_material = sky_mat
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.78, 0.72, 0.62)
    env.ambient_light_energy = 0.85
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -28, 0)
    sun.light_color = Color(1.0, 0.88, 0.70)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

func _create_stage() -> void:
    var ground_body := StaticBody3D.new()
    ground_body.position = Vector3(0, -0.7, -65)
    var ground_shape := CollisionShape3D.new()
    var ground_box := BoxShape3D.new()
    ground_box.size = Vector3(180, 1, 240)
    ground_shape.shape = ground_box
    ground_body.add_child(ground_shape)
    add_child(ground_body)

    _box("Dry valley terrain", Vector3(0, -0.7, -65), Vector3(180, 1, 240), Color(0.43, 0.34, 0.23))
    _box("Gravel rally road", Vector3(0, -0.12, -65), Vector3(10, 0.2, 220), Color(0.55, 0.46, 0.34))
    _create_cordoba_mountains()

    for side: float in [-1.0, 1.0]:
        for i in range(24):
            var z: float = -float(i) * 9.0
            var x: float = side * (8.0 + sin(float(i) * 0.48) * 3.0)
            _box("Roadside boulder", Vector3(x, -0.02, z - 8.0), Vector3(0.8, 0.45, 1.1), Color(0.34, 0.30, 0.24))
            if i % 2 == 0:
                _scrub(Vector3(side * (14.0 + sin(float(i)) * 4.0), 0, z - 7.0))

    _stage_sign(Vector3(-8.0, 0.0, -18.0), "CORDOBA")
    _stage_sign(Vector3(8.0, 0.0, -118.0), "EL CONDOR")

    _box("Finish left", Vector3(-5, 2, -205), Vector3(0.25, 4, 0.25), Color(0.9, 0.9, 0.85))
    _box("Finish right", Vector3(5, 2, -205), Vector3(0.25, 4, 0.25), Color(0.9, 0.9, 0.85))
    _box("Finish banner", Vector3(0, 4, -205), Vector3(10, 0.35, 0.3), Color(0.08, 0.20, 0.42))

func _create_cordoba_mountains() -> void:
    var mountain_mesh := SphereMesh.new()
    mountain_mesh.radial_segments = 12
    mountain_mesh.rings = 6
    for i in range(9):
        var z: float = -float(i) * 27.0 - 12.0
        var mountain := MeshInstance3D.new()
        mountain.mesh = mountain_mesh
        mountain.position = Vector3(-48.0 - float(i % 3) * 5.0, 9.0 + float(i % 3) * 2.0, z)
        mountain.scale = Vector3(23.0, 15.0 + float(i % 3) * 3.0, 34.0)
        mountain.material_override = _material(Color(0.43, 0.36, 0.28))
        add_child(mountain)

        var far_peak := MeshInstance3D.new()
        far_peak.mesh = mountain_mesh
        far_peak.position = Vector3(48.0 + float(i % 2) * 7.0, 11.0, z - 8.0)
        far_peak.scale = Vector3(25.0, 18.0, 38.0)
        far_peak.material_override = _material(Color(0.36, 0.34, 0.30))
        add_child(far_peak)

func _scrub(pos: Vector3) -> void:
    var bush := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radial_segments = 8
    mesh.rings = 4
    bush.mesh = mesh
    bush.position = pos + Vector3(0, 0.65, 0)
    bush.scale = Vector3(1.2, 0.75, 1.0)
    bush.material_override = _material(Color(0.24, 0.29, 0.16))
    add_child(bush)

func _stage_sign(pos: Vector3, caption: String) -> void:
    _box("Stage sign post", pos + Vector3(0, 1.0, 0), Vector3(0.14, 2.0, 0.14), Color(0.22, 0.20, 0.17))
    _box("Stage sign board", pos + Vector3(0, 2.0, 0), Vector3(2.8, 0.8, 0.18), Color(0.06, 0.18, 0.34))
    var label := Label3D.new()
    label.text = caption
    label.position = pos + Vector3(0, 2.0, 0.11)
    label.font_size = 48
    label.modulate = Color.WHITE
    add_child(label)

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 1.0
    return material

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var instance := MeshInstance3D.new()
    instance.name = label
    instance.mesh = mesh
    instance.position = pos
    instance.material_override = _material(color)
    add_child(instance)
    return instance

func _create_car() -> void:
    var car = CarController.new()
    car.position = Vector3(0, 0.8, -4)
    add_child(car)

func _create_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var title := Label.new()
    title.text = "RALLY GROUP  |  ARGENTINA - CORDOBA"
    title.position = Vector2(22, 18)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(title)

    var hint := Label.new()
    hint.text = "EL CONDOR  •  ETAPA DE RIPIO"
    hint.position = Vector2(22, 52)
    hint.add_theme_font_size_override("font_size", 16)
    hint.add_theme_color_override("font_color", Color(1.0, 0.91, 0.75))
    layer.add_child(hint)

    var screen := get_viewport().get_visible_rect().size
    _add_touch_button(layer, "◀", Vector2(28, screen.y - 108), "steer_left")
    _add_touch_button(layer, "▶", Vector2(118, screen.y - 108), "steer_right")
    _add_touch_button(layer, "FRENO", Vector2(screen.x - 200, screen.y - 108), "brake")
    _add_touch_button(layer, "GAS", Vector2(screen.x - 105, screen.y - 108), "accelerate")

func _add_touch_button(layer: CanvasLayer, caption: String, pos: Vector2, action: String) -> void:
    var button := TouchScreenButton.new()
    button.action = action
    var shape := RectangleShape2D.new()
    shape.size = Vector2(78, 78)
    button.shape = shape
    button.position = pos
    button.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
    layer.add_child(button)

    var label := Label.new()
    label.text = caption
    label.position = button.position + Vector2(5, 25)
    label.add_theme_font_size_override("font_size", 16)
    label.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(label)

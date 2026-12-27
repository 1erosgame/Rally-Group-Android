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
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.75, 0.78)
    env.ambient_light_energy = 0.8
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)

func _create_stage() -> void:
    var ground_body := StaticBody3D.new()
    ground_body.position = Vector3(0, -0.7, -65)
    var ground_shape := CollisionShape3D.new()
    var ground_box := BoxShape3D.new()
    ground_box.size = Vector3(150, 1, 220)
    ground_shape.shape = ground_box
    ground_body.add_child(ground_shape)
    add_child(ground_body)
    _box("Terrain", Vector3(0, -0.7, -65), Vector3(150, 1, 220), Color(0.36, 0.29, 0.2))
    _box("Road", Vector3(0, -0.12, -65), Vector3(10, 0.2, 220), Color(0.48, 0.39, 0.28))

    for side in [-1.0, 1.0]:
        for i in range(22):
            var z := -i * 10.0
            var x := side * (9.0 + sin(float(i) * 0.48) * 3.0)
            _box("Roadside rock", Vector3(x, -0.05, z - 8), Vector3(0.8, 0.5, 1.2), Color(0.3, 0.29, 0.25))
            if i % 2 == 0:
                _tree(Vector3(side * (15.0 + sin(float(i)) * 4.0), 0, z - 7))

    # Finish marker
    _box("Finish left", Vector3(-5, 2, -205), Vector3(0.25, 4, 0.25), Color(0.9, 0.9, 0.85))
    _box("Finish right", Vector3(5, 2, -205), Vector3(0.25, 4, 0.25), Color(0.9, 0.9, 0.85))
    _box("Finish banner", Vector3(0, 4, -205), Vector3(10, 0.35, 0.3), Color(0.85, 0.12, 0.08))

func _tree(pos: Vector3) -> void:
    var trunk := _box("Tree trunk", pos + Vector3(0, 1.1, 0), Vector3(0.45, 2.2, 0.45), Color(0.24, 0.16, 0.1))
    var crown := _box("Tree crown", pos + Vector3(0, 3.2, 0), Vector3(2.4, 2.8, 2.4), Color(0.16, 0.25, 0.15))
    trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var instance := MeshInstance3D.new()
    instance.name = label
    instance.mesh = mesh
    instance.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 1.0
    instance.material_override = material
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
    title.text = "RALLY GROUP  |  ETAPA DE TIERRA"
    title.position = Vector2(22, 18)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(title)

    var hint := Label.new()
    hint.text = "Acelerar: pedal derecho   |   Frenar: pedal izquierdo   |   Girar: botones inferiores"
    hint.position = Vector2(22, 52)
    hint.add_theme_font_size_override("font_size", 14)
    hint.add_theme_color_override("font_color", Color(0.95, 0.95, 0.9))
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

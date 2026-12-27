extends CharacterBody3D

const MAX_SPEED := 36.0
const REVERSE_SPEED := 10.0
const ACCELERATION := 17.0
const BRAKING := 27.0
const DRAG := 5.0
const STEERING_RATE := 1.65

var speed := 0.0
var steering := 0.0
var camera: Camera3D

func _ready() -> void:
    _build_car()
    _build_camera()

func _physics_process(delta: float) -> void:
    var throttle: float = Input.get_action_strength("accelerate")
    var brake: float = Input.get_action_strength("brake")
    var steer_input: float = Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")

    if throttle > 0.0:
        speed = move_toward(speed, MAX_SPEED, ACCELERATION * throttle * delta)
    elif brake > 0.0:
        if speed > 1.0:
            speed = move_toward(speed, 0.0, BRAKING * brake * delta)
        else:
            speed = move_toward(speed, -REVERSE_SPEED, ACCELERATION * brake * delta)
    else:
        speed = move_toward(speed, 0.0, DRAG * delta)

    steering = move_toward(steering, steer_input, 4.0 * delta)
    var steering_effect: float = clampf(absf(speed) / 8.0, 0.0, 1.0)
    rotate_y(-steering * STEERING_RATE * steering_effect * delta)
    velocity = -global_transform.basis.z * speed
    velocity.y -= 18.0 * delta
    move_and_slide()

    if camera:
        camera.global_position = camera.global_position.lerp(global_position + global_transform.basis * Vector3(0, 4.2, 8.5), 5.0 * delta)
        camera.look_at(global_position + Vector3(0, 1.0, 0), Vector3.UP)

func _build_car() -> void:
    var collision := CollisionShape3D.new()
    var body_shape := BoxShape3D.new()
    body_shape.size = Vector3(1.9, 1.2, 3.6)
    collision.shape = body_shape
    collision.position = Vector3(0, 0.5, 0)
    add_child(collision)
    _add_box(Vector3(0, 0.45, 0), Vector3(1.9, 0.65, 3.6), Color(0.78, 0.08, 0.06))
    _add_box(Vector3(0, 0.95, -0.25), Vector3(1.45, 0.55, 1.65), Color(0.12, 0.15, 0.17))
    for x: float in [-1.0, 1.0]:
        for z: float in [-1.15, 1.15]:
            var wheel := _add_box(Vector3(x, 0.05, z), Vector3(0.38, 0.72, 0.82), Color(0.035, 0.035, 0.035))
            wheel.rotation.z = PI / 2.0

func _add_box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var item := MeshInstance3D.new()
    item.mesh = mesh
    item.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.75
    item.material_override = mat
    add_child(item)
    return item

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0, 4.2, 8.5)
    camera.current = true
    camera.fov = 72.0
    add_child(camera)
    camera.look_at(global_position + Vector3(0, 1, -5), Vector3.UP)

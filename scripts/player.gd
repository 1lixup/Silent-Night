extends CharacterBody3D

@export var move_speed: float = 3.2
@export var mouse_sensitivity: float = 0.002
@export var gravity: float = 18.0

var look_touch_id: int = -1
var last_touch_position: Vector2 = Vector2.ZERO
var camera_pitch: float = 0.0

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_view(event.relative)
    elif event is InputEventScreenTouch:
        if event.pressed and look_touch_id == -1 and event.position.x > get_viewport().size.x * 0.42:
            look_touch_id = event.index
            last_touch_position = event.position
        elif not event.pressed and event.index == look_touch_id:
            look_touch_id = -1
    elif event is InputEventScreenDrag and event.index == look_touch_id:
        var delta := event.position - last_touch_position
        last_touch_position = event.position
        _rotate_view(delta)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_view(delta: Vector2) -> void:
    rotate_y(-delta.x * mouse_sensitivity)
    camera_pitch = clampf(camera_pitch - delta.y * mouse_sensitivity, deg_to_rad(-80), deg_to_rad(80))
    camera.rotation.x = camera_pitch

func _physics_process(delta: float) -> void:
    var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input_2d.x, 0, input_2d.y)).normalized()

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    move_and_slide()

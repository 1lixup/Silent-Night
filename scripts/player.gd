extends CharacterBody3D

@export var move_speed: float = 3.2
@export var mouse_sensitivity: float = 0.002
@export var touch_look_sensitivity: float = 0.004
@export var gravity: float = 18.0
@export var joystick_radius: float = 90.0

var look_touch_id: int = -1
var move_touch_id: int = -1
var last_touch_position: Vector2 = Vector2.ZERO
var move_touch_origin: Vector2 = Vector2.ZERO
var touch_move: Vector2 = Vector2.ZERO
var camera_pitch: float = 0.0

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_view(event.relative, mouse_sensitivity)
    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().size.x * 0.45 and move_touch_id == -1:
                move_touch_id = event.index
                move_touch_origin = event.position
                touch_move = Vector2.ZERO
            elif event.position.x >= get_viewport().size.x * 0.45 and look_touch_id == -1:
                look_touch_id = event.index
                last_touch_position = event.position
        else:
            if event.index == move_touch_id:
                move_touch_id = -1
                touch_move = Vector2.ZERO
            if event.index == look_touch_id:
                look_touch_id = -1
    elif event is InputEventScreenDrag:
        if event.index == move_touch_id:
            touch_move = ((event.position - move_touch_origin) / joystick_radius).limit_length(1.0)
        elif event.index == look_touch_id:
            var delta: Vector2 = event.position - last_touch_position
            last_touch_position = event.position
            _rotate_view(delta, touch_look_sensitivity)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_view(delta: Vector2, sensitivity: float) -> void:
    rotate_y(-delta.x * sensitivity)
    camera_pitch = clampf(camera_pitch - delta.y * sensitivity, deg_to_rad(-80), deg_to_rad(80))
    camera.rotation.x = camera_pitch

func _physics_process(delta: float) -> void:
    var input_2d := touch_move
    if Input.is_key_pressed(KEY_A):
        input_2d.x -= 1.0
    if Input.is_key_pressed(KEY_D):
        input_2d.x += 1.0
    if Input.is_key_pressed(KEY_W):
        input_2d.y -= 1.0
    if Input.is_key_pressed(KEY_S):
        input_2d.y += 1.0
    input_2d = input_2d.limit_length(1.0)

    var direction := (transform.basis * Vector3(input_2d.x, 0, input_2d.y)).normalized()

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    move_and_slide()

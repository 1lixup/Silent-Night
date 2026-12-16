extends CharacterBody3D

const JUMP_VELOCITY := 4.5
const RUN_SPEED := 3.2
const WALKING_SPEED := 1.8
const MIN_LOOK_ANGLE := deg_to_rad(-60.0)
const MAX_LOOK_ANGLE := deg_to_rad(70.0)
const FIRST_PERSON_HIDDEN_LAYER := 2
const INTERACTION_DISTANCE := 3.0
@onready var flashlight_fill: OmniLight3D = $camera_mount/Camera3D/FlashlightFill
@onready var flashlight: SpotLight3D = $camera_mount/Camera3D/Flashlight


@onready var jumpscare_animation_player: AnimationPlayer = $JumpscareAnimationPlayer
@onready var jumpscare_audio: AudioStreamPlayer = $JumpscareAudio
@onready var game_over_menu: Control = $CanvasLayer/GameOverMenu
@onready var restart_button: Button = $CanvasLayer/GameOverMenu/CenterContainer/MenuPanel/MenuContent/RestartButton

var controls_enabled := true
var jumpscare_active := false



@export var sensitivity := 0.12
@export var FLASH_BY_DEFAULT : bool = true
@onready var camera_mount: Node3D = $camera_mount
@onready var camera: Camera3D = $camera_mount/Camera3D
@onready var key_text: Label = $CanvasLayer/BoxContainer/KeyText
@onready var fps_label: Label = $CanvasLayer/FpsLabel
@onready var animation_player: AnimationPlayer = $visuals/mixamo_base/AnimationPlayer
@onready var visuals: Node3D = $visuals

var base_camera_position: Vector3
var bob_time := 0.0
var is_running := false
var look_pitch := 0.0
var virtual_move := Vector2.ZERO
var joystick_touch_index := -1
var look_touch_index := -1
var crouching := false
var normal_camera_y := 0.0
var interaction_tap := false
var touch_hud: CanvasLayer
var joystick_base: Panel
var joystick_knob: Panel
var crouch_button: Button


func _ready() -> void:
	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	base_camera_position = camera_mount.position
	camera.near = 0.05
	camera.cull_mask &= ~FIRST_PERSON_HIDDEN_LAYER
	_set_flashlight_visible(FLASH_BY_DEFAULT)
	_hide_from_first_person_camera(visuals)
	key_text.hide()
	game_over_menu.hide()
	restart_button.pressed.connect(_on_restart_button_pressed)
	normal_camera_y = camera_mount.position.y
	_create_touch_controls()




func _create_touch_controls() -> void:
	touch_hud = CanvasLayer.new()
	touch_hud.layer = 20
	add_child(touch_hud)
	joystick_base = Panel.new()
	joystick_base.anchor_left = 0.0
	joystick_base.anchor_top = 1.0
	joystick_base.anchor_right = 0.0
	joystick_base.anchor_bottom = 1.0
	joystick_base.offset_left = 34
	joystick_base.offset_top = -174
	joystick_base.offset_right = 174
	joystick_base.offset_bottom = -34
	joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_base.add_theme_stylebox_override("panel", _circle_style(Color(0.08, 0.08, 0.08, 0.45), Color(0.9, 0.9, 0.9, 0.85)))
	touch_hud.add_child(joystick_base)
	joystick_knob = Panel.new()
	joystick_knob.position = Vector2(43, 43)
	joystick_knob.size = Vector2(54, 54)
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_knob.add_theme_stylebox_override("panel", _circle_style(Color(0.96, 0.96, 0.96, 0.95), Color(0.05, 0.05, 0.05, 0.9)))
	joystick_base.add_child(joystick_knob)
	crouch_button = _touch_button("AGACHAR", Vector2(26, 26), Vector2(124, 48), false)
	crouch_button.pressed.connect(_toggle_crouch)
	var light_button := _touch_button("LINTERNA", Vector2(-150, -184), Vector2(124, 48), true)
	light_button.pressed.connect(_toggle_flashlight)
	var use_button := _touch_button("USAR", Vector2(-150, -120), Vector2(124, 58), true)
	use_button.pressed.connect(func(): interaction_tap = true)

func _circle_style(fill: Color, outline: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = outline
	box.set_border_width_all(3)
	box.set_corner_radius_all(70)
	return box

func _touch_button(caption: String, offset: Vector2, dimensions: Vector2, right_side: bool) -> Button:
	var button := Button.new()
	button.text = caption
	button.size = dimensions
	button.anchor_left = 1.0 if right_side else 0.0
	button.anchor_right = 1.0 if right_side else 0.0
	button.anchor_top = 1.0 if right_side else 0.0
	button.anchor_bottom = 1.0 if right_side else 0.0
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + dimensions.x
	button.offset_bottom = offset.y + dimensions.y
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02, 0.02, 0.02, 0.62)
	style.border_color = Color(0.9, 0.9, 0.9, 0.85)
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
	touch_hud.add_child(button)
	return button

func _toggle_crouch() -> void:
	crouching = !crouching
	camera_mount.position.y = normal_camera_y - (0.42 if crouching else 0.0)
	crouch_button.text = "LEVANTAR" if crouching else "AGACHAR"

func _toggle_flashlight() -> void:
	FLASH_BY_DEFAULT = !FLASH_BY_DEFAULT
	_set_flashlight_visible(FLASH_BY_DEFAULT)

func _update_virtual_joystick(screen_position: Vector2) -> void:
	var center := joystick_base.global_position + joystick_base.size * 0.5
	var offset := screen_position - center
	if offset.length() > 48.0:
		offset = offset.normalized() * 48.0
	virtual_move = offset / 48.0
	joystick_knob.position = Vector2(43, 43) + offset

func _input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if event is InputEventMouseMotion:
		_apply_look(event.relative)
	elif event is InputEventScreenTouch:
		var screen_size := get_viewport().get_visible_rect().size
		if event.pressed:
			if event.position.x < screen_size.x * 0.38 and event.position.y > screen_size.y * 0.52 and joystick_touch_index == -1:
				joystick_touch_index = event.index
				_update_virtual_joystick(event.position)
			elif event.position.x >= screen_size.x * 0.38 and event.position.y < screen_size.y - 205.0:
				look_touch_index = event.index
		else:
			if event.index == joystick_touch_index:
				joystick_touch_index = -1
				virtual_move = Vector2.ZERO
				joystick_knob.position = Vector2(43, 43)
			elif event.index == look_touch_index:
				look_touch_index = -1
	elif event is InputEventScreenDrag:
		if event.index == joystick_touch_index:
			_update_virtual_joystick(event.position)
		elif event.index == look_touch_index:
			_apply_look(event.relative)


func _apply_look(relative_motion: Vector2) -> void:
	var look_delta: Vector2 = relative_motion * sensitivity
	rotate_y(deg_to_rad(-look_delta.x))
	visuals.rotate_y(deg_to_rad(look_delta.x))
	look_pitch = clamp(look_pitch + deg_to_rad(-look_delta.y), MIN_LOOK_ANGLE, MAX_LOOK_ANGLE)
	camera_mount.rotation.x = look_pitch

func _physics_process(delta: float) -> void:
	fps_label.hide()

	is_running = Input.is_action_pressed("run")
	var speed := RUN_SPEED if is_running else WALKING_SPEED
	
	if not controls_enabled or _is_inventory_open():
		velocity = Vector3.ZERO
		return
	_handle_interaction()
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	# flash light logique 
	if Input.is_action_just_pressed("flash"):
		_toggle_flashlight()
		
	var input_dir := Input.get_vector("right", "left", "forward", "back")
	if joystick_touch_index != -1:
		input_dir = virtual_move
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		_play_movement_animation()
		visuals.look_at(direction + position)
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		_play_animation("idle")
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	_update_camera_bob(delta, direction)
	move_and_slide()

func start_jumpscare(enemy: Node3D) -> void:
	if jumpscare_active:
		return

	jumpscare_active = true
	controls_enabled = false
	velocity = Vector3.ZERO
	key_text.hide()

	# Remove camera bob before aiming at the enemy.
	camera_mount.position = base_camera_position
	camera_mount.rotation = Vector3.ZERO
	look_pitch = 0.0
	camera.rotation = Vector3.ZERO

	# Turn the player's horizontal forward direction toward the enemy.
	var look_target := enemy.global_position
	look_target.y = global_position.y
	if global_position.distance_squared_to(look_target) > 0.0001:
		look_at(look_target, Vector3.UP)

	# Stop the first-person body from keeping an unrelated visual direction.
	visuals.rotation.y = 0.0

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if jumpscare_audio.stream != null:
		jumpscare_audio.play()

	jumpscare_animation_player.play(&"jumpscare_camera")
	await jumpscare_animation_player.animation_finished

	game_over_menu.show()
	restart_button.grab_focus()


func _handle_interaction() -> void:
	var query := PhysicsRayQueryParameters3D.create(
		camera.global_position,
		camera.global_position + (-camera.global_basis.z * INTERACTION_DISTANCE)
	)
	query.exclude = [self]
	query.collide_with_areas = true

	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		key_text.hide()
		return

	var collider: Object = hit["collider"]
	if collider == null:
		key_text.hide()
		return

	if collider.has_method("interact"):
		key_text.text = str(collider.call("get_interaction_prompt")) if collider.has_method("get_interaction_prompt") else "TOCÁ RECOGER / INTERACTUAR"
		key_text.show()
		if Input.is_action_just_pressed("interact") or interaction_tap:
			collider.interact()
	else:
		key_text.hide()


	interaction_tap = false

func _is_inventory_open() -> bool:
	var inventory := get_tree().get_first_node_in_group("inventory_ui") as CanvasLayer
	return inventory != null and inventory.visible

func _play_movement_animation() -> void:
	if is_running:
		_play_animation("running")
	else:
		_play_animation("walking")


func _play_animation(animation_name: StringName) -> void:
	if animation_player.current_animation != animation_name:
		animation_player.play(animation_name)


func _update_camera_bob(delta: float, direction: Vector3) -> void:
	var is_moving := direction.length() > 0.1 and is_on_floor()
	if is_moving:
		bob_time += delta * (2.0 if is_running else 1.2)
		var bob_strength := 0.05 if is_running else 0.03
		camera_mount.position.y = base_camera_position.y + sin(bob_time * 8.0) * bob_strength
		camera_mount.position.x = base_camera_position.x + cos(bob_time * 4.0) * bob_strength * 0.5
	else:
		bob_time = 0.0
		camera_mount.position = camera_mount.position.lerp(base_camera_position, 0.1)


func _hide_from_first_person_camera(node: Node) -> void:
	if node is VisualInstance3D:
		node.layers = FIRST_PERSON_HIDDEN_LAYER

	for child in node.get_children():
		_hide_from_first_person_camera(child)


func _set_flashlight_visible(visible: bool) -> void:
	flashlight.visible = visible
	flashlight_fill.visible = visible

func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()

extends CharacterBody3D

@export var move_speed := 1.15
@export var notice_distance := 12.0
@export var attack_distance := 1.35
@export var grace_period := 35.0
var target: Node3D
var attack_cooldown := 0.0
var elapsed := 0.0

func _ready() -> void:
	add_to_group("school_stalker")
	_build_creature()
	var player: Node = get_tree().get_first_node_in_group("player")
	if player is Node3D:
		target = player

func _physics_process(delta: float) -> void:
	elapsed += delta
	if target == null or not is_instance_valid(target):
		var found: Node = get_tree().get_first_node_in_group("player")
		if found is Node3D:
			target = found
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var offset := target.global_position - global_position
	offset.y = 0.0
	if elapsed >= grace_period and offset.length() < notice_distance and offset.length() > attack_distance:
		var direction := offset.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if elapsed >= grace_period and offset.length() <= attack_distance and attack_cooldown <= 0.0:
		attack_cooldown = 2.5
		if target.has_method("start_jumpscare"):
			target.start_jumpscare(self)

func _build_creature() -> void:
	var dark := _mat(Color(0.035, 0.025, 0.028))
	var skin := _mat(Color(0.16, 0.12, 0.13))
	var eye := _mat(Color(0.65, 0.015, 0.025), true)
	_add_capsule("Torso", Vector3(0, 1.18, 0), 0.34, 1.05, dark)
	_add_sphere("Head", Vector3(0, 1.92, -0.02), Vector3(0.24, 0.3, 0.22), skin)
	_add_sphere("Left eye", Vector3(-0.095, 1.98, -0.215), Vector3(0.045, 0.035, 0.025), eye)
	_add_sphere("Right eye", Vector3(0.095, 1.98, -0.215), Vector3(0.045, 0.035, 0.025), eye)
	_add_capsule("Left arm", Vector3(-0.39, 1.28, 0), 0.105, 0.95, skin, Vector3(0, 0, -0.22))
	_add_capsule("Right arm", Vector3(0.39, 1.28, 0), 0.105, 0.95, skin, Vector3(0, 0, 0.22))
	_add_capsule("Left leg", Vector3(-0.16, 0.42, 0), 0.13, 0.85, dark, Vector3(0, 0, -0.08))
	_add_capsule("Right leg", Vector3(0.16, 0.42, 0), 0.13, 0.85, dark, Vector3(0, 0, 0.08))
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 2.0
	shape.shape = capsule
	shape.position.y = 1.0
	add_child(shape)

func _mat(color: Color, emission := false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	if emission:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 2.0
	return material

func _add_sphere(label: String, pos: Vector3, size: Vector3, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = label
	var shape := SphereMesh.new()
	shape.radius = 0.5
	shape.height = 1.0
	mesh.mesh = shape
	mesh.scale = size
	mesh.position = pos
	mesh.material_override = material
	add_child(mesh)

func _add_capsule(label: String, pos: Vector3, radius: float, height: float, material: Material, tilt := Vector3.ZERO) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = label
	var shape := CapsuleMesh.new()
	shape.radius = radius
	shape.height = height
	mesh.mesh = shape
	mesh.position = pos
	mesh.rotation = tilt
	mesh.material_override = material
	add_child(mesh)

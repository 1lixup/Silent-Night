extends Node3D
# First playable school blockout for Silent Night.
# Geometry is generated from primitive meshes to keep the Android build light.

const WALL := Vector3(0.22, 3.2, 0.25)
const FLOOR_SIZE := Vector3(24.0, 0.35, 36.0)
const SECOND_Y := 4.0

var wall_material: StandardMaterial3D
var floor_material: StandardMaterial3D
var trim_material: StandardMaterial3D

func _ready() -> void:
	wall_material = _material(Color(0.25, 0.27, 0.28))
	floor_material = _material(Color(0.12, 0.13, 0.14))
	trim_material = _material(Color(0.075, 0.08, 0.085))
	_build_floor(Vector3(0, -0.2, 0), FLOOR_SIZE)
	_build_floor(Vector3(0, SECOND_Y, 0), FLOOR_SIZE)
	_build_ceilings()
	_build_outer_shell()
	_build_locked_exit_door()
	_build_corridor_walls(0.0)
	_build_corridor_walls(SECOND_Y)
	_build_room_partitions(0.0)
	_build_room_partitions(SECOND_Y)
	_build_classrooms(0.0)
	_build_classrooms(SECOND_Y)
	_build_office()
	_build_cafeteria()
	_build_bathrooms()
	_build_gym()
	_build_stairs()
	_build_signs()
	_build_corridor_lighting()
	_spawn_school_stalker()
	_build_hallway_details()

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.92
	return m

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, mat: Material, collision := true) -> void:
	var body := StaticBody3D.new()
	body.name = name
	body.position = pos
	parent.add_child(body)
	body.owner = get_tree().edited_scene_root if Engine.is_editor_hint() else null
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)
	if collision:
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)

func _build_floor(pos: Vector3, size: Vector3) -> void:
	_box(self, "Concrete floor", pos, size, floor_material)

func _build_ceilings() -> void:
	var ceiling := _material(Color(0.075, 0.078, 0.08))
	_prop("First floor ceiling", Vector3(0, 3.28, 0), Vector3(23.6, 0.18, 35.6), ceiling)
	_prop("Upper floor ceiling", Vector3(0, 7.28, 0), Vector3(23.6, 0.18, 35.6), ceiling)
	var lamp_material := _material(Color(0.48, 0.43, 0.32))
	for level in [0.0, SECOND_Y]:
		for z in [-12.0, -4.0, 4.0, 12.0]:
			_prop("Old ceiling light fixture", Vector3(0, level + 3.12, z), Vector3(1.5, 0.05, 0.35), lamp_material)

func _wall(pos: Vector3, size: Vector3) -> void:
	_box(self, "Plaster wall", pos, size, wall_material)

func _build_outer_shell() -> void:
	for y in [1.4, SECOND_Y + 1.4]:
		_wall(Vector3(0, y, -18), Vector3(24, 3.2, 0.35))
		if is_equal_approx(y, 1.4):
			_wall(Vector3(-6.5, y, 18), Vector3(11, 3.2, 0.35))
			_wall(Vector3(6.5, y, 18), Vector3(11, 3.2, 0.35))
		else:
			_wall(Vector3(0, y, 18), Vector3(24, 3.2, 0.35))
		_wall(Vector3(-12, y, 0), Vector3(0.35, 3.2, 36))
		_wall(Vector3(12, y, 0), Vector3(0.35, 3.2, 36))

func _build_locked_exit_door() -> void:
	var door := StaticBody3D.new()
	door.name = "Locked_Main_Exit"
	door.position = Vector3(0, 1.4, 17.78)
	door.set_script(load("res://script/items/locked_school_door.gd"))
	add_child(door)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.8, 2.8, 0.16)
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(Color(0.12, 0.075, 0.055))
	door.add_child(mesh_instance)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.8, 2.8, 0.2)
	shape.shape = box
	door.add_child(shape)

func _build_corridor_walls(level: float) -> void:
	var y := level + 1.4
	# Broken corridor partitions leave door-sized openings into classrooms.
	for side in [-1.0, 1.0]:
		for z in [-16.0, -12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0, 16.0]:
			_wall(Vector3(side * 4.4, y, z), Vector3(0.22, 2.8, 3.0))
	# Cross walls create recognizable classroom wings.
	for z in [-12.0, -4.0, 4.0, 12.0]:
		for side in [-1.0, 1.0]:
			# Leave a doorway into each classroom wing.
			_wall(Vector3(side * 6.0, y, z), Vector3(3.2, 2.8, 0.22))
			_wall(Vector3(side * 10.0, y, z), Vector3(3.2, 2.8, 0.22))

func _build_room_partitions(level: float) -> void:
	var y := level + 1.4
	# Smaller rooms at the front: administration, bathrooms and storage.
	_wall(Vector3(-8.0, y, -15.0), Vector3(7.5, 2.8, 0.2))
	_wall(Vector3(8.0, y, -15.0), Vector3(7.5, 2.8, 0.2))
	_wall(Vector3(-8.0, y, 15.0), Vector3(7.5, 2.8, 0.2))
	_wall(Vector3(8.0, y, 15.0), Vector3(7.5, 2.8, 0.2))

func _build_stairs() -> void:
	# Simple broad stair run beside the central hall.
	for i in range(12):
		var step := Vector3(2.8, 0.34, 0.75)
		var pos := Vector3(8.0, 0.17 + i * 0.32, 7.0 - i * 0.72)
		_box(self, "Stair step %02d" % i, pos, step, trim_material)

func _build_signs() -> void:
	_add_sign("DIRECCIÓN", Vector3(-8.0, 2.1, -16.7))
	_add_sign("AULAS", Vector3(0, 2.1, -17.2))
	_add_sign("COMEDOR", Vector3(8.0, 2.1, 16.5))
	_add_sign("PLANTA ALTA", Vector3(8.0, 6.1, 8.0))

func _add_sign(label_text: String, pos: Vector3) -> void:
	var label := Label3D.new()
	label.text = label_text
	label.position = pos
	label.font_size = 32
	label.modulate = Color(0.72, 0.74, 0.72)
	label.outline_size = 6
	add_child(label)


func _prop(name: String, pos: Vector3, size: Vector3, mat: Material) -> void:
	var visual := MeshInstance3D.new()
	visual.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	visual.material_override = mat
	visual.position = pos
	add_child(visual)

func _build_classrooms(level: float) -> void:
	var wood := _material(Color(0.30, 0.22, 0.15))
	var dark_wood := _material(Color(0.16, 0.13, 0.11))
	var board := _material(Color(0.055, 0.10, 0.085))
	for side in [-1.0, 1.0]:
		for room_z in [-8.0, 0.0, 8.0]:
			var center_x := side * 8.1
			var board_x := side * 10.9
			_prop("Classroom blackboard", Vector3(board_x, level + 1.75, room_z - 2.9), Vector3(0.12, 1.25, 3.4), board)
			for row in range(2):
				for column in range(3):
					var desk_x := center_x + side * (float(column) - 1.0) * 1.05
					var desk_z := room_z + float(row) * 1.5 - 0.1
					_prop("Student desk", Vector3(desk_x, level + 0.78, desk_z), Vector3(0.78, 0.14, 0.58), wood)
					_prop("Desk legs", Vector3(desk_x, level + 0.43, desk_z), Vector3(0.07, 0.62, 0.07), dark_wood)
					_prop("Student chair", Vector3(desk_x, level + 0.48, desk_z + 0.48), Vector3(0.48, 0.12, 0.42), dark_wood)
			_prop("Teacher desk", Vector3(center_x, level + 0.78, room_z - 2.0), Vector3(1.35, 0.16, 0.72), dark_wood)

func _build_office() -> void:
	var wood := _material(Color(0.22, 0.16, 0.12))
	var metal := _material(Color(0.20, 0.21, 0.21))
	_prop("Office desk", Vector3(-8.2, 0.78, -16.2), Vector3(2.2, 0.16, 0.9), wood)
	_prop("Office desk pedestal", Vector3(-8.9, 0.42, -16.2), Vector3(0.42, 0.62, 0.72), metal)
	_prop("Office filing cabinet", Vector3(-10.7, 0.95, -16.5), Vector3(0.65, 1.8, 0.72), metal)
	_prop("Office chair", Vector3(-8.2, 0.55, -17.1), Vector3(0.58, 0.9, 0.58), darken(wood))

func darken(source: Material) -> Material:
	var result := StandardMaterial3D.new()
	if source is StandardMaterial3D:
		result.albedo_color = (source as StandardMaterial3D).albedo_color.darkened(0.35)
	return result

func _build_cafeteria() -> void:
	var wood := _material(Color(0.28, 0.23, 0.17))
	var legs := _material(Color(0.12, 0.13, 0.13))
	for row in range(3):
		for column in range(2):
			var x := 7.0 + float(column) * 2.6
			var z := 13.0 + float(row) * 1.55
			_prop("Cafeteria table", Vector3(x, 0.82, z), Vector3(1.9, 0.16, 0.82), wood)
			_prop("Cafeteria table legs", Vector3(x, 0.42, z), Vector3(1.65, 0.65, 0.08), legs)
			for side in [-1.0, 1.0]:
				_prop("Cafeteria bench", Vector3(x, 0.48, z + side * 0.65), Vector3(1.75, 0.14, 0.28), wood)

func _build_bathrooms() -> void:
	var tile := _material(Color(0.34, 0.35, 0.34))
	var porcelain := _material(Color(0.48, 0.49, 0.46))
	for side in [-1.0, 1.0]:
		var x := side * 8.0
		_prop("Bathroom sink", Vector3(x, 4.88, -16.0), Vector3(1.5, 0.18, 0.55), porcelain)
		for stall in range(2):
			var z := -14.2 + float(stall) * 1.35
			_prop("Bathroom cubicle divider", Vector3(x + side * 1.0, 5.0, z), Vector3(0.10, 1.8, 1.1), tile)
			_prop("Bathroom toilet", Vector3(x - side * 0.2, 4.48, z), Vector3(0.48, 0.45, 0.62), porcelain)

func _build_gym() -> void:
	var line := _material(Color(0.62, 0.58, 0.46))
	var wood := _material(Color(0.25, 0.20, 0.15))
	# A worn court marking and a simple basketball hoop on the upper floor.
	_prop("Gym court center line", Vector3(8.0, 4.015, 7.0), Vector3(0.08, 0.025, 12.0), line)
	_prop("Gym court center circle", Vector3(8.0, 4.025, 7.0), Vector3(3.0, 0.025, 0.08), line)
	_prop("Gym hoop backboard", Vector3(8.0, 7.0, 13.6), Vector3(1.5, 0.9, 0.12), wood)
	_prop("Gym hoop support", Vector3(8.0, 5.8, 13.8), Vector3(0.12, 2.4, 0.12), wood)


func _build_corridor_lighting() -> void:
	# Soft, warm ceiling lights make the school readable without removing its horror mood.
	for level in [0.0, SECOND_Y]:
		for z in [-12.0, -4.0, 4.0, 12.0]:
			var lamp := OmniLight3D.new()
			lamp.name = "Flickering corridor light"
			lamp.position = Vector3(0.0, level + 2.75, z)
			lamp.light_color = Color(0.78, 0.82, 0.76)
			lamp.light_energy = 0.48
			lamp.omni_range = 7.0
			lamp.omni_attenuation = 1.6
			lamp.shadow_enabled = false
			add_child(lamp)

func _spawn_school_stalker() -> void:
	var stalker := CharacterBody3D.new()
	stalker.name = "The_Watcher"
	stalker.set_script(load("res://script/enemy/school_stalker.gd"))
	stalker.position = Vector3(0, 0.05, 12.0)
	add_child(stalker)

func _build_hallway_details() -> void:
	var rust := _material(Color(0.12, 0.095, 0.075))
	var plaster := _material(Color(0.19, 0.19, 0.18))
	for level in [0.0, SECOND_Y]:
		for z in [-14.0, -6.0, 2.0, 10.0, 16.0]:
			_prop("Wall damage panel", Vector3(-4.25, level + 1.25, z), Vector3(0.045, 1.0, 1.1), plaster)
			_prop("Wall damage panel", Vector3(4.25, level + 1.25, z), Vector3(0.045, 1.0, 1.1), plaster)
		for z in [-10.0, -2.0, 6.0, 14.0]:
			_prop("Old locker", Vector3(-10.9, level + 1.05, z), Vector3(0.75, 2.1, 0.65), rust)
			_prop("Old locker", Vector3(10.9, level + 1.05, z), Vector3(0.75, 2.1, 0.65), rust)

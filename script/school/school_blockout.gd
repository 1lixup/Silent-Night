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
	_build_outer_shell()
	_build_corridor_walls(0.0)
	_build_corridor_walls(SECOND_Y)
	_build_room_partitions(0.0)
	_build_room_partitions(SECOND_Y)
	_build_stairs()
	_build_signs()
	call_deferred("_configure_school_navigation")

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

func _wall(pos: Vector3, size: Vector3) -> void:
	_box(self, "Plaster wall", pos, size, wall_material)

func _build_outer_shell() -> void:
	for y in [1.4, SECOND_Y + 1.4]:
		_wall(Vector3(0, y, -18), Vector3(24, 3.2, 0.35))
		_wall(Vector3(0, y, 18), Vector3(24, 3.2, 0.35))
		_wall(Vector3(-12, y, 0), Vector3(0.35, 3.2, 36))
		_wall(Vector3(12, y, 0), Vector3(0.35, 3.2, 36))

func _build_corridor_walls(level: float) -> void:
	var y := level + 1.4
	# Long central corridor with openings at both ends.
	_wall(Vector3(-4.4, y, 0), Vector3(0.22, 2.8, 31))
	_wall(Vector3(4.4, y, 0), Vector3(0.22, 2.8, 31))
	# Cross walls create recognizable classroom wings.
	for z in [-12.0, -4.0, 4.0, 12.0]:
		_wall(Vector3(-8.2, y, z), Vector3(7.6, 2.8, 0.22))
		_wall(Vector3(8.2, y, z), Vector3(7.6, 2.8, 0.22))

func _build_room_partitions(level: float) -> void:
	var y := level + 1.4
	# Smaller rooms at the front: administration, bathrooms and storage.
	_wall(Vector3(-8.0, y, -15.0), Vector3(7.5, 2.8, 0.2))
	_wall(Vector3(8.0, y, -15.0), Vector3(7.5, 2.8, 0.2))
	_wall(Vector3(-8.0, y, 15.0), Vector3(7.5, 2.8, 0.2))
	_wall(Vector3(8.0, y, 15.0), Vector3(7.5, 2.8, 0.2))

func _build_stairs() -> void:
	# Simple broad stair run beside the central hall.
	for i in range(10):
		var step := Vector3(2.8, 0.22 + i * 0.38, 0.75)
		var pos := Vector3(8.0, -0.05 + i * 0.38, 7.0 - i * 0.72)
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

func _configure_school_navigation() -> void:
	# The old navigation mesh belonged to the abandoned house. Rebuild it
	# from the collision geometry generated for this school instead.
	var nav_region := get_parent() as NavigationRegion3D
	if nav_region == null or nav_region.navigation_mesh == null:
		push_warning("School navigation region was not found.")
		return

	var school_nav := nav_region.navigation_mesh.duplicate() as NavigationMesh
	nav_region.navigation_mesh = school_nav
	school_nav.geometry_root_node = NodePath("Abandoned_House")
	school_nav.geometry_source_geometry_mode = 1
	school_nav.geometry_parsed_geometry_type = 1
	school_nav.geometry_collision_mask = 1
	school_nav.agent_height = 1.8
	school_nav.agent_radius = 0.25
	school_nav.agent_max_climb = 0.4
	school_nav.agent_max_slope = 45.0
	school_nav.cell_size = 0.2
	school_nav.cell_height = 0.1
	nav_region.bake_navigation_mesh(false)

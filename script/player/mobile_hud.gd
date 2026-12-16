extends CanvasLayer

const CONTROL_TEXT := Color(0.94, 0.93, 0.90)
const CONTROL_BORDER := Color(0.62, 0.62, 0.59, 0.88)
const CONTROL_FILL := Color(0.025, 0.026, 0.029, 0.76)

func _ready() -> void:
	_add_objective_label()
	Inventory.changed.connect(_update_objective)
	_update_objective()
	_add_action_button("USAR", "interact", -112, -270)
	_add_action_button("CORRER", "run", -112, -198)
	_add_action_button("LINTERNA", "flash", -112, -126)
	_add_inventory_button()
	_add_crouch_button()

func _make_button(caption: String, top: float) -> Button:
	var button := Button.new()
	button.text = caption
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = -132.0
	button.offset_right = -22.0
	button.offset_top = top
	button.offset_bottom = top + 58.0
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", CONTROL_TEXT)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color(1.0, 0.82, 0.78))
	var normal := _control_style(CONTROL_FILL, CONTROL_BORDER, 15)
	var pressed := _control_style(Color(0.18, 0.035, 0.04, 0.88), Color(0.82, 0.22, 0.22, 0.98), 15)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_child(button)
	return button

func _control_style(fill: Color, outline: Color, radius: int) -> StyleBoxFlat:
	var panel := StyleBoxFlat.new()
	panel.bg_color = fill
	panel.border_color = outline
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(radius)
	panel.content_margin_left = 5
	panel.content_margin_right = 5
	return panel

func _add_action_button(caption: String, action_name: String, _left: float, top: float) -> void:
	var button := _make_button(caption, top)
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	button.tree_exiting.connect(func():
		if Input.is_action_pressed(action_name):
			Input.action_release(action_name)
	)

func _add_crouch_button() -> void:
	var button := Button.new()
	button.text = "AGACHAR"
	button.anchor_left = 0.0
	button.anchor_right = 0.0
	button.anchor_top = 0.0
	button.anchor_bottom = 0.0
	button.offset_left = 28.0
	button.offset_top = 24.0
	button.offset_right = 142.0
	button.offset_bottom = 78.0
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", CONTROL_TEXT)
	var normal := _control_style(CONTROL_FILL, CONTROL_BORDER, 15)
	var pressed := _control_style(Color(0.18, 0.035, 0.04, 0.88), Color(0.82, 0.22, 0.22, 0.98), 15)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.pressed.connect(func():
		var player := get_tree().get_first_node_in_group("player")
		if player != null and player.has_method("set_crouching"):
			player.call("set_crouching", not bool(player.get("crouching")))
			button.text = "LEVANTAR" if bool(player.get("crouching")) else "AGACHAR"
	)
	add_child(button)

func _add_inventory_button() -> void:
	var button := _make_button("MOCHILA", -54.0)
	button.pressed.connect(func():
		var inventory := get_tree().get_first_node_in_group("inventory_ui") as CanvasLayer
		if inventory != null:
			inventory.visible = not inventory.visible
			if inventory.visible:
				inventory.call("update_inventory")
	)

func _add_objective_label() -> void:
	var label := Label.new()
	label.name = "Objective"
	label.add_to_group("game_objective")
	label.anchor_left = 0.5
	label.anchor_right = 0.5
	label.offset_left = -210.0
	label.offset_right = 210.0
	label.offset_top = 16.0
	label.offset_bottom = 44.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color(0.88, 0.84, 0.75))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(label)

func _update_objective() -> void:
	var label := get_node_or_null("Objective") as Label
	if label == null:
		return
	label.text = "BUSCÁ LA LLAVE Y ENCONTRÁ LA SALIDA" if not Inventory.has_item("key") else "TENÉS LA LLAVE: BUSCÁ LA PUERTA PRINCIPAL"

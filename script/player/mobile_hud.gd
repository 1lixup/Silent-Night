extends CanvasLayer

func _ready() -> void:
	_add_action_button("RECOGER", "interact", -112, -270)
	_add_action_button("CORRER", "run", -112, -342)
	_add_action_button("LINTERNA", "flash", -112, -198)
	_add_inventory_button()

func _make_button(caption: String, top: float) -> Button:
	var button := Button.new()
	button.text = caption
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = -112.0
	button.offset_right = -16.0
	button.offset_top = top
	button.offset_bottom = top + 62.0
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.025, 0.025, 0.028, 0.82)
	panel.border_color = Color(0.48, 0.08, 0.10, 0.95)
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", panel)
	button.add_theme_stylebox_override("hover", panel)
	button.add_theme_stylebox_override("pressed", panel)
	add_child(button)
	return button

func _add_action_button(caption: String, action_name: String, left: float, top: float) -> void:
	var button := _make_button(caption, top)
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))

func _add_inventory_button() -> void:
	var button := _make_button("MOCHILA", -124.0)
	button.pressed.connect(func():
		var inventory := get_tree().get_first_node_in_group("inventory_ui")
		if inventory != null:
			inventory.visible = not inventory.visible
			if inventory.visible:
				inventory.update_inventory()
	)

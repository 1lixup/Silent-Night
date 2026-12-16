extends Control

const SCHOOL_SCENE := "res://scenes/world.tscn"
const BACKGROUND_PATH := "res://assets/menu/school-background.jpg"
const FONT_PATH := "res://assets/fonts/DejaVuSansCondensed-Bold.ttf"

var menu_box: VBoxContainer
var options_box: VBoxContainer
var credits_box: VBoxContainer
var menu_font: FontFile

func _ready() -> void:
	menu_font = load(FONT_PATH) as FontFile
	_build_menu()

func _build_menu() -> void:
	var viewport_size := get_viewport_rect().size
	var compact := viewport_size.y < 500.0
	var background := TextureRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if ResourceLoader.exists(BACKGROUND_PATH):
		background.texture = load(BACKGROUND_PATH) as Texture2D
	add_child(background)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.002, 0.002, 0.004, 0.86)
	add_child(shade)

	var left_panel := MarginContainer.new()
	left_panel.anchor_left = 0.045
	left_panel.anchor_top = 0.055
	left_panel.anchor_bottom = 0.945
	left_panel.anchor_right = 0.62 if viewport_size.x > viewport_size.y else 0.93
	left_panel.add_theme_constant_override("margin_left", 14)
	left_panel.add_theme_constant_override("margin_right", 14)
	left_panel.add_theme_constant_override("margin_top", 6)
	left_panel.add_theme_constant_override("margin_bottom", 6)
	add_child(left_panel)

	menu_box = VBoxContainer.new()
	menu_box.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_box.add_theme_constant_override("separation", 5 if compact else 10)
	left_panel.add_child(menu_box)

	menu_box.add_child(_label("NO HAY NADIE QUE PUEDA ESCUCHARTE.", 10 if compact else 12, Color(0.78, 0.80, 0.82)))
	var title := _label("SILENT\nNIGHT", 42 if compact else 58, Color(0.96, 0.96, 0.93))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	menu_box.add_child(title)

	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(72, 3)
	line.color = Color(0.66, 0.075, 0.09)
	menu_box.add_child(line)

	_add_menu_button("JUGAR", _on_play, compact)
	var continue_button := _add_menu_button("CONTINUAR", _on_continue, compact)
	continue_button.disabled = true
	_add_menu_button("OPCIONES", _show_options, compact)
	_add_menu_button("CRÉDITOS", _show_credits, compact)
	_add_menu_button("SALIR", _on_exit, compact)
	menu_box.add_child(_label("LA ESCUELA NUNCA ESTUVO VACÍA.", 9 if compact else 11, Color(0.68, 0.69, 0.70)))

	options_box = VBoxContainer.new()
	options_box.visible = false
	options_box.add_theme_constant_override("separation", 10)
	left_panel.add_child(options_box)
	options_box.add_child(_label("OPCIONES", 28, Color(0.96, 0.96, 0.93)))
	options_box.add_child(_label("VOLUMEN", 13, Color(0.82, 0.82, 0.82)))
	var volume := HSlider.new()
	volume.min_value = 0
	volume.max_value = 100
	volume.value = 80
	volume.custom_minimum_size = Vector2(210, 30)
	volume.value_changed.connect(_on_volume_changed)
	options_box.add_child(volume)
	var back_options := _make_button("VOLVER", compact)
	back_options.pressed.connect(_show_main)
	options_box.add_child(back_options)

	credits_box = VBoxContainer.new()
	credits_box.visible = false
	credits_box.add_theme_constant_override("separation", 8)
	left_panel.add_child(credits_box)
	credits_box.add_child(_label("CRÉDITOS", 28, Color(0.96, 0.96, 0.93)))
	var credits_text := _label("SILENT NIGHT\nUn juego de terror protagonizado por Ciro.\n\nFotografía: Dmitriy Protsenko\nWikimedia Commons · Dominio público", 12, Color(0.82, 0.82, 0.82))
	credits_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	credits_box.add_child(credits_text)
	var back_credits := _make_button("VOLVER", compact)
	back_credits.pressed.connect(_show_main)
	credits_box.add_child(back_credits)

func _label(caption: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if menu_font != null:
		label.add_theme_font_override("font", menu_font)
	return label

func _add_menu_button(caption: String, action: Callable, compact: bool) -> Button:
	var button := _make_button(caption, compact)
	button.pressed.connect(action)
	menu_box.add_child(button)
	return button

func _make_button(caption: String, compact: bool) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(210, 34 if compact else 44)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 14 if compact else 16)
	button.add_theme_color_override("font_color", Color(0.93, 0.93, 0.91))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	if menu_font != null:
		button.add_theme_font_override("font", menu_font)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.015, 0.02, 0.03, 0.78)
	normal.border_width_left = 3
	normal.border_color = Color(0.52, 0.075, 0.09, 0.98)
	normal.content_margin_left = 14
	normal.content_margin_top = 4
	normal.content_margin_bottom = 4
	normal.corner_radius_top_left = 2
	normal.corner_radius_bottom_left = 2
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.20, 0.025, 0.035, 0.94)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("disabled", normal)
	return button

func _show_main() -> void:
	menu_box.visible = true
	options_box.visible = false
	credits_box.visible = false

func _show_options() -> void:
	menu_box.visible = false
	options_box.visible = true
	credits_box.visible = false

func _show_credits() -> void:
	menu_box.visible = false
	options_box.visible = false
	credits_box.visible = true

func _on_volume_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value / 100.0, 0.001)))

func _on_play() -> void:
	get_tree().change_scene_to_file(SCHOOL_SCENE)

func _on_continue() -> void:
	get_tree().change_scene_to_file(SCHOOL_SCENE)

func _on_exit() -> void:
	get_tree().quit()

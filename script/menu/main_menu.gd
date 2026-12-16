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
	shade.color = Color(0.005, 0.006, 0.008, 0.70)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var content := VBoxContainer.new()
	content.custom_minimum_size = Vector2(minf(viewport_size.x * 0.58, 360.0), 0)
	content.add_theme_constant_override("separation", 10 if compact else 15)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(content)

	content.add_child(_label("LA ESCUELA NUNCA ESTUVO VACÍA", 11 if compact else 13, Color(0.72, 0.72, 0.70)))
	var title := _label("SILENT NIGHT", 36 if compact else 52, Color(0.94, 0.92, 0.88))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(150, 2)
	line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	line.color = Color(0.55, 0.045, 0.065)
	content.add_child(line)

	menu_box = VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 7 if compact else 10)
	content.add_child(menu_box)
	_add_menu_button("JUGAR", _on_play, compact)
	var continue_button := _add_menu_button("CONTINUAR", _on_continue, compact)
	continue_button.disabled = true
	_add_menu_button("OPCIONES", _show_options, compact)
	_add_menu_button("CRÉDITOS", _show_credits, compact)
	_add_menu_button("SALIR", _on_exit, compact)

	options_box = VBoxContainer.new()
	options_box.visible = false
	options_box.add_theme_constant_override("separation", 10)
	content.add_child(options_box)
	options_box.add_child(_label("OPCIONES", 25, Color(0.94, 0.92, 0.88)))
	options_box.add_child(_label("VOLUMEN", 13, Color(0.82, 0.82, 0.82)))
	var volume := HSlider.new()
	volume.min_value = 0
	volume.max_value = 100
	volume.value = 80
	volume.custom_minimum_size = Vector2(220, 32)
	volume.value_changed.connect(_on_volume_changed)
	options_box.add_child(volume)
	var back_options := _make_button("VOLVER", compact)
	back_options.pressed.connect(_show_main)
	options_box.add_child(back_options)

	credits_box = VBoxContainer.new()
	credits_box.visible = false
	credits_box.add_theme_constant_override("separation", 8)
	content.add_child(credits_box)
	credits_box.add_child(_label("CRÉDITOS", 25, Color(0.94, 0.92, 0.88)))
	var credits_text := _label("SILENT NIGHT\nUn juego de terror protagonizado por Ciro.\n\nFotografía: Dmitriy Protsenko\nWikimedia Commons · Dominio público", 12, Color(0.82, 0.82, 0.82))
	credits_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	credits_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	credits_box.add_child(credits_text)
	var back_credits := _make_button("VOLVER", compact)
	back_credits.pressed.connect(_show_main)
	credits_box.add_child(back_credits)

func _label(caption: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	button.custom_minimum_size = Vector2(220, 38 if compact else 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_font_size_override("font_size", 14 if compact else 16)
	button.add_theme_color_override("font_color", Color(0.89, 0.88, 0.84))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	if menu_font != null:
		button.add_theme_font_override("font", menu_font)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.015, 0.016, 0.018, 0.72)
	normal.border_color = Color(0.36, 0.34, 0.31, 0.85)
	normal.set_border_width_all(1)
	normal.content_margin_top = 5
	normal.content_margin_bottom = 5
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.18, 0.025, 0.035, 0.94)
	hover.border_color = Color(0.58, 0.07, 0.09, 1.0)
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

extends Control

const SCHOOL_SCENE := "res://scenes/world.tscn"
const BACKGROUND_PATH := "res://assets/menu/school-background.jpg"
const FONT_PATH := "res://assets/fonts/DejaVuSansCondensed-Bold.ttf"

var menu_box: VBoxContainer
var options_box: VBoxContainer
var menu_font: FontFile

func _ready() -> void:
	menu_font = load(FONT_PATH) as FontFile if ResourceLoader.exists(FONT_PATH) else null
	_build_menu()

func _build_menu() -> void:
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
	shade.color = Color(0.015, 0.014, 0.012, 0.42)
	add_child(shade)

	# Granny-inspired composition: simple menu on the left, game title on the right.
	var left := VBoxContainer.new()
	left.anchor_left = 0.075
	left.anchor_top = 0.22
	left.anchor_bottom = 0.78
	left.anchor_right = 0.34
	left.add_theme_constant_override("separation", 20)
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(left)

	menu_box = VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 18)
	left.add_child(menu_box)
	_add_menu_button("PLAY", _on_play)
	_add_menu_button("MORE GAMES", _show_options)
	_add_menu_button("QUIT", _on_exit)

	options_box = VBoxContainer.new()
	options_box.visible = false
	options_box.add_theme_constant_override("separation", 14)
	left.add_child(options_box)
	options_box.add_child(_label("OPTIONS", 25, Color(0.94, 0.92, 0.88)))
	options_box.add_child(_label("VOLUME", 15, Color(0.82, 0.82, 0.82)))
	var volume := HSlider.new()
	volume.min_value = 0
	volume.max_value = 100
	volume.value = 80
	volume.custom_minimum_size = Vector2(210, 34)
	volume.value_changed.connect(_on_volume_changed)
	options_box.add_child(volume)
	var back := _make_button("BACK")
	back.pressed.connect(_show_main)
	options_box.add_child(back)

	var title := _label("SILENT", 64, Color(0.96, 0.94, 0.89))
	title.anchor_left = 0.53
	title.anchor_right = 0.96
	title.anchor_top = 0.27
	title.anchor_bottom = 0.70
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	add_child(title)

func _label(caption: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if menu_font != null:
		label.add_theme_font_override("font", menu_font)
	return label

func _add_menu_button(caption: String, action: Callable) -> void:
	var button := _make_button(caption)
	button.pressed.connect(action)
	menu_box.add_child(button)

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(190, 54)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color(0.96, 0.94, 0.89))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	if menu_font != null:
		button.add_theme_font_override("font", menu_font)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.008, 0.008, 0.008, 0.62)
	normal.set_content_margin_all(5)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.20, 0.025, 0.03, 0.88)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return button

func _show_main() -> void:
	menu_box.visible = true
	options_box.visible = false

func _show_options() -> void:
	menu_box.visible = false
	options_box.visible = true

func _on_volume_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value / 100.0, 0.001)))

func _on_play() -> void:
	get_tree().change_scene_to_file(SCHOOL_SCENE)

func _on_exit() -> void:
	get_tree().quit()

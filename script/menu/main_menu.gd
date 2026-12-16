extends Control

const SCHOOL_SCENE := "res://scenes/world.tscn"
const PHOTO_URL := "https://commons.wikimedia.org/wiki/Special:FilePath/Abandoned_School_(45542005632).jpg?width=1600"
const PHOTO_CACHE := "user://silent_night_menu.jpg"

var background: TextureRect
var request: HTTPRequest
var menu_box: VBoxContainer
var options_box: VBoxContainer
var credits_box: VBoxContainer
var continue_button: Button

func _ready() -> void:
	_build_menu()
	_load_background()

func _build_menu() -> void:
	background = TextureRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(background)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.02, 0.035, 0.68)
	add_child(shade)

	var left_panel := MarginContainer.new()
	left_panel.anchor_left = 0.045
	left_panel.anchor_top = 0.08
	left_panel.anchor_bottom = 0.92
	left_panel.anchor_right = 0.52
	left_panel.add_theme_constant_override("margin_left", 18)
	left_panel.add_theme_constant_override("margin_right", 18)
	left_panel.add_theme_constant_override("margin_top", 12)
	left_panel.add_theme_constant_override("margin_bottom", 12)
	add_child(left_panel)

	var viewport_size := get_viewport_rect().size
	left_panel.anchor_right = 0.88 if viewport_size.x < 700.0 else 0.52
	menu_box = VBoxContainer.new()
	menu_box.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_box.add_theme_constant_override("separation", 8 if viewport_size.y < 500.0 else 13)
	left_panel.add_child(menu_box)

	var eyebrow := Label.new()
	eyebrow.text = "UNA ESCUELA. UNA NOCHE. NINGUNA SALIDA."
	eyebrow.add_theme_font_size_override("font_size", 12)
	eyebrow.add_theme_color_override("font_color", Color(0.78, 0.8, 0.82))
	menu_box.add_child(eyebrow)

	var title := Label.new()
	title.text = "SILENT\nNIGHT"
	title.add_theme_font_size_override("font_size", 42 if viewport_size.y < 500.0 else 56)
	title.add_theme_color_override("font_color", Color(0.96, 0.96, 0.93))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	menu_box.add_child(title)

	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(76, 3)
	line.color = Color(0.68, 0.12, 0.12)
	menu_box.add_child(line)

	_add_menu_button("JUGAR", _on_play)
	continue_button = _add_menu_button("CONTINUAR", _on_continue)
	continue_button.disabled = true # Se habilitará cuando exista un sistema de guardado real.
	_add_menu_button("OPCIONES", _show_options)
	_add_menu_button("CRÉDITOS", _show_credits)
	_add_menu_button("SALIR", _on_exit)

	var footer := Label.new()
	footer.text = "CIRO NO DEBIÓ VOLVER."
	footer.add_theme_font_size_override("font_size", 11)
	footer.add_theme_color_override("font_color", Color(0.68, 0.69, 0.7))
	menu_box.add_child(footer)

	options_box = VBoxContainer.new()
	options_box.visible = false
	options_box.add_theme_constant_override("separation", 12)
	left_panel.add_child(options_box)
	var options_title := Label.new()
	options_title.text = "OPCIONES"
	options_title.add_theme_font_size_override("font_size", 30)
	options_box.add_child(options_title)
	var volume_label := Label.new()
	volume_label.text = "VOLUMEN"
	options_box.add_child(volume_label)
	var volume := HSlider.new()
	volume.min_value = 0
	volume.max_value = 100
	volume.value = 80
	volume.custom_minimum_size = Vector2(220, 32)
	volume.value_changed.connect(_on_volume_changed)
	options_box.add_child(volume)
	var back_options := _make_button("VOLVER")
	back_options.pressed.connect(_show_main)
	options_box.add_child(back_options)

	credits_box = VBoxContainer.new()
	credits_box.visible = false
	credits_box.add_theme_constant_override("separation", 10)
	left_panel.add_child(credits_box)
	var credits_title := Label.new()
	credits_title.text = "CRÉDITOS"
	credits_title.add_theme_font_size_override("font_size", 30)
	credits_box.add_child(credits_title)
	var credits_text := Label.new()
	credits_text.text = "SILENT NIGHT\nUn juego de terror protagonizado por Ciro.\n\nFotografía: Dmitriy Protsenko\nWikimedia Commons · Dominio público\nArchivo: Abandoned School (45542005632).jpg"
	credits_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	credits_text.add_theme_font_size_override("font_size", 13)
	credits_box.add_child(credits_text)
	var back_credits := _make_button("VOLVER")
	back_credits.pressed.connect(_show_main)
	credits_box.add_child(back_credits)

	request = HTTPRequest.new()
	request.timeout = 20.0
	request.request_completed.connect(_on_photo_downloaded)
	add_child(request)

func _add_menu_button(caption: String, action: Callable) -> Button:
	var button := _make_button(caption)
	button.pressed.connect(action)
	menu_box.add_child(button)
	return button

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(210, 40 if get_viewport_rect().size.y < 500.0 else 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color(0.93, 0.93, 0.91))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.025, 0.03, 0.045, 0.72)
	normal.border_width_left = 3
	normal.border_color = Color(0.48, 0.08, 0.08, 0.95)
	normal.content_margin_left = 16
	normal.corner_radius_top_left = 2
	normal.corner_radius_bottom_left = 2
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.22, 0.035, 0.04, 0.9)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	return button

func _load_background() -> void:
	if FileAccess.file_exists(PHOTO_CACHE):
		var cached := Image.new()
		if cached.load(PHOTO_CACHE) == OK:
			background.texture = ImageTexture.create_from_image(cached)
			return
	if request.request(PHOTO_URL) != OK:
		push_warning("No se pudo iniciar la descarga de la fotografía del menú.")

func _on_photo_downloaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		push_warning("No se pudo descargar la fotografía del menú. Se mantiene el fondo oscuro.")
		return
	var photo := Image.new()
	var error := photo.load_jpg_from_buffer(body)
	if error != OK:
		push_warning("La fotografía descargada no se pudo abrir.")
		return
	photo.resize(1600, 1067, Image.INTERPOLATE_LANCZOS)
	photo.save_jpg(PHOTO_CACHE, 0.82)
	background.texture = ImageTexture.create_from_image(photo)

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

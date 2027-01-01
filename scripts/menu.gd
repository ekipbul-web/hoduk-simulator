extends Control

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color(0.055, 0.075, 0.09, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var glow := ColorRect.new()
	glow.color = Color(0.16, 0.22, 0.18, 1.0)
	glow.position = Vector2(0, 360)
	glow.size = Vector2(1280, 360)
	background.add_child(glow)

	var title := Label.new()
	title.text = "HÖDÜK"
	title.position = Vector2(70, 95)
	title.size = Vector2(700, 110)
	title.add_theme_font_size_override("font_size", 88)
	title.add_theme_color_override("font_color", Color(1.0, 0.73, 0.12))
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "SIMULATOR  •  BİR MAHALLE MACERASI"
	subtitle.position = Vector2(82, 205)
	subtitle.size = Vector2(700, 48)
	subtitle.add_theme_font_size_override("font_size", 25)
	subtitle.add_theme_color_override("font_color", Color(0.96, 0.91, 0.79))
	add_child(subtitle)

	var description := Label.new()
	description.text = "Kendi mahalleni keşfet. İş bul, para kazan,\nevinin ve hayatının sahibi ol."
	description.position = Vector2(85, 300)
	description.size = Vector2(620, 100)
	description.add_theme_font_size_override("font_size", 24)
	description.add_theme_color_override("font_color", Color(0.82, 0.85, 0.83))
	add_child(description)

	var play := Button.new()
	play.text = "MAHALLEYE GİR"
	play.position = Vector2(85, 455)
	play.size = Vector2(390, 82)
	play.add_theme_font_size_override("font_size", 32)
	play.add_theme_color_override("font_color", Color(0.08, 0.08, 0.07))
	play.add_theme_stylebox_override("normal", _button_style(Color(1.0, 0.72, 0.08)))
	play.add_theme_stylebox_override("hover", _button_style(Color(1.0, 0.82, 0.24)))
	play.pressed.connect(_start_game)
	add_child(play)

	var version := Label.new()
	version.text = "ERKEN ERİŞİM  •  v0.1.0"
	version.position = Vector2(88, 660)
	version.add_theme_font_size_override("font_size", 17)
	version.add_theme_color_override("font_color", Color(0.66, 0.69, 0.66))
	add_child(version)

	var side_note := Label.new()
	side_note.text = "AÇIK DÜNYA\nMAHALLE HAYATI\nGÖREVLER VE MESLEKLER"
	side_note.position = Vector2(850, 250)
	side_note.size = Vector2(360, 180)
	side_note.add_theme_font_size_override("font_size", 27)
	side_note.add_theme_color_override("font_color", Color(0.95, 0.9, 0.77))
	add_child(side_note)

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	style.content_margin_left = 20
	style.content_margin_right = 20
	return style

func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")

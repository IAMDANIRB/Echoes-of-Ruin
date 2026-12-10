extends CanvasLayer

@onready var fondo: ColorRect = $Fondo
@onready var contenido: Control = $Contenido
@onready var boton: Button = $Contenido/Menu

func _ready():
	visible = false
	boton.pressed.connect(_on_menu_pressed)
	_estilizar_boton(boton)

func mostrar():
	visible = true
	get_tree().paused = true
	fondo.modulate.a = 0.0
	contenido.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(fondo, "modulate:a", 1.0, 0.6)
	tween.tween_property(contenido, "modulate:a", 1.0, 0.6)
	boton.grab_focus()

func _on_menu_pressed():
	visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")

func _caja(fondo_c: Color, borde: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fondo_c
	s.border_color = borde
	s.set_border_width_all(2)
	s.set_corner_radius_all(0)
	s.content_margin_left = 24
	s.content_margin_right = 24
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func _estilizar_boton(b: Button):
	b.custom_minimum_size = Vector2(200, 0)
	b.add_theme_stylebox_override("normal", _caja(Color("#1B1B22"), Color("#6B6B7A")))
	b.add_theme_stylebox_override("hover", _caja(Color("#7A1F2B"), Color("#E0525F")))
	b.add_theme_stylebox_override("pressed", _caja(Color("#4A121A"), Color("#E0525F")))
	b.add_theme_stylebox_override("focus", _caja(Color("#7A1F2B"), Color("#E0525F")))
	b.add_theme_color_override("font_color", Color("#D8D8E0"))
	b.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	b.add_theme_color_override("font_pressed_color", Color("#FFC9CE"))
	b.add_theme_color_override("font_focus_color", Color("#FFFFFF"))

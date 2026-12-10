extends CanvasLayer

@onready var slider_musica: HSlider = $Panel/VBox/Musica/Slider
@onready var slider_sfx: HSlider = $Panel/VBox/Efectos/Slider
@onready var check_pantalla: CheckButton = $Panel/VBox/PantallaCompleta
@onready var check_crt: CheckButton = $Panel/VBox/CRT
@onready var boton_volver: Button = $Panel/VBox/Volver

func _ready():
	visible = false
	slider_musica.value_changed.connect(_on_musica)
	slider_sfx.value_changed.connect(_on_sfx)
	check_pantalla.toggled.connect(_on_pantalla)
	check_crt.toggled.connect(_on_crt)
	boton_volver.pressed.connect(cerrar)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("#1B1B22")
	estilo.border_color = Color("#6B6B7A")
	estilo.set_border_width_all(2)
	estilo.content_margin_left = 32
	estilo.content_margin_right = 32
	estilo.content_margin_top = 24
	estilo.content_margin_bottom = 24
	$Panel.add_theme_stylebox_override("panel", estilo)

func abrir():
	# set_value_no_signal: coloca el valor sin disparar el cambio
	slider_musica.set_value_no_signal(Settings.volumen_musica)
	slider_sfx.set_value_no_signal(Settings.volumen_sfx)
	check_pantalla.set_pressed_no_signal(Settings.pantalla_completa)
	check_crt.set_pressed_no_signal(Settings.crt)
	visible = true
	boton_volver.grab_focus()

func cerrar():
	visible = false
	Settings.guardar()

func _on_musica(v: float):
	Settings.volumen_musica = v
	Settings.aplicar()

func _on_sfx(v: float):
	Settings.volumen_sfx = v
	Settings.aplicar()

func _on_pantalla(activo: bool):
	Settings.pantalla_completa = activo
	Settings.aplicar()

func _on_crt(activo: bool):
	Settings.crt = activo
	Settings.aplicar()

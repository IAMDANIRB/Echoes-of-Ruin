extends CanvasLayer

@onready var fondo : ColorRect = $Fondo
@onready var contenido : VBoxContainer = $Contenido

func _ready():
	visible = false
	GlobalSignals.OnPlayerDied.connect(mostrar)
	$Contenido/Menu.pressed.connect(_on_menu_pressed)

func mostrar():
	visible = true
	fondo.modulate.a = 0.0
	contenido.modulate.a = 0.0
	get_tree().paused = true

	var tween := create_tween()
	tween.tween_property(fondo, "modulate:a", 1.0, 0.6)
	tween.tween_property(contenido, "modulate:a", 1.0, 0.4)
	await tween.finished
	$Contenido/Menu.grab_focus()

func _on_menu_pressed():
	visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")

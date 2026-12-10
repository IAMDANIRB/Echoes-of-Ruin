extends CanvasLayer

func _ready():
	visible = Settings.crt
	Settings.crt_cambiado.connect(_on_crt_cambiado)

func _on_crt_cambiado(activo: bool):
	visible = activo

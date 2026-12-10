extends Node

const RUTA := "user://settings.cfg"

var volumen_musica := 0.8
var volumen_sfx := 0.8
var pantalla_completa := false
var crt := true

signal crt_cambiado(activo: bool)

func _ready():
	cargar()
	aplicar()

func cargar():
	var cfg := ConfigFile.new()
	if cfg.load(RUTA) != OK:
		return   # primera vez: se quedan los valores por defecto
	volumen_musica = cfg.get_value("audio", "musica", volumen_musica)
	volumen_sfx = cfg.get_value("audio", "sfx", volumen_sfx)
	pantalla_completa = cfg.get_value("video", "pantalla_completa", pantalla_completa)
	crt = cfg.get_value("video", "crt", crt)

func guardar():
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "musica", volumen_musica)
	cfg.set_value("audio", "sfx", volumen_sfx)
	cfg.set_value("video", "pantalla_completa", pantalla_completa)
	cfg.set_value("video", "crt", crt)
	cfg.save(RUTA)

func aplicar():
	_set_bus("Music", volumen_musica)
	_set_bus("SFX", volumen_sfx)
	if pantalla_completa:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	crt_cambiado.emit(crt)

func _set_bus(nombre: String, lineal: float):
	var idx := AudioServer.get_bus_index(nombre)
	if idx == -1:
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(lineal))
	AudioServer.set_bus_mute(idx, lineal <= 0.001)

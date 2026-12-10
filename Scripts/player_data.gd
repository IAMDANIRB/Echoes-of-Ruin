extends Node

const NIVEL_FINAL := 3

var nivel : int = 1
var cur_hp : int = 8
var max_hp : int = 8
var move_speed : float = 50.0
var shoot_rate : float = 0.4
var damage_bonus : int = 0   # se suma al daño base del proyectil

func reset():
	nivel = 1
	cur_hp = 8
	max_hp = 8
	move_speed = 50.0
	shoot_rate = 0.4
	damage_bonus = 0

func aplicar_buff(tipo: String):
	match tipo:
		"damage":
			damage_bonus += 1
		"speed":
			move_speed += 8.0
		"fire_rate":
			shoot_rate = maxf(0.12, shoot_rate * 0.85)

func es_ultimo_nivel() -> bool:
	return nivel >= NIVEL_FINAL

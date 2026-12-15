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

# Escalado de la dificultad de los enemigos según el nivel
const ESCALA_VIDA := 0.4        # +40 % de vida por nivel
const ESCALA_VELOCIDAD := 0.15  # +15 % de velocidad por nivel

func mult_vida() -> float:
	return 1.0 + ESCALA_VIDA * (nivel - 1)

func mult_velocidad() -> float:
	return 1.0 + ESCALA_VELOCIDAD * (nivel - 1)

func bonus_dano() -> int:
	# nivel 1 y 2: +0, nivel 3: +1
	return floori((nivel - 1) / 2.0)

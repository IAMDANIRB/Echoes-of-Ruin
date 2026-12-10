extends Area2D

@export var base_speed : float = 100
var owner_character : CharacterBody2D

func _process(delta):
	translate(-transform.y * base_speed * delta)

func _on_body_entered(body):
	if body == owner_character:
		return

	if body.has_method("take_damage"):
		var dano := 1
		# solo los disparos del jugador reciben el bonus
		if owner_character and owner_character.is_in_group("Player"):
			dano += PlayerData.damage_bonus
		body.take_damage(dano)

	queue_free()

func _on_timer_timeout() -> void:
	pass 

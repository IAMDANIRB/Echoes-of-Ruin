extends Area2D

@export var boss : Enemy

func _ready():
	GlobalSignals.OnDefeatEnemy.connect(_on_defeat_enemy)
	visible = false
	$CollisionShape2D.disabled = true

func _on_defeat_enemy(enemy : Enemy):
	if enemy != boss:
		return

	visible = true
	$CollisionShape2D.set_deferred("disabled", false)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	set_deferred("monitoring", false)
	body.save_stats()

	if PlayerData.es_ultimo_nivel():
		Music.stop()
		Victoria.mostrar()
	else:
		BuffSelect.mostrar()
		await BuffSelect.elegido
		PlayerData.nivel += 1
		Transition.reload_scene()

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
	body.save_stats()
	get_tree().reload_current_scene.call_deferred()

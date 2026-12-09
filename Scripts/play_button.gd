extends Button

func _on_pressed() -> void:
	PlayerData.reset()
	get_tree().change_scene_to_file("res://Scenes/Levels/level_1.tscn")

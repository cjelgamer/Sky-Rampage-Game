extends Node2D



func _on_button_jugar_pressed() -> void:
	get_tree().change_scene_to_file("res://src/Scenes/Level_1.tscn")
	pass # Replace with function body.




func _on_button_pressed() -> void:
	get_tree().quit()
	pass # Replace with function body.

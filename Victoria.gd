extends Control

func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://src/Scenes/Menu.tscn")

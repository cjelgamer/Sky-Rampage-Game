extends Control

var nivel_actual := ""

func configurar(nivel: String):
	nivel_actual = nivel

func _on_reintentar_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://src/Scenes/%s.tscn" % nivel_actual)

func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://src/Scenes/Menu.tscn")

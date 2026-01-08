extends Node2D

var enemigos_vivos := 2

func enemigo_muerto():
	enemigos_vivos -= 1
	print("☠ Enemigo muerto. Restan:", enemigos_vivos)

	if enemigos_vivos <= 0:
		mostrar_victoria()

func mostrar_victoria():
	get_tree().paused = true

	var escena = preload("res://Victoria.tscn").instantiate()
	add_child(escena)

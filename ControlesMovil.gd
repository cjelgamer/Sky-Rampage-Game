extends Control

# IZQUIERDA
func _on_button_izquierda_button_down():
	Input.action_press("mover_izquierda")

func _on_button_izquierda_button_up():
	Input.action_release("mover_izquierda")


# DERECHA
func _on_button_derecha_button_down():
	Input.action_press("mover_derecha")

func _on_button_derecha_button_up():
	Input.action_release("mover_derecha")


# SALTAR
func _on_button_saltar_button_down():
	Input.action_press("saltar")

func _on_button_saltar_button_up():
	Input.action_release("saltar")


# DISPARAR
func _on_button_disparar_button_down():
	Input.action_press("disparar")

func _on_button_disparar_button_up():
	Input.action_release("disparar")

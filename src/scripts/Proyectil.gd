extends CharacterBody2D

@export var velocidad: float = 400.0
var direccion: Vector2 = Vector2.UP

func _physics_process(delta):
	# Usamos move_and_collide en lugar de position += ... para no empujar otros cuerpos
	var colision = move_and_collide(direccion * velocidad * delta)

	if colision:
		var body = colision.get_collider()

		# Si golpea al enemigo, le hace daño
		if body and body.is_in_group("enemigo"):
			if body.has_method("recibir_daño"):
				body.call("recibir_daño")
		
		# Desaparece siempre tras colisionar con algo
		queue_free()
		return

	# Si sale de la pantalla, eliminarlo también
	if global_position.y < -50 or global_position.y > 1000:
		queue_free()

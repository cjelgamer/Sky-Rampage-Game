extends CharacterBody2D

@export var velocidad: float = 350.0
@export var direccion: Vector2 = Vector2.DOWN
@export var anim_velocidad: float = 1.0

# 🐦 Hedor corto (AVE)
@export var duracion_hedor_ave: float = 0.8

# 🦇 Hedor largo (MURCIÉLAGO)
@export var duracion_hedor_murcielago: float = 1.5

# ⏱️ Duración activa
var duracion_hedor: float = 1.2

# ⏱️ Fade
@export var tiempo_fade: float = 0.6

var jugador: Node = null
var rastreo_activo: bool = false

var en_hedor: bool = false
var tiempo_hedor: float = 0.0
var ya_daño: bool = false  # 🔒 Para evitar daño múltiple del mismo proyectil

@onready var sprite: Sprite2D = $Sprite2D
@onready var colision: CollisionShape2D = $CollisionShape2D


func _ready():
	add_to_group("proyectil_enemigo")

	if has_node("AnimationPlayer"):
		$AnimationPlayer.speed_scale = anim_velocidad
		if $AnimationPlayer.has_animation("idle"):
			$AnimationPlayer.play("idle")

	sprite.modulate.a = 1.0


func _physics_process(delta):
	# 🟢 HEDOR EN EL SUELO
	if en_hedor:
		tiempo_hedor += delta

		# 🔥 DAÑO SI EL JUGADOR TOCA EL HEDOR (desde cualquier dirección)
		# Solo dañar UNA vez por proyectil
		if not ya_daño:
			# Buscar al jugador dinámicamente si no tenemos referencia
			if not jugador or not jugador.is_inside_tree():
				jugador = get_tree().get_first_node_in_group("jugador")
			
			if jugador and jugador.is_inside_tree():
				# Calcular distancia entre el proyectil y el jugador
				var distancia = global_position.distance_to(jugador.global_position)
				# Radio de colisión - debe chocar físicamente con el objeto
				var radio_colision = 15.0
				
				if distancia < radio_colision:
					if jugador.has_method("recibir_golpe"):
						jugador.recibir_golpe()
						ya_daño = true  # 🔒 Marcar que ya hizo daño

		# 🔹 Fade
		if tiempo_hedor >= duracion_hedor - tiempo_fade:
			var t := (tiempo_hedor - (duracion_hedor - tiempo_fade)) / tiempo_fade
			sprite.modulate.a = clamp(1.0 - t, 0.0, 1.0)

		if tiempo_hedor >= duracion_hedor:
			queue_free()
		return

	# 🔹 Movimiento normal (en el aire)
	if rastreo_activo and jugador and jugador.is_inside_tree():
		var dir: Vector2 = (jugador.global_position - global_position).normalized()
		direccion = direccion.lerp(dir, 0.12)

	var collision = move_and_collide(direccion * velocidad * delta)
	if collision:
		var body = collision.get_collider()

		if body and body.is_in_group("jugador"):
			if body.has_method("recibir_golpe"):
				body.recibir_golpe()

		activar_hedor()
		return

	if not get_viewport_rect().has_point(global_position):
		queue_free()


# 💩 ACTIVAR HEDOR
func activar_hedor():
	if en_hedor:
		return

	en_hedor = true
	velocidad = 0.0
	direccion = Vector2.ZERO
	tiempo_hedor = 0.0
	sprite.modulate.a = 1.0

	if has_node("AnimationPlayer"):
		$AnimationPlayer.stop()
		if $AnimationPlayer.has_animation("hedor"):
			$AnimationPlayer.play("hedor")


func configurar_como_ave():
	duracion_hedor = duracion_hedor_ave


func configurar_como_murcielago():
	duracion_hedor = duracion_hedor_murcielago

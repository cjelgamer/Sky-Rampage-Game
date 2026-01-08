extends CharacterBody2D

@export var velocidad_base: float = 120.0          
@export var escena_proyectil_enemigo: PackedScene
@export var tiempo_disparo_base: float = 1.8
@export var anim_caja_velocidad: float = 1.5
@export var velocidad_max: float = 700.0
@export var velocidad_proyectil_base: float = 300.0  

@export var escena_moneda: PackedScene

enum Estado { ATACANDO, SOLTANDO_MONEDAS }
var estado_actual := Estado.ATACANDO


# 🟢 Duración del hedor del popó del ave
@export var duracion_hedor_ave: float = 2.0

@export var vida_maxima := 3
var vida_actual := vida_maxima
var ui_vida: Node = null


var direccion: int = 1
var velocidad_actual: float
var golpes_recibidos: int = 0
var tiempo_disparo_actual: float
var jugador: Node = null
var animacion_actual: String = ""

# Golpes necesarios para cambiar de nivel
var golpes_para_cambiar_nivel: int = 5  


func _ready():
	add_to_group("enemigo")

	velocidad_actual = velocidad_base
	tiempo_disparo_actual = tiempo_disparo_base

	jugador = get_tree().get_root().get_node_or_null("Main/Jugador")

	if has_node("AnimationPlayer"):
		cambiar_animacion("volar")

	# 🎨 Solo disparar si NO estamos en el menú (enemigos decorativos)
	var scene_name = get_tree().current_scene.name
	if scene_name != "Menu":
		comportamiento_principal()

	
	if get_tree().current_scene.name == "Level_3":
		vida_actual = vida_maxima
		ui_vida = get_tree().get_first_node_in_group("ui_ave")
		if ui_vida:
			ui_vida.actualizar(vida_actual, vida_maxima)	


func _physics_process(delta):
	var movimiento = Vector2(direccion * velocidad_actual, 0)
	var collision = move_and_collide(movimiento * delta)

	if collision:
		direccion *= -1
		$Sprite2D.flip_h = (direccion == 1)
		cambiar_animacion("volar")

	# Oscilación vertical suave
	global_position.y += sin(Time.get_ticks_msec() / 400.0) * 0.5


func cambiar_animacion(nombre: String):
	if has_node("AnimationPlayer") and animacion_actual != nombre:
		animacion_actual = nombre
		$AnimationPlayer.play(nombre)


func comportamiento_principal():
	while true:
		# 🔫 FASE ATAQUE
		estado_actual = Estado.ATACANDO
		var tiempo_ataque := randf_range(2.0, 4.0)
		var t := 0.0

		while t < tiempo_ataque:
			if estado_actual != Estado.ATACANDO:
				break

			disparar()
			var espera := randf_range(0.4, tiempo_disparo_actual)
			await get_tree().create_timer(espera).timeout
			t += espera

		# 🪙 FASE MONEDAS
		estado_actual = Estado.SOLTANDO_MONEDAS
		soltar_monedas()

		# pausa sin atacar
		await get_tree().create_timer(randf_range(1.0, 2.0)).timeout

func disparar():
	if escena_proyectil_enemigo == null:
		print("⚠️ No se asignó la escena del proyectil enemigo.")
		return

	var proyectil = escena_proyectil_enemigo.instantiate()
	proyectil.global_position = global_position + Vector2(0, 20)

	# 🔹 Parámetros del proyectil
	proyectil.jugador = jugador
	proyectil.rastreo_activo = true
	proyectil.configurar_como_ave()

	# 🔹 Velocidad aleatoria
	var random_factor = randf_range(0.8, 1.2)
	proyectil.velocidad = (velocidad_proyectil_base + golpes_recibidos * 30) * random_factor

	# 🔹 Predicción simple del movimiento del jugador
	if jugador:
		var prediccion_tiempo = 0.25
		var prediccion_pos = jugador.global_position + jugador.velocity * prediccion_tiempo
		var dir = (prediccion_pos - global_position).normalized()
		proyectil.direccion = Vector2.DOWN.lerp(dir, 0.4).normalized()
	else:
		proyectil.direccion = Vector2.DOWN

	get_tree().current_scene.call_deferred("add_child", proyectil)
	cambiar_animacion("volar")


func recibir_daño():
	var scene_name = get_tree().current_scene.name

	# ================= LEVEL 3 =================
	if scene_name == "Level_3":
		vida_actual -= 1

		if ui_vida:
			ui_vida.actualizar(vida_actual, vida_maxima)

		if vida_actual <= 0:
			morir()
		return
	# ===========================================

	golpes_recibidos += 1
	print("🔥 Ave golpeada:", golpes_recibidos, "veces")

	# Actualizar UI
	var label = get_tree().get_root().get_node_or_null("Level_1/CanvasLayer/LabelGolpes")
	if label:
		label.text = str(golpes_recibidos) + " / " + str(golpes_para_cambiar_nivel)

	# Ajustes de dificultad
	velocidad_actual = min(velocidad_actual * 1.1, velocidad_max)
	anim_caja_velocidad *= 1.15
	tiempo_disparo_actual = max(tiempo_disparo_actual * 0.92, 0.35)
	velocidad_proyectil_base = min(velocidad_proyectil_base + 20, 600)

	if golpes_recibidos >= golpes_para_cambiar_nivel:
		cambiar_nivel()

func cambiar_nivel():
	var scene_name = get_tree().current_scene.name

	if scene_name == "Level_3":
		# 🚫 En Level_3 el enemigo NO cambia nivel
		return

	if scene_name == "Level_1":
		print("🎉 Nivel completado, cargando Level_2.tscn...")
		get_tree().change_scene_to_file("res://src/Scenes/Level_2.tscn")

func morir():
	queue_free()

	var level = get_tree().current_scene
	if level.has_method("enemigo_muerto"):
		level.enemigo_muerto()


func soltar_monedas():
	if escena_moneda == null:
		return

	var scene_name = get_tree().current_scene.name

	var min_monedas := 1
	var max_monedas := 3

	if scene_name == "Level_3":
		max_monedas = 2   # 🔥 LIMITAMOS EN NIVEL 3

	var cantidad := randi_range(min_monedas, max_monedas)

	for i in range(cantidad):
		var moneda = escena_moneda.instantiate()
		moneda.global_position = global_position + Vector2(
			randf_range(-20, 20),
			randf_range(-5, 5)
		)
		get_tree().current_scene.add_child(moneda)

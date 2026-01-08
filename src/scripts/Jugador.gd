extends CharacterBody2D

@export var velocidad: float = 110.0        # 🔹 un pelín más lenta
@export var salto_fuerza: float = -250.0
@export var gravedad: float = 900.0
@export var escena_proyectil: PackedScene
@export var tiempo_recarga: float = 0.5

# ❤️ VIDAS
@export var vidas_maximas: int = 3
var vidas_actuales: int
var corazones_ui: Node = null


var direccion: int = 0
var puede_disparar: bool = true
var animacion_actual: String = ""
var esta_vivo: bool = true
var invencible: bool = false

var monedas := 0
var monedas_ui: Node = null

@export var duracion_bonus := 10.0
var bonus_doble_disparo := false


func _ready():
	add_to_group("jugador")
	vidas_actuales = vidas_maximas
	# Buscar la escena Corazones en el árbol
	corazones_ui = get_tree().get_first_node_in_group("corazones")
	if corazones_ui:
		corazones_ui.actualizar_corazones(vidas_actuales)
	else:
		print("no se encontro corazones")
	
	monedas_ui = get_tree().get_first_node_in_group("monedas_ui")
	if monedas_ui:
		monedas_ui.actualizar(monedas)

	if has_node("AnimationPlayer"):
		cambiar_animacion("idle")


func _physics_process(delta):
	if not esta_vivo:
		return

	aplicar_gravedad(delta)
	procesar_movimiento()
	procesar_salto()
	procesar_disparo()
	move_and_slide()


# --- Movimiento horizontal ---
func procesar_movimiento():
	direccion = 0
	if Input.is_action_pressed("mover_izquierda"):
		direccion = -1
		$Sprite2D.flip_h = false
	elif Input.is_action_pressed("mover_derecha"):
		direccion = 1
		$Sprite2D.flip_h = true

	velocity.x = direccion * velocidad

	if direccion == 0 and is_on_floor():
		cambiar_animacion("idle")


# --- Aplicar gravedad ---
func aplicar_gravedad(delta):
	if not is_on_floor():
		velocity.y += gravedad * delta
	elif velocity.y > 0:
		velocity.y = 0


# --- Salto ---
func procesar_salto():
	if Input.is_action_just_pressed("saltar") and is_on_floor():
		velocity.y = salto_fuerza


# --- Disparo ---
func procesar_disparo():
	if Input.is_action_just_pressed("disparar") and puede_disparar:
		disparar_proyectil()
		puede_disparar = false
		await get_tree().create_timer(tiempo_recarga).timeout
		puede_disparar = true


# --- Crear proyectil ---
func disparar_proyectil():
	if escena_proyectil == null:
		push_warning("escena_proyectil no asignada")
		return
		
	if bonus_doble_disparo:
		disparar_doble()
	else:
		disparar_simple()



func disparar_simple():
	var proyectil = escena_proyectil.instantiate()
	proyectil.global_position = $PuntoDisparo.global_position + Vector2(0, -20)
	proyectil.direccion = Vector2.UP
	proyectil.velocidad = 220.0
	get_tree().current_scene.add_child(proyectil)

func disparar_doble():
	var base_pos = $PuntoDisparo.global_position + Vector2(0, -20)

	var offset_x := 8      # 🔑 separación real segura
	var spread := 0.12     # ángulo casi vertical

	var izquierda = escena_proyectil.instantiate()
	izquierda.global_position = base_pos + Vector2(-offset_x, 0)
	izquierda.direccion = Vector2(-spread, -1).normalized()
	izquierda.velocidad = 220.0

	var derecha = escena_proyectil.instantiate()
	derecha.global_position = base_pos + Vector2(offset_x, 0)
	derecha.direccion = Vector2(spread, -1).normalized()
	derecha.velocidad = 220.0

	get_tree().current_scene.add_child(izquierda)
	get_tree().current_scene.add_child(derecha)


# --- Animaciones ---
func cambiar_animacion(nombre: String):
	if has_node("AnimationPlayer") and animacion_actual != nombre:
		animacion_actual = nombre
		$AnimationPlayer.play(nombre)


# --- Detección de impacto desde proyectil enemigo ---
func recibir_golpe():
	if not esta_vivo or invencible:
		return

	vidas_actuales -= 1
	#print("💔 Vida perdida. Vidas restantes:", vidas_actuales)
	if corazones_ui:
		corazones_ui.actualizar_corazones(vidas_actuales)
		
	if vidas_actuales <= 0:
		jugador_muere()
	else:
		activar_invencibilidad()


func activar_invencibilidad():
	invencible = true

	# feedback visual opcional
	modulate.a = 0.5

	await get_tree().create_timer(1.0).timeout

	modulate.a = 1.0
	invencible = false



# --- Muerte del jugador ---
func jugador_muere():
	esta_vivo = false
	print("💀 El jugador ha muerto.")
	set_physics_process(false)

	mostrar_game_over()

func mostrar_game_over():
	var escena = preload("res://GameOver.tscn").instantiate()
	get_tree().current_scene.add_child(escena)

	var nivel = get_tree().current_scene.name
	escena.configurar(nivel)

	get_tree().paused = true

	
func recoger_moneda():
	monedas += 1
	print("🪙 Monedas:", monedas)
	if monedas_ui:
		monedas_ui.actualizar(monedas)

	verificar_bonus()
	
func verificar_bonus():
	if monedas % 10 == 0:
		activar_doble_disparo()

func activar_doble_disparo():
	if bonus_doble_disparo:
		return

	bonus_doble_disparo = true
	print("🔥 BONUS: doble disparo activado")

	await get_tree().create_timer(duracion_bonus).timeout
	bonus_doble_disparo = false
	print("❄️ BONUS terminado")

	

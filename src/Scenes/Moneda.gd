extends Area2D

@export var tiempo_vida := 5.0
@export var gravedad := 900.0
@export var velocidad_caida_max := 600.0

var recogida := false
var velocidad_y := 0.0
var en_suelo := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_suelo: RayCast2D = $RayCast2D


func _ready():
	add_to_group("moneda")
	sprite.play("moneda_cayendo")
	monitoring = true
	#aaaaprint("🪙 Moneda lista, esperando jugador...")


func _physics_process(delta):
	if en_suelo:
		return

	velocidad_y += gravedad * delta
	velocidad_y = min(velocidad_y, velocidad_caida_max)
	global_position.y += velocidad_y * delta

	if ray_suelo.is_colliding():
		en_suelo = true
		velocidad_y = 0

		var punto = ray_suelo.get_collision_point()
		global_position.y = punto.y - 6

		sprite.play("animacion_moneda_suelo")
		#print("🪙 Moneda en el suelo")

		await get_tree().create_timer(tiempo_vida).timeout
		#print("🪙 Moneda desaparece por tiempo")
		queue_free()


func _on_body_entered(body):
	#print("⚡ Algo entró en la moneda:", body.name)

	if recogida:
		return

	if body.is_in_group("jugador"):
		#print("✅ Jugador recogió la moneda")
		recogida = true

		if body.has_method("recoger_moneda"):
			body.recoger_moneda()

		queue_free()

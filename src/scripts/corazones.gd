extends Control

@onready var contenedor := get_node("Contenedor_corazones")
var corazones: Array = []

func _ready():
	if contenedor == null:
		push_error("❌ No se encontró Contenedor_corazones")
		return

	corazones = contenedor.get_children()
	actualizar_corazones(3)

func actualizar_corazones(vidas_actuales: int):
	for i in range(corazones.size()):
		corazones[i].visible = i < vidas_actuales

extends Control

@onready var label := $HBoxContainer/Label as Label

func _ready():
	if label == null:
		push_error("❌ Label no encontrado en MonedasUI")
		return

	label.text = "0"

func actualizar(cantidad: int):
	if label:
		label.text = str(cantidad)
 

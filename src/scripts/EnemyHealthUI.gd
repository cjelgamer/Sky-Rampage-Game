extends Control

func actualizar(actual: int, maximo: int):
	$LabelVida.text = str(actual) + " / " + str(maximo)

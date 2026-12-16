extends Node2D

@export_multiline var texto = "Para andar utilize as teclas 'A' e 'D'"

func _ready():
	$PanelContainer/Label.text = texto

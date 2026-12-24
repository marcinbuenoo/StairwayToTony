extends Area2D

func _ready():
	$Dica.hide()
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.has_method("finish_level"):
		body.finish_level()
		$Dica.show()

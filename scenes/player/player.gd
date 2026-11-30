extends CharacterBody2D

@export var gravity = 900
@export var speed = 100

func _physics_process(delta):
	var direction = Input.get_axis("move_left","move_right")
	
	velocity.x = speed * direction
	
	if not is_on_floor():
		velocity.y += gravity * delta
	
	move_and_slide()
	

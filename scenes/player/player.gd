extends CharacterBody2D

@export var speed = 100
@export var run_speed = 160
@export var acceleration = 800
@export var friction = 1000
@export var air_friction = 300
@export var jump_height = 48.0
@export var time_to_apex = 0.35
@export var jump_cut = 0.5
@export var fall_multiplier = 1.5
var spawn_position = Vector2.ZERO

@export var jump_buffer_time = 0.1
var jump_buffer_timer = 0.0

@export var coyote_time = 0.1
var coyote_timer = 0.0

# O @onready calcula o valor depois que a cena carrega e os números do Inspetor já estão aplicados.
@onready var gravity = 2 * jump_height / (time_to_apex * time_to_apex)
@onready var jump_velocity = -2 * jump_height / time_to_apex
@onready var sprite = $Node2D/AnimatedSprite2D

func _ready():
	spawn_position = Vector2(global_position)

func _physics_process(delta):
	var direction = Input.get_axis("move_left","move_right")
	
	var current_speed = speed
	if Input.is_action_pressed("run"):
		current_speed = run_speed
		
	var current_friction = friction
	if not is_on_floor():
		current_friction = air_friction
	
	if Input.is_action_just_pressed("restart"):
		die()
	
	# Peso de movimentação e animação
	if direction != 0:
		velocity.x = move_toward(velocity.x, current_speed * direction, acceleration * delta)
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, current_friction * delta)
		
	# Coyote Time
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta
		
	# Jump Buffer
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta
		
	# Configuração do pulo
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = jump_velocity
		coyote_timer = 0
		jump_buffer_timer = 0
		
	# Configuração do pulo caso player solte antes
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= jump_cut
		 
	# Gravidade básica + fall multiplier para queda
	if not is_on_floor():
		if velocity.y > 0:
			velocity.y += gravity * fall_multiplier * delta
		else:
			velocity.y += gravity * delta
	
	if not is_on_floor():
		if velocity.y < 0:
			sprite.play("jump")
		else:
			sprite.play("fall")
	elif direction !=0	:
		sprite.play("walk")
	else: 
		sprite.play("stop")
	
	move_and_slide()

# Função para morrer
func die():
	global_position = spawn_position
	velocity = Vector2.ZERO
	coyote_timer = 0
	jump_buffer_timer = 0
	sprite.flip_h = false
	
# Função de checkpoint
func set_checkpoint(new_position):
	spawn_position = new_position

extends CharacterBody2D

# Movimento
@export var speed = 100
@export var run_speed = 160
@export var acceleration = 800
@export var friction = 1000
@export var air_friction = 300

# Pulo e queda
@export var jump_height = 48.0
@export var time_to_apex = 0.35
@export var jump_cut = 0.5
@export var fall_multiplier = 1.5

# Variáveis do Jump Buffer
@export var jump_buffer_time = 0.1
var jump_buffer_timer = 0.0

# Variáveis do Coyote Time
@export var coyote_time = 0.1
var coyote_timer = 0.0

# Variáveis do Dash
@export var dash_speed = 300
@export var dash_time = 0.15
var dash_direction = 0
var dash_timer = 0.0
var can_dash = true

# Variáveis do Wall Jump
@export var wall_jump_boost = 1.15
@export var wall_jump_push = 110
@export var wall_jump_lock_time = 0.3
@export var wall_jump_hold_push = 220
var wall_jump_lock = 0.0
var last_wall_side = 0

# Posição de retorno ao morrer
var spawn_position = Vector2.ZERO

# Fica true quando o Tony chega ao fim da fase
var finished = false

# O @onready calcula o valor depois que a cena carrega e os números do Inspetor já estão aplicados.
@onready var gravity = 2 * jump_height / (time_to_apex * time_to_apex)
@onready var jump_velocity = -2 * jump_height / time_to_apex
@onready var sprite = $Node2D/AnimatedSprite2D

func _ready():
	spawn_position = global_position

func _physics_process(delta):
	if finished:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
			return
		velocity.x = 0
		apply_gravity(delta)
		update_animation(0)
		move_and_slide()
		return
	
	var direction = sign(Input.get_axis("move_left", "move_right"))

	if Input.is_action_just_pressed("restart"):
		die()

	update_jump_buffer(delta)

	# Durante o dash, o resto da física não roda.
	if handle_dash(direction, delta):
		return

	move_horizontal(direction, delta)
	update_timers(delta)
	handle_jump()
	apply_gravity(delta)
	update_animation(direction)
	move_and_slide()

# Começa e executa o dash. Devolve true enquanto o dash estiver em andamento.
func handle_dash(direction, delta):
	if Input.is_action_just_pressed("dash") and can_dash and dash_timer <= 0 and not is_on_floor():
		can_dash = false
		dash_timer = dash_time
		coyote_timer = 0
		wall_jump_lock = 0
		dash_direction = direction
		if dash_direction == 0:
			dash_direction = -1 if sprite.flip_h else 1

	if dash_timer > 0:
		dash_timer -= delta
		velocity.x = dash_direction * dash_speed
		velocity.y = 0
		move_and_slide()
		return true

	return false

# Corrida, aceleração, atrito e o travamento do wall jump
func move_horizontal(direction, delta):
	var current_speed = speed
	if Input.is_action_pressed("run"):
		current_speed = run_speed

	var current_friction = friction
	if not is_on_floor():
		current_friction = air_friction

	if wall_jump_lock > 0:
		wall_jump_lock -= delta
		if is_on_wall():
			wall_jump_lock = 0
		elif Input.is_action_pressed("jump"):
			velocity.x = move_toward(velocity.x, sign(velocity.x) * wall_jump_hold_push, acceleration * delta)
		else:
			wall_jump_lock = min(wall_jump_lock, 0.1)
	elif direction != 0:
		velocity.x = move_toward(velocity.x, current_speed * direction, acceleration * delta)
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, current_friction * delta)

# Recarga do dash, Coyote Time e Jump Buffer
func update_timers(delta):
	if is_on_floor():
		can_dash = true
		last_wall_side = 0
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta

func update_jump_buffer(delta):
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta

# Pulo normal, pulo curto e wall jump
func handle_jump():
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = jump_velocity
		coyote_timer = 0
		jump_buffer_timer = 0

	# Soltar o botão cedo encurta o pulo
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= jump_cut
	
	if jump_buffer_timer > 0 and not is_on_floor() and is_on_wall() and sign(get_wall_normal().x) != last_wall_side:
		velocity.y = jump_velocity * wall_jump_boost
		velocity.x = get_wall_normal().x * wall_jump_push
		wall_jump_lock = wall_jump_lock_time
		jump_buffer_timer = 0
		sprite.flip_h = velocity.x < 0
		sprite.play("jump")
		sprite.frame = 1
		# Guarda a última parede do wall jump
		last_wall_side = sign(get_wall_normal().x)

# Gravidade básica + fall multiplier na queda
func apply_gravity(delta):
	if not is_on_floor():
		if velocity.y > 0:
			velocity.y += gravity * fall_multiplier * delta
		else:
			velocity.y += gravity * delta

func update_animation(direction):
	sprite.speed_scale = 1.0 
	if not is_on_floor():
		if velocity.y < 0:
			if sprite.animation != "jump":
				sprite.play("jump")
		else:
			sprite.play("fall")
	elif direction != 0:
		sprite.play("walk")
		sprite.speed_scale = abs(velocity.x) / speed
	else:
		sprite.play("stop")

# Função para morrer
func die():
	global_position = spawn_position
	velocity = Vector2.ZERO
	coyote_timer = 0
	jump_buffer_timer = 0
	sprite.flip_h = false
	dash_timer = 0
	can_dash = true
	last_wall_side = 0
	wall_jump_lock = 0

# Função de checkpoint
func set_checkpoint(new_position):
	spawn_position = new_position
	
# Função de fim da fase
func finish_level():
	finished = true

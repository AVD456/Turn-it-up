class_name Player extends CharacterBody2D

var speed : float = 100.0
var acceleration : float = 5
var deceleration : float = 10
var air_resistance : float = 5.0

var x_input : float = 0.0
var direction : int = 0

var jump_peak : float = 50.0
var ascent_time : float = 0.375
var descent_time : float = 0.325
var jump_velocity : float = (2 * jump_peak / ascent_time) * -1
var ascent_gravity : float = ((-2 * jump_peak) / (ascent_time * ascent_time)) * -1
var descent_gravity : float = ((-2 * jump_peak) / (descent_time * descent_time)) * -1
var is_jumping : bool = false

var dash_speed : float = 400.0
var dash_direction : Vector2 = Vector2.ZERO
var can_dash : bool = false
var is_dashing : bool = false

var max_air_dashes : int = 1
var air_dashes : int = 1

var dash_cooldown_time : float = 0.2
var dash_cooldown_timer : float = 0.0
var dash_time : float = 0.125
var dash_timer : float = 0.0

var jump_cutoff : float = 0.5
var jump_cutoff_weight : float = 0.5
var jump_buffer_time : float = 0.2
var jump_buffer_timer : float = 0.0
var coyote_time : float = 0.2
var coyote_timer : float = 0.0

var is_wall_sliding : bool = false
var wall_slide_speed : float = descent_gravity / 30
var wall_jump_velocity : Vector2 = Vector2(300, jump_velocity)

var on_floor : bool = false
var on_left_wall : bool = false
var on_right_wall : bool = false
var on_wall : bool = on_left_wall or on_right_wall

@onready var Sprite : AnimatedSprite2D = $Sprite
@onready var PlayerCollider : CollisionShape2D = $PlayerCollider
@onready var Hurtbox : Area2D = $Hurtbox

@onready var LeftWallChecker : RayCast2D = $LeftWallChecker
@onready var RightWallChecker : RayCast2D = $RightWallChecker

@export var up : String = "w"
@export var down : String = "s"
@export var left : String = "a"
@export var right : String = "d"
@export var jump : String = "space"
@export var dash : String = "j"

var invulnerable : float = 0.0
var dead : bool = false

func _physics_process(delta: float) -> void:
	_update_timers(delta)
	
	on_floor = is_on_floor()
	on_left_wall = LeftWallChecker.is_colliding()
	on_right_wall = RightWallChecker.is_colliding()
	
	if is_dashing:
		dash_state(delta)
	else:
		normal_state(delta)

	move_and_slide()

func dash_state(delta : float):
	velocity = dash_direction * dash_speed
	dash_timer -= delta
	
	if dash_timer <= 0.0:
		is_dashing = false
		dash_cooldown_timer = dash_cooldown_time
		velocity.x /= 1.5
		velocity.y /= 1.75

func normal_state(delta : float):
	x_input = Input.get_axis(left, right)
	
	velocity.x = lerp(velocity.x, x_input * speed, delta * (acceleration if x_input else (deceleration if on_floor else air_resistance)))
	
	if x_input:
		direction = sign(int(x_input))
		
	Sprite.flip_h = false if direction == 1 else true
	
	if on_floor:
		air_dashes = max_air_dashes
		is_wall_sliding = false
		is_jumping = false
		#maybe oneway platformer later
	else:
		if (on_left_wall and direction > 0) or (on_right_wall and direction < 0):
			is_wall_sliding = true
		elif not on_wall:
			is_wall_sliding = false
			
		if Input.is_action_just_pressed(jump) and is_wall_sliding:
			velocity.x = wall_jump_velocity.x * (1 if on_right_wall else -1)
			velocity.y = wall_jump_velocity.y
		
	if is_wall_sliding:
		velocity.y = min(wall_slide_speed, velocity.y)
	
	if not is_wall_sliding and (Input.is_action_just_pressed(jump) and coyote_timer > 0.0) or (jump_buffer_timer > 0.0 and on_floor):
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		is_jumping = true
	
	if not Input.is_action_pressed(jump) and velocity.y < (jump_velocity * jump_cutoff) and is_jumping:
		velocity.y = lerp(velocity.y, 0.0, jump_cutoff_weight)
		
	velocity.y += (ascent_gravity if velocity.y < 0.0 else descent_gravity) * delta
		
	if Input.is_action_just_pressed(dash) and ((on_floor and dash_cooldown_timer <= 0.0) or (not on_floor and air_dashes > 0)):
		air_dashes -= 1
		dash_timer = dash_time
		is_dashing = true
		coyote_time = 0.0
		is_jumping = false
		
		var input = Input.get_vector(left, right, up, down)
		
		if input != Vector2.ZERO:
			dash_direction = input.normalized()
			if dash_direction.x != 0:
				direction = int(signf(dash_direction.x))
		else:
			dash_direction = Vector2(direction, 0)

func _update_timers(delta : float):
	if on_floor:
		coyote_timer = coyote_time
	else:
		coyote_timer = max(coyote_timer - delta, 0.0)
	
	if Input.is_action_just_pressed(jump):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = max(jump_buffer_timer - delta, 0.0)
	
	dash_cooldown_timer = max(dash_cooldown_timer - delta, 0.0)
	invulnerable = max(invulnerable - delta, 0.0)
	
func die():
	if dead or invulnerable > 0.0:
		return
	
	dead = true
	#particle pls
	global_position = GameState.spawn_position
	velocity = Vector2.ZERO
	is_dashing = false
	#reset abilities like enabling dashing here
	dead = false
	

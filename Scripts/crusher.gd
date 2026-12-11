extends Hazard

@export var telegraph : float = 1.0
@export var hold : float = 0.25
@export var rise : float = 0.75
@export var travel : float = 32.0

@onready var sprite : Node2D = $Sprite
@onready var hitbox : Area2D = $Sprite/Hitbox
@onready var shape : CollisionShape2D = $Sprite/Hitbox/CollisionShape2D

func _ready() -> void:
	hitbox.body_entered.connect(_on_hit)
	offset += 1.0
	
func update(cycle : float):

	shape = $Sprite/Hitbox/CollisionShape2D

	var slam_time = period - hold - rise
	var telegraph_time = slam_time - telegraph
	
	var y_level = 0.0
	var warning = false
	var lethal = false
	
	if cycle < telegraph_time:
		pass
	elif cycle < slam_time:
		warning = true
		y_level = -0.1 * (cycle - telegraph_time) / telegraph
	elif cycle < slam_time + hold:
		y_level = 1.0
		lethal = true
		print("SLAM", cycle, "beat", Conductor.song_beat)
	else:
		y_level = 1.0 - (cycle - slam_time - hold) / rise
		
	sprite.position.y = y_level * travel
	sprite.modulate = Color(1.0, 0.4, 0.4) if warning else Color.WHITE
	shape.set_deferred("disabled", not lethal)

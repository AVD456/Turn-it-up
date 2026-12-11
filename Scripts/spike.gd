extends Hazard

#make this smoother. use y level instead of scale, and tween or move_towards the positions

@export var hidden_scale : float = 0.0005

@onready var Sprite : Sprite2D = $Sprite
@onready var shape : CollisionShape2D = $Hitbox/CollisionShape2D

var lethal = true
	
func _ready() -> void:
	super._ready()
	if period <= 0.0:
		set_process(false)
		set_up(true)
	else:
		set_up(false)
		
func update(cycle : float):
	set_up(cycle >= period / 2)
	
func set_up(up : bool):
	Sprite.scale.y = 1.0 if up else hidden_scale
	
	if up != lethal:
		lethal = up
		shape.set_deferred("disabled", not lethal)
		
func _physics_process(delta: float) -> void:
	if lethal:
		player_overlapping($Hitbox)

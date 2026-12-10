extends Hazard

var first_point : Vector2 = Vector2.ZERO
@export var second_point : Vector2 = Vector2(0, 96)

func _ready() -> void:
	super._ready()
	first_point = position
	period = 8
	
func update(cycle : float):
	var time = abs(cycle / period * 2.0 - 1.0)
	time = smoothstep(0.0, 1.0, time)
	position = first_point + second_point * time
	$Sprite.rotation += 0.4

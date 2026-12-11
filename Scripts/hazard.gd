class_name Hazard extends Node2D

@export var period : float = 4.0
@export var offset : float = 0.0

var cycle : float = 0.0

func _ready() -> void:
	var hitbox = get_node_or_null("Hitbox") as Area2D
	if hitbox:
		hitbox.body_entered.connect(_on_hit)
		
func _process(delta: float) -> void:
	cycle = fposmod(Conductor.song_beat - offset, period)
	update(cycle)
	
func update(cycle : float):
	pass
	
func player_overlapping(area : Area2D):
	for body in area.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.die()
	
func _on_hit(body : Node):
	if body.is_in_group("player"):
		body.die()
	

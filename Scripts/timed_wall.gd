extends Hazard

@export var kill_if_inside : bool = false
@export var player_half_size : Vector2 = Vector2(2.5, 9)

@onready var tiles : TileMapLayer = $Tiles

var solid : bool = true

func _ready() -> void:
	super._ready()
	set_solid(false)
	
func update(cycle : float):
	var want_solid = cycle >= period / 2
	
	if want_solid and not solid:
		if not player_inside():
			set_solid(true)
		elif kill_if_inside:
			set_solid(true)
			kill_player()
	elif not want_solid and solid:
		set_solid(false)
		
func set_solid(on : bool):
	solid = on
	tiles.collision_enabled = on
	tiles.modulate.a = 1.0 if on else 0.25
	
func kill_player():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.die()
		
func player_inside():
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return false
		
	var center = player.global_position
	for dx in [-1.0, 0.0, 1.0]:
		for dy in [-1.0, 0.0, 1.0]:
			var pt = center + Vector2(dx * player_half_size.x, dy * player_half_size.y)
			var cell = tiles.local_to_map(tiles.to_local(pt))
			if tiles.get_cell_source_id(cell) != -1:
				return true
	return false

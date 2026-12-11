extends Camera2D

const VIEW : Vector2 = Vector2(384, 216)

var player : Node2D
var rooms : Array[Room] = []
var current : Room = null
var _transitioning : bool = false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	for room in get_tree().get_nodes_in_group("rooms"):
		rooms.append(room)
	
	current = _room_at(player.global_position)
	
	if current:
		GameState.curret_room = current.room_index
		GameState.spawn_position = current.spawn_point()
		global_position = clamp_camera(current.rect())
		#Music.set_room(current.room_index)
		
func _process(delta: float) -> void:
	if player == null or _transitioning:
		return
		
	var room = _room_at(player.global_position)
	if room != null and room != current:
		_enter_room(room)
		return
	if current == null:
		return
		
	var target = clamp_camera(current.rect())
	global_position = global_position.lerp(target, 1.0 - exp(-10.0 * delta))
	global_position = global_position.round()
	
func clamp_camera(rect : Rect2) -> Vector2:
	var half = VIEW / 2
	var low = rect.position + half
	var high = rect.end - half
	
	return Vector2(
		clampf(player.global_position.x, low.x, max(low.x, high.x)),
		clampf(player.global_position.y, low.y, max(low.y, high.y))
	)
	
func _room_at(position : Vector2) -> Room:
	for room in rooms:
		if room.rect().has_point(position):
			return room
	return null

func _enter_room(room : Room):
	current = room
	
	GameState.curret_room = room.room_index
	GameState.spawn_position = room.spawn_point()
	Music.set_room(room.room_index)
	
	transition(room)
	
func transition(room : Room):
	_transitioning = true
	player.set_physics_process(false)
	var tween = create_tween()
	tween.tween_property(self, "global_position", clamp_camera(room.rect()), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	player.set_physics_process(true)
	_transitioning = false 

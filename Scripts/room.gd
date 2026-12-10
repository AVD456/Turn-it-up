@tool
class_name Room extends Node2D

@export var room_index : int = 0
@export var size : Vector2 = Vector2(384, 224):
	set(value):
		size = value
		queue_redraw()

func _ready() -> void:
	if not Engine.is_editor_hint():
		add_to_group("rooms")
	queue_redraw()

func rect() -> Rect2:
	return Rect2(global_position, size)

func spawn_point() -> Vector2:
	return $Spawnpoint.global_position

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 0, 0.9), false, 2.0)

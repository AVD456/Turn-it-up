extends Node2D

@onready var music : AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	Conductor.start(music, 100.0)

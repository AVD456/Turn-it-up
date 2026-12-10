extends Node2D

@onready var music : AudioStreamPlayer = $AudioStreamPlayer
@onready var flash : ColorRect = $flash
@onready var mover : ColorRect = $mover

func _ready() -> void:
	Conductor.beat.connect(func(n): print("beat", n))
	Conductor.start(music, 100.0)
	
func _process(delta: float) -> void:
	flash.modulate.a = Conductor.beat_pulse()
	var time = abs(fposmod(Conductor.song_beat, 4.0))
	mover.position.x = 100.0 + time * 200.0
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_up"):
		music.pitch_scale += 0.1
	if event.is_action_pressed("ui_down"):
		music.pitch_scale -= 0.1
	
	print(music.pitch_scale)
	
	if event.is_action_pressed("ui_left"):
		Conductor.latency_offset -= 0.01
		print("offset ", Conductor.latency_offset)
	if event.is_action_pressed("ui_right"):
		Conductor.latency_offset += 0.01
		print("offset ", Conductor.latency_offset)

extends Hazard

@export var length : float = 160.0
@export var thickness : float = 8.0
@export var warning_beats : float = 1.0
@export var on_beats : float = 1.0

@onready var Beam : ColorRect = $Beam
@onready var shape : CollisionShape2D = $Hitbox/CollisionShape2D

var lethal : bool = true

func _ready() -> void:
	offset += 1.0
	super._ready()
	var rect = RectangleShape2D.new()
	rect.size = Vector2(length, thickness * 0.6)
	shape.shape = rect
	shape.position = Vector2(length / 2, 0.0)
	apply(0.0, 0.0, false)
	
func update(cycle : float):
	var warn = max(warning_beats, Conductor.seconds_to_beats(0.35))
	var fire_at = period - on_beats
	var warn_at = max(0.0, fire_at - warn)
	
	if cycle > fire_at:
		apply(thickness, 1.0, true)
	elif cycle >= warn_at:
		apply(2.0, 0.6, false)
	else:
		apply(0.0, 0.0, false)
		
func apply(h: float, alpha: float, on: bool):
	Beam.visible = h > 0.0
	Beam.size = Vector2(length, max(h, 0.1))
	Beam.position = Vector2(0.0, -h / 2)
	Beam.modulate.a = alpha
	
	if on != lethal:
		lethal = on
		shape.set_deferred("disabled", not lethal)
		
func _physics_process(delta: float) -> void:
	if lethal:
		player_overlapping($Hitbox)

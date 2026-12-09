extends Node2D


@onready var sprite: Sprite2D = $Sprite

var lifetime: float = 0.3
var fade_speed: float = 3.0

func _ready():
	# Start fading out
	set_process(true)

func _process(delta):
	modulate.a -= fade_speed * delta
	if modulate.a <= 0.0:
		queue_free()

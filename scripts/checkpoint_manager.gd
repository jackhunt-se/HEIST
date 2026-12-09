extends Node

var last_location: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false

func set_checkpoint(pos: Vector2):
	last_location = pos
	has_checkpoint = true
	
func clear_checkpoint():
	last_location = Vector2.ZERO
	has_checkpoint = false

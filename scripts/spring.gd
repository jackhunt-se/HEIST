extends Area2D

@export var spring_power: int = 800

func _on_body_entered(body):
	if body is PlayerController:
		body.spring(spring_power, rotation + PI/2.0)
		$AnimationPlayer.play("Spring")
		print("spring entered")

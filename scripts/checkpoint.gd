extends Area2D

func _on_body_entered(body):
	if body is PlayerController:
		print("checkpoint reached!")
		CheckpointManager.set_checkpoint($RespawnPoint.global_position)

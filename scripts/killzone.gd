extends Area2D

@onready var timer = $Timer
var player

func _ready():
	player = get_parent().get_node_or_null("Player")


func _on_body_entered(body):
	if body is PlayerController:
		kill_player(body)


func kill_player(body):
	Engine.time_scale = 0.5
	body.get_node("CollisionShape2D").queue_free()
	timer.start()


func _on_timer_timeout():
	Engine.time_scale = 1
	get_tree().reload_current_scene()
	GameManager.reset_score()

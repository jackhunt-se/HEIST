extends Control

@onready var fade_transition = $FadeTransition
@onready var fade_timer = $FadeTransition/Fade_timer
@onready var fade_animation = $FadeTransition/AnimationPlayer

func _ready():
	fade_transition.show()
	fade_timer.start()
	fade_animation.play("Fade_out")
	SpeedrunTimer.visible = false
	
# Wait for input to transition
func _input(event):
	if Input.is_action_pressed("ui_accept") or Input.is_action_pressed("pause"):
		fade_transition.show()
		fade_timer.start()
		fade_animation.play("Fade_in")
		get_tree().call_deferred("change_scene_to_file", "res://scenes/main_menu.tscn")

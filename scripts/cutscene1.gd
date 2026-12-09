extends Control

@onready var textures = [
	$TextureRect1,
	$TextureRect2,
	$TextureRect3,
	$TextureRect4,
	$TextureRect5
]
@onready var fade = $FadeTransition
@onready var fade_timer = $FadeTransition/FadeTimer
@onready var fade_animation = $FadeTransition/AnimationPlayer


var current_index = 0
var next_scene_path = "res://scenes/areas/area_5.tscn"

func _ready():
	for i in range(textures.size()):
		textures[i].visible = (i == 0)

func _input(event):
	if event.is_action_pressed("ui_accept"):
		current_index += 1
		if current_index >= textures.size():
			play_fade_and_change_scene()
		else:
			update_textures()

func update_textures():
	for i in range(textures.size()):
		textures[i].visible = (i == current_index)

func play_fade_and_change_scene():
	if next_scene_path != "":
		fade.show()
		fade_timer.start()
		fade_animation.play("Fade_in")
		get_tree().call_deferred("change_scene_to_file", next_scene_path)
		

extends Node

const pause_menu_path = "res://scenes/pause_menu.tscn"
const MENU_MUSIC = preload("res://assets/music/HEIST! - MM TRACK.mp3")
const INBETWEEN_MUSIC = preload("res://assets/music/HEIST! - TUTORIAL TRACK.mp3")
const LEVEL_MUSIC = preload("res://assets/music/HEIST! - LEVEL TRACK.mp3")

@onready var music_player = $MusicPlayer

var current_area = 1
var area_path = "res://scenes/areas/"
var pause_menu_instance = null
var current_music_type: String = ""
var current_scene_path: String = ""
var score: int = 0
var previous_scene_path: String = ""

func _process(_delta):
	if Input.is_action_pressed("pause") and not is_in_non_pausable_scene():
		pause()
		
	var scene = get_tree().current_scene
	if scene and scene.scene_file_path != current_scene_path:
		previous_scene_path = current_scene_path
		current_scene_path = scene.scene_file_path
		handle_scene_change(current_scene_path)


func handle_scene_change(current_scene_path):
	CheckpointManager.clear_checkpoint()
	if current_scene_path in ["res://scenes/main_menu.tscn", "res://scenes/title_screen.tscn"]:
		play_music("menu")
		SpeedrunTimer.visible = false
	elif current_scene_path in ["res://scenes/areas/area_5.tscn", "res://scenes/areas/area_6.tscn"]:
		play_music("level")
		SpeedrunTimer.visible = true
		SpeedrunTimer.start()
	else:
		play_music("inbetween")
		SpeedrunTimer.visible = false


# Next Level Function
func next_level():
	var current_scene = get_tree().current_scene
	if current_scene.scene_file_path == "res://scenes/areas/area_5.tscn":
		current_area = 5
	elif current_scene.scene_file_path == "res://scenes/areas/area_6.tscn":
		current_area = 6
		
	current_area += 1
	var full_path = area_path + "area_" + str(current_area) + ".tscn"
	
	if current_area == 5:
		full_path = "res://scenes/cutscenes/cutscene_1.tscn"
		
	if not ResourceLoader.exists(full_path): # End of the game
		get_tree().call_deferred("change_scene_to_file", "res://scenes/cutscenes/cutscene_2.tscn")
		current_area = 1
		return
		
	get_tree().call_deferred("change_scene_to_file", full_path)
	print("The player has moved to area " + str(current_area))

# Pause Function
func pause():
	if get_tree().paused:
		return # Already Paused
	get_tree().paused = true
	if pause_menu_instance == null:
		var pause_menu_scene = preload("res://scenes/pause_menu.tscn")
		pause_menu_instance = pause_menu_scene.instantiate()
		var ui_node = get_tree().current_scene.get_node("UI/MainUI")
		if ui_node:
			ui_node.add_child(pause_menu_instance)
		else:
			# fallback
			get_tree().current_scene.add_child(pause_menu_instance)
			

func is_in_non_pausable_scene() -> bool:
	var current_scene = get_tree().current_scene
	if current_scene == null:
		return true  # Safety fallback: disable pause if no scene
	var scene_path = current_scene.scene_file_path  # full path
	var disallowed = [
		"res://scenes/main_menu.tscn",
		"res://scenes/settings.tscn",
		"res://scenes/level_select.tscn",
		"res://scenes/title_screen.tscn",
		"res://scenes/cutscenes/cutscene_1.tscn",
		"res://scenes/cutscenes/cutscene_2.tscn"
	]
	return scene_path in disallowed


func reset_progress():
	print("reseting progress")
	current_area = 1
	

func play_music(type: String):
	if current_music_type == type:
		return # Don't restart if same track
	current_music_type = type
	
	match type:
		"menu":
			music_player.stream = MENU_MUSIC
		"inbetween":
			music_player.stream = INBETWEEN_MUSIC
		"level":
			music_player.stream = LEVEL_MUSIC
			
	music_player.play()
	
	
func add_point():
	score += 1
	print("Coin ", score, " Collected!")
	
	
func reset_score():
	print("You Dropped ", score, " Coins!")
	score = 0

extends Control

@onready var fade_transition = $FadeTransition
@onready var fade_timer = $FadeTransition/Fade_timer
@onready var fade_animation = $FadeTransition/AnimationPlayer

var can_go_back: bool = true

func _ready():
	# Commented line is to delete leaderboard records
	#SpeedrunTimer.clear_all_run_times()
	fade_transition.show()
	fade_timer.start()
	fade_animation.play("Fade_out")
	SpeedrunTimer.stop()
	SpeedrunTimer.reset()
	GameManager.reset_progress()
	GameManager.play_music("menu")
	$MainContainer/PlayButton.grab_focus()
	$SettingsContainer/MainVolSlider.value = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master"))
	$SettingsContainer/MusicVolSlider.value = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
	$SettingsContainer/SFXVolSlider.value = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))

func _input(event):
	if Input.is_action_just_pressed("ui_cancel") and can_go_back:
		can_go_back = false
		await get_tree().create_timer(0.2).timeout
		can_go_back = true
		if $MainContainer.visible == true:
			fade_transition.show()
			fade_timer.start()
			fade_animation.play("Fade_in")
			get_tree().call_deferred("change_scene_to_file", "res://scenes/title_screen.tscn")
		elif $SettingsContainer.visible == true or $LeaderboardContainer.visible == true or $LevelSelectContainer.visible == true:
			$MainContainer.visible = true
			$LevelSelectContainer.visible = false
			$SettingsContainer.visible = false
			$LeaderboardContainer.visible = false
			$MainContainer/PlayButton.grab_focus()
		elif $LeaderboardContainer5.visible == true or $LeaderboardContainer6.visible == true:
			$LeaderboardContainer.visible = true
			$LeaderboardContainer5.visible = false
			$LeaderboardContainer6.visible = false
			$LeaderboardContainer/Leaderboard5Button.grab_focus()

# --- MAIN MENU --- 

func _on_play_button_pressed():
	fade_transition.show()
	fade_timer.start()
	fade_animation.play("Fade_in")
	get_tree().call_deferred("change_scene_to_file", "res://scenes/areas/area_1.tscn")
	
	

func _on_level_select_button_pressed():
	$MainContainer.visible = false
	$LevelSelectContainer.visible = true
	$LevelSelectContainer/Level1Button.grab_focus()


func _on_settings_button_pressed():
	$MainContainer.visible = false
	$SettingsContainer.visible = true
	$SettingsContainer/FullscreenButton.grab_focus()
	
func _on_leaderboard_button_pressed() -> void:
	$MainContainer.visible = false
	$LeaderboardContainer.visible = true
	$LeaderboardContainer/Leaderboard5Button.grab_focus()


func _on_quit_game_button_pressed():
	get_tree().quit()


# --- LEVEL SELECT MENU --- 

func _on_level_1_button_pressed():
	fade_transition.show()
	fade_timer.start()
	fade_animation.play("Fade_in")
	get_tree().call_deferred("change_scene_to_file", "res://scenes/cutscenes/cutscene_1.tscn")
	SpeedrunTimer.start()


func _on_level_2_button_pressed():
	fade_transition.show()
	fade_timer.start()
	fade_animation.play("Fade_in")
	get_tree().call_deferred("change_scene_to_file", "res://scenes/areas/area_6.tscn")
	SpeedrunTimer.start()

# --- SETTINGS MENU --- 

func _on_back_button_pressed():
	$MainContainer.visible = true
	$SettingsContainer.visible = false
	$LevelSelectContainer.visible = false
	$MainContainer/PlayButton.grab_focus()
	

func _on_fullscreen_button_toggled(toggled_on):
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)


func _on_main_vol_slider_value_changed(value):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), value)


func _on_music_vol_slider_value_changed(value):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), value)


func _on_sfx_vol_slider_value_changed(value):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), value)
	
	
# --- LEADERBOARD MENU ---

func _on_leaderboard_5_button_pressed() -> void:
	$LeaderboardContainer.visible = false
	$LeaderboardContainer5.visible = true
	$LeaderboardContainer5/Leaderboard5BackButton.grab_focus()
	populate_leaderboard(5)
	

func _on_leaderboard_6_button_pressed() -> void:
	$LeaderboardContainer.visible = false
	$LeaderboardContainer6.visible = true
	$LeaderboardContainer6/Leaderboard6BackButton.grab_focus()
	populate_leaderboard(6)
	

func populate_leaderboard(area: int):
	var times = SpeedrunTimer.load_run_times(area)
	var scores_list = null
	
	match area:
		5:
			scores_list = $LeaderboardContainer5/ScoresList
		6:
			scores_list = $LeaderboardContainer6/ScoresList
		_:
			print("Invalid leaderboard area"); return

	for child in scores_list.get_children():
		child.queue_free()
	
	var font_file = load("res://assets/fonts/PixelOperator8.ttf") as FontFile
	var label_settings = LabelSettings.new()
	label_settings.font = font_file
	label_settings.font_size = 32

	for i in range(times.size()):
		var label = Label.new()
		label.label_settings = label_settings
		label.add_theme_color_override("font_color", Color.WHITE)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var t = times[i]
		var mins = int(fmod(t, 3600) / 60)
		var secs = int(fmod(t, 60))
		var msec = int(fmod(t, 1) * 1000)
		label.text = "%d. %02d:%02d.%03d" % [i + 1, mins, secs, msec]
		scores_list.add_child(label)



func _on_leaderboard_back_button_pressed() -> void:
	$LeaderboardContainer.visible = false
	$MainContainer.visible = true
	$MainContainer/PlayButton.grab_focus()
	

func _on_leaderboard_5_back_button_pressed() -> void:
	$LeaderboardContainer5.visible = false
	$LeaderboardContainer.visible = true
	$LeaderboardContainer/Leaderboard5Button.grab_focus()


func _on_leaderboard_6_back_button_pressed() -> void:
	$LeaderboardContainer6.visible = false
	$LeaderboardContainer.visible = true
	$LeaderboardContainer/Leaderboard5Button.grab_focus()

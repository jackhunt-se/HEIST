extends Control

const main_menu_path = "res://scenes/main_menu.tscn"

var is_closing: bool = false
var can_go_back: bool = true

func _ready():
	get_tree().paused = true
	$MainContainer/ResumeButton.grab_focus()
	$SettingsContainer/MainVolSlider.value = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master"))
	$SettingsContainer/MusicVolSlider.value = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
	$SettingsContainer/SFXVolSlider.value = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))


func _input(event):
	if Input.is_action_just_pressed("ui_cancel") and can_go_back:
		can_go_back = false
		await get_tree().create_timer(0.2).timeout
		can_go_back = true
		close()
	

func close():
	if is_closing:
		return
		
	is_closing = true
	print("closing pause menu")
	get_tree().paused = false
	queue_free()
	get_node("/root/GameManager").pause_menu_instance = null


func _on_resume_button_pressed():
	close()


func _on_retry_button_pressed():
	CheckpointManager.clear_checkpoint()
	get_tree().paused = false
	get_tree().reload_current_scene()
	SpeedrunTimer.stop()
	SpeedrunTimer.start()

func _on_settings_button_pressed():
	$MainContainer.visible = false
	$SettingsContainer.visible = true
	$SettingsContainer/FullscreenButton.grab_focus()


func _on_quit_button_pressed():
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", main_menu_path)
	queue_free()
	
	
# --- SETTINGS MENU --- #

func _on_back_button_pressed():
	$MainContainer.visible = true
	$SettingsContainer.visible = false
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

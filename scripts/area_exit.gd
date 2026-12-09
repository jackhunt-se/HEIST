extends Area2D

func _on_body_entered(body):
	if body is PlayerController:
		var scene_path = get_tree().current_scene.scene_file_path
		if scene_path in ["res://scenes/areas/area_5.tscn", "res://scenes/areas/area_6.tscn"]:
			# Get current timer time
			var time = SpeedrunTimer.get_current_time()
			if time > 0.0:
				var area = int(scene_path.get_file().get_basename().split("_")[-1])
				SpeedrunTimer.stop()
				SpeedrunTimer.save_run_time(area)
				print("Saved time for area", area, ": ", time)
			else:
				print("Skipped saving zero time for area", scene_path)
		GameManager.next_level()


func get_area_from_path(path: String) -> int:
	if path.ends_with("area_5.tscn"):
		return 5
	if path.ends_with("area_6.tscn"):
		return 6
	return -1

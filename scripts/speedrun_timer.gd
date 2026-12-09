extends CanvasLayer

const SAVE_PATH_5: String = "user://leaderboard_area_5.save"
const SAVE_PATH_6: String = "user://leaderboard_area_6.save"

@onready var Mins = $SpeedrunTimerPanel/Minutes
@onready var Secs = $SpeedrunTimerPanel/Seconds
@onready var Msecs = $SpeedrunTimerPanel/Msecs

var time: float = 0.0
var minutes: int = 0
var seconds: int = 0
var msec: int = 0
var run_time: String = ""

func _ready():
	stop()

func _process(delta):
	time += delta
	msec = int(fmod(time, 1) * 1000)
	seconds = int(fmod(time, 60))
	minutes = int(fmod(time, 3600) / 60)
	Mins.text = "%02d:" % minutes
	Secs.text = "%02d." % seconds
	Msecs.text = "%03d" % msec

func start():
	reset()
	set_process(true)

func stop():
	run_time = get_time_formatted()
	set_process(false)
	
func reset():
	time = 0.0
	msec = 0
	seconds = 0
	minutes = 0
	Mins.text = "00:"
	Secs.text = "00."
	Msecs.text = "000"
	
func get_time_formatted():
	return "%02d:%02d.%03d" % [minutes, seconds, msec]


func save_run_time(area: int):
	if time <= 0.0:
		print("Not saving 0 time for area", area)
		return

	var path = get_path_for_area(area)
	var times = load_run_times(area)
	times.append(time) # Add the current run time
	times.sort() # Sort ascending so fastest times come first

	if times.size() > 10:
		times = times.slice(0, 10) # Keep only the top 10

	var file = FileAccess.open(path, FileAccess.WRITE)
	for t in times:
		file.store_line(str(t))
	file.close()



func load_run_times(area: int) -> Array:
	var times: Array = []
	var path = get_path_for_area(area)
	if FileAccess.file_exists(path):
		var file = FileAccess.open(path, FileAccess.READ)
		while not file.eof_reached():
			var line = file.get_line()
			if line != "":
				times.append(float(line))
	times.sort()
	return times

func get_path_for_area(area: int) -> String:
	match area:
		5:
			return SAVE_PATH_5
		6:
			return SAVE_PATH_6
		_:
			return "user://leaderboard_unknown.save"
			
			
func get_current_time() -> float:
	return time


func clear_all_run_times():
	var levels = [5, 6] # Add more area numbers here if you expand the leaderboard
	for level in levels:
		var path = get_path_for_area(level)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
			print("Deleted leaderboard file for area_", level)
		else:
			print("No leaderboard file to delete for area_", level)

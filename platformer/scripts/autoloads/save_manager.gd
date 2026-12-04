extends Node

const SAVE_PATH := "user://progress.json"

var progress: Dictionary = {
	"levels": {},
}


func _ready() -> void:
	load_game()


func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Failed to save game: %s" % FileAccess.get_open_error())
		return

	file.store_string(JSON.stringify(progress, "\t"))
	file.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)

	if file == null:
		push_error("Failed to load game: %s" % FileAccess.get_open_error())
		return

	var json := JSON.new()
	var error := json.parse(file.get_as_text())
	file.close()

	if error != OK:
		push_error("Failed to parse progress file")
		return

	var data: Variant = json.data

	if typeof(data) != TYPE_DICTIONARY:
		push_error("Invalid progress file")
		return

	if typeof(data.get("levels")) != TYPE_DICTIONARY:
		push_error("Invalid level data")
		return

	progress = data


func complete_level(level_id: String, completion_time: float, display_time: String) -> void:
	if level_id.is_empty() or completion_time <= 0.0:
		push_warning("Invalid level completion")
		return

	var levels: Dictionary = progress["levels"]

	if not levels.has(level_id):
		levels[level_id] = {
			"completed": false,
			"best_time": -1.0,
			"display_time": "00:00.00"
		}

	var level_data: Dictionary = levels[level_id]
	level_data["completed"] = true

	var previous_best: float = level_data["best_time"]

	if previous_best < 0.0 or completion_time < previous_best:
		level_data["best_time"] = completion_time
		level_data["display_time"] = display_time

	save_game()


func is_level_completed(level_id: String) -> bool:
	var levels: Dictionary = progress["levels"]
	if not levels.has(level_id):
		return false

	return levels[level_id].get("completed", false)


func get_best_time(level_id: String) -> float:
	var levels: Dictionary = progress["levels"]
	if not levels.has(level_id):
		return -1.0

	return levels[level_id].get("best_time", -1.0)


func get_best_time_as_string(level_id: String) -> String:
	var levels: Dictionary = progress["levels"]

	if not levels.has(level_id):
		return "00:00.00"

	return levels[level_id].get("display_time", "00:00.00")


func reset_progress() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Failed to reset level data: %s" % FileAccess.get_open_error())
		return

	progress = { "levels" : {}, }
	file.store_string(JSON.stringify(progress, "\t"))
	file.close()

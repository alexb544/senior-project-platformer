class_name LevelSelectButton
extends Button

@export_range(1, 9) var level_number: int

var level_uid: String


func _ready() -> void:
    level_uid = Globals.LEVELS.get(level_number)
    text = str(level_number)
class_name LevelSelectButton
extends Button

@export var level_number: int = 0

var level_uid: String


func _ready() -> void:
    level_uid = Globals.LEVELS.get(level_number)
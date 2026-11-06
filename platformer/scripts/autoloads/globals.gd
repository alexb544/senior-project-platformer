extends Node

const LEVELS: Dictionary = {
    0 : "", # demo level (removed)
    1 : "uid://dlpvvngv32dbk", # level 1
    2 : "uid://dmqwm1whvogj4", # level 2
    3 : "", 
    4 : "", 
    5 : "", 
    6 : "", 
    7 : "", 
    8 : "", 
    9 : "", 
}

const MENUS: Dictionary = {
    "main"         : "uid://c8yi7pd41l7y4",
    "pause"        : "uid://c5j0c6o5n5bav",
    "level_select" : "uid://ce6a2kitwpswn",
    "settings"     : "uid://dpm6ay4yo434k",
}

var game: GameManager

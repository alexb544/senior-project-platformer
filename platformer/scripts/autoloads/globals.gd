extends Node

## UIDs for levels in the game.
const LEVELS: Dictionary = {
     0 : "uid://dyulmo2noaid0", # tutorial
     1 : "uid://cpb4w0ax1o75t", # level 1
     2 : "uid://cr4hp1b1afvdd", # level 2
     3 : "",
     4 : "", 
     5 : "", 
     6 : "", 
     7 : "", 
     8 : "", 
     9 : "", 
    10 : "", 
}

## UIDs for menus in the game.
const MENUS: Dictionary = {
    "main"         : "uid://c8yi7pd41l7y4",
    "pause"        : "uid://c5j0c6o5n5bav",
    "level_select" : "uid://ce6a2kitwpswn",
    "settings"     : "uid://dpm6ay4yo434k",
}

var game: GameManager

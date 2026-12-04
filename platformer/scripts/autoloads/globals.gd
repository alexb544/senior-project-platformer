extends Node

## UIDs for levels in the game.
const LEVELS: Dictionary = {
	  0 : "uid://dyulmo2noaid0",
	  1 : "uid://cpb4w0ax1o75t",
	  2 : "uid://cr4hp1b1afvdd",
	  3 : "",
	  4 : "",
	  5 : "",
}

## UIDs for menus in the game.
const MENUS: Dictionary = {
	 "main"         : "uid://c8yi7pd41l7y4",
	 "pause"        : "uid://c5j0c6o5n5bav",
	 "level_select" : "uid://ce6a2kitwpswn",
	 "settings"     : "uid://dpm6ay4yo434k",
}

## Data for the level select menu to display
const LEVEL_DATA: Dictionary = {
	0: {
		"name"  : "Tutorial",
		"image" : "uid://cnxt11m711mqt",
		"stars" : 0,
	},
	1: {
		"name"  : "Level 1",
		"image" : "uid://cnxt11m711mqt",
		"stars" : 2,
	},
	2: {
		"name"  : "Fall Guy",
		"image" : "uid://brwm66tgrdqmk",
		"stars" : 3,
	},
	3: {
		"name"  : "",
		"image" : "",
		"stars" : 0,
	},
	4: {
		"name"  : "",
		"image" : "",
		"stars" : 0,
	},
	5: {
		"name"  : "",
		"image" : "",
		"stars" : 0,
	},
}

## Times to beat for each level to earn stars.
## Values are ordered for 1, 2, and 3 star times respectively
const LEVEL_TIMES: Dictionary = {
	0 : [0.15, 0.10, 0.05],
	1 : [0.15, 0.10, 0.05],
	2 : [0.15, 0.10, 0.05],
	3 : [0.15, 0.10, 0.05],
	4 : [0.15, 0.10, 0.05],
	5 : [0.15, 0.10, 0.05],
}

var game: GameManager
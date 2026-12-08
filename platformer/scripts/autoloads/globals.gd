extends Node

## UIDs for levels in the game.
const LEVELS: Dictionary = {
	  0 : "uid://dyulmo2noaid0",
	  1 : "uid://dio2v6orhv5lg",
	  2 : "uid://cr4hp1b1afvdd",
	  3 : "uid://dtvf4atayunsl",
	  4 : "uid://b135uyvisl61p",
	  5 : "uid://vq2m0l6niimj",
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
		"name"  : "Rooftop Run",
		"image" : "uid://bjmqafam0shd6",
		"stars" : 1,
	},
	2: {
		"name"  : "Zig-Zag",
		"image" : "uid://brwm66tgrdqmk",
		"stars" : 2,
	},
	3: {
		"name"  : "Escape The Mine",
		"image" : "uid://bawice43nudl0",
		"stars" : 3,
	},
	4: {
		"name"  : "Maze",
		"image" : "uid://dgi3nwy5hwlm1",
		"stars" : 0,
	},
	5: {
		"name"  : "Home",
		"image" : "uid://bc0ey5b53hcib",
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
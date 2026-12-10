extends Node
## Global session state (autoload "Game"). Holds the hero.
## No save/load yet, so progress resets when the game closes.

const STARTING_HERO := "res://data/hero/starting_hero.tres"

var hero: Hero


func _ready() -> void:
	hero = (load(STARTING_HERO) as HeroDef).create_hero()

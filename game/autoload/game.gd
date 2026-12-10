extends Node
## Global session state (autoload "Game"): the hero and the world.
## No save/load yet, so progress resets when the game closes.

const STARTING_HERO := "res://data/hero/starting_hero.tres"
const EXPLORATION_SCENE := "res://scenes/exploration/exploration.tscn"

var hero: Hero
var world := WorldState.new()
## Where minigames and the status screen go back to.
var return_scene: String = EXPLORATION_SCENE
## Recent exploration messages, kept across scene changes.
var exploration_log: PackedStringArray = []


func _ready() -> void:
	hero = (load(STARTING_HERO) as HeroDef).create_hero()

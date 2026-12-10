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
## Name of the map last announced in the exploration log (avoids repeats on scene return).
var last_announced_map: String = ""
## Explorer fight handed to the battle scene (see Explorer.fight_started).
var pending_fight: Dictionary = {}
## Set by the battle scene when it ends: {won: bool, gold: int}.
var fight_result: Dictionary = {}


func _ready() -> void:
	hero = (load(STARTING_HERO) as HeroDef).create_hero()

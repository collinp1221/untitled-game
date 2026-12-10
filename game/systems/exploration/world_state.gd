class_name WorldState
extends RefCounted
## Persistent exploration state: where the hero is, what's been explored, found,
## opened and defeated. (Save/load will serialize this.)

const NO_POS := Vector2i(-1, -1)

var map_id: String = "overworld"
## NO_POS means "use the map's spawn marker".
var pos: Vector2i = NO_POS
## One-off facts, e.g. "opened:cave:12,4", "defeated:overworld:30,8", "found:cave:3,3".
var flags: Dictionary[String, bool] = {}
## map id → one byte per tile (1 = explored).
var explored: Dictionary[String, PackedByteArray] = {}
## Where the hero wakes after a defeat: the last inn rested at (D-030 proposal).
## Before any inn, the overworld spawn.
var inn_map_id: String = "overworld"
var inn_pos: Vector2i = NO_POS
## Placeholder currency until items/economy exist.
var gold: int = 0


func has_flag(key: String) -> bool:
	return flags.get(key, false)


func set_flag(key: String) -> void:
	flags[key] = true

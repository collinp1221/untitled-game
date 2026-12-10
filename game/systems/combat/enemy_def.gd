class_name EnemyDef
extends Resource
## An enemy type. Data: game/data/enemies/<id>.tres. See docs/design/systems/combat.md.

const DIR := "res://data/enemies"
const REQUIRED_STATS: Array[StringName] = [&"hp", &"atk", &"def", &"spd"]

@export var id: StringName
@export var display_name: String
## Stat id → value. Needs hp, atk, def, spd. Optional: dodge_chance, fire_resist, ...
@export var stats: Dictionary[StringName, float] = {}
@export var attacks: Array[AttackDef] = []
## Hero combat XP on defeat.
@export var xp: float = 10.0
@export var gold_min: int = 0
@export var gold_max: int = 0
## Rolled on victory, each independently (D-035).
@export var drops: Array[DropDef] = []


static func load_by_id(p_id: StringName) -> EnemyDef:
	var path := DIR.path_join(String(p_id) + ".tres")
	return load(path) as EnemyDef if ResourceLoader.exists(path) else null

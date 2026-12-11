class_name SkillRanks
extends Resource
## Significant skill levels (D-078): one ladder of named ranks shared by every skill.
## Each rank reached multiplies the skill's per-level effects by (1 + bonus_per_rank),
## compounding, through the skill_power:<id> stat. Data: data/ranks/skill_ranks.tres.
## See docs/design/systems/significant-levels.md.

const PATH := "res://data/ranks/skill_ranks.tres"

## The rungs, ascending.
@export var levels: PackedInt32Array = []
## One name per rung.
@export var names: PackedStringArray = []
## One color per rung (the XP bar and status screen use it).
@export var colors: PackedColorArray = []
@export var bonus_per_rank: float = 0.1  # TODO(tuning)

static var _default: SkillRanks


static func get_default() -> SkillRanks:
	if _default == null:
		_default = load(PATH) as SkillRanks
	return _default


## How many rungs `level` has reached (0 = none yet).
func rank_at(level: int) -> int:
	var r := 0
	for rung: int in levels:
		if level >= rung:
			r += 1
		else:
			break
	return r


## Name of rank `rank` (1-based); "" for rank 0.
func rank_name(rank: int) -> String:
	if rank <= 0:
		return ""
	return names[mini(rank, names.size()) - 1]


func rank_color(rank: int, fallback: Color) -> Color:
	if rank <= 0 or colors.is_empty():
		return fallback
	return colors[mini(rank, colors.size()) - 1]


## The level of rank `rank` (1-based).
func rank_level(rank: int) -> int:
	return levels[rank - 1]


## The next rung above `level`, or -1 past the last one.
func next_level(level: int) -> int:
	for rung: int in levels:
		if rung > level:
			return rung
	return -1


func is_rung(level: int) -> bool:
	return level in levels


## What rank `rank` multiplies per-level effects by: (1 + bonus) ^ rank.
func power(rank: int) -> float:
	return pow(1.0 + bonus_per_rank, rank)

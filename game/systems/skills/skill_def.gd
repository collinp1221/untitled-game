class_name SkillDef
extends Resource
## Static definition of a skill (data). Runtime progress lives in Skill.
## Content lives in game/data/skills/*.tres. See docs/design/systems/skills.md.

@export var id: StringName
@export var display_name: String
## What the skill grants: StatGrant, TraitUnlock, AbilityUnlock, ... (D-016).
@export var effects: Array[SkillEffect] = []
@export var starting_cap: int = 10  # TODO(tuning)
## XP needed to go from level L to L+1 = xp_base * (L + 1) ^ xp_growth
@export var xp_base: float = 100.0  # TODO(tuning)
@export var xp_growth: float = 1.5  # TODO(tuning)


func xp_to_next(level: int) -> float:
	return xp_base * pow(float(level + 1), xp_growth)

class_name SkillDef
extends Resource
## Static definition of a skill (data). Runtime progress lives in Skill.
## Content lives in game/data/skills/*.tres. See docs/design/systems/skills.md.

enum Source { TRAINING, COMBAT }

@export var id: StringName
@export var display_name: String
## What the skill grants: StatGrant, TraitUnlock, AbilityUnlock, ... (D-016).
@export var effects: Array[SkillEffect] = []
@export var starting_cap: int = 10  # TODO(tuning)
## TRAINING skills get XP from minigames. COMBAT skills only from combat events (D-030, D-031).
@export var source: Source = Source.TRAINING
## Hidden from the player until it first gains XP (combat-only skills, D-031).
@export var starts_hidden: bool = false
## Combat events that may give this skill XP (COMBAT skills only).
@export var xp_triggers: Array[XpTrigger] = []
## Shown when a hidden skill is discovered.
@export_multiline var discovery_text: String = ""
## XP needed to go from level L to L+1 = xp_base * (L + 1) ^ xp_growth
@export var xp_base: float = 100.0  # TODO(tuning)
@export var xp_growth: float = 1.5  # TODO(tuning)


func xp_to_next(level: int) -> float:
	return xp_base * pow(float(level + 1), xp_growth)

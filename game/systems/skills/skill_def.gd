class_name SkillDef
extends Resource
## Static definition of a skill (data). Runtime progress lives in Skill.
## Content lives in game/data/skills/*.tres. See docs/design/systems/skills.md.

enum Source { TRAINING, COMBAT, EXPLORATION }

@export var id: StringName
@export var display_name: String
## What the skill grants: StatGrant, TraitUnlock, AbilityUnlock, ... (D-016).
@export var effects: Array[SkillEffect] = []
## TRAINING skills get XP from minigames. COMBAT skills only from combat events (D-030, D-031).
## EXPLORATION skills (Perception, D-077) from exploration events. Only TRAINING skills get
## the guardians' training XP multiplier.
@export var source: Source = Source.TRAINING
## Hidden from the player until it first gains XP (combat-only skills, D-031).
@export var starts_hidden: bool = false
## Events that may give this skill XP (COMBAT and EXPLORATION skills).
@export var xp_triggers: Array[XpTrigger] = []
## Shown when a hidden skill is discovered.
@export_multiline var discovery_text: String = ""
## XP needed to go from level L to L+1 = xp_base * xp_growth ^ L. No cap (D-047): each level
## costs ~1% more, so returns diminish (a soft cap) until training multipliers catch up.
@export var xp_base: float = 5.0  # TODO(tuning)
@export var xp_growth: float = 1.01  # TODO(tuning)
## Multiplies all XP this skill gets. Rare skills can level fast once found (open question).
@export var xp_multiplier: float = 1.0


func xp_to_next(level: int) -> float:
	# Guarded: a growth below 1 or a zero base would make levels free (an endless level-up loop).
	return maxf(xp_base, 0.001) * pow(maxf(xp_growth, 1.0), level)

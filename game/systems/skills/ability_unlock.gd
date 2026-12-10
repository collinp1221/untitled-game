class_name AbilityUnlock
extends SkillEffect
## Unlocks an active combat ability (e.g. &"cleave"), used through tactics or Focus (D-014).

@export var ability_id: StringName


static func make(p_ability_id: StringName, p_min_level: int = 1) -> AbilityUnlock:
	var e := AbilityUnlock.new()
	e.ability_id = p_ability_id
	e.min_level = p_min_level
	return e


func apply(hero: Hero, _level: int, source: StringName) -> void:
	hero.abilities.add(ability_id, source)

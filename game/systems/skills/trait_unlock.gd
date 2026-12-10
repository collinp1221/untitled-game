class_name TraitUnlock
extends SkillEffect
## Unlocks a passive combat behavior (e.g. &"parry"). Combat owns the trait's rules.
## Its chance or strength should come from a stat (e.g. &"parry_chance").

@export var trait_id: StringName


static func make(p_trait_id: StringName, p_min_level: int = 1) -> TraitUnlock:
	var e := TraitUnlock.new()
	e.trait_id = p_trait_id
	e.min_level = p_min_level
	return e


func apply(hero: Hero, _level: int, source: StringName) -> void:
	hero.traits.add(trait_id, source)

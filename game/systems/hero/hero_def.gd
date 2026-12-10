class_name HeroDef
extends Resource
## Data for a fresh hero: base stats and starting skills.
## The starting hero is game/data/hero/starting_hero.tres.

## Stat id → base value. Every stat a skill or item references must be listed here.
@export var base_stats: Dictionary[StringName, float] = {}
@export var skills: Array[SkillDef] = []


func create_hero() -> Hero:
	var hero := Hero.new()
	for id: StringName in base_stats:
		hero.stats.add_stat(id, base_stats[id])
	for def: SkillDef in skills:
		hero.add_skill(def)
	return hero

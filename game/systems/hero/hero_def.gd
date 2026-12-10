class_name HeroDef
extends Resource
## Data for a fresh hero: base stats and starting skills.
## The starting hero is game/data/hero/starting_hero.tres.

## Stat id → base value. Every stat a skill or item references must be listed here.
@export var base_stats: Dictionary[StringName, float] = {}
@export var skills: Array[SkillDef] = []
## Gear the hero starts with, equipped.
@export var starting_equipment: Array[ItemDef] = []
## Stat id → hard upper limit, e.g. dodge_chance 0.6 (D-047).
@export var stat_ceilings: Dictionary[StringName, float] = {}
## Stat id → flat bonus per hero level above 1.
@export var level_growth: Dictionary[StringName, float] = {}
## Combat XP to go from hero level L to L+1 = level_xp_base * L ^ level_xp_growth.
@export var level_xp_base: float = 50.0  # TODO(tuning)
@export var level_xp_growth: float = 1.5  # TODO(tuning)


func create_hero() -> Hero:
	var hero := Hero.new()
	for id: StringName in base_stats:
		hero.stats.add_stat(id, base_stats[id])
	for id: StringName in stat_ceilings:
		hero.stats.get_stat(id).ceiling = stat_ceilings[id]
	for def: SkillDef in skills:
		hero.add_skill(def)
	hero.level_growth = level_growth.duplicate()
	hero.level_xp_base = level_xp_base
	hero.level_xp_growth = level_xp_growth
	for item: ItemDef in starting_equipment:
		hero.inventory.equip(hero.inventory.add(item), hero)
	hero.heal_full()
	return hero

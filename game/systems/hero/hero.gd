class_name Hero
extends RefCounted
## The player character (solo hero, D-013). Pure logic, no nodes.
## Holds stats, skills, and the traits/abilities that skills (and later items) grant.
## Everything granted is tagged with a source, so it can be cleared and re-applied.

var stats := StatBlock.new()
## Passive combat behaviors, e.g. &"parry". See docs/design/systems/skills.md.
var traits := GrantedSet.new()
## Active combat abilities, e.g. &"cleave".
var abilities := GrantedSet.new()
## Items and equipment (D-034).
var inventory := Inventory.new()

## Current HP. Carries over between fights; inns restore it.
var hp: float = 0.0
## Hero level (the grinding path, D-030). Uncapped. Combat XP raises it.
var level: int = 1
## Combat XP toward the next hero level.
var combat_xp: float = 0.0
## Stat id → flat bonus per level above 1 (from HeroDef).
var level_growth: Dictionary[StringName, float] = {}
var level_xp_base: float = 50.0
var level_xp_growth: float = 1.5

const LEVEL_SOURCE := &"level"

var _skills: Dictionary[StringName, Skill] = {}


func add_skill(def: SkillDef) -> Skill:
	assert(not _skills.has(def.id), "Duplicate skill: %s" % def.id)
	var skill := Skill.new(def)
	_skills[def.id] = skill
	# Bind the id, not the skill: binding/capturing the skill would form a reference cycle.
	skill.leveled_up.connect(_on_skill_leveled_up.bind(def.id))
	skill.apply_to(self)
	return skill


func has_skill(id: StringName) -> bool:
	return _skills.has(id)


## Returns null if the hero doesn't have the skill.
func get_skill(id: StringName) -> Skill:
	return _skills.get(id, null)


## 0 if the hero doesn't have the skill. Used for field-use checks (D-012).
func get_skill_level(id: StringName) -> int:
	var skill := get_skill(id)
	return skill.level if skill else 0


func skill_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(_skills.keys())
	return out


## Gives XP to a skill. Returns levels gained.
func train(skill_id: StringName, xp: float) -> int:
	var skill := get_skill(skill_id)
	assert(skill != null, "Unknown skill: %s" % skill_id)
	return skill.add_xp(xp) if skill else 0


func max_hp() -> float:
	return stats.get_value(&"hp")


func heal_full() -> void:
	hp = max_hp()


func is_alive() -> bool:
	return hp > 0.0


## Combat XP needed to go from hero level L to L+1.
func xp_to_next_level(p_level: int = level) -> float:
	return level_xp_base * pow(float(p_level), level_xp_growth)


## Adds combat XP. Returns hero levels gained. Max HP gains also heal by the same amount.
func add_combat_xp(amount: float) -> int:
	combat_xp += maxf(amount, 0.0)
	var gained := 0
	while combat_xp >= xp_to_next_level():
		combat_xp -= xp_to_next_level()
		level += 1
		gained += 1
	if gained > 0:
		var old_max := max_hp()
		apply_level()
		hp += max_hp() - old_max
	return gained


## Re-applies the stat bonuses for the current hero level.
func apply_level() -> void:
	stats.remove_modifiers_from(LEVEL_SOURCE)
	for id: StringName in level_growth:
		var stat := stats.get_stat(id)
		if stat and level > 1:
			stat.add_modifier(StatModifier.new(StatModifier.Type.FLAT, level_growth[id] * (level - 1), LEVEL_SOURCE))


## Progress for save files. Static data (defs, base stats) is not saved: it comes from HeroDef.
func to_save() -> Dictionary:
	var skills := {}
	for id: StringName in _skills:
		var s := _skills[id]
		skills[String(id)] = {"level": s.level, "xp": s.xp, "cap": s.cap, "discovered": s.discovered}
	return {"hp": hp, "level": level, "combat_xp": combat_xp, "skills": skills, "inventory": inventory.to_save()}


## Applies saved progress to a fresh hero (from HeroDef.create_hero()). Skills in the
## save that no longer exist are skipped. Skills added since keep their defaults.
func load_save(data: Dictionary) -> void:
	level = maxi(int(data.get("level", 1)), 1)
	combat_xp = float(data.get("combat_xp", 0.0))
	apply_level()
	var skills: Dictionary = data.get("skills", {})
	for key: String in skills:
		var skill := get_skill(StringName(key))
		if skill == null:
			push_warning("Save has unknown skill %s, skipped" % key)
			continue
		var s: Dictionary = skills[key]
		skill.restore(int(s.get("level", 0)), float(s.get("xp", 0.0)), int(s.get("cap", 0)), bool(s.get("discovered", true)))
		skill.apply_to(self)
	if data.has("inventory"):  # saves before version 2 keep the starting gear
		inventory.load_save(data["inventory"], self)
	hp = clampf(float(data.get("hp", max_hp())), 1.0, max_hp())


## Removes everything granted by `source`: stat modifiers, traits, abilities.
func clear_source(source: StringName) -> void:
	stats.remove_modifiers_from(source)
	traits.remove_source(source)
	abilities.remove_source(source)


func _on_skill_leveled_up(_level: int, skill_id: StringName) -> void:
	get_skill(skill_id).apply_to(self)

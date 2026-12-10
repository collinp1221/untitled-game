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


## Removes everything granted by `source`: stat modifiers, traits, abilities.
func clear_source(source: StringName) -> void:
	stats.remove_modifiers_from(source)
	traits.remove_source(source)
	abilities.remove_source(source)


func _on_skill_leveled_up(_level: int, skill_id: StringName) -> void:
	get_skill(skill_id).apply_to(self)

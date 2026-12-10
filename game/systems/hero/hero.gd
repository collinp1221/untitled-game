class_name Hero
extends RefCounted
## The player character (solo hero, D-013): stats plus skills. Pure logic, no nodes.
## Skill levels are kept applied to `stats` automatically.

var stats := StatBlock.new()
var _skills: Dictionary[StringName, Skill] = {}


func add_skill(def: SkillDef) -> Skill:
	assert(not _skills.has(def.id), "Duplicate skill: %s" % def.id)
	var skill := Skill.new(def)
	_skills[def.id] = skill
	# Bind the id, not the skill: binding/capturing the skill would form a reference cycle.
	skill.leveled_up.connect(_on_skill_leveled_up.bind(def.id))
	skill.apply_to(stats)
	return skill


func _on_skill_leveled_up(_level: int, skill_id: StringName) -> void:
	get_skill(skill_id).apply_to(stats)


func has_skill(id: StringName) -> bool:
	return _skills.has(id)


## Returns null if the hero doesn't have the skill.
func get_skill(id: StringName) -> Skill:
	return _skills.get(id, null)


func skill_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(_skills.keys())
	return out


## Gives XP to a skill. Returns levels gained.
func train(skill_id: StringName, xp: float) -> int:
	var skill := get_skill(skill_id)
	assert(skill != null, "Unknown skill: %s" % skill_id)
	return skill.add_xp(xp) if skill else 0

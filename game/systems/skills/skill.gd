class_name Skill
extends RefCounted
## Runtime state of one skill: level, XP toward the next level, and cap (D-011).
## Skill levels feed stats through StatModifiers with source "skill:<id>".
## See docs/design/systems/skills.md.

signal leveled_up(new_level: int)
signal xp_changed
signal cap_changed(new_cap: int)

var def: SkillDef
var level: int = 0
## XP toward the next level (not lifetime XP).
var xp: float = 0.0
var cap: int


func _init(p_def: SkillDef) -> void:
	def = p_def
	cap = p_def.starting_cap


func get_source() -> StringName:
	return StringName("skill:%s" % def.id)


func is_capped() -> bool:
	return level >= cap


## Adds XP and levels up as far as the cap allows. XP earned while capped is
## discarded (see open questions in the skills doc). Returns levels gained.
func add_xp(amount: float) -> int:
	assert(amount >= 0.0, "Negative XP")
	if is_capped() or amount <= 0.0:
		return 0
	xp += amount
	var gained := 0
	while level < cap and xp >= def.xp_to_next(level):
		xp -= def.xp_to_next(level)
		level += 1
		gained += 1
	if is_capped():
		xp = 0.0
	xp_changed.emit()
	if gained > 0:
		leveled_up.emit(level)
	return gained


## Raises the cap. Lowering is ignored: caps only go up.
func raise_cap(new_cap: int) -> void:
	if new_cap <= cap:
		return
	cap = new_cap
	cap_changed.emit(cap)


## Replaces this skill's modifiers on `stats` with ones matching the current level.
func apply_to(stats: StatBlock) -> void:
	stats.remove_modifiers_from(get_source())
	if level == 0:
		return
	for grant: StatGrant in def.grants:
		var stat := stats.get_stat(grant.stat)
		if stat == null:
			push_warning("Skill %s grants unknown stat %s" % [def.id, grant.stat])
			continue
		stat.add_modifier(StatModifier.new(grant.type, grant.per_level * level, get_source()))

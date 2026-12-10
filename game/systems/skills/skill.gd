class_name Skill
extends RefCounted
## Runtime state of one skill: level, XP toward the next level, and cap (D-011).
## What the skill grants comes from its def's effects, tagged with source "skill:<id>".
## See docs/design/systems/skills.md.

signal leveled_up(new_level: int)
signal xp_changed
signal cap_changed(new_cap: int)

var def: SkillDef
var level: int = 0
## XP toward the next level (not lifetime XP).
var xp: float = 0.0
var cap: int
## False for a hidden skill the player hasn't found yet.
var discovered: bool = true


func _init(p_def: SkillDef) -> void:
	def = p_def
	cap = p_def.starting_cap
	discovered = not p_def.starts_hidden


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


## Sets saved progress directly (save/load). Re-apply with apply_to() afterwards.
func restore(p_level: int, p_xp: float, p_cap: int, p_discovered: bool) -> void:
	cap = maxi(p_cap, def.starting_cap)
	level = clampi(p_level, 0, cap)
	xp = maxf(p_xp, 0.0)
	discovered = p_discovered or not def.starts_hidden


## Raises the cap. Lowering is ignored: caps only go up.
func raise_cap(new_cap: int) -> void:
	if new_cap <= cap:
		return
	cap = new_cap
	cap_changed.emit(cap)


## Replaces everything this skill grants on `hero` with what matches the current level.
func apply_to(hero: Hero) -> void:
	var source := get_source()
	hero.clear_source(source)
	for effect: SkillEffect in def.effects:
		if effect.is_active(level):
			effect.apply(hero, level, source)

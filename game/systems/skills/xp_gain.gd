class_name XpGain
extends RefCounted
## One XP bar's change over a fight or training run: where it started and where it ended,
## plus what the levels in between grant. Result screens animate it (XpBarTimeline).
## Built by diffing a snapshot taken before against the hero after. See
## docs/design/systems/xp-gain-screen.md.

## Shown as the bar's name ("Hero" for the hero level, else the skill's display name).
var label: String = ""
## True for the hero level bar, false for a skill.
var is_hero: bool = false
var from_level: int = 0
## Bar fill at the start, 0..1.
var from_fill: float = 0.0
var to_level: int = 0
var to_fill: float = 0.0
## Numeric grants by level: {stat, per_level, flat, min_level, percent: bool}.
## Value at level L = flat + per_level * L while L >= min_level, else 0.
var grants: Array[Dictionary] = []
## Unlocks crossed on the way: {level: int, text: String}, sorted by level.
var milestones: Array[Dictionary] = []


## Bar progress in "levels": level + fill. The animation moves between these two.
func start_progress() -> float:
	return from_level + from_fill


func end_progress() -> float:
	return to_level + to_fill


func levels_gained() -> int:
	return to_level - from_level


## Stat changes from from_level to `level`: {stat: StringName, delta: float, percent: bool}.
func stat_gains(level: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for g: Dictionary in grants:
		var delta := _grant_value(g, level) - _grant_value(g, from_level)
		if not is_zero_approx(delta):
			out.append({"stat": g["stat"], "delta": delta, "percent": g["percent"]})
	return out


static func _grant_value(g: Dictionary, level: int) -> float:
	if level < int(g["min_level"]):
		return 0.0
	return float(g["flat"]) + float(g["per_level"]) * level


## Everything an XpGain diff needs from the hero, taken before a fight or training run.
static func snapshot(hero: Hero) -> Dictionary:
	var skills := {}
	for id: StringName in hero.skill_ids():
		var s := hero.get_skill(id)
		skills[id] = {"level": s.level, "xp": s.xp, "discovered": s.discovered}
	return {"level": hero.level, "xp": hero.combat_xp, "skills": skills}


## The bars that moved since `snap`: the hero level first, then skills in hero order.
## Hidden (undiscovered) skills are left out.
static func since(hero: Hero, snap: Dictionary) -> Array[XpGain]:
	var out: Array[XpGain] = []
	var hero_level: int = snap["level"]
	var hero_xp: float = snap["xp"]
	if hero.level != hero_level or not is_equal_approx(hero.combat_xp, hero_xp):
		var g := XpGain.new()
		g.label = "Hero"
		g.is_hero = true
		g.from_level = hero_level
		g.from_fill = _fill(hero_xp, hero.xp_to_next_level(hero_level))
		g.to_level = hero.level
		g.to_fill = _fill(hero.combat_xp, hero.xp_to_next_level())
		for stat: StringName in hero.level_growth:
			var per: float = hero.level_growth[stat]
			g.grants.append({"stat": stat, "per_level": per, "flat": -per, "min_level": 2, "percent": false})
		out.append(g)
	var skills: Dictionary = snap["skills"]
	for id: StringName in hero.skill_ids():
		var s := hero.get_skill(id)
		if not s.discovered:
			continue
		var before: Dictionary = skills.get(id, {"level": 0, "xp": 0.0})
		var lvl: int = before["level"]
		var xp: float = before["xp"]
		if s.level == lvl and is_equal_approx(s.xp, xp):
			continue
		out.append(for_skill(s, lvl, xp))
	return out


## The gain of `skill` from (level, xp) to where it is now.
static func for_skill(skill: Skill, level: int, xp: float) -> XpGain:
	var g := XpGain.new()
	g.label = skill.def.display_name
	g.from_level = level
	g.from_fill = _fill(xp, skill.def.xp_to_next(level))
	g.to_level = skill.level
	g.to_fill = _fill(skill.xp, skill.def.xp_to_next(skill.level))
	for effect: SkillEffect in skill.def.effects:
		var grant := effect as StatGrant
		if grant:
			g.grants.append({"stat": grant.stat, "per_level": grant.per_level, "flat": grant.flat,
				"min_level": grant.min_level, "percent": grant.type != StatModifier.Type.FLAT})
		elif effect.min_level > level and effect.min_level <= skill.level:
			g.milestones.append({"level": effect.min_level, "text": _unlock_text(effect)})
	g.milestones.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["level"]) < int(b["level"]))
	return g


static func _unlock_text(effect: SkillEffect) -> String:
	var ability := effect as AbilityUnlock
	if ability:
		var def := AbilityDef.load_by_id(ability.ability_id)
		return "New ability: %s!" % (def.display_name if def else String(ability.ability_id))
	var t := effect as TraitUnlock
	if t:
		return "New trait: %s!" % String(t.trait_id).capitalize()
	return "New power!"


static func _fill(xp: float, needed: float) -> float:
	return clampf(xp / needed, 0.0, 1.0) if needed > 0.0 else 0.0

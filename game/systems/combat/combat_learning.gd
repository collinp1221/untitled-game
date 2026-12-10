class_name CombatLearning
extends RefCounted
## Learn by doing (D-031): turns combat events into chances of XP for combat-only
## skills (SkillDef.source == COMBAT). See docs/design/systems/combat.md.


## Rolls every matching XP trigger on the hero's combat skills.
## `significance` scales XP for triggers that use it (1.0 = an ordinary moment).
## Returns one entry per skill that gained XP:
## {skill: StringName, name: String, xp: float, levels: int, discovered: bool, text: String}
static func on_event(hero: Hero, event: String, element: StringName, significance: float,
		rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: StringName in hero.skill_ids():
		var skill := hero.get_skill(id)
		if skill.def.source != SkillDef.Source.COMBAT or skill.is_capped():
			continue
		var xp := 0.0
		for t: XpTrigger in skill.def.xp_triggers:
			if t.matches(event, element) and rng.randf() < t.chance:
				xp += t.xp * (significance if t.scale_with_significance else 1.0)
		if xp <= 0.0:
			continue
		var discovered_now := not skill.discovered
		skill.discovered = true
		var levels := skill.add_xp(xp)
		out.append({
			"skill": id, "name": skill.def.display_name, "xp": xp, "levels": levels,
			"discovered": discovered_now, "text": _describe(skill, discovered_now, levels),
		})
	return out


static func _describe(skill: Skill, discovered_now: bool, levels: int) -> String:
	var parts: PackedStringArray = []
	if discovered_now:
		var flavor := skill.def.discovery_text
		parts.append(("%s " % flavor if not flavor.is_empty() else "") + "%s discovered!" % skill.def.display_name)
	if levels > 0:
		parts.append("%s rose to Lv %d!" % [skill.def.display_name, skill.level])
	return " ".join(parts)

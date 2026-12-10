extends TestCase
## Validates content under res://data, so a broken .tres fails the suite
## instead of failing at runtime.

const STARTING_HERO := "res://data/hero/starting_hero.tres"
const SKILLS_DIR := "res://data/skills"


func _hero_def() -> HeroDef:
	return load(STARTING_HERO) as HeroDef


func _all_skill_defs() -> Array[SkillDef]:
	var out: Array[SkillDef] = []
	for file: String in DirAccess.get_files_at(SKILLS_DIR):
		if file.ends_with(".tres"):
			out.append(load(SKILLS_DIR.path_join(file)) as SkillDef)
	return out


func test_starting_hero_loads_and_builds() -> void:
	var def := _hero_def()
	assert_true(def != null, "starting_hero.tres should load as HeroDef")
	if def == null:
		return
	var hero := def.create_hero()
	assert_eq(hero.skill_ids().size(), def.skills.size())
	assert_almost_eq(hero.stats.get_value(&"hp"), def.base_stats[&"hp"])


func test_every_skill_file_is_valid() -> void:
	var known_stats := _hero_def().base_stats
	var seen_ids: Dictionary[StringName, bool] = {}
	var skills := _all_skill_defs()
	assert_true(skills.size() > 0, "no skill files found")
	for def: SkillDef in skills:
		assert_true(def != null, "skill file failed to load as SkillDef")
		if def == null:
			continue
		assert_false(String(def.id).is_empty(), "skill with empty id")
		assert_false(seen_ids.has(def.id), "duplicate skill id %s" % def.id)
		seen_ids[def.id] = true
		assert_true(def.starting_cap > 0, "%s: starting_cap must be > 0" % def.id)
		assert_true(def.effects.size() > 0, "%s: has no effects" % def.id)
		for effect: SkillEffect in def.effects:
			assert_true(effect != null, "%s: null effect" % def.id)
			var grant := effect as StatGrant
			if grant:
				assert_true(known_stats.has(grant.stat),
					"%s grants unknown stat %s (add it to starting_hero base_stats)" % [def.id, grant.stat])


func test_starting_hero_has_all_skills() -> void:
	var hero := _hero_def().create_hero()
	for def: SkillDef in _all_skill_defs():
		assert_true(hero.has_skill(def.id), "starting hero lacks skill %s" % def.id)


func test_starter_parry_unlocks_trait_at_level_one() -> void:
	var hero := _hero_def().create_hero()
	hero.train(&"parry", hero.get_skill(&"parry").def.xp_to_next(0))
	assert_true(hero.traits.has(&"parry"))
	assert_true(hero.stats.get_value(&"parry_chance") > 0.0)

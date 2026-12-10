extends TestCase
## Skill effects (D-016): stat grants, trait and ability unlocks, milestones.


## A Parry-like skill: +0.5% parry_chance per level, parry trait at 1, riposte at 3.
func _parry_hero() -> Hero:
	var hero := Hero.new()
	hero.stats.add_stat(&"parry_chance", 0.0)
	var d := SkillDef.new()
	d.id = &"parry"
	d.xp_base = 100.0
	d.xp_growth = 1.0  # flat 100 XP per level, for easy maths
	d.effects = [
		StatGrant.make(&"parry_chance", 0.005),
		TraitUnlock.make(&"parry", 1),
		TraitUnlock.make(&"riposte", 3),
	] as Array[SkillEffect]
	hero.add_skill(d)
	return hero


func test_nothing_granted_at_level_zero() -> void:
	var hero := _parry_hero()
	assert_false(hero.traits.has(&"parry"))
	assert_almost_eq(hero.stats.get_value(&"parry_chance"), 0.0)


func test_trait_unlocks_at_min_level() -> void:
	var hero := _parry_hero()
	hero.train(&"parry", 100.0)
	assert_true(hero.traits.has(&"parry"))
	assert_false(hero.traits.has(&"riposte"))
	hero.train(&"parry", 200.0)  # level 3
	assert_true(hero.traits.has(&"riposte"))


func test_trait_chance_scales_through_stats() -> void:
	var hero := _parry_hero()
	hero.train(&"parry", 300.0)  # level 3
	assert_almost_eq(hero.stats.get_value(&"parry_chance"), 0.015)
	# Other sources (e.g. items) stack on the same stat.
	hero.stats.get_stat(&"parry_chance").add_modifier(
		StatModifier.new(StatModifier.Type.FLAT, 0.1, &"item:buckler"))
	assert_almost_eq(hero.stats.get_value(&"parry_chance"), 0.115)


func test_ability_unlock() -> void:
	var hero := Hero.new()
	hero.stats.add_stat(&"atk")
	var d := SkillDef.new()
	d.id = &"swordplay"
	d.xp_base = 100.0
	d.xp_growth = 1.0
	d.effects = [AbilityUnlock.make(&"cleave", 2)] as Array[SkillEffect]
	hero.add_skill(d)
	hero.train(&"swordplay", 100.0)
	assert_false(hero.abilities.has(&"cleave"))
	hero.train(&"swordplay", 100.0)
	assert_true(hero.abilities.has(&"cleave"))


func test_milestone_flat_bonus() -> void:
	var g := StatGrant.make(&"atk", 0.0)
	g.flat = 50.0
	g.min_level = 10
	assert_false(g.is_active(9))
	assert_true(g.is_active(10))
	assert_almost_eq(g.get_value(10), 50.0)


func test_clear_source_removes_everything_from_skill() -> void:
	var hero := _parry_hero()
	hero.train(&"parry", 300.0)
	hero.clear_source(&"skill:parry")
	assert_false(hero.traits.has(&"parry"))
	assert_almost_eq(hero.stats.get_value(&"parry_chance"), 0.0)


func test_field_use_reads_skill_level() -> void:
	var hero := _parry_hero()
	hero.train(&"parry", 200.0)
	assert_eq(hero.get_skill_level(&"parry"), 2)
	assert_eq(hero.get_skill_level(&"climbing"), 0)

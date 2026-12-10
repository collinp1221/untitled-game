extends TestCase


func _hero() -> Hero:
	var hero := Hero.new()
	hero.stats.add_stat(&"atk", 10.0)
	var d := SkillDef.new()
	d.id = &"swordplay"
	d.xp_base = 100.0
	d.xp_growth = 1.0
	d.effects = [StatGrant.make(&"atk", 3.0)] as Array[SkillEffect]
	hero.add_skill(d)
	return hero


func test_training_updates_stats() -> void:
	var hero := _hero()
	assert_eq(hero.train(&"swordplay", 100.0), 1)
	assert_almost_eq(hero.stats.get_value(&"atk"), 13.0)
	hero.train(&"swordplay", 200.0)  # level 2 (curve: 100, 200, ...)
	assert_almost_eq(hero.stats.get_value(&"atk"), 16.0)


func test_skill_lookup() -> void:
	var hero := _hero()
	assert_true(hero.has_skill(&"swordplay"))
	assert_eq(hero.get_skill(&"nope"), null)
	assert_eq(hero.skill_ids(), [&"swordplay"] as Array[StringName])

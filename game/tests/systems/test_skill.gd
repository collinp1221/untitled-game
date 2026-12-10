extends TestCase


func _def() -> SkillDef:
	var d := SkillDef.new()
	d.id = &"swordplay"
	d.xp_base = 100.0
	d.xp_growth = 1.5
	d.effects = [StatGrant.make(&"atk", 2.0)] as Array[SkillEffect]
	return d


func test_xp_curve_grows_by_a_factor_per_level() -> void:
	var d := _def()
	assert_almost_eq(d.xp_to_next(0), 100.0)
	assert_almost_eq(d.xp_to_next(1), 150.0)
	assert_almost_eq(d.xp_to_next(2), 225.0)


func test_starts_at_level_zero() -> void:
	var s := Skill.new(_def())
	assert_eq(s.level, 0)


func test_add_xp_levels_up_and_keeps_remainder() -> void:
	var s := Skill.new(_def())
	assert_eq(s.add_xp(150.0), 1)
	assert_eq(s.level, 1)
	assert_almost_eq(s.xp, 50.0)


func test_add_xp_can_gain_multiple_levels() -> void:
	var s := Skill.new(_def())
	assert_eq(s.add_xp(100.0 + 150.0 + 1.0), 2)


func test_no_cap_and_returns_diminish() -> void:
	# Default curve (D-047): no cap, but each level costs ~1% more, so doubling XP buys
	# a roughly fixed number of extra levels instead of double.
	var d := SkillDef.new()
	d.id = &"x"
	var a := Skill.new(d)
	a.add_xp(10_000.0)
	var b := Skill.new(d)
	b.add_xp(20_000.0)
	assert_true(a.level > 300, "lots of levels: %d" % a.level)
	assert_true(b.level > a.level, "no cap")
	assert_true(b.level < a.level * 1.3, "double the XP, far less than double the levels (%d vs %d)" % [b.level, a.level])


func test_apply_to_replaces_instead_of_stacking() -> void:
	var hero := Hero.new()
	hero.stats.add_stat(&"atk", 10.0)
	var s := Skill.new(_def())
	s.add_xp(100.0 + 150.0)  # level 2
	s.apply_to(hero)
	assert_almost_eq(hero.stats.get_value(&"atk"), 14.0)
	s.apply_to(hero)
	assert_almost_eq(hero.stats.get_value(&"atk"), 14.0)

extends TestCase


func _def(cap: int = 10) -> SkillDef:
	var d := SkillDef.new()
	d.id = &"swordplay"
	d.starting_cap = cap
	d.xp_base = 100.0
	d.xp_growth = 1.5
	d.grants = [StatGrant.make(&"atk", 2.0)] as Array[StatGrant]
	return d


func test_xp_curve() -> void:
	var d := _def()
	assert_almost_eq(d.xp_to_next(0), 100.0)
	assert_almost_eq(d.xp_to_next(1), 282.8427, 0.001)


func test_starts_at_level_zero_with_def_cap() -> void:
	var s := Skill.new(_def(7))
	assert_eq(s.level, 0)
	assert_eq(s.cap, 7)


func test_add_xp_levels_up_and_keeps_remainder() -> void:
	var s := Skill.new(_def())
	assert_eq(s.add_xp(150.0), 1)
	assert_eq(s.level, 1)
	assert_almost_eq(s.xp, 50.0)


func test_add_xp_can_gain_multiple_levels() -> void:
	var s := Skill.new(_def())
	assert_eq(s.add_xp(100.0 + 282.8427 + 1.0), 2)


func test_cap_stops_leveling_and_discards_xp() -> void:
	var s := Skill.new(_def(1))
	assert_eq(s.add_xp(10000.0), 1)
	assert_true(s.is_capped())
	assert_almost_eq(s.xp, 0.0)
	assert_eq(s.add_xp(500.0), 0)
	assert_almost_eq(s.xp, 0.0)


func test_raise_cap_allows_more_levels() -> void:
	var s := Skill.new(_def(1))
	s.add_xp(100.0)
	s.raise_cap(3)
	assert_false(s.is_capped())
	assert_eq(s.add_xp(282.8428), 1)


func test_raise_cap_never_lowers() -> void:
	var s := Skill.new(_def(5))
	s.raise_cap(2)
	assert_eq(s.cap, 5)


func test_apply_to_grants_per_level_modifiers() -> void:
	var stats := StatBlock.new()
	stats.add_stat(&"atk", 10.0)
	var s := Skill.new(_def())
	s.add_xp(100.0 + 282.8428)  # level 2
	s.apply_to(stats)
	assert_almost_eq(stats.get_value(&"atk"), 14.0)
	s.apply_to(stats)  # re-applying replaces, doesn't stack
	assert_almost_eq(stats.get_value(&"atk"), 14.0)

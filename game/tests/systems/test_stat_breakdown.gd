extends TestCase


func _stat() -> Stat:
	var s := Stat.new(10.0)
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 4.0, &"level"))
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 1.0, &"skill:swordplay"))
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 2.0, &"skill:swordplay"))
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_ADD, 0.1, &"equip:weapon"))
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_ADD, 0.15, &"equip:armor"))
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_MULT, 1.0, &"guardian:a"))
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_MULT, 0.5, &"guardian:a"))
	return s


func test_total_matches_the_stat() -> void:
	var s := _stat()
	var b := StatBreakdown.of(s)
	assert_almost_eq(b.value, s.get_value())
	assert_almost_eq(b.uncapped, s.get_uncapped_value())
	assert_almost_eq(b.base, 10.0)
	assert_almost_eq(b.flat_total, 7.0)
	assert_almost_eq(b.percent_add_total, 0.25)
	assert_almost_eq(b.mult_total, 3.0)


func test_same_source_merges_biggest_first() -> void:
	var b := StatBreakdown.of(_stat())
	assert_eq(b.flat.size(), 2)
	assert_eq(b.flat[0]["source"], &"level")
	assert_almost_eq(float(b.flat[1]["value"]), 3.0, 0.0001, "swordplay 1 + 2")
	assert_eq(b.percent_add[0]["source"], &"equip:armor")
	assert_eq(b.percent_mult.size(), 1)
	assert_almost_eq(float(b.percent_mult[0]["value"]), 2.0, 0.0001, "x2 then x1.5 compound to x3")


func test_ceiling() -> void:
	var s := Stat.new(0.5)
	s.ceiling = 0.6
	assert_false(StatBreakdown.of(s).is_capped())
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 0.3, &"skill:footwork"))
	var b := StatBreakdown.of(s)
	assert_true(b.is_capped())
	assert_almost_eq(b.value, 0.6)
	assert_almost_eq(b.uncapped, 0.8)


func test_no_modifiers() -> void:
	var b := StatBreakdown.of(Stat.new(5.0))
	assert_almost_eq(b.value, 5.0)
	assert_eq(b.flat.size(), 0)
	assert_false(b.is_capped())

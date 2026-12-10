extends TestCase


func test_base_value_with_no_modifiers() -> void:
	assert_almost_eq(Stat.new(10.0).get_value(), 10.0)


func test_flat_modifiers_add_to_base() -> void:
	var s := Stat.new(10.0)
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 5.0))
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 3.0))
	assert_almost_eq(s.get_value(), 18.0)


func test_percent_add_modifiers_sum_before_applying() -> void:
	var s := Stat.new(100.0)
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_ADD, 0.5))
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_ADD, 0.5))
	assert_almost_eq(s.get_value(), 200.0)


func test_percent_mult_modifiers_compound() -> void:
	var s := Stat.new(100.0)
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_MULT, 0.5))
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_MULT, 0.5))
	assert_almost_eq(s.get_value(), 225.0)


func test_full_formula_order() -> void:
	# (10 + 10) * (1 + 0.5) * (1 + 1.0) = 60
	var s := Stat.new(10.0)
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_MULT, 1.0))
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_ADD, 0.5))
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 10.0))
	assert_almost_eq(s.get_value(), 60.0)


func test_remove_modifiers_from_source() -> void:
	var s := Stat.new(10.0)
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 5.0, &"item:sword"))
	s.add_modifier(StatModifier.new(StatModifier.Type.PERCENT_ADD, 1.0, &"item:sword"))
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 2.0, &"training"))
	assert_eq(s.remove_modifiers_from(&"item:sword"), 2)
	assert_almost_eq(s.get_value(), 12.0)


func test_remove_single_modifier() -> void:
	var s := Stat.new(10.0)
	var m := StatModifier.new(StatModifier.Type.FLAT, 5.0)
	s.add_modifier(m)
	assert_true(s.remove_modifier(m))
	assert_false(s.remove_modifier(m), "second removal should fail")
	assert_almost_eq(s.get_value(), 10.0)


func test_changed_signal_fires() -> void:
	var s := Stat.new(10.0)
	var count := [0]
	s.changed.connect(func() -> void: count[0] += 1)
	s.base = 20.0
	s.add_modifier(StatModifier.new(StatModifier.Type.FLAT, 1.0, &"x"))
	s.remove_modifiers_from(&"x")
	s.base = 20.0  # unchanged value: no signal
	assert_eq(count[0], 3)

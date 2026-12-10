extends TestCase


func test_add_and_read_stats() -> void:
	var block := StatBlock.new()
	block.add_stat(&"atk", 5.0)
	assert_true(block.has_stat(&"atk"))
	assert_false(block.has_stat(&"def"))
	assert_almost_eq(block.get_value(&"atk"), 5.0)
	assert_eq(block.get_stat(&"def"), null)


func test_ids_lists_all_stats() -> void:
	var block := StatBlock.new()
	block.add_stat(&"hp")
	block.add_stat(&"atk")
	assert_eq(block.ids().size(), 2)


func test_remove_modifiers_from_source_across_stats() -> void:
	var block := StatBlock.new()
	block.add_stat(&"atk", 1.0).add_modifier(StatModifier.new(StatModifier.Type.FLAT, 1.0, &"s"))
	block.add_stat(&"def", 1.0).add_modifier(StatModifier.new(StatModifier.Type.FLAT, 1.0, &"s"))
	assert_eq(block.remove_modifiers_from(&"s"), 2)
	assert_almost_eq(block.get_value(&"atk"), 1.0)


func test_stat_changed_signal_carries_id() -> void:
	var block := StatBlock.new()
	block.add_stat(&"atk", 1.0)
	var seen: Array[StringName] = []
	block.stat_changed.connect(func(id: StringName) -> void: seen.append(id))
	block.get_stat(&"atk").base = 2.0
	assert_eq(seen, [&"atk"] as Array[StringName])

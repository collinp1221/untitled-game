extends TestCase


func test_add_and_has() -> void:
	var gs := GrantedSet.new()
	gs.add(&"parry", &"skill:parry")
	assert_true(gs.has(&"parry"))
	assert_false(gs.has(&"dodge"))


func test_id_stays_while_any_source_grants_it() -> void:
	var gs := GrantedSet.new()
	gs.add(&"parry", &"skill:parry")
	gs.add(&"parry", &"item:buckler")
	assert_eq(gs.remove_source(&"skill:parry"), 1)
	assert_true(gs.has(&"parry"))
	gs.remove_source(&"item:buckler")
	assert_false(gs.has(&"parry"))


func test_duplicate_add_is_ignored() -> void:
	var gs := GrantedSet.new()
	gs.add(&"parry", &"s")
	gs.add(&"parry", &"s")
	assert_eq(gs.sources_of(&"parry").size(), 1)


func test_ids() -> void:
	var gs := GrantedSet.new()
	gs.add(&"a", &"s")
	gs.add(&"b", &"s")
	assert_eq(gs.ids().size(), 2)

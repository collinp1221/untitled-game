extends TestCase


func _hero() -> Hero:
	return (load("res://data/hero/starting_hero.tres") as HeroDef).create_hero()


## Swordplay's ATK per level, from the data.
func _sword_per_level(hero: Hero) -> float:
	for e: SkillEffect in hero.get_skill(&"swordplay").def.effects:
		var g := e as StatGrant
		if g and g.stat == &"atk":
			return g.per_level
	return 0.0


func test_the_ladder() -> void:
	var r := SkillRanks.get_default()
	assert_eq(r.rank_at(49), 0)
	assert_eq(r.rank_at(50), 1)
	assert_eq(r.rank_name(1), "Novice")
	assert_eq(r.rank_at(300), 3)
	assert_eq(r.rank_name(3), "Journeyman")
	assert_eq(r.next_level(300), 500)
	assert_eq(r.names.size(), r.levels.size())
	assert_eq(r.colors.size(), r.levels.size())


func test_rank_bonus_scales_per_level_effects() -> void:
	var hero := _hero()
	var atk_base := hero.stats.get_value(&"atk")
	var sword := hero.get_skill(&"swordplay")
	sword.restore(250, 0.0, true)  # Journeyman: three ranks
	sword.apply_to(hero)
	var per_level := _sword_per_level(hero)
	assert_almost_eq(hero.stats.get_value(&"atk") - atk_base, 250 * per_level * pow(1.1, 3), 0.001)


func test_rank_bonus_skips_flat_milestones() -> void:
	var hero := _hero()
	var c := hero.get_skill(&"composure")
	c.restore(100, 0.0, true)
	c.apply_to(hero)
	assert_almost_eq(hero.stats.get_value(&"focus_max"), 4.0, 0.0001, "+1 at 100, not x1.46")


func test_rank_up_is_a_milestone_on_the_result_screen() -> void:
	var hero := _hero()
	var sword := hero.get_skill(&"swordplay")
	sword.restore(95, 0.0, true)
	sword.apply_to(hero)
	sword.add_xp(1000.0)
	var gain := XpGain.for_skill(sword, 95, 0.0)
	var ranks: Array = gain.milestones.filter(func(m: Dictionary) -> bool: return int(m["rank"]) > 0)
	assert_eq(ranks.size(), 1)
	assert_eq(int(ranks[0]["level"]), 100)
	assert_true(String(ranks[0]["text"]).begins_with("Apprentice"))


func test_stat_milestones_show_their_text() -> void:
	var hero := _hero()
	var fw := hero.get_skill(&"footwork")
	fw.restore(45, 0.0, true)
	fw.add_xp(500.0)
	var gain := XpGain.for_skill(fw, 45, 0.0)
	var texts: Array = gain.milestones.map(func(m: Dictionary) -> String: return m["text"])
	assert_true(texts.any(func(t: String) -> bool: return t.begins_with("Light Step")))


func test_effect_line_includes_the_rank_bonus() -> void:
	var hero := _hero()
	var sword := hero.get_skill(&"swordplay")
	sword.add_xp(10_000.0)
	var gain := XpGain.for_skill(sword, 0, 0.0)
	var atk: Array = gain.stat_gains(250).filter(func(g: Dictionary) -> bool: return g["stat"] == &"atk")
	assert_almost_eq(float(atk[0]["delta"]), 250 * _sword_per_level(hero) * pow(1.1, 3), 0.001)


func test_status_breakdown_names_the_rank() -> void:
	var hero := _hero()
	var sword := hero.get_skill(&"swordplay")
	sword.restore(120, 0.0, true)
	sword.apply_to(hero)
	assert_eq(hero.describe_source(&"skill:swordplay"), "Swordplay Lv 120 (Apprentice)")

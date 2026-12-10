extends TestCase

var _results: Array[int] = []


func _tuning() -> SandbagsTuning:
	return load("res://data/minigames/swinging_sandbags.tres") as SandbagsTuning


## A game with one bag we control: lane 0, period 10, first pass at t=5.
func _single_bag_game() -> SandbagsGame:
	var g := SandbagsGame.new(_tuning(), 1)
	g.bags.clear()
	g.bags.append(Sandbag.new(0, 10.0, 5.0))
	g.pass_resolved.connect(_on_pass)
	return g


func _on_pass(_bag: Sandbag, result: SandbagsGame.Result) -> void:
	_results.append(result)


func test_starts_in_the_middle_with_three_lanes() -> void:
	var g := SandbagsGame.new(_tuning(), 1)
	assert_eq(g.lane_count(), 3)
	assert_eq(g.hero_lane, 1)
	assert_eq(g.bags.size(), 3)


func test_steps_stay_in_bounds() -> void:
	var g := SandbagsGame.new(_tuning(), 1)
	g.step(-1, 0.1)
	g.step(-1, 0.2)
	assert_eq(g.hero_lane, 0)
	g.step(1, 0.3)
	g.step(1, 0.4)
	g.step(1, 0.5)
	assert_eq(g.hero_lane, 2)


func test_standing_in_the_lane_is_a_hit() -> void:
	var g := _single_bag_game()
	g.step(-1, 1.0)  # lane 0
	g.update(5.0)
	assert_eq(_results, [SandbagsGame.Result.HIT] as Array[int])
	assert_eq(g.run.lives, 2)


func test_leaving_just_in_time_is_perfect() -> void:
	var g := _single_bag_game()
	g.step(-1, 1.0)
	g.step(1, 4.8)  # left 0.2 s before the pass
	g.update(5.0)
	assert_eq(_results, [SandbagsGame.Result.PERFECT] as Array[int])
	assert_almost_eq(g.run.score, _tuning().points_perfect)


func test_leaving_earlier_is_a_plain_dodge() -> void:
	var g := _single_bag_game()
	g.step(-1, 1.0)
	g.step(1, 4.4)  # 0.6 s before
	g.update(5.0)
	assert_eq(_results, [SandbagsGame.Result.DODGE] as Array[int])


func test_camping_in_a_quiet_lane_earns_nothing() -> void:
	var g := _single_bag_game()  # hero starts in lane 1, never visits lane 0
	g.update(5.0)
	assert_eq(_results, [SandbagsGame.Result.NONE] as Array[int])
	assert_almost_eq(g.run.score, 0.0)
	assert_eq(g.run.lives, 3)


func test_invulnerable_right_after_a_hit() -> void:
	var g := _single_bag_game()
	g.bags.append(Sandbag.new(0, 10.0, 5.3))
	g.step(-1, 1.0)
	g.update(5.5)
	assert_eq(_results, [SandbagsGame.Result.HIT, SandbagsGame.Result.NONE] as Array[int])
	assert_eq(g.run.lives, 2)


func test_bags_keep_swinging() -> void:
	var g := _single_bag_game()
	g.update(5.0)
	assert_almost_eq(g.bags[0].next_pass, 15.0)


func test_side_swinger_hits_two_lanes() -> void:
	var g := _single_bag_game()
	g.bags[0].side_swinger = true
	g.update(5.0)  # hero in lane 1
	assert_eq(_results, [SandbagsGame.Result.HIT] as Array[int])


func test_never_every_lane_at_once() -> void:
	var g := SandbagsGame.new(_tuning(), 3)
	for b: Sandbag in g.bags:
		g._schedule(b, 5.0)  # try to make all three pass together
	var times: Array[float] = []
	for b: Sandbag in g.bags:
		times.append(b.next_pass)
	times.sort()
	assert_true(times[-1] - times[0] >= _tuning().fair_window, "the coach held one back: %s" % [times])


var _pass_log: Array[Dictionary] = []


func _log_pass(bag: Sandbag, _result: SandbagsGame.Result, g: SandbagsGame) -> void:
	_pass_log.append({"t": bag.next_pass, "lanes": bag.lanes(), "count": g.lane_count()})


func test_always_a_lane_to_rest_in() -> void:
	# Fairness for humans: no fair_window-long stretch of passes hits every lane.
	var w := _tuning().fair_window - 0.001
	for seed_value: int in [1, 2, 3, 4]:
		_pass_log.clear()
		var g := SandbagsGame.new(_tuning(), seed_value)
		g.pass_resolved.connect(_log_pass.bind(g))
		var t := 0.0
		while t < 300.0 and not g.run.is_over:
			g.autoplay_step(t)
			g.update(t)
			t += 1.0 / 60.0
		g.pass_resolved.disconnect(_log_pass)
		for i in _pass_log.size():
			var hit: Dictionary[int, bool] = {}
			var j := i
			while j < _pass_log.size() and float(_pass_log[j]["t"]) - float(_pass_log[i]["t"]) <= w:
				for l: int in _pass_log[j]["lanes"]:
					hit[l] = true
				j += 1
			assert_true(hit.size() < int(_pass_log[i]["count"]),
				"seed %d: every lane hit within %.2f s from t=%.2f" % [seed_value, w, float(_pass_log[i]["t"])])
			if hit.size() >= int(_pass_log[i]["count"]):
				return


func test_bot_survives_a_long_run_and_climbs_tiers() -> void:
	# Proves a safe lane is always reachable, across tier changes and side-swingers.
	for seed_value: int in [1, 2, 3]:
		var g := SandbagsGame.new(_tuning(), seed_value)
		var t := 0.0
		while t < 400.0 and not g.run.is_over:
			g.autoplay_step(t)
			g.update(t)
			t += 1.0 / 60.0
		assert_false(g.run.is_over, "seed %d: the bot was hit out at %.1f s" % [seed_value, t])
		assert_eq(g.run.misses, 0, "seed %d: hits taken" % seed_value)
		assert_true(g.run.tier >= 6, "seed %d: reached tier %d" % [seed_value, g.run.tier])
		assert_eq(g.lane_count(), 5)


func test_tiers_ramp_smoothly() -> void:
	var t := _tuning()
	for i in range(2, t.tiers.size() + 3):
		var prev := t.tier_params(i - 1)
		var cur := t.tier_params(i)
		assert_true(cur.lanes >= prev.lanes, "tier %d lanes" % i)
		assert_true(cur.period_max <= prev.period_max + 0.0001, "tier %d gets no slower" % i)


func test_a_late_step_does_not_walk_into_a_finished_pass() -> void:
	var g := _single_bag_game()
	g.step(-1, 5.02)  # the lane 0 bag passed at 5.0; no update() ran in between
	assert_eq(_results, [SandbagsGame.Result.NONE] as Array[int])
	assert_eq(g.run.lives, 3)

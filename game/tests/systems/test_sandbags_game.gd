extends TestCase

var _results: Array[int] = []
var _waves: Array[Dictionary] = []


## The real tuning, with 3 lives: these tests count lives (the game data has one, D-073).
func _tuning() -> SandbagsTuning:
	var t := (load("res://data/minigames/swinging_sandbags.tres") as SandbagsTuning).duplicate(true) as SandbagsTuning
	t.rules.starting_lives = 3
	t.rules.max_lives = 3
	return t


## A game whose next wave we control: lane 0 at t=5. The hero starts in lane 1.
func _controlled_game() -> SandbagsGame:
	var g := SandbagsGame.new(_tuning(), 1)
	g._set_wave(5.0, [0] as Array[int])
	g.pass_resolved.connect(_on_pass)
	return g


func _on_pass(_bag: Sandbag, result: SandbagsGame.Result) -> void:
	_results.append(result)


func _on_wave(time: float, lanes: Array[int], g: SandbagsGame) -> void:
	_waves.append({"t": time, "lanes": lanes, "hero": g.hero_lane, "count": g.lane_count(),
		"max_gap": g.max_gap_distance(), "interval": g.wave_interval()})


## Distance from the hero to the nearest lane the wave leaves open.
func _gap_distance(w: Dictionary) -> int:
	var lanes: Array[int] = w["lanes"]
	var best := 99
	for l in int(w["count"]):
		if not lanes.has(l):
			best = mini(best, absi(l - int(w["hero"])))
	return best


func test_starts_in_the_middle_with_one_bag_per_lane() -> void:
	var g := SandbagsGame.new(_tuning(), 1)
	assert_eq(g.lane_count(), 3)
	assert_eq(g.hero_lane, 1)
	assert_eq(g.bags.size(), 3)


func test_first_wave_aims_at_the_hero() -> void:
	var g := SandbagsGame.new(_tuning(), 1)
	assert_almost_eq(g.next_wave_time(), _tuning().start_delay)
	assert_eq(g.next_wave_lanes(), [1] as Array[int])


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
	var g := _controlled_game()
	g.step(-1, 1.0)  # lane 0
	g.update(5.0)
	assert_eq(_results, [SandbagsGame.Result.HIT] as Array[int])
	assert_eq(g.run.lives, 2)


func test_leaving_just_in_time_is_perfect() -> void:
	var g := _controlled_game()
	g.step(-1, 1.0)
	g.step(1, 4.8)  # left 0.2 s before the pass
	g.update(5.0)
	assert_eq(_results, [SandbagsGame.Result.PERFECT] as Array[int])
	assert_almost_eq(g.run.score, _tuning().points_perfect)


func test_leaving_earlier_is_a_plain_dodge() -> void:
	var g := _controlled_game()
	g.step(-1, 1.0)
	g.step(1, 4.4)  # 0.6 s before
	g.update(5.0)
	assert_eq(_results, [SandbagsGame.Result.DODGE] as Array[int])


func test_a_bag_in_a_lane_you_never_visited_earns_nothing() -> void:
	var g := _controlled_game()
	g.update(5.0)
	assert_eq(_results, [SandbagsGame.Result.NONE] as Array[int])
	assert_almost_eq(g.run.score, 0.0)
	assert_eq(g.run.lives, 3)


func test_a_wave_hits_its_lanes_together() -> void:
	var g := _controlled_game()
	g._set_wave(5.0, [0, 1] as Array[int])
	g.update(5.0)
	assert_eq(_results, [SandbagsGame.Result.NONE, SandbagsGame.Result.HIT] as Array[int])


func test_invulnerable_right_after_a_hit() -> void:
	var g := _controlled_game()
	g._set_wave(5.0, [1] as Array[int])
	g.update(5.0)
	g._set_wave(5.3, [1] as Array[int])
	g.update(5.5)
	assert_eq(_results, [SandbagsGame.Result.HIT, SandbagsGame.Result.NONE] as Array[int])
	assert_eq(g.run.lives, 2)


func test_waves_keep_coming_on_the_tempo() -> void:
	var g := _controlled_game()
	g.update(5.0)
	assert_almost_eq(g.next_wave_time(), 5.0 + g.wave_interval())


func test_a_late_step_does_not_walk_into_a_finished_pass() -> void:
	var g := _controlled_game()
	g.step(-1, 5.02)  # the lane 0 wave passed at 5.0; no update() ran in between
	assert_eq(_results, [SandbagsGame.Result.NONE] as Array[int])
	assert_eq(g.run.lives, 3)


func test_every_wave_aims_at_the_hero_and_leaves_a_gap() -> void:
	for seed_value: int in [1, 2, 3]:
		_waves.clear()
		var g := SandbagsGame.new(_tuning(), seed_value)
		g.wave_planned.connect(_on_wave.bind(g))
		var t := 0.0
		while t < 300.0 and not g.run.is_over:
			g.autoplay_step(t)
			g.update(t)
			t += 1.0 / 60.0
		g.wave_planned.disconnect(_on_wave)
		assert_true(_waves.size() > 100, "seed %d: %d waves" % [seed_value, _waves.size()])
		for i in _waves.size():
			var w: Dictionary = _waves[i]
			var lanes: Array[int] = w["lanes"]
			assert_true(lanes.has(int(w["hero"])), "seed %d wave %d aims at the hero" % [seed_value, i])
			assert_true(lanes.size() < int(w["count"]), "seed %d wave %d leaves a gap" % [seed_value, i])
			assert_true(_gap_distance(w) <= int(w["max_gap"]),
				"seed %d wave %d: nearest gap %d lanes away" % [seed_value, i, _gap_distance(w)])
			if i > 0:
				var gap := float(w["t"]) - float(_waves[i - 1]["t"])
				assert_true(gap >= _tuning().min_interval - 0.0001, "seed %d wave %d: %.2f s apart" % [seed_value, i, gap])


func test_bot_survives_a_long_run_and_climbs_tiers() -> void:
	for seed_value: int in [1, 2, 3]:
		var g := SandbagsGame.new(_tuning(), seed_value)
		var t := 0.0
		while t < 400.0 and not g.run.is_over:
			g.autoplay_step(t)
			g.update(t)
			t += 1.0 / 60.0
		assert_false(g.run.is_over, "seed %d: the bot was hit out at %.1f s" % [seed_value, t])
		assert_eq(g.run.misses, 0, "seed %d: hits taken" % seed_value)
		assert_true(g.run.tier >= 7, "seed %d: reached tier %d" % [seed_value, g.run.tier])
		assert_eq(g.lane_count(), 5)
		assert_eq(g.bags.size(), 5)


func test_tiers_ramp_smoothly() -> void:
	var t := _tuning()
	for i in range(2, t.tiers.size() + 4):
		var prev := t.tier_params(i - 1)
		var cur := t.tier_params(i)
		assert_true(cur.lanes >= prev.lanes, "tier %d lanes" % i)
		assert_true(cur.wave_interval <= prev.wave_interval + 0.0001, "tier %d gets no slower" % i)
		assert_true(cur.max_bags >= prev.max_bags, "tier %d waves get no narrower" % i)
		assert_true(cur.max_bags < cur.lanes, "tier %d leaves a gap" % i)
		assert_true(cur.min_bags <= cur.max_bags, "tier %d bag range" % i)
		assert_true(cur.max_gap_distance >= prev.max_gap_distance, "tier %d gaps get no nearer" % i)


func test_far_gaps_get_extra_time() -> void:
	_waves.clear()
	var g := SandbagsGame.new(_tuning(), 2)
	g.wave_planned.connect(_on_wave.bind(g))
	var t := 0.0
	while t < 400.0 and not g.run.is_over:
		g.autoplay_step(t)
		g.update(t)
		t += 1.0 / 60.0
	g.wave_planned.disconnect(_on_wave)
	var far := 0
	for i in range(1, _waves.size()):
		var w: Dictionary = _waves[i]
		var d := _gap_distance(w)
		if d > _tuning().near_gap_distance:
			far += 1
			var gap := float(w["t"]) - float(_waves[i - 1]["t"])
			assert_true(gap >= float(w["interval"]) + g.extra_time_for_gap(d) - 0.0001,
				"wave %d: gap %d lanes away but only %.2f s" % [i, d, gap])
	assert_true(far > 5, "far-gap waves happen late in a run: %d" % far)


func test_extra_time_grows_with_distance() -> void:
	var g := SandbagsGame.new(_tuning(), 1)
	assert_almost_eq(g.extra_time_for_gap(1), 0.0)
	assert_almost_eq(g.extra_time_for_gap(2), 0.0)
	assert_almost_eq(g.extra_time_for_gap(4), 2 * _tuning().extra_time_per_far_lane)


func test_lead_in_sets_the_first_wave() -> void:
	assert_almost_eq(SandbagsGame.new(_tuning(), 1, 1.2).next_wave_time(), 1.2)
	assert_almost_eq(SandbagsGame.new(_tuning(), 1).next_wave_time(), _tuning().start_delay)

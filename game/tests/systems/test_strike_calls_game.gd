extends TestCase

const STEP := 1.0 / 120.0


func _game(seed_value: int = 42) -> StrikeCallsGame:
	return StrikeCallsGame.new(StrikeCallsTuning.make_default(), seed_value)


## Advances time to `until`. If `bot`, strikes every real call exactly on time.
func _simulate(game: StrikeCallsGame, from: float, until: float, bot: bool, step: float = STEP) -> float:
	var t := from
	while t < until and not game.run.is_over:
		game.update(t)
		if bot:
			for call: StrikeCall in game.pending_calls():
				if not call.is_feint and t >= call.time:
					game.press(call.zone, call.time)
		t += step
	return t


func test_perfect_bot_at_low_frame_rate() -> void:
	var game := _game()
	_simulate(game, 0.0, 90.0, true, 0.1)
	assert_eq(game.run.misses, 0)


func test_perfect_bot_never_misses_and_climbs_tiers() -> void:
	var game := _game()
	_simulate(game, 0.0, 90.0, true)
	assert_eq(game.run.misses, 0)
	assert_true(game.run.tier >= 6, "should reach tier 6 in 90 s, got %d" % game.run.tier)
	assert_true(game.get_bpm() >= 80.0)
	assert_true(game.run.score > 0.0)


func test_idle_player_runs_out_of_lives() -> void:
	var game := _game()
	_simulate(game, 0.0, 60.0, false)
	assert_true(game.run.is_over)
	assert_eq(game.run.hits, 0)


func test_no_calls_during_count_in() -> void:
	var game := _game()
	game.update(3.5)  # 75 BPM: count-in beats at 0.8..3.2 s, first call at 4.0 s, shown from 3.2 s
	var calls := game.pending_calls()
	assert_eq(calls.size(), 1)
	assert_almost_eq(calls[0].time, 4.0)


func test_good_vs_perfect_timing() -> void:
	var game := _game()
	game.update(3.5)
	var call: StrikeCall = game.pending_calls()[0]
	game.press(call.zone, call.time + 0.1)  # outside perfect, inside good
	assert_eq(call.result, StrikeCall.Result.GOOD)


func test_wrong_zone_is_a_miss() -> void:
	var game := _game()
	game.update(3.5)
	var call: StrikeCall = game.pending_calls()[0]
	var wrong := (call.zone + 1) % 4 as StrikeCall.Zone
	game.press(wrong, call.time)
	assert_eq(game.run.misses, 1)


func test_tier_ramp_is_smooth() -> void:
	# Each tier asks for at most ~25% more calls per second than the one before.
	var tuning := StrikeCallsTuning.make_default()
	for tier in range(2, 12):
		var ratio := tuning.tier_params(tier).call_rate() / tuning.tier_params(tier - 1).call_rate()
		assert_true(ratio <= 1.26, "tier %d jumps %.2fx" % [tier, ratio])


func test_pattern_controls_calls() -> void:
	var t := StrikeCallsTier.make(60.0, "x.", 4, 0.0)
	assert_true(t.has_call(0))
	assert_false(t.has_call(1))
	assert_true(t.has_call(2))


func test_strikes_during_count_in_are_ignored() -> void:
	var game := _game()
	game.update(1.0)
	game.press(StrikeCall.Zone.HIGH, 1.0)
	assert_eq(game.run.misses, 0)


func test_hitting_a_feint_is_a_miss() -> void:
	var tuning := StrikeCallsTuning.make_default()
	tuning.tiers[0].feint_chance = 1.0
	var game := StrikeCallsGame.new(tuning, 7)
	game.update(3.5)
	var call: StrikeCall = game.pending_calls()[0]
	assert_true(call.is_feint)
	game.press(call.zone, call.time)
	assert_eq(call.result, StrikeCall.Result.MISS)
	assert_eq(game.run.misses, 1)


func test_ignored_feint_is_avoided_without_penalty() -> void:
	var tuning := StrikeCallsTuning.make_default()
	tuning.tiers[0].feint_chance = 1.0
	var game := StrikeCallsGame.new(tuning, 7)
	game.update(3.5)
	var call: StrikeCall = game.pending_calls()[0]
	game.update(call.time + 0.2)
	assert_eq(call.result, StrikeCall.Result.AVOIDED)
	assert_eq(game.run.misses, 0)


func test_lead_in_delays_the_first_beat() -> void:
	var t := load("res://data/minigames/strike_calls.tres") as StrikeCallsTuning
	var g := StrikeCallsGame.new(t, 1, 1.2)
	var beats: Array[int] = []
	g.beat.connect(func(i: int) -> void: beats.append(i))
	g.update(1.2 + g.beat_length() - 0.01)
	assert_eq(beats.size(), 0, "quiet during the lead-in")
	g.update(1.2 + g.beat_length() + 0.01)
	assert_eq(beats.size(), 1)

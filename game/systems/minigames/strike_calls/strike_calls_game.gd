class_name StrikeCallsGame
extends RefCounted
## Strike Calls logic (Swordplay minigame). Node-free and time-driven: the scene calls
## update(now) every frame and press(zone, now) on input. Times are seconds since run start.
## See docs/design/minigames/strike-calls.md.
## Rough first pass (D-021): density, centre zone and feints only. No doubles, holds or combos yet.

signal beat(index: int)
signal call_added(call: StrikeCall)
signal call_judged(call: StrikeCall)
## A strike that matched no call (counts as a miss).
signal stray_strike(zone: StrikeCall.Zone)

var tuning: StrikeCallsTuning
var run: MinigameRun

var _rng := RandomNumberGenerator.new()
var _tier: StrikeCallsTier
## Pending calls, oldest first.
var _calls: Array[StrikeCall] = []
## Planned beats that haven't sounded yet.
var _beat_times: PackedFloat64Array = []
var _plan_time: float
var _beats_planned: int = 0
var _beats_sounded: int = 0
var _any_call_planned: bool = false


## seed 0 = random. `lead_in`: extra quiet time before the first beat (a restart inside a
## training session uses it so the player gets their bearings, D-074).
func _init(p_tuning: StrikeCallsTuning, p_seed: int = 0, lead_in: float = 0.0) -> void:
	tuning = p_tuning
	run = MinigameRun.new(tuning.rules)
	if p_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = p_seed
	_tier = tuning.tier_params(1)
	run.tier_changed.connect(_on_tier_changed)
	_plan_time = lead_in + beat_length()


func beat_length() -> float:
	return 60.0 / _tier.bpm


func get_bpm() -> float:
	return _tier.bpm


func pending_calls() -> Array[StrikeCall]:
	return _calls.duplicate()


func update(now: float) -> void:
	if run.is_over:
		return
	# Plan each beat one beat ahead, so calls can be shown early.
	while now >= _plan_time - beat_length():
		_plan_beat(_plan_time)
		_plan_time += beat_length()
	while not _beat_times.is_empty() and now >= _beat_times[0]:
		_beat_times.remove_at(0)
		beat.emit(_beats_sounded)
		_beats_sounded += 1
	# Calls whose window has passed.
	while not _calls.is_empty() and now > _calls[0].time + tuning.good_window:
		var call: StrikeCall = _calls.pop_front()
		if call.is_feint:
			call.result = StrikeCall.Result.AVOIDED
			call_judged.emit(call)
		else:
			call.result = StrikeCall.Result.MISS
			call_judged.emit(call)
			run.record_miss()
			if run.is_over:
				return


func press(zone: StrikeCall.Zone, now: float) -> void:
	if run.is_over or not _any_call_planned:
		return  # ignore strikes during the count-in
	var best: StrikeCall = null
	var best_dt := INF
	for call: StrikeCall in _calls:
		var dt := absf(now - call.time)
		if call.zone == zone and dt <= tuning.good_window and dt < best_dt:
			best = call
			best_dt = dt
	if best == null:
		stray_strike.emit(zone)
		run.record_miss()
		return
	_calls.erase(best)
	if best.is_feint:
		best.result = StrikeCall.Result.MISS
		call_judged.emit(best)
		run.record_miss()
		return
	var perfect := best_dt <= tuning.perfect_window
	best.result = StrikeCall.Result.PERFECT if perfect else StrikeCall.Result.GOOD
	call_judged.emit(best)
	run.record_hit(tuning.points_perfect if perfect else tuning.points_good, perfect)


func _plan_beat(time: float) -> void:
	_beat_times.append(time)
	var index := _beats_planned
	_beats_planned += 1
	if index < tuning.count_in_beats:
		return
	if not _tier.has_call(index - tuning.count_in_beats):
		return
	var call := StrikeCall.new()
	call.time = time
	call.show_time = time - beat_length()
	call.zone = _rng.randi_range(0, _tier.zone_count - 1) as StrikeCall.Zone
	call.is_feint = _rng.randf() < _tier.feint_chance
	_calls.append(call)
	_any_call_planned = true
	call_added.emit(call)


func _on_tier_changed(tier: int) -> void:
	_tier = tuning.tier_params(tier)

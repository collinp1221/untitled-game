class_name SandbagsGame
extends RefCounted
## Swinging Sandbags logic (Footwork minigame, D-042, D-043). Node-free and time-driven: the
## scene calls update(now) every frame and step(dir, now) on input. Times are seconds since start.
## The coach releases waves on a tempo. Every bag in a wave passes the hero's row at the same
## moment. Each wave aims at the hero's lane and always leaves at least one lane open.
## Being in a wave's lane then is a hit. Having just left it is a dodge (a close call if late).
## See docs/design/minigames/swinging-sandbags.md.

enum Result { DODGE, PERFECT, HIT, NONE }

signal pass_resolved(bag: Sandbag, result: Result)
signal wave_planned(time: float, lanes: Array[int])
signal stepped(lane: int)
signal lanes_changed(count: int)

var tuning: SandbagsTuning
var run: MinigameRun
var hero_lane: int
## One bag per lane, index = lane.
var bags: Array[Sandbag] = []

var _rng := RandomNumberGenerator.new()
var _tier: SandbagsTier
var _wave_time: float = INF
var _wave_lanes: Array[int] = []
## lane → last time the hero was in it.
var _last_in_lane: Dictionary[int, float] = {}
var _invulnerable_until: float = -1.0


## seed 0 = random. `lead_in` >= 0 overrides the time before the first wave (a restart
## inside a training session uses a short one, D-074).
func _init(p_tuning: SandbagsTuning, p_seed: int = 0, lead_in: float = -1.0) -> void:
	tuning = p_tuning
	run = MinigameRun.new(tuning.rules)
	if p_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = p_seed
	_tier = tuning.tier_params(1)
	hero_lane = _tier.lanes / 2
	_sync_bags()
	run.tier_changed.connect(_on_tier_changed)
	_plan_wave(lead_in if lead_in >= 0.0 else tuning.start_delay)


func lane_count() -> int:
	return _tier.lanes


func wave_interval() -> float:
	return _tier.wave_interval


func max_gap_distance() -> int:
	return _tier.max_gap_distance


## Extra time a wave gets when its nearest gap is `distance` lanes from the hero.
func extra_time_for_gap(distance: int) -> float:
	return maxi(0, distance - tuning.near_gap_distance) * tuning.extra_time_per_far_lane


## Time and lanes of the next wave.
func next_wave_time() -> float:
	return _wave_time


func next_wave_lanes() -> Array[int]:
	return _wave_lanes.duplicate()


func is_invulnerable(now: float) -> bool:
	return now < _invulnerable_until


## Moves the hero one lane (dir -1 or +1). Steps are instant. Waves due by `now` resolve
## first, so a step is judged at its own time even if a frame came late.
func step(dir: int, now: float) -> void:
	update(now)
	if run.is_over:
		return
	var target := clampi(hero_lane + dir, 0, lane_count() - 1)
	if target == hero_lane:
		return
	_last_in_lane[hero_lane] = now
	hero_lane = target
	stepped.emit(hero_lane)


func update(now: float) -> void:
	while not run.is_over and _wave_time <= now:
		var t := _wave_time
		_resolve_wave(t)
		if run.is_over:
			return
		_plan_wave(t + _tier.wave_interval)


func _resolve_wave(t: float) -> void:
	var lanes := _wave_lanes.duplicate()
	for lane: int in lanes:
		var bag := bags[lane]
		bag.last_pass = t
		bag.next_pass = INF
	for lane: int in lanes:
		if run.is_over:
			return
		_resolve(bags[lane], t)


func _resolve(bag: Sandbag, t: float) -> void:
	if bag.lane == hero_lane:
		if is_invulnerable(t):
			pass_resolved.emit(bag, Result.NONE)
			return
		_invulnerable_until = t + tuning.invulnerable_after_hit
		pass_resolved.emit(bag, Result.HIT)
		run.record_miss()
		return
	var since := t - float(_last_in_lane.get(bag.lane, -INF))
	if since <= tuning.perfect_window:
		pass_resolved.emit(bag, Result.PERFECT)
		run.record_hit(tuning.points_perfect, true)
	elif since <= tuning.dodge_window:
		pass_resolved.emit(bag, Result.DODGE)
		run.record_hit(tuning.points_dodge)
	else:
		pass_resolved.emit(bag, Result.NONE)


## Plans the next wave: one bag aimed at the hero's lane, plus random others. Its nearest open
## lane is within the tier's max_gap_distance of the hero. Far gaps get extra time.
## `t` is the earliest time (the tempo); a far gap pushes the wave later.
func _plan_wave(t: float) -> void:
	var count := clampi(_rng.randi_range(_tier.min_bags, _tier.max_bags), 1, lane_count() - 1)
	var near: Array[int] = []
	for l in lane_count():
		if l != hero_lane and absi(l - hero_lane) <= _tier.max_gap_distance:
			near.append(l)
	var gap: int = near[_rng.randi_range(0, near.size() - 1)]
	var others: Array[int] = []
	for l in lane_count():
		if l != hero_lane and l != gap:
			others.append(l)
	# Fisher-Yates with our own RNG, so runs are reproducible from the seed.
	for i in range(others.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := others[i]
		others[i] = others[j]
		others[j] = tmp
	# Random fill: other open lanes may sit nearer than the chosen gap. Extra time follows
	# the actual nearest gap.
	var lanes: Array[int] = [hero_lane]
	lanes.append_array(others.slice(0, count - 1))
	var extra := extra_time_for_gap(_gap_distance(lanes))
	_set_wave(t + extra, lanes, extra)


## Distance from the hero to the nearest lane the wave leaves open.
func _gap_distance(lanes: Array[int]) -> int:
	var best := lane_count()
	for l in lane_count():
		if not lanes.has(l):
			best = mini(best, absi(l - hero_lane))
	return best


## Sets the next wave directly (also used by tests). `extra` lengthens the swing-in.
func _set_wave(t: float, lanes: Array[int], extra: float = 0.0) -> void:
	for l: int in _wave_lanes:
		bags[l].next_pass = INF
	_wave_time = t
	_wave_lanes = lanes.duplicate()
	var swing := minf(tuning.swing_time, _tier.wave_interval * 0.9) + extra
	for l: int in lanes:
		bags[l].next_pass = t
		bags[l].swing = swing
		bags[l].extra_time = extra
	wave_planned.emit(t, _wave_lanes.duplicate())


## One bag per lane.
func _sync_bags() -> void:
	while bags.size() < _tier.lanes:
		bags.append(Sandbag.new(bags.size()))


func _on_tier_changed(tier: int) -> void:
	var old_lanes := lane_count()
	_tier = tuning.tier_params(tier)
	_sync_bags()
	if _tier.lanes != old_lanes:
		lanes_changed.emit(_tier.lanes)


## Simple perfect bot (scene autoplay and tests): if the hero's lane will be hit soon,
## step (all the way) to the nearest lane that stays clear. Returns the lanes moved (0 = none).
func autoplay_step(now: float, lookahead: float = 0.3) -> int:
	update(now)
	if run.is_over or not _lane_threatened(hero_lane, now, lookahead):
		return 0
	for dist in range(1, lane_count()):
		for dir: int in [-1, 1]:
			var l := hero_lane + dir * dist
			if l >= 0 and l < lane_count() and not _lane_threatened(l, now, lookahead):
				for i in dist:
					step(dir, now)
				return dir * dist
	return 0


func _lane_threatened(lane: int, now: float, lookahead: float) -> bool:
	return _wave_lanes.has(lane) and _wave_time >= now and _wave_time - now <= lookahead

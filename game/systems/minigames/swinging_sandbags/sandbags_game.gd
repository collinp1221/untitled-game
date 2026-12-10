class_name SandbagsGame
extends RefCounted
## Swinging Sandbags logic (Footwork minigame, D-042). Node-free and time-driven: the scene
## calls update(now) every frame and step(dir, now) on input. Times are seconds since start.
## Each lane's bag passes the hero's row once per period. Being in its lane then is a hit.
## Having stood there within dodge_window (and left) is a dodge. Camping in a quiet lane earns nothing.
## See docs/design/minigames/swinging-sandbags.md.

enum Result { DODGE, PERFECT, HIT, NONE }

signal pass_resolved(bag: Sandbag, result: Result)
signal stepped(lane: int)
signal lanes_changed(count: int)

var tuning: SandbagsTuning
var run: MinigameRun
var hero_lane: int
var bags: Array[Sandbag] = []

var _rng := RandomNumberGenerator.new()
var _tier: SandbagsTier
## lane → last time the hero was in it (now, while standing there).
var _last_in_lane: Dictionary[int, float] = {}
var _invulnerable_until: float = -1.0
var _now: float = 0.0


## seed 0 = random.
func _init(p_tuning: SandbagsTuning, p_seed: int = 0) -> void:
	tuning = p_tuning
	run = MinigameRun.new(tuning.rules)
	if p_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = p_seed
	_tier = tuning.tier_params(1)
	hero_lane = _tier.lanes / 2
	for lane in _tier.lanes:
		_add_bag(lane, tuning.start_delay + lane * 0.9 + _rng.randf_range(0.0, 0.6))
	run.tier_changed.connect(_on_tier_changed)


func lane_count() -> int:
	return _tier.lanes


func is_invulnerable(now: float) -> bool:
	return now < _invulnerable_until


## Moves the hero one lane (dir -1 or +1). Steps are instant. Passes due by `now`
## resolve first, so a step is judged at its own time even if a frame came late.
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
	_now = now
	while not run.is_over:
		var bag := _next_bag()
		if bag == null or bag.next_pass > now:
			return
		# Record the pass first: resolving it can change tier, which reschedules every bag.
		bag.last_pass = bag.next_pass
		bag.last_lanes = bag.lanes()
		_resolve(bag, bag.next_pass)
		_schedule(bag, bag.next_pass + bag.period)


## The bag that passes next (earliest), or null.
func _next_bag() -> Sandbag:
	var best: Sandbag = null
	for b: Sandbag in bags:
		if best == null or b.next_pass < best.next_pass:
			best = b
	return best


func _resolve(bag: Sandbag, t: float) -> void:
	if bag.hits_lane(hero_lane):
		if is_invulnerable(t):
			pass_resolved.emit(bag, Result.NONE)
			return
		_invulnerable_until = t + tuning.invulnerable_after_hit
		pass_resolved.emit(bag, Result.HIT)
		run.record_miss()
		return
	# Most recent time the hero stood in any lane this bag hits.
	var last := -INF
	for l: int in bag.lanes():
		last = maxf(last, float(_last_in_lane.get(l, -INF)))
	var since := t - last
	if since <= tuning.perfect_window:
		pass_resolved.emit(bag, Result.PERFECT)
		run.record_hit(tuning.points_perfect)
	elif since <= tuning.dodge_window:
		pass_resolved.emit(bag, Result.DODGE)
		run.record_hit(tuning.points_dodge)
	else:
		pass_resolved.emit(bag, Result.NONE)


## Sets a bag's next pass, held back while that would block every lane at once.
func _schedule(bag: Sandbag, t: float) -> void:
	bag.next_pass = t
	var guard := 0
	while _blocks_all_lanes(bag) and guard < 50:
		bag.next_pass += tuning.hold_step
		guard += 1


## Would this bag's pass, together with other passes in some fair_window around it, hit every lane?
func _blocks_all_lanes(bag: Sandbag) -> bool:
	var w := tuning.fair_window
	var t := bag.next_pass
	var times: Array[float] = []
	var lanes: Array[Array] = []
	for b: Sandbag in bags:
		if b == bag:
			continue
		if absf(b.last_pass - t) < w:
			times.append(b.last_pass)
			lanes.append(b.last_lanes)
		if b.next_pass != b.last_pass and absf(b.next_pass - t) < w:
			times.append(b.next_pass)
			lanes.append(b.lanes())
	# A window's lane set only changes at pass times, so try every window that starts
	# at a pass in [t - w, t], plus the one starting at t.
	var starts: Array[float] = [t]
	for pt: float in times:
		if pt <= t and pt >= t - w:
			starts.append(pt)
	for s: float in starts:
		var hit: Dictionary[int, bool] = {}
		for l: int in bag.lanes():
			hit[l] = true
		for i in times.size():
			if times[i] >= s and times[i] <= s + w:
				for l: int in lanes[i]:
					hit[l] = true
		if hit.size() >= lane_count():
			return true
	return false


func _add_bag(lane: int, first_pass: float) -> Sandbag:
	var bag := Sandbag.new(lane, _roll_period(), first_pass)
	bags.append(bag)
	_schedule(bag, first_pass)
	return bag


func _roll_period() -> float:
	return _rng.randf_range(_tier.period_min, _tier.period_max)


func _on_tier_changed(tier: int) -> void:
	var old_lanes := lane_count()
	_tier = tuning.tier_params(tier)
	for bag: Sandbag in bags:
		bag.period = _roll_period()
		bag.side_swinger = bag.lane < _tier.lanes - 1 and _rng.randf() < _tier.side_swinger_chance
	for bag: Sandbag in bags:
		_schedule(bag, bag.next_pass)  # side-swingers may now overlap other passes
	for lane in range(old_lanes, _tier.lanes):
		_add_bag(lane, _now + 1.5 + _rng.randf_range(0.0, 1.0))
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
	for b: Sandbag in bags:
		if b.hits_lane(lane) and b.next_pass >= now and b.next_pass - now <= lookahead:
			return true
	return false

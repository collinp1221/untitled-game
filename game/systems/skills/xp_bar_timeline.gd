class_name XpBarTimeline
extends RefCounted
## Pacing for one animated XP bar: maps time since the bar started to bar progress
## (level + fill). Each full bar fills faster than the one before, so many level-ups
## accelerate into a rush; the whole level-up part is capped, so 1,000 levels still
## take a few seconds. The last partial bar eases out. Pure logic, tested headless.

const FIRST_FILL := 0.7  # seconds for the first full bar  # TODO(tuning)
const ACCEL := 0.8  # each next full bar takes this times as long  # TODO(tuning)
const MIN_FILL := 0.07  # fastest a bar fills before the cap squeezes it  # TODO(tuning)
const MAX_LEVEL_UP_TIME := 4.0  # all level-ups together  # TODO(tuning)
## Bars at the start keep their pace when the cap squeezes the rest.
const KEPT_BARS := 3
const LAST_FILL := 0.8  # seconds for a whole final partial bar  # TODO(tuning)
const MIN_LAST := 0.25

var start: float
var end: float
## Segment i ends at progress floor(start) + i + 1 (the last one ends at `end`).
var _durations: Array[float] = []
var _from: Array[float] = []
var _to: Array[float] = []
## Index of the final partial bar (eased), or -1.
var _tail := -1


func _init(p_start: float, p_end: float) -> void:
	start = p_start
	end = maxf(p_end, p_start)
	var level := floori(start)
	var last_level := floori(end)
	var p := start
	var i := 0
	while level < last_level:
		# A full (or first partial) bar up to the next level.
		var span := (level + 1) - p
		_add(p, level + 1, maxf(MIN_FILL, FIRST_FILL * pow(ACCEL, i)) * span)
		p = level + 1
		level += 1
		i += 1
	_squeeze()
	if end > p or _durations.is_empty():
		_tail = _durations.size()
		_add(p, end, maxf(MIN_LAST, LAST_FILL * (end - p)))


func _add(from: float, to: float, seconds: float) -> void:
	_from.append(from)
	_to.append(to)
	_durations.append(seconds)


## Scales the bars after the first few so the level-ups fit in MAX_LEVEL_UP_TIME.
func _squeeze() -> void:
	var total := 0.0
	var kept := 0.0
	for i in _durations.size():
		total += _durations[i]
		if i < KEPT_BARS:
			kept += _durations[i]
	if total <= MAX_LEVEL_UP_TIME or total - kept <= 0.0:
		return
	var scale := maxf(MAX_LEVEL_UP_TIME - kept, 0.0) / (total - kept)
	for i in range(KEPT_BARS, _durations.size()):
		_durations[i] *= scale


func duration() -> float:
	var total := 0.0
	for d in _durations:
		total += d
	return total


## Bar progress (level + fill) at `t` seconds after the bar started.
func progress_at(t: float) -> float:
	if t <= 0.0:
		return start
	for i in _durations.size():
		if t < _durations[i]:
			var k := t / _durations[i]
			if i == _tail:
				k = 1.0 - pow(1.0 - k, 3.0)  # ease out into the final partial bar
			return lerpf(_from[i], _to[i], k)
		t -= _durations[i]
	return end

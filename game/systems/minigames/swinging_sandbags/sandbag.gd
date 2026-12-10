class_name Sandbag
extends RefCounted
## One swinging sandbag in Swinging Sandbags. It passes the hero's row once per period.

## Leftmost lane it hits. A side-swinger also hits lane + 1.
var lane: int
var side_swinger: bool = false
## Seconds between passes.
var period: float
## Time of the next pass (seconds since run start).
var next_pass: float
## Time of the previous pass (for drawing the swing back).
var last_pass: float = -INF
## Lanes the previous pass covered (a tier change can turn a bag into a side-swinger after it).
var last_lanes: Array[int] = []


func _init(p_lane: int, p_period: float, p_next_pass: float) -> void:
	lane = p_lane
	period = p_period
	next_pass = p_next_pass


func lanes() -> Array[int]:
	var result: Array[int] = [lane]
	if side_swinger:
		result.append(lane + 1)
	return result


func hits_lane(l: int) -> bool:
	return l == lane or (side_swinger and l == lane + 1)


## 0 = just passed, 1 = passing now. For sorting.
func approach(now: float) -> float:
	return clampf(1.0 - (next_pass - now) / period, 0.0, 1.0)


## How far out toward the hero the bag is: 1 at a pass, 0 back at the beam line.
## Swings back for half a period after a pass, waits while held, swings in for half a period.
## Fastest at the pass (like a pendulum at the bottom), so the moment of impact is sharp.
func reach(now: float) -> float:
	var half := period / 2.0
	var since := now - last_pass
	if since < half:
		return pow(1.0 - since / half, 2.0)
	var until := next_pass - now
	if until < half:
		return pow(1.0 - until / half, 2.0)
	return 0.0

class_name Sandbag
extends RefCounted
## One sandbag in Swinging Sandbags, hanging over its lane. The coach releases bags in
## waves: every bag in a wave passes the hero's row at the same moment.

var lane: int
## Time of its next pass (seconds since run start), or INF while it hangs idle.
var next_pass: float = INF
## Time of the previous pass (for drawing the swing back).
var last_pass: float = -INF
## Seconds it takes to swing in (and back out).
var swing: float = 1.0
## Extra warning this pass gets (a far gap, D-045). The scene shows the ring that much earlier.
var extra_time: float = 0.0


func _init(p_lane: int) -> void:
	lane = p_lane


## How far out toward the hero the bag is: 1 at a pass, 0 hanging at the beam line.
## Fastest at the pass (like a pendulum at the bottom), so the moment of impact is sharp.
func reach(now: float) -> float:
	var back := 0.0
	var since := now - last_pass
	if since >= 0.0 and since < swing:
		back = pow(1.0 - since / swing, 2.0)
	var coming := 0.0
	var until := next_pass - now
	if until >= 0.0 and until < swing:
		coming = pow(1.0 - until / swing, 2.0)
	return maxf(back, coming)

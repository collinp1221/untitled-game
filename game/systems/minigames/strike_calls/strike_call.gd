class_name StrikeCall
extends RefCounted
## One called strike in Strike Calls: hit `zone` at `time` (or, for a feint, don't).

enum Zone { HIGH, LEFT, RIGHT, LOW, CENTRE }
enum Result { PENDING, PERFECT, GOOD, MISS, AVOIDED }

## When the strike should land (seconds since run start).
var time: float
## When the call becomes visible (one beat earlier).
var show_time: float
var zone: Zone
var is_feint: bool = false
var result: Result = Result.PENDING

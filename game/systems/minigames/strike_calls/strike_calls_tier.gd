class_name StrikeCallsTier
extends Resource
## Parameters for one difficulty tier of Strike Calls.

@export var bpm: float = 60.0
## Which beats get a call, repeating: "x" = call, "." = rest. "x.x.x.x." = every
## other beat, "x" = every beat. Using 8-beat patterns lets density rise in small steps.
@export var pattern: String = "x"
## 4 = High/Left/Right/Low, 5 adds Centre.
@export_range(1, 5) var zone_count: int = 4
@export_range(0.0, 1.0) var feint_chance: float = 0.0


static func make(p_bpm: float, p_pattern: String, p_zones: int, p_feint: float) -> StrikeCallsTier:
	var t := StrikeCallsTier.new()
	t.bpm = p_bpm
	t.pattern = p_pattern
	t.zone_count = p_zones
	t.feint_chance = p_feint
	return t


## Does the beat at `index` (counted from the first beat after the count-in) get a call?
func has_call(index: int) -> bool:
	if pattern.is_empty():
		return false
	return pattern[index % pattern.length()] == "x"


## Calls per second, for comparing tiers.
func call_rate() -> float:
	if pattern.is_empty():
		return 0.0
	return pattern.count("x") / float(pattern.length()) * bpm / 60.0

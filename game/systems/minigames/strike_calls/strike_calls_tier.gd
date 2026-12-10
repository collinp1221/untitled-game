class_name StrikeCallsTier
extends Resource
## Parameters for one difficulty tier of Strike Calls.

@export var bpm: float = 60.0
## 1 = a call on every beat, 2 = every other beat, ...
@export var call_every_beats: int = 1
## 4 = High/Left/Right/Low, 5 adds Centre.
@export_range(1, 5) var zone_count: int = 4
@export_range(0.0, 1.0) var feint_chance: float = 0.0


static func make(p_bpm: float, p_every: int, p_zones: int, p_feint: float) -> StrikeCallsTier:
	var t := StrikeCallsTier.new()
	t.bpm = p_bpm
	t.call_every_beats = p_every
	t.zone_count = p_zones
	t.feint_chance = p_feint
	return t

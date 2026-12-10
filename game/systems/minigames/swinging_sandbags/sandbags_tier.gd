class_name SandbagsTier
extends Resource
## Parameters for one difficulty tier of Swinging Sandbags.

@export_range(2, 7) var lanes: int = 3
## Each bag's swing period is rolled in this range (rope length).
@export var period_min: float = 3.0
@export var period_max: float = 3.6
## Chance per bag (not in the last lane) of being a side-swinger that hits 2 lanes.
@export_range(0.0, 1.0) var side_swinger_chance: float = 0.0


static func make(p_lanes: int, p_min: float, p_max: float, p_side: float = 0.0) -> SandbagsTier:
	var t := SandbagsTier.new()
	t.lanes = p_lanes
	t.period_min = p_min
	t.period_max = p_max
	t.side_swinger_chance = p_side
	return t

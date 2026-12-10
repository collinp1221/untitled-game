class_name SandbagsTier
extends Resource
## Parameters for one difficulty tier of Swinging Sandbags (D-043).

@export_range(2, 7) var lanes: int = 3
## Seconds between waves (the tempo).
@export var wave_interval: float = 1.6
## Bags per wave are rolled in this range. Always at least one lane is left open.
@export_range(1, 6) var min_bags: int = 1
@export_range(1, 6) var max_bags: int = 1


static func make(p_lanes: int, p_interval: float, p_min: int, p_max: int) -> SandbagsTier:
	var t := SandbagsTier.new()
	t.lanes = p_lanes
	t.wave_interval = p_interval
	t.min_bags = p_min
	t.max_bags = p_max
	return t

class_name SandbagsTuning
extends Resource
## All tuning for Swinging Sandbags. Live values: game/data/minigames/swinging_sandbags.tres.
## make_default() holds the placeholder values the .tres was generated from.
## See docs/design/minigames/swinging-sandbags.md.

@export var rules: MinigameRules
@export var tiers: Array[SandbagsTier] = []
## Beyond the last tier, the wave interval shrinks by this factor per tier...
@export var interval_scale_after_last: float = 0.95
## ...but never below this (time to read the next wave and move).
@export var min_interval: float = 0.7
## Gaps up to this many lanes away get no extra time.
@export var near_gap_distance: int = 2
## A wave whose nearest gap is further than that comes this much later per extra lane, and
## its bags start swinging that much earlier, so there's time to cover the distance. TODO(tuning)
@export var extra_time_per_far_lane: float = 0.25
## Seconds a bag takes to swing in. Capped at 90% of the wave interval.
@export var swing_time: float = 1.0
## A pass through a lane you stood in within this many seconds counts as a dodge.
@export var dodge_window: float = 1.0
## Left the lane within this many seconds before the pass: a perfect dodge.
@export var perfect_window: float = 0.3
@export var points_dodge: float = 5.0
@export var points_perfect: float = 10.0
## No damage for this long after a hit.
@export var invulnerable_after_hit: float = 0.8
## Seconds before the first wave.
@export var start_delay: float = 2.0


## Tier N's parameters (1-based). Beyond the list, the last tier at a faster tempo.
func tier_params(tier: int) -> SandbagsTier:
	assert(not tiers.is_empty(), "SandbagsTuning has no tiers")
	if tier <= tiers.size():
		return tiers[tier - 1]
	var last := tiers[-1]
	var interval := maxf(last.wave_interval * pow(interval_scale_after_last, tier - tiers.size()), min_interval)
	return SandbagsTier.make(last.lanes, interval, last.min_bags, last.max_bags, last.max_gap_distance)


# TODO(tuning): every value here is a placeholder.
static func make_default() -> SandbagsTuning:
	var t := SandbagsTuning.new()
	t.rules = MinigameRules.new()
	t.rules.hits_per_tier = PackedInt32Array([8, 10, 12, 12, 14, 16])
	t.rules.xp_rate = 0.1
	# Speed first, then wider waves, then more lanes, which make the gap harder to find (D-043).
	t.tiers = [
		SandbagsTier.make(3, 1.6, 1, 1),
		SandbagsTier.make(3, 1.3, 1, 1),
		SandbagsTier.make(3, 1.3, 1, 2),
		SandbagsTier.make(3, 1.1, 1, 2),
		SandbagsTier.make(4, 1.1, 2, 3),
		SandbagsTier.make(5, 1.1, 2, 4),
		SandbagsTier.make(5, 1.05, 2, 4, 4),  # far gaps: dash across the yard
	] as Array[SandbagsTier]
	return t

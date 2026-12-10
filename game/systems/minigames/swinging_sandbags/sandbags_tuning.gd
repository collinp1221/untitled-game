class_name SandbagsTuning
extends Resource
## All tuning for Swinging Sandbags. Live values: game/data/minigames/swinging_sandbags.tres.
## make_default() holds the placeholder values the .tres was generated from.
## See docs/design/minigames/swinging-sandbags.md.

@export var rules: MinigameRules
@export var tiers: Array[SandbagsTier] = []
## Beyond the last tier, periods shrink by this factor per tier.
@export var period_scale_after_last: float = 0.95
## Swings never get faster than this (without it, endless tiers shrink periods toward zero).
@export var min_period: float = 1.2
## A pass through a lane you stood in within this many seconds counts as a dodge.
@export var dodge_window: float = 1.0
## Left the lane within this many seconds before the pass: a perfect dodge.
@export var perfect_window: float = 0.3
@export var points_dodge: float = 5.0
@export var points_perfect: float = 10.0
## No damage for this long after a hit.
@export var invulnerable_after_hit: float = 0.8
## Seconds before the first pass.
@export var start_delay: float = 2.0
## Fairness: within any window this long, passes never cover every lane, so there is always
## a lane you can stand in long enough to react. TODO(tuning)
@export var fair_window: float = 0.8
## How long the coach holds a bag back when releasing it would block every lane.
@export var hold_step: float = 0.4


## Tier N's parameters (1-based). Beyond the list, the last tier with shorter periods.
func tier_params(tier: int) -> SandbagsTier:
	assert(not tiers.is_empty(), "SandbagsTuning has no tiers")
	if tier <= tiers.size():
		return tiers[tier - 1]
	var last := tiers[-1]
	var scale := pow(period_scale_after_last, tier - tiers.size())
	return SandbagsTier.make(last.lanes, maxf(last.period_min * scale, min_period),
		maxf(last.period_max * scale, min_period + 0.3), last.side_swinger_chance)


# TODO(tuning): every value here is a placeholder.
static func make_default() -> SandbagsTuning:
	var t := SandbagsTuning.new()
	t.rules = MinigameRules.new()
	t.rules.hits_per_tier = PackedInt32Array([8, 10, 12, 12, 14, 16])
	t.rules.xp_rate = 0.1
	t.tiers = [
		SandbagsTier.make(3, 3.0, 3.6),
		SandbagsTier.make(3, 2.4, 3.0),
		SandbagsTier.make(4, 2.4, 3.0),
		SandbagsTier.make(4, 2.0, 2.6),
		SandbagsTier.make(5, 2.0, 2.6),
		SandbagsTier.make(5, 1.8, 2.4, 0.25),
	] as Array[SandbagsTier]
	return t

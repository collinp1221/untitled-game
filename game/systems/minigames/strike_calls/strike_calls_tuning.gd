class_name StrikeCallsTuning
extends Resource
## All tuning for Strike Calls. The live values are in game/data/minigames/strike_calls.tres.
## make_default() holds the placeholder values the .tres was generated from.

@export var rules: MinigameRules
@export var tiers: Array[StrikeCallsTier] = []
## BPM added per tier beyond the last listed tier.
@export var bpm_step_after_last: float = 6.0
@export var perfect_window: float = 0.05
@export var good_window: float = 0.12
@export var points_perfect: float = 10.0
@export var points_good: float = 5.0
## Beats of drum before the first call.
@export var count_in_beats: int = 4


## Tier N's parameters (1-based). Beyond the list, repeats the last tier with faster BPM.
func tier_params(tier: int) -> StrikeCallsTier:
	assert(not tiers.is_empty(), "StrikeCallsTuning has no tiers")
	if tier <= tiers.size():
		return tiers[tier - 1]
	var last := tiers[-1]
	var extra := tier - tiers.size()
	return StrikeCallsTier.make(last.bpm + bpm_step_after_last * extra,
		last.pattern, last.zone_count, last.feint_chance)


# TODO(tuning): every value here is a placeholder (D-020).
static func make_default() -> StrikeCallsTuning:
	var t := StrikeCallsTuning.new()
	t.rules = MinigameRules.new()
	# Tier 1 is short. Density then rises in small steps at a steady tempo, before
	# tempo and new elements take over (playtest 1: tier 1 was too long and 1→2 too abrupt).
	t.rules.hits_per_tier = PackedInt32Array([8, 10, 10, 12, 12, 14, 16])
	t.tiers = [
		StrikeCallsTier.make(75.0, "x.x.x.x.", 4, 0.0),  # 0.63 calls/s
		StrikeCallsTier.make(75.0, "x.x.x.xx", 4, 0.0),  # 0.78
		StrikeCallsTier.make(75.0, "x.xxx.xx", 4, 0.0),  # 0.94
		StrikeCallsTier.make(75.0, "x.xxxxxx", 4, 0.0),  # 1.09
		StrikeCallsTier.make(75.0, "x", 4, 0.0),         # 1.25
		StrikeCallsTier.make(80.0, "x", 5, 0.0),         # 1.33, centre zone
		StrikeCallsTier.make(85.0, "x", 5, 0.2),         # 1.42, feints
	] as Array[StrikeCallsTier]
	return t

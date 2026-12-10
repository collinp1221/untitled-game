class_name StrikeCallsTuning
extends Resource
## All tuning for Strike Calls. The live values are in game/data/minigames/strike_calls.tres.
## make_default() holds the placeholder values the .tres was generated from.

@export var rules: MinigameRules
@export var tiers: Array[StrikeCallsTier] = []
## BPM added per tier beyond the last listed tier.
@export var bpm_step_after_last: float = 8.0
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
		last.call_every_beats, last.zone_count, last.feint_chance)


# TODO(tuning): every value here is a placeholder (D-020).
static func make_default() -> StrikeCallsTuning:
	var t := StrikeCallsTuning.new()
	t.rules = MinigameRules.new()
	t.tiers = [
		StrikeCallsTier.make(60.0, 2, 4, 0.0),
		StrikeCallsTier.make(70.0, 1, 4, 0.0),
		StrikeCallsTier.make(80.0, 1, 5, 0.0),
		StrikeCallsTier.make(90.0, 1, 5, 0.2),
	] as Array[StrikeCallsTier]
	return t

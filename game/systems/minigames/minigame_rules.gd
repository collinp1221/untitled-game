class_name MinigameRules
extends Resource
## Shared tuning for a training minigame run (D-018): lives, tiers, multiplier, XP rate.
## See docs/design/systems/training-minigames.md.

@export var starting_lives: int = 3  # TODO(tuning)
@export var max_lives: int = 3  # TODO(tuning)
## Regain a lost life on every Nth tier reached (tiers 1+N, 1+2N, ...). 0 = never.
@export var tiers_per_life: int = 3  # TODO(tuning)


## Does reaching `tier` give a life back?
func regains_life_at(tier: int) -> bool:
	return tiers_per_life > 0 and tier > 1 and (tier - 1) % tiers_per_life == 0
## Hits needed to clear each tier (index 0 = tier 1). The last value repeats for later tiers.
@export var hits_per_tier: PackedInt32Array = PackedInt32Array([16])  # TODO(tuning)
## Points per hit are scaled by 1 + tier_value_step * (tier - 1).
@export var tier_value_step: float = 0.5  # TODO(tuning)
## Streak needed for x2, x3, ... After the last entry, one more step every multiplier_step_after_last hits.
@export var multiplier_thresholds: PackedInt32Array = PackedInt32Array([10, 25, 50, 100])  # TODO(tuning)
@export var multiplier_step_after_last: int = 100  # TODO(tuning)
## A perfect hit counts this many times toward the streak (so the multiplier) and the tier.
@export var perfect_weight: int = 2  # TODO(tuning)
## Final score × xp_rate = skill XP.
@export var xp_rate: float = 0.1  # TODO(tuning)


func hits_for_tier(tier: int) -> int:
	if hits_per_tier.is_empty():
		return 0
	return hits_per_tier[mini(tier, hits_per_tier.size()) - 1]


func multiplier_for_streak(streak: int) -> int:
	return 1 + _steps_for_streak(streak)


## Streak after a miss: back to the start of the previous multiplier step.
func streak_after_miss(streak: int) -> int:
	return _streak_for_steps(_steps_for_streak(streak) - 1)


func _steps_for_streak(streak: int) -> int:
	var steps := 0
	for t: int in multiplier_thresholds:
		if streak >= t:
			steps += 1
	if not multiplier_thresholds.is_empty() and multiplier_step_after_last > 0:
		var last: int = multiplier_thresholds[-1]
		if streak >= last:
			steps += floori(float(streak - last) / multiplier_step_after_last)
	return steps


func _streak_for_steps(steps: int) -> int:
	if steps <= 0:
		return 0
	if steps <= multiplier_thresholds.size():
		return multiplier_thresholds[steps - 1]
	return multiplier_thresholds[-1] + (steps - multiplier_thresholds.size()) * multiplier_step_after_last

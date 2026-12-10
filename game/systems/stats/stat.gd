class_name Stat
extends RefCounted
## A numeric stat: base value plus modifiers from any number of sources.
## final = (base + sum FLAT) * (1 + sum PERCENT_ADD) * product(1 + PERCENT_MULT),
## then clamped to `ceiling` (a hard limit, e.g. 60% dodge chance, D-047).
## See docs/design/systems/stats.md.

signal changed

var base: float:
	set(v):
		if v == base:
			return
		base = v
		changed.emit()

## Hard upper limit on the final value. INF = none.
var ceiling: float = INF

var _modifiers: Array[StatModifier] = []


func _init(p_base: float = 0.0) -> void:
	base = p_base


func add_modifier(modifier: StatModifier) -> void:
	_modifiers.append(modifier)
	changed.emit()


## Removes one specific modifier instance. Returns true if it was present.
func remove_modifier(modifier: StatModifier) -> bool:
	var i := _modifiers.find(modifier)
	if i == -1:
		return false
	_modifiers.remove_at(i)
	changed.emit()
	return true


## Removes every modifier applied by `source`. Returns how many were removed.
func remove_modifiers_from(source: StringName) -> int:
	var before := _modifiers.size()
	_modifiers = _modifiers.filter(func(m: StatModifier) -> bool: return m.source != source)
	var removed := before - _modifiers.size()
	if removed > 0:
		changed.emit()
	return removed


func get_modifiers() -> Array[StatModifier]:
	return _modifiers.duplicate()


func get_value() -> float:
	return minf(get_uncapped_value(), ceiling)


## The value before the ceiling (for showing how far past it a stat is).
func get_uncapped_value() -> float:
	var flat := 0.0
	var pct_add := 0.0
	var mult := 1.0
	for m: StatModifier in _modifiers:
		match m.type:
			StatModifier.Type.FLAT:
				flat += m.value
			StatModifier.Type.PERCENT_ADD:
				pct_add += m.value
			StatModifier.Type.PERCENT_MULT:
				mult *= 1.0 + m.value
	return (base + flat) * (1.0 + pct_add) * mult

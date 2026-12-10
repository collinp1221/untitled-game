class_name StatBreakdown
extends RefCounted
## Where a stat's value comes from: base, then each source's contribution per modifier
## type, then the ceiling. Same math as Stat.get_uncapped_value(), kept in step by tests.
## Modifiers from the same source and type are merged (FLAT and PERCENT_ADD sum,
## PERCENT_MULT compounds). See docs/design/systems/stats.md.

var base: float = 0.0
## {source: StringName, value: float}, biggest first.
var flat: Array[Dictionary] = []
var percent_add: Array[Dictionary] = []
## value = the source's combined multiplier minus 1 (0.5 = x1.5).
var percent_mult: Array[Dictionary] = []
var flat_total: float = 0.0
var percent_add_total: float = 0.0
## Product of all PERCENT_MULT factors (1.0 = none).
var mult_total: float = 1.0
var uncapped: float = 0.0
var ceiling: float = INF
var value: float = 0.0


static func of(stat: Stat) -> StatBreakdown:
	var b := StatBreakdown.new()
	b.base = stat.base
	b.ceiling = stat.ceiling
	var flat_by: Dictionary[StringName, float] = {}
	var add_by: Dictionary[StringName, float] = {}
	var mult_by: Dictionary[StringName, float] = {}
	for m: StatModifier in stat.get_modifiers():
		match m.type:
			StatModifier.Type.FLAT:
				flat_by[m.source] = flat_by.get(m.source, 0.0) + m.value
				b.flat_total += m.value
			StatModifier.Type.PERCENT_ADD:
				add_by[m.source] = add_by.get(m.source, 0.0) + m.value
				b.percent_add_total += m.value
			StatModifier.Type.PERCENT_MULT:
				mult_by[m.source] = mult_by.get(m.source, 1.0) * (1.0 + m.value)
				b.mult_total *= 1.0 + m.value
	b.flat = _entries(flat_by, 0.0)
	b.percent_add = _entries(add_by, 0.0)
	b.percent_mult = _entries(mult_by, 1.0)
	b.uncapped = (b.base + b.flat_total) * (1.0 + b.percent_add_total) * b.mult_total
	b.value = minf(b.uncapped, b.ceiling)
	return b


## True when the ceiling is cutting the value down.
func is_capped() -> bool:
	return uncapped > ceiling


static func _entries(by: Dictionary[StringName, float], offset: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for source: StringName in by:
		out.append({"source": source, "value": by[source] - offset})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["value"]) > float(b["value"]))
	return out

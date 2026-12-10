class_name StatBlock
extends RefCounted
## A named set of Stats, e.g. a hero's HP, ATK, DEF.
## See docs/design/systems/stats.md.

signal stat_changed(id: StringName)

var _stats: Dictionary[StringName, Stat] = {}


func add_stat(id: StringName, base: float = 0.0) -> Stat:
	assert(not _stats.has(id), "Duplicate stat: %s" % id)
	var stat := Stat.new(base)
	# Bound method, not a lambda: a lambda capturing self would form a reference cycle and leak.
	stat.changed.connect(_on_stat_changed.bind(id))
	_stats[id] = stat
	return stat


func _on_stat_changed(id: StringName) -> void:
	stat_changed.emit(id)


func has_stat(id: StringName) -> bool:
	return _stats.has(id)


## Returns null if the stat doesn't exist.
func get_stat(id: StringName) -> Stat:
	return _stats.get(id, null)


func get_value(id: StringName) -> float:
	var stat := get_stat(id)
	assert(stat != null, "Unknown stat: %s" % id)
	return stat.get_value() if stat else 0.0


func ids() -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(_stats.keys())
	return out


## Removes every modifier from `source` across all stats. Returns how many were removed.
func remove_modifiers_from(source: StringName) -> int:
	var removed := 0
	for stat: Stat in _stats.values():
		removed += stat.remove_modifiers_from(source)
	return removed

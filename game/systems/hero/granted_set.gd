class_name GrantedSet
extends RefCounted
## A set of ids (traits, abilities, ...), each granted by one or more sources.
## An id stays in the set while at least one source still grants it.

signal changed

var _sources_by_id: Dictionary[StringName, PackedStringArray] = {}


func add(id: StringName, source: StringName) -> void:
	var sources: PackedStringArray = _sources_by_id.get(id, PackedStringArray())
	if source in sources:
		return
	sources.append(source)
	_sources_by_id[id] = sources
	changed.emit()


## Removes everything granted by `source`. Returns how many grants were removed.
func remove_source(source: StringName) -> int:
	var removed := 0
	for id: StringName in _sources_by_id.keys():
		var sources: PackedStringArray = _sources_by_id[id]
		var i := sources.find(source)
		if i == -1:
			continue
		sources.remove_at(i)
		removed += 1
		if sources.is_empty():
			_sources_by_id.erase(id)
		else:
			_sources_by_id[id] = sources
	if removed > 0:
		changed.emit()
	return removed


func has(id: StringName) -> bool:
	return _sources_by_id.has(id)


func ids() -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(_sources_by_id.keys())
	return out


func sources_of(id: StringName) -> PackedStringArray:
	return _sources_by_id.get(id, PackedStringArray())

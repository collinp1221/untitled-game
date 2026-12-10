class_name DropDef
extends Resource
## One possible item drop from an enemy (D-035).

@export var item_id: StringName
@export_range(0.0, 1.0) var chance: float = 0.5
@export var count: int = 1


static func make(p_item: StringName, p_chance: float, p_count: int = 1) -> DropDef:
	var d := DropDef.new()
	d.item_id = p_item
	d.chance = p_chance
	d.count = p_count
	return d

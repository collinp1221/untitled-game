class_name StatGrant
extends Resource
## How much of one stat a skill grants per skill level.
## At skill level N, the skill applies one modifier of `type` with value N * per_level.

@export var stat: StringName
@export var type: StatModifier.Type = StatModifier.Type.FLAT
@export var per_level: float = 1.0


static func make(p_stat: StringName, p_per_level: float, p_type: StatModifier.Type = StatModifier.Type.FLAT) -> StatGrant:
	var g := StatGrant.new()
	g.stat = p_stat
	g.per_level = p_per_level
	g.type = p_type
	return g

class_name StatGrant
extends SkillEffect
## Numeric bonus to one stat. While active, applies one modifier of `type` with
## value flat + per_level * level. Milestone bonuses: per_level = 0, flat = X, min_level = N.

@export var stat: StringName
@export var type: StatModifier.Type = StatModifier.Type.FLAT
@export var per_level: float = 1.0
@export var flat: float = 0.0


static func make(p_stat: StringName, p_per_level: float, p_type: StatModifier.Type = StatModifier.Type.FLAT) -> StatGrant:
	var g := StatGrant.new()
	g.stat = p_stat
	g.per_level = p_per_level
	g.type = p_type
	return g


func get_value(level: int) -> float:
	return flat + per_level * level


func apply(hero: Hero, level: int, source: StringName) -> void:
	var target := hero.stats.get_stat(stat)
	if target == null:
		push_warning("StatGrant for unknown stat %s (source %s)" % [stat, source])
		return
	target.add_modifier(StatModifier.new(type, get_value(level), source))

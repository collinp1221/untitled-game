class_name StatGrant
extends SkillEffect
## Numeric bonus to one stat. While active, applies one modifier of `type` with
## value flat + per_level * level * power. Milestone bonuses: per_level = 0, flat = X, min_level = N.
## `power` is the skill's skill_power:<id> stat (its rank bonus, D-078); 1 for other sources.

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
	var power := 1.0
	var text := String(source)
	if text.begins_with("skill:"):
		var power_id := Hero.skill_power_stat(StringName(text.trim_prefix("skill:")))
		if hero.stats.has_stat(power_id):
			power = hero.stats.get_value(power_id)
	target.add_modifier(StatModifier.new(type, flat + per_level * level * power, source))

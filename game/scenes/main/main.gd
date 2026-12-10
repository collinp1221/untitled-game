extends Control
## Placeholder hub: shows the hero and links to training. Rough until the real
## hub/town exists (D-021). Progress is not saved yet.

const STRIKE_CALLS := "res://scenes/minigames/strike_calls/strike_calls.tscn"

@onready var _label: Label = $Label


func _ready() -> void:
	_label.text = _describe_hero()
	var button := Button.new()
	button.text = "Train Swordplay  (Strike Calls)"
	button.position = Vector2(48, 560)
	button.custom_minimum_size = Vector2(360, 56)
	button.pressed.connect(func() -> void: get_tree().change_scene_to_file(STRIKE_CALLS))
	add_child(button)
	button.grab_focus()


func _describe_hero() -> String:
	var hero: Hero = Game.hero
	var lines: PackedStringArray = ["HERO  (placeholder hub: progress isn't saved yet)", ""]
	for id: StringName in hero.stats.ids():
		lines.append("%-14s %s" % [id, _fmt(hero.stats.get_value(id))])
	lines.append("")
	for id: StringName in hero.skill_ids():
		var s := hero.get_skill(id)
		lines.append("%-10s Lv %d / %d   (%d / %d XP)" % [s.def.display_name, s.level, s.cap, int(s.xp), int(s.def.xp_to_next(s.level))])
	lines.append("")
	lines.append("Traits: %s" % ", ".join(hero.traits.ids()))
	lines.append("Abilities: %s" % ", ".join(hero.abilities.ids()))
	return "\n".join(lines)


func _fmt(v: float) -> String:
	return "%.1f%%" % (v * 100.0) if v < 1.0 and v != 0.0 else str(snappedf(v, 0.01))

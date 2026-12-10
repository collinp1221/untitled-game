extends Control
## Placeholder status screen (Tab from exploration): shows the hero. Rough (D-021).
## Progress is not saved yet.

const STRIKE_CALLS := "res://scenes/minigames/strike_calls/strike_calls.tscn"

@onready var _label: Label = $Label


func _ready() -> void:
	_label.text = _describe_hero()
	var back := _add_button("Back to the world  (Tab / Esc)", Vector2(48, 600))
	back.pressed.connect(_go_back)
	var train := _add_button("Debug: train Swordplay", Vector2(430, 600))
	train.pressed.connect(func() -> void: get_tree().change_scene_to_file(STRIKE_CALLS))
	back.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode in [KEY_TAB, KEY_ESCAPE]:
		_go_back()


func _go_back() -> void:
	get_tree().change_scene_to_file(Game.EXPLORATION_SCENE)


func _add_button(text: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = Vector2(360, 52)
	add_child(b)
	return b


func _describe_hero() -> String:
	var hero: Hero = Game.hero
	var lines: PackedStringArray = ["HERO  (placeholder status screen: progress isn't saved yet)", ""]
	lines.append("Level %d   (%d / %d XP)    HP %d / %d" % [hero.level, int(hero.combat_xp), int(hero.xp_to_next_level()), ceili(hero.hp), ceili(hero.max_hp())])
	lines.append("")
	for id: StringName in hero.stats.ids():
		lines.append("%-14s %s" % [id, _fmt(hero.stats.get_value(id))])
	lines.append("")
	for id: StringName in hero.skill_ids():
		var s := hero.get_skill(id)
		if not s.discovered:
			continue
		lines.append("%-10s Lv %d / %d   (%d / %d XP)" % [s.def.display_name, s.level, s.cap, int(s.xp), int(s.def.xp_to_next(s.level))])
	lines.append("")
	lines.append("Traits: %s" % ", ".join(hero.traits.ids()))
	lines.append("Abilities: %s" % ", ".join(hero.abilities.ids()))
	lines.append("Gold: %d" % Game.world.gold)
	return "\n".join(lines)


func _fmt(v: float) -> String:
	return "%.1f%%" % (v * 100.0) if v < 1.0 and v != 0.0 else str(snappedf(v, 0.01))

extends Control
## Placeholder status screen (Tab from exploration): the hero, plus Save (world map only,
## D-033) and Quit to title. Rough (D-021).

const STRIKE_CALLS := "res://scenes/minigames/strike_calls/strike_calls.tscn"

@onready var _label: Label = $Label
var _save_button: Button
var _status: Label


func _ready() -> void:
	_label.add_theme_font_size_override("font_size", 16)
	_label.text = _describe_hero()
	var back := _add_button("Back to the world  (Tab / Esc)", Vector2(48, 620))
	back.pressed.connect(_go_back)
	_save_button = _add_button("Save (slot %d)" % Game.current_slot, Vector2(420, 620))
	_save_button.pressed.connect(_save)
	var quit := _add_button("Quit to title", Vector2(792, 620))
	quit.pressed.connect(func() -> void: get_tree().change_scene_to_file(Game.TITLE_SCENE))
	var items := _add_button("Items & equipment  (I)", Vector2(48, 560))
	items.pressed.connect(func() -> void: get_tree().change_scene_to_file(Game.INVENTORY_SCENE))
	var train := _add_button("Debug: train Swordplay", Vector2(792, 560))
	train.pressed.connect(func() -> void: get_tree().change_scene_to_file(STRIKE_CALLS))
	_status = Label.new()
	_status.position = Vector2(420, 580)
	add_child(_status)
	if not Game.can_save():
		_save_button.disabled = true
		_status.text = "No save slot (scene run directly)." if Game.current_slot == 0 \
			else "You can only save on the world map."
	back.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode in [KEY_TAB, KEY_ESCAPE]:
		_go_back()


func _go_back() -> void:
	get_tree().change_scene_to_file(Game.EXPLORATION_SCENE)


func _save() -> void:
	var err := Game.save_game()
	_status.text = "Saved to slot %d." % Game.current_slot if err == OK else "Save failed: %s" % error_string(err)


func _add_button(text: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = Vector2(340, 48)
	add_child(b)
	return b


func _describe_hero() -> String:
	var hero: Hero = Game.hero
	var lines: PackedStringArray = ["HERO", ""]
	lines.append("Level %d   (%d / %d XP)    HP %d / %d    Gold %d" % [hero.level, int(hero.combat_xp),
		int(hero.xp_to_next_level()), ceili(hero.hp), ceili(hero.max_hp()), Game.world.gold])
	lines.append("")
	for id: StringName in hero.stats.ids():
		if String(id).begins_with("training_xp"):
			continue
		var stat := hero.stats.get_stat(id)
		var at_ceiling := stat.get_uncapped_value() > stat.ceiling
		lines.append("%-14s %s%s" % [id, _fmt(stat.get_value()), "  (max)" if at_ceiling else ""])
	lines.append("Training XP    x%s" % _fmt(hero.stats.get_value(Hero.TRAINING_XP)))
	lines.append("")
	for id: StringName in hero.skill_ids():
		var s := hero.get_skill(id)
		if not s.discovered:
			continue
		var mult := hero.xp_multiplier(id)
		lines.append("%-16s Lv %d   (%d / %d XP)%s" % [s.def.display_name, s.level, int(s.xp),
			int(s.def.xp_to_next(s.level)), "   XP x%s" % _fmt(mult) if not is_equal_approx(mult, 1.0) else ""])
	lines.append("")
	lines.append("Traits: %s" % ", ".join(hero.traits.ids()))
	lines.append("Abilities: %s" % ", ".join(hero.abilities.ids()))
	return "\n".join(lines)


func _fmt(v: float) -> String:
	return "%.2f%%" % (v * 100.0) if absf(v) < 1.0 and v != 0.0 else str(snappedf(v, 0.01))

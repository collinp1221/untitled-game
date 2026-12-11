extends Control
## Battle scene: rough placeholder presentation (D-021). All rules live in Battle.
## Plays Game.pending_fight, then hands the result back via Game.fight_result.
## Debug args (when run directly): --enemies=wolf+bat (or "wolf,bat")  --autoreturn  --flee (try to flee on the first hero turn)

const TURN_TIME := 0.7  # seconds per turn at x1
const SPEEDS: Array[float] = [1.0, 2.0, 4.0]
const MAX_LOG := 7
const TIMELINE_LEN := 8
const ENEMY_COLORS := {
	&"slime": Color(0.35, 0.8, 0.4), &"bat": Color(0.5, 0.4, 0.6), &"ember_bat": Color(0.95, 0.45, 0.15),
	&"wolf": Color(0.6, 0.6, 0.65), &"stone_warden": Color(0.55, 0.5, 0.45),
	&"bristleback": Color(0.55, 0.38, 0.25), &"sporeling": Color(0.8, 0.75, 0.55),
	&"shellback": Color(0.35, 0.5, 0.45), &"cinderhide": Color(0.75, 0.3, 0.15),
	&"rootwarden": Color(0.3, 0.5, 0.25), &"alpha_wolf": Color(0.45, 0.45, 0.52),
}
const LOG_COLORS := {
	"learn": Color(1.0, 0.85, 0.3), "level_up": Color(1.0, 0.85, 0.3), "victory": Color(0.5, 1.0, 0.5),
	"defeat": Color(1.0, 0.4, 0.4), "focus": Color(0.5, 0.85, 1.0), "riposte": Color(0.5, 0.85, 1.0),
	"dodge": Color(0.7, 0.9, 1.0), "parry": Color(0.7, 0.9, 1.0),
	"fled": Color(0.7, 0.9, 1.0), "flee_failed": Color(1.0, 0.6, 0.4),
	"item": Color(0.5, 0.85, 1.0), "summon": Color(1.0, 0.6, 0.4), "loot": Color(0.9, 0.8, 0.5), "absorb": Color(0.6, 1.0, 0.6), "heal": Color(0.6, 1.0, 0.6),
}

var _battle: Battle
var _log: Array[Dictionary] = []  # {text, color}
var _timer := 0.0
var _speed_index := 0
var _flash: Dictionary[int, float] = {}  # target index → seconds left
var _popups: Array[Dictionary] = []  # {target, text, color, age}
var _auto_return := false
## Hero and skill progress before the fight, for the result screen's XP bars.
var _before: Dictionary = {}
var _result_view: XpGainView
var _result_rect := Rect2()
## Defeat screen (D-051): the best try at this fight before this one (1.0 = none), and
## where the enemy-HP block starts.
var _prev_best := 1.0
var _fight_key := ""


func _ready() -> void:
	var ids: Array[String] = []
	var flee := false
	if Game.pending_fight.has("enemies"):
		ids.assign(Game.pending_fight["enemies"])
	for arg: String in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if arg.begins_with("--enemies=") and ids.is_empty():
			ids.assign(arg.trim_prefix("--enemies=").replace("+", ",").split(",", false))
		elif arg == "--autoreturn":
			_auto_return = true
		elif arg == "--flee":
			flee = true
	if ids.is_empty():
		ids = ["slime", "bat"]
	var defs: Array[EnemyDef] = []
	for id: String in ids:
		var def := EnemyDef.load_by_id(StringName(id))
		if def:
			defs.append(def)
		else:
			push_error("Unknown enemy: %s" % id)
	_before = XpGain.snapshot(Game.hero)
	_battle = Battle.new(Game.hero, defs)
	_battle.allow_flee = Game.pending_fight.get("kind", "") != "guardian"
	_battle.request_flee(flee)
	var names: PackedStringArray = []
	for e: Combatant in _battle.enemies:
		names.append(e.display_name)
	_add_log("Battle! %s" % ", ".join(names), Color.WHITE)


func _process(delta: float) -> void:
	for k: int in _flash.keys():
		_flash[k] -= delta
		if _flash[k] <= 0.0:
			_flash.erase(k)
	for p: Dictionary in _popups:
		p["age"] = float(p["age"]) + delta
	_popups = _popups.filter(func(p: Dictionary) -> bool: return float(p["age"]) < 1.0)
	if _battle.is_over():
		if _result_view == null:
			_show_result()
		if _auto_return and _result_view.is_done():
			_auto_return = false
			get_tree().create_timer(2.0).timeout.connect(_finish)
	else:
		_timer += delta * SPEEDS[_speed_index]
		if _timer >= TURN_TIME:
			_timer = 0.0
			_show(_battle.step())
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if _battle.is_over():
		if _result_view == null:
			return
		if key.keycode in [KEY_SPACE, KEY_ENTER] and not _result_view.is_done():
			_result_view.skip()
		elif key.keycode in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE]:
			_finish()
		return
	if key.keycode == KEY_SPACE:
		_speed_index = (_speed_index + 1) % SPEEDS.size()
	elif key.keycode == KEY_TAB:
		_show(_battle.run_to_end())
	elif key.keycode == KEY_F:
		if not _battle.can_flee():
			_add_log("There's no running from this fight.", Color(1, 1, 1, 0.6))
		elif _battle.flee_pending:
			_battle.request_flee(false)
			_add_log("The hero stands and fights.", Color(1, 1, 1, 0.6))
		else:
			_battle.request_flee()
			_add_log("The hero will try to flee next turn (%d%% chance)." % roundi(_battle.flee_chance() * 100.0),
				Color(0.7, 0.9, 1.0))
	elif key.keycode >= KEY_1 and key.keycode <= KEY_9:
		var abilities := _battle.hero_abilities()
		var items := Game.hero.inventory.consumables()
		var i := key.keycode - KEY_1
		if i < abilities.size():
			if _battle.can_use_focus(abilities[i].id):
				_show(_battle.use_focus(abilities[i].id))
			else:
				_add_log("Not enough Focus for %s." % abilities[i].display_name, Color(1, 1, 1, 0.6))
		elif i - abilities.size() < items.size():
			var item := items[i - abilities.size()]
			if _battle.can_use_item(item.id):
				_show(_battle.use_item(item.id))
			else:
				_add_log("Not enough Focus to use a %s." % item.display_name, Color(1, 1, 1, 0.6))


func _finish() -> void:
	Game.fight_result = {"won": _battle.won(), "fled": _battle.fled(), "gold": int(_battle.rewards.get("gold", 0)),
		"enemy_hp_left": _battle.enemy_hp_left()}
	get_tree().change_scene_to_file(Game.return_scene)


## The combat result screen: victory or defeat, rewards, then every XP bar that moved.
func _show_result() -> void:
	var gains := XpGain.since(Game.hero, _before)
	_fight_key = String(Game.pending_fight.get("key", ""))
	_prev_best = Game.world.best_try(_fight_key)
	_result_view = XpGainView.new()
	var extra := _progress_height()
	var height := 150.0 + extra + maxf(gains.size(), 1) * XpGainView.ROW_HEIGHT + 50.0
	_result_rect = Rect2((size.x - 760.0) / 2.0, maxf((size.y - height) / 2.0, 10.0), 760.0, height)
	_result_view.position = _result_rect.position + Vector2(50, 140 + extra)
	_result_view.size = Vector2(_result_rect.size.x - 100, maxf(gains.size(), 1) * XpGainView.ROW_HEIGHT)
	add_child(_result_view)
	_result_view.play(gains)


## Height of the defeat screen's "how close you got" block (0 after a win).
func _progress_height() -> float:
	return 0.0 if _battle.won() or _battle.fled() else _battle.enemies.size() * 30.0 + 44.0


## On a defeat: each enemy's HP left, then how this try compares with the best one.
func _draw_progress(font: Font, at: Vector2) -> void:
	var width := _result_rect.size.x - 100.0
	var y := at.y
	for e: Combatant in _battle.enemies:
		var share := clampf(e.hp / e.max_hp(), 0.0, 1.0)
		draw_string(font, Vector2(at.x, y + 15), e.display_name, HORIZONTAL_ALIGNMENT_LEFT, 200, 17)
		var bar := Rect2(at.x + 210, y + 2, width - 290, 16)
		draw_rect(bar, Color(0.25, 0.08, 0.08))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)), Color(0.85, 0.3, 0.3))
		draw_string(font, Vector2(at.x, y + 15), _pct(share) + " left", HORIZONTAL_ALIGNMENT_RIGHT, width, 17)
		y += 30.0
	var left := _battle.enemy_hp_left()
	var text := ""
	var color := Color(1, 1, 1, 0.6)
	if not _fight_key.is_empty():
		if _prev_best >= 1.0:
			text = "First try. Train and come back stronger."
		elif left < _prev_best:
			text = "Closer than last time! Best was %s HP left." % _pct(_prev_best)
			color = Color(1.0, 0.86, 0.35)
		else:
			text = "Best try so far: %s HP left." % _pct(_prev_best)
	if not text.is_empty():
		draw_string(font, Vector2(at.x, y + 22), text, HORIZONTAL_ALIGNMENT_CENTER, width, 18, color)


## "35%", or "<1%" for a sliver.
static func _pct(share: float) -> String:
	if share > 0.0 and share < 0.01:
		return "<1%"
	return "%d%%" % ceili(share * 100.0)


func _show(events: Array[Dictionary]) -> void:
	for e: Dictionary in events:
		var type: String = e["type"]
		_add_log(e["text"], LOG_COLORS.get(type, Color.WHITE))
		var target: int = e["target"]
		match type:
			"hit":
				_flash[target] = 0.25
				var element: StringName = e.get("element", &"")
				if e.get("crit", false):
					_popups.append({"target": target, "text": "%d!" % int(e["damage"]), "age": 0.0,
						"color": Color(1.0, 0.85, 0.2), "size": 36})
				else:
					_popups.append({"target": target, "text": str(int(e["damage"])), "age": 0.0,
						"color": Color(1.0, 0.55, 0.2) if element == &"fire" else Color.WHITE})
			"absorb", "item":
				_popups.append({"target": target, "text": "+%d" % int(e["heal"]), "age": 0.0, "color": Color(0.5, 1.0, 0.5)})
			"dodge":
				_popups.append({"target": target, "text": "Dodge", "age": 0.0, "color": Color(0.7, 0.9, 1.0)})
			"parry":
				_popups.append({"target": target, "text": "Parry", "age": 0.0, "color": Color(0.7, 0.9, 1.0)})


func _add_log(text: String, color: Color) -> void:
	_log.append({"text": text, "color": color})
	while _log.size() > MAX_LOG:
		_log.remove_at(0)


# --- drawing ------------------------------------------------------------------

func _unit_pos(index: int) -> Vector2:
	if index == Battle.HERO:
		return Vector2(size.x * 0.25, size.y * 0.45)
	var n := _battle.enemies.size()
	var spacing := minf(130.0, 340.0 / maxf(n - 1, 1))
	return Vector2(size.x * 0.7, size.y * 0.45 + (index - (n - 1) / 2.0) * spacing)


func _draw() -> void:
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.09, 0.12))
	draw_rect(Rect2(0, size.y * 0.6, size.x, size.y * 0.4), Color(0.14, 0.13, 0.16))
	_draw_timeline(font)
	_draw_unit(font, Battle.HERO, _battle.hero_unit, Color.WHITE, 34.0)
	for i in _battle.enemies.size():
		var e := _battle.enemies[i]
		_draw_unit(font, i, e, ENEMY_COLORS.get(e.enemy_def.id, Color(0.8, 0.3, 0.3)), 28.0)
	for p: Dictionary in _popups:
		var age: float = p["age"]
		var pos := _unit_pos(p["target"]) + Vector2(-40, -50 - age * 40.0)
		var c: Color = p["color"]
		c.a = 1.0 - age
		draw_string(font, pos, p["text"], HORIZONTAL_ALIGNMENT_CENTER, 80, int(p.get("size", 26)), c)
	_draw_hud(font)


func _draw_unit(font: Font, index: int, u: Combatant, color: Color, radius: float) -> void:
	var pos := _unit_pos(index)
	if not u.is_alive():
		color = Color(0.3, 0.3, 0.3)
	if _flash.has(index):
		color = Color(1, 0.3, 0.3)
	draw_circle(pos, radius, color)
	draw_circle(pos, radius, Color.BLACK, false, 2.0)
	var bar := Rect2(pos + Vector2(-60, radius + 10), Vector2(120, 10))
	draw_rect(bar, Color(0.25, 0.08, 0.08))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(u.hp / u.max_hp(), 0.0, 1.0), bar.size.y)), Color(0.3, 0.85, 0.35))
	draw_string(font, pos + Vector2(-90, radius + 40), "%s  %d/%d" % [u.display_name, ceili(u.hp), ceili(u.max_hp())],
		HORIZONTAL_ALIGNMENT_CENTER, 180, 16)


func _draw_timeline(font: Font) -> void:
	draw_rect(Rect2(0, 0, size.x, 56), Color(0, 0, 0, 0.5))
	if _battle.is_over():
		return
	draw_string(font, Vector2(16, 34), "Next", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.6))
	var x := 70.0
	for u: Combatant in _battle.preview(TIMELINE_LEN):
		var c: Color = Color.WHITE if u.is_hero else ENEMY_COLORS.get(u.enemy_def.id, Color(0.8, 0.3, 0.3))
		draw_rect(Rect2(x, 12, 110, 32), c.darkened(0.5))
		draw_rect(Rect2(x, 12, 110, 32), c, false, 2.0)
		draw_string(font, Vector2(x, 34), u.display_name, HORIZONTAL_ALIGNMENT_CENTER, 110, 15)
		x += 118.0


func _draw_hud(font: Font) -> void:
	# Focus pips and Focus abilities under the hero.
	var hero_pos := _unit_pos(Battle.HERO)
	var pip_y := hero_pos.y + 100
	draw_string(font, Vector2(hero_pos.x - 90, pip_y + 6), "Focus", HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	for i in _battle.max_focus():
		# Each pip fills like a pie as fractional Focus builds up (D-060).
		var c := Vector2(hero_pos.x - 20 + i * 24, pip_y)
		var fill := clampf(_battle.focus - i, 0.0, 1.0)
		draw_circle(c, 8, Color(0.25, 0.25, 0.3))
		if fill >= 0.999:
			draw_circle(c, 8, Color(0.4, 0.8, 1.0))
		elif fill > 0.0:
			var pts := PackedVector2Array([c])
			for k in 25:
				var ang := -PI / 2.0 + TAU * fill * k / 24.0
				pts.append(c + Vector2(cos(ang), sin(ang)) * 8.0)
			draw_colored_polygon(pts, Color(0.4, 0.8, 1.0, 0.75))
	var abilities := _battle.hero_abilities()
	var options: Array[Dictionary] = []
	for a: AbilityDef in abilities:
		options.append({"text": "%s (%d Focus)" % [a.display_name, a.focus_cost], "usable": _battle.can_use_focus(a.id)})
	for item: ItemDef in Game.hero.inventory.consumables():
		options.append({"text": "%s ×%d (%d Focus)" % [item.display_name, Game.hero.inventory.count(item.id), Battle.ITEM_FOCUS_COST],
			"usable": _battle.can_use_item(item.id)})
	for i in options.size():
		draw_string(font, Vector2(hero_pos.x - 90, pip_y + 34 + i * 22), "%d: %s" % [i + 1, options[i]["text"]],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 1.0 if options[i]["usable"] else 0.4))
	# Log.
	var log_top := size.y - 24 * MAX_LOG - 20
	draw_rect(Rect2(0, log_top, size.x, size.y - log_top), Color(0, 0, 0, 0.55))
	for i in _log.size():
		draw_string(font, Vector2(16, log_top + 26 + i * 24), _log[i]["text"], HORIZONTAL_ALIGNMENT_LEFT,
			size.x - 32, 17, _log[i]["color"])
	# Controls / result.
	var flee := "F: Flee (%d%%)" % roundi(_battle.flee_chance() * 100.0) if _battle.can_flee() else "Can't Flee"
	if _battle.flee_pending:
		flee = "Fleeing Next Turn (F: Cancel)"
	var hint := "Space: Speed x%d    Tab: Skip to End    1-%d: Focus Actions    %s" % [
		int(SPEEDS[_speed_index]), options.size(), flee]
	if _battle.is_over():
		_draw_result(font)
		return
	draw_string(font, Vector2(size.x - 16 - 760, 84), hint, HORIZONTAL_ALIGNMENT_RIGHT, 760, 15, Color(1, 1, 1, 0.7))


func _draw_result(font: Font) -> void:
	if _result_view == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.45))
	var r := _result_rect
	draw_rect(r, Color(0.05, 0.05, 0.07, 0.92))
	draw_rect(r, Color(1, 1, 1, 0.15), false, 2.0)
	var won := _battle.won()
	var title := "VICTORY" if won else ("ESCAPED" if _battle.fled() else "DEFEAT")
	var title_color := Color(0.5, 1, 0.5) if won else (Color(0.7, 0.9, 1.0) if _battle.fled() else Color(1, 0.4, 0.4))
	draw_string(font, r.position + Vector2(0, 62), title, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 48, title_color)
	var line := "The hero falls. Nothing is learned from a lost fight."
	if _battle.fled():
		line = "You got away. No rewards, and nothing learned."
	if won:
		line = "+%d XP    +%d gold" % [int(_battle.rewards.get("xp", 0.0)), int(_battle.rewards.get("gold", 0))]
		var items: Dictionary = _battle.rewards.get("items", {})
		if not items.is_empty():
			var parts: PackedStringArray = []
			for item_name: String in items:
				parts.append("%s ×%d" % [item_name, items[item_name]] if int(items[item_name]) > 1 else item_name)
			line += "    Found: %s" % ", ".join(parts)
	draw_string(font, r.position + Vector2(20, 104), line, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 40, 20,
		Color(1, 1, 1, 0.85))
	if not won and not _battle.fled():
		_draw_progress(font, r.position + Vector2(50, 140))
	var hint := "Space: Skip" if not _result_view.is_done() else "Space / Enter: Continue"
	draw_string(font, r.position + Vector2(0, r.size.y - 22), hint, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 18,
		Color(1, 1, 1, 0.7))

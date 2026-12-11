class_name XpGainView
extends Control
## Animated XP bars for a result screen (training and combat). Plays a list of XpGain
## one bar after another: each bar fills, every level-up flashes, pops the level, rings
## a rising note and throws sparks; milestones and the end of a bar play a fanfare.
## A rank-up (D-078) pauses the bar, flashes, shows a banner and recolors the bar.
## Pacing comes from XpBarTimeline. The parent forwards "skip" input (skip()).

signal finished

const ROW_HEIGHT := 96.0
const BAR_Y := 34.0
const BAR_HEIGHT := 20.0
const PRE_DELAY := 0.15  # TODO(tuning)
const GAP := 0.3  # between bars  # TODO(tuning)
## Semitones for consecutive level-ups (major pentatonic), held at the top once reached.
const NOTES: Array[int] = [0, 2, 4, 7, 9, 12, 14, 16, 19]
const DING_SPACING := 0.055
const TICK_SPACING := 0.07
const HERO_COLOR := Color(1.0, 0.78, 0.3)
const SKILL_COLOR := Color(0.35, 0.75, 1.0)
const GOLD := Color(1.0, 0.86, 0.35)
## How long a rank-up holds its bar, and how long its banner shows.
const RANK_HOLD := 0.9  # TODO(tuning)
const BANNER_TIME := 1.6  # TODO(tuning)

var _gains: Array[XpGain] = []
var _timelines: Array[XpBarTimeline] = []
var _starts: Array[float] = []
## Per bar: {level, progress, ups, pop (time of the last level-up), milestones (shown count), done,
## held (seconds paused for rank-ups so far)}.
var _rows: Array[Dictionary] = []
var _t := 0.0
var _end_time := 0.0
var _done := false
var _last_ding := -10.0
var _last_tick := -10.0
## {pos, vel, age, color}
var _sparks: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
## The latest rank-up: {text, color, row, t}; empty when none.
var _banner: Dictionary = {}

var _ding: AudioStreamPlayer
var _fanfare: AudioStreamPlayer
var _tick: AudioStreamPlayer


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ding = _make_player(SfxSynth.ding(), -4.0)
	_fanfare = _make_player(SfxSynth.fanfare(), -2.0)
	_tick = _make_player(SfxSynth.tick(), -12.0)


func _make_player(stream: AudioStream, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	p.max_polyphony = 6
	add_child(p)
	return p


## Starts animating `gains` (an empty list finishes at once).
func play(gains: Array[XpGain]) -> void:
	_gains = gains
	_timelines.clear()
	_starts.clear()
	_rows.clear()
	_sparks.clear()
	_banner = {}
	_t = 0.0
	_done = false
	var at := PRE_DELAY
	for g: XpGain in gains:
		var tl := XpBarTimeline.new(g.start_progress(), g.end_progress())
		_timelines.append(tl)
		_starts.append(at)
		at += tl.duration() + GAP
		_rows.append({"level": g.from_level, "progress": g.start_progress(), "ups": 0, "pop": -10.0,
			"milestones": 0, "done": false, "held": 0.0})
	_end_time = at
	if gains.is_empty():
		_finish()


func is_done() -> bool:
	return _done


## Jumps every bar to its end (one fanfare if anything leveled).
func skip() -> void:
	if _done:
		return
	_t = _end_time
	_update_rows(true)
	for row: Dictionary in _rows:
		if int(row["ups"]) > 0:
			_fanfare.play()
			break
	_finish()


## Height the bars need.
func content_height() -> float:
	return maxf(_gains.size(), 1) * ROW_HEIGHT


func _finish() -> void:
	_done = true
	finished.emit()


func _process(delta: float) -> void:
	if not _done:
		_t += delta
		_update_rows(false)
		if _t >= _end_time:
			_finish()
	for s: Dictionary in _sparks:
		s["age"] = float(s["age"]) + delta
		s["vel"] = (s["vel"] as Vector2) + Vector2(0, 700) * delta
		s["pos"] = (s["pos"] as Vector2) + (s["vel"] as Vector2) * delta
	_sparks = _sparks.filter(func(s: Dictionary) -> bool: return float(s["age"]) < 0.7)
	queue_redraw()


func _update_rows(quiet: bool) -> void:
	for i in _rows.size():
		var row := _rows[i]
		var local := _t - _starts[i] - float(row["held"])
		if _t < _starts[i]:
			continue
		# Never backwards: while a rank-up holds the bar, local time catches up first.
		var p := maxf(_timelines[i].progress_at(maxf(local, 0.0)), float(row["progress"]))
		var moved := p > float(row["progress"])
		row["progress"] = p
		var level := floori(p + 0.000001)
		var old: int = row["level"]
		if level > old:
			row["ups"] = int(row["ups"]) + level - old
			row["level"] = level
			row["pop"] = _t
			if not quiet:
				_burst(i)
				if _t - _last_ding >= DING_SPACING:
					_last_ding = _t
					var note: int = NOTES[mini(int(row["ups"]) - 1, NOTES.size() - 1)]
					_ding.pitch_scale = pow(2.0, note / 12.0)
					_ding.play()
		elif moved and not quiet and _t - _last_tick >= TICK_SPACING:
			_last_tick = _t
			_tick.pitch_scale = 1.0 + (p - floorf(p)) * 0.5
			_tick.play()
		var shown: int = row["milestones"]
		var stones := _gains[i].milestones
		var rank_up := -1
		while shown < stones.size() and int(stones[shown]["level"]) <= level:
			if int(stones[shown].get("rank", 0)) > 0:
				rank_up = shown
			shown += 1
			if not quiet:
				_fanfare.play()
		if rank_up >= 0 and not quiet:
			_rank_up(i, stones[rank_up])
		row["milestones"] = shown
		if local >= _timelines[i].duration() and not row["done"]:
			row["done"] = true
			if not quiet and int(row["ups"]) > 0:
				_fanfare.play()


## A rank-up: hold this bar (and push later bars back), banner, flash, a second fanfare.
func _rank_up(i: int, stone: Dictionary) -> void:
	var r: int = stone["rank"]
	var ranks := SkillRanks.get_default()
	_banner = {"text": "%s  —  %s!" % [_gains[i].label.to_upper(), ranks.rank_name(r).to_upper()],
		"sub": stone["text"], "color": ranks.rank_color(r, GOLD), "row": i, "t": _t}
	_rows[i]["held"] = float(_rows[i]["held"]) + RANK_HOLD
	for j in range(i + 1, _starts.size()):
		_starts[j] += RANK_HOLD
	_end_time += RANK_HOLD
	_fanfare.pitch_scale = 1.0
	_fanfare.play()
	for k in 3:
		_burst(i)


func _burst(row: int) -> void:
	if _sparks.size() > 160:
		return
	var origin := Vector2(size.x, row * ROW_HEIGHT + BAR_Y + BAR_HEIGHT / 2.0)
	var color := _bar_color(row, int(_rows[row]["level"]))
	for k in 8:
		_sparks.append({"pos": origin, "age": 0.0,
			"vel": Vector2(_rng.randf_range(-260.0, 120.0), _rng.randf_range(-420.0, -80.0)),
			"color": color.lerp(Color.WHITE, _rng.randf_range(0.2, 0.8))})


# --- drawing ------------------------------------------------------------------

func _draw() -> void:
	var font := get_theme_default_font()
	if _gains.is_empty():
		draw_string(font, Vector2(0, 30), "No XP gained.", HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color(1, 1, 1, 0.6))
		return
	for i in _gains.size():
		_draw_row(font, i)
	_draw_banner(font)
	for s: Dictionary in _sparks:
		var c: Color = s["color"]
		var life := 1.0 - float(s["age"]) / 0.7
		c.a = life
		draw_circle(s["pos"], 2.0 + 3.0 * life, c)
		draw_circle(s["pos"], 1.5 + 1.0 * life, Color(1, 1, 1, life))


func _draw_row(font: Font, i: int) -> void:
	var g := _gains[i]
	var row := _rows[i]
	var y := i * ROW_HEIGHT
	var started := _t >= _starts[i]
	var alpha := 1.0 if started else 0.45
	var since_pop := _t - float(row["pop"])
	var pop := exp(-since_pop * 9.0)  # 1 right at a level-up, fading fast (text pops)
	var flash := exp(-since_pop * 18.0)  # shorter, for the bar itself
	var level: int = row["level"]
	var base := _bar_color(i, level)
	var ups: int = row["ups"]
	# Name and level (the level number pops on each level-up).
	var name_text := "%s" % g.label
	draw_string(font, Vector2(0, y + 24), name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1, alpha))
	var name_w := font.get_string_size(name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var rank_name := SkillRanks.get_default().rank_name(g.rank_at(level))
	var lv_text := "Lv %d" % level + ("  %s" % rank_name if not rank_name.is_empty() else "")
	var lv_pos := Vector2(name_w + 18, y + 24)
	var lv_color := Color.WHITE.lerp(GOLD, minf(pop * 1.5 + (0.6 if ups > 0 else 0.0), 1.0))
	lv_color.a = alpha
	_draw_scaled(font, lv_text, lv_pos, 22, 1.0 + 0.6 * pop, lv_color)
	# Levels gained, right-aligned, growing a little with the count.
	if ups > 0:
		var up_text := "+%d LEVEL%s" % [ups, "S" if ups > 1 else ""]
		var up_size := 20 + mini(ups, 40) / 4
		var w := font.get_string_size(up_text, HORIZONTAL_ALIGNMENT_LEFT, -1, up_size).x
		_draw_scaled(font, up_text, Vector2(size.x - w, y + 24), up_size, 1.0 + 0.35 * pop, GOLD, w)
	# The bar.
	var bar := Rect2(0, y + BAR_Y, size.x, BAR_HEIGHT)
	draw_rect(bar, Color(0.08, 0.08, 0.1, 0.9 * alpha))
	var p: float = row["progress"]
	var fill := p - floorf(p)
	var fill_color := base.lerp(Color.WHITE, clampf(flash * 1.2, 0.0, 1.0))
	fill_color.a = alpha
	if fill > 0.0:
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * fill, bar.size.y)), fill_color)
		# Bright leading edge.
		var head := bar.position.x + bar.size.x * fill
		draw_rect(Rect2(head - 3, bar.position.y - 2, 3, bar.size.y + 4), Color(1, 1, 1, 0.9 * alpha))
	# Level-up flash over the whole bar, and a glow that swells around it.
	if flash > 0.02:
		draw_rect(bar, Color(1, 1, 1, 0.35 * flash))
	if pop > 0.02:
		draw_rect(bar.grow(3.0 + 6.0 * pop), Color(base.r, base.g, base.b, 0.7 * pop), false, 2.0)
	draw_rect(bar, Color(1, 1, 1, 0.25 * alpha), false, 1.0)
	# What the levels so far grant, and milestones crossed.
	var parts: PackedStringArray = []
	for s: Dictionary in g.stat_gains(level):
		parts.append(_fmt_gain(s))
	var line := "   ".join(parts)
	var shown: int = row["milestones"]
	if shown > 0:
		# Unlocks, plus only the latest rank reached (earlier ranks had their banner).
		var stones: PackedStringArray = []
		var last_rank := -1
		for k in shown:
			if int(g.milestones[k].get("rank", 0)) > 0:
				last_rank = k
		for k in shown:
			if int(g.milestones[k].get("rank", 0)) == 0 or k == last_rank:
				stones.append(g.milestones[k]["text"])
		draw_string(font, Vector2(0, y + BAR_Y + BAR_HEIGHT + 44), "   ".join(stones), HORIZONTAL_ALIGNMENT_LEFT,
			size.x, 18, GOLD)
	if not line.is_empty():
		draw_string(font, Vector2(0, y + BAR_Y + BAR_HEIGHT + 22), line, HORIZONTAL_ALIGNMENT_LEFT, size.x, 16,
			Color(0.6, 1.0, 0.6, alpha))


## Skill bars take their rank's color (D-078); the hero bar stays gold.
func _bar_color(i: int, level: int) -> Color:
	var g := _gains[i]
	if g.is_hero:
		return HERO_COLOR
	return SkillRanks.get_default().rank_color(g.rank_at(level), SKILL_COLOR)


## The rank-up banner across the bar's row, plus a full-view flash as it appears.
func _draw_banner(font: Font) -> void:
	if _banner.is_empty():
		return
	var age := _t - float(_banner["t"])
	if age > BANNER_TIME:
		return
	var fade := clampf((BANNER_TIME - age) / 0.4, 0.0, 1.0)
	var flash := exp(-age * 8.0)
	if flash > 0.02:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.3 * flash))
	var color: Color = _banner["color"]
	var y := int(_banner["row"]) * ROW_HEIGHT + 2.0
	var grow := 1.0 + 0.25 * exp(-age * 7.0)
	draw_rect(Rect2(-12, y, size.x + 24, ROW_HEIGHT - 8), Color(0.04, 0.04, 0.06, 0.88 * fade))
	draw_rect(Rect2(-12, y, size.x + 24, ROW_HEIGHT - 8), Color(color, fade), false, 3.0)
	var title: String = _banner["text"]
	var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
	_draw_scaled(font, title, Vector2((size.x - tw) / 2.0, y + 42), 34, grow, Color(color, fade))
	draw_string(font, Vector2(0, y + 74), _banner["sub"], HORIZONTAL_ALIGNMENT_CENTER, size.x, 20,
		Color(1, 1, 1, 0.9 * fade))


## Draws text scaled around its left middle (or its right middle when `right_width` > 0,
## for right-aligned text), so it grows in place.
func _draw_scaled(font: Font, text: String, pos: Vector2, font_size: int, scale: float, color: Color,
		right_width: float = 0.0) -> void:
	var anchor := pos + Vector2(right_width, -font_size * 0.35)
	draw_set_transform(anchor, 0.0, Vector2(scale, scale))
	draw_string(font, pos - anchor, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
	draw_set_transform(Vector2.ZERO)


static func _fmt_gain(s: Dictionary) -> String:
	var stat: StringName = s["stat"]
	var d: float = s["delta"]
	if bool(s["percent"]):  # a PERCENT_ADD / PERCENT_MULT grant: a fraction of the stat
		return "%s%% %s" % [("+" if d >= 0.0 else "") + StatFormat.num(d * 100.0), StatFormat.stat_name(stat)]
	return "%s %s" % [StatFormat.delta(stat, d), StatFormat.stat_name(stat)]

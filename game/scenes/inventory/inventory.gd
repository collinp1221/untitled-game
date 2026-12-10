extends Control
## Inventory screen (I from exploration, or from the status screen). Rough (D-021).
## Equipment has its own slot panel, separate from the bag grid (D-039). Cells show
## item sprites once items have them (ItemDef.icon); placeholders until then.
## Keys: arrows move, Tab switches slots/bag, Enter equips / unequips / uses, Esc or I: back.
## Mouse: click selects, double-click acts.

const CELL := 72.0
const GAP := 8.0
const COLS := 8
const MIN_BAG_CELLS := 32
const SLOT_ORIGIN := Vector2(48, 96)
const SLOT_STEP := 96.0
const BAG_ORIGIN := Vector2(430, 96)
const SLOT_NAMES := {&"weapon": "Weapon", &"armor": "Armor", &"accessory1": "Accessory", &"accessory2": "Accessory"}

enum Area { SLOTS, BAG }

var _area := Area.BAG
var _slot_index := 0
var _bag_index := 0
## Bag contents: {piece: GearPiece} or {id: StringName}.
var _bag: Array[Dictionary] = []
var _status := ""


func _ready() -> void:
	# Debug (scene run directly): --sample fills the bag so the layout can be checked.
	if (OS.get_cmdline_user_args() + OS.get_cmdline_args()).has("--sample"):
		for id: StringName in [&"iron_sword", &"ember_blade", &"leather_armor", &"duelists_ring", &"ember_charm"]:
			_inv().add(ItemDef.load_by_id(id))
		_inv().add(ItemDef.load_by_id(&"potion"), 3)
		_inv().add(ItemDef.load_by_id(&"wolf_pelt"), 5)
		_inv().gear[2].upgrade = 3
	_rebuild()
	if _bag.is_empty():
		_area = Area.SLOTS


func _process(_delta: float) -> void:
	queue_redraw()


func _inv() -> Inventory:
	return Game.hero.inventory


func _rebuild() -> void:
	_bag.clear()
	for p: GearPiece in _inv().bag_gear():
		_bag.append({"piece": p})
	for id: StringName in _inv().stack_ids():
		_bag.append({"id": id})
	_bag_index = clampi(_bag_index, 0, maxi(_bag.size() - 1, 0))


# --- input --------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	if mouse and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
		_click(mouse.position, mouse.double_click)
		return
	var key := event as InputEventKey
	if key == null or not key.pressed:
		return
	match key.keycode:
		KEY_ESCAPE, KEY_I:
			if not key.echo:
				get_tree().change_scene_to_file(Game.EXPLORATION_SCENE)
		KEY_TAB:
			_area = Area.SLOTS if _area == Area.BAG else Area.BAG
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if not key.echo:
				_act()
		KEY_UP, KEY_W:
			_move(Vector2i.UP)
		KEY_DOWN, KEY_S:
			_move(Vector2i.DOWN)
		KEY_LEFT, KEY_A:
			_move(Vector2i.LEFT)
		KEY_RIGHT, KEY_D:
			_move(Vector2i.RIGHT)


func _move(dir: Vector2i) -> void:
	if _area == Area.SLOTS:
		if dir == Vector2i.RIGHT:
			_area = Area.BAG
		elif dir.y != 0:
			_slot_index = clampi(_slot_index + dir.y, 0, Inventory.SLOTS.size() - 1)
		return
	if dir == Vector2i.LEFT and _bag_index % COLS == 0:
		_area = Area.SLOTS
		return
	var next := _bag_index + dir.x + dir.y * COLS
	if next >= 0 and next < _bag.size():
		_bag_index = next


func _click(pos: Vector2, double: bool) -> void:
	for i in Inventory.SLOTS.size():
		if _slot_rect(i).has_point(pos):
			_area = Area.SLOTS
			_slot_index = i
			if double:
				_act()
			return
	for i in _bag.size():
		if _bag_rect(i).has_point(pos):
			_area = Area.BAG
			_bag_index = i
			if double:
				_act()
			return


func _act() -> void:
	var hero := Game.hero
	if _area == Area.SLOTS:
		var slot := Inventory.SLOTS[_slot_index]
		var piece: GearPiece = _inv().equipped.get(slot, null)
		if piece:
			_inv().unequip(slot, hero)
			_status = "Unequipped %s." % piece.display_name()
		_rebuild()
		return
	if _bag.is_empty():
		return
	var entry := _bag[_bag_index]
	if entry.has("piece"):
		var piece: GearPiece = entry["piece"]
		if _inv().equip(piece, hero, _preferred_slot(piece)):
			_status = "Equipped %s." % piece.display_name()
	else:
		var def := ItemDef.load_by_id(entry["id"])
		if def and def.kind == ItemDef.Kind.CONSUMABLE:
			var healed := _inv().use(def.id, hero)
			_status = "Recovered %d HP." % int(healed) if healed >= 0.0 else "Can't use that."
		else:
			_status = "Materials are used by the smith."
	_rebuild()


## The selected slot if the piece fits it (so you can choose which accessory slot), else auto.
func _preferred_slot(piece: GearPiece) -> StringName:
	var selected := Inventory.SLOTS[_slot_index]
	return selected if Inventory.slots_for(piece.def).has(selected) else &""


# --- drawing ------------------------------------------------------------------------

func _slot_rect(i: int) -> Rect2:
	return Rect2(SLOT_ORIGIN + Vector2(0, i * SLOT_STEP), Vector2(CELL, CELL))


func _bag_rect(i: int) -> Rect2:
	return Rect2(BAG_ORIGIN + Vector2((i % COLS) * (CELL + GAP), (i / COLS) * (CELL + GAP)), Vector2(CELL, CELL))


func _draw() -> void:
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.13, 0.12, 0.15))
	draw_string(font, Vector2(48, 50), "INVENTORY", HORIZONTAL_ALIGNMENT_LEFT, -1, 28)
	draw_string(font, Vector2(48, 84), "EQUIPPED", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.6))
	draw_string(font, Vector2(BAG_ORIGIN.x, 84), "BAG", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.6))
	var focused_slot := Inventory.SLOTS[_slot_index]
	# Equipment slots
	for i in Inventory.SLOTS.size():
		var slot := Inventory.SLOTS[i]
		var rect := _slot_rect(i)
		var piece: GearPiece = _inv().equipped.get(slot, null)
		_draw_cell(rect, _area == Area.SLOTS and i == _slot_index, false)
		var name_text := "(empty)"
		if piece:
			ItemIcon.draw(self, rect, piece.def, font)
			name_text = piece.display_name()
		draw_string(font, rect.position + Vector2(CELL + 14, 26), SLOT_NAMES[slot].to_upper(),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1, 0.55))
		draw_string(font, rect.position + Vector2(CELL + 14, 52), name_text, HORIZONTAL_ALIGNMENT_LEFT, 260, 18,
			Color.WHITE if piece else Color(1, 1, 1, 0.4))
	# Bag grid (cells that fit the focused slot are highlighted while slots are focused)
	var cells := maxi(MIN_BAG_CELLS, ceili(_bag.size() / float(COLS)) * COLS)
	for i in cells:
		var rect := _bag_rect(i)
		var fits := false
		if i < _bag.size() and _area == Area.SLOTS and _bag[i].has("piece"):
			fits = Inventory.slots_for((_bag[i]["piece"] as GearPiece).def).has(focused_slot)
		_draw_cell(rect, _area == Area.BAG and i == _bag_index, fits)
		if i >= _bag.size():
			continue
		var entry := _bag[i]
		if entry.has("piece"):
			var piece: GearPiece = entry["piece"]
			ItemIcon.draw(self, rect, piece.def, font)
			if piece.upgrade > 0:
				draw_string(font, rect.position + Vector2(6, 18), "+%d" % piece.upgrade, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.9, 0.4))
		else:
			var def := ItemDef.load_by_id(entry["id"])
			if def:
				ItemIcon.draw(self, rect, def, font)
			draw_string(font, rect.position + Vector2(0, CELL - 8), "×%d" % _inv().count(entry["id"]),
				HORIZONTAL_ALIGNMENT_RIGHT, CELL - 8, 14)
	_draw_details(font)
	draw_string(font, Vector2(48, 690), "Arrows: move   Tab: slots / bag   Enter: equip / unequip / use   Esc or I: back",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.55))


func _draw_cell(rect: Rect2, focused: bool, highlight: bool) -> void:
	draw_rect(rect, Color(0.2, 0.19, 0.23))
	var border := Color(1, 1, 1, 0.15)
	if highlight:
		border = Color(0.5, 0.85, 1.0, 0.8)
	if focused:
		border = Color(1, 0.85, 0.35)
	draw_rect(rect, border, false, 3.0 if focused else 1.5)


func _draw_details(font: Font) -> void:
	var top := 440.0
	var lines: PackedStringArray = []
	var piece: GearPiece = null
	var def: ItemDef = null
	if _area == Area.SLOTS:
		piece = _inv().equipped.get(Inventory.SLOTS[_slot_index], null)
	elif not _bag.is_empty():
		var entry := _bag[_bag_index]
		piece = entry.get("piece", null)
		if entry.has("id"):
			def = ItemDef.load_by_id(entry["id"])
	if piece:
		def = piece.def
	if def:
		lines.append("%s   (%s)" % [piece.display_name() if piece else def.display_name, ItemDef.Kind.keys()[def.kind].capitalize()])
		if not def.description.is_empty():
			lines.append(def.description)
		if piece:
			lines.append(", ".join(piece.describe_effects()))
			# Compare with what's equipped where this would go.
			if not _inv().is_equipped(piece):
				var slot := _preferred_slot(piece)
				if slot == &"":
					slot = Inventory.slots_for(def)[0]
				var current: GearPiece = _inv().equipped.get(slot, null)
				if current:
					lines.append("Equipped now: %s (%s)" % [current.display_name(), ", ".join(current.describe_effects())])
	for i in lines.size():
		draw_string(font, Vector2(BAG_ORIGIN.x, top + 28 + i * 24), lines[i], HORIZONTAL_ALIGNMENT_LEFT, 800, 17,
			Color.WHITE if i == 0 else Color(1, 1, 1, 0.8))
	var h := Game.hero
	var stats := "HP %d/%d   ATK %d   DEF %d   SPD %d   Fire resist %d%%   Gold %d" % [
		ceili(h.hp), ceili(h.max_hp()), int(h.stats.get_value(&"atk")), int(h.stats.get_value(&"def")),
		int(h.stats.get_value(&"spd")), roundi(h.stats.get_value(&"fire_resist") * 100.0), Game.world.gold]
	draw_string(font, Vector2(48, 640), stats, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	if not _status.is_empty():
		draw_string(font, Vector2(48, 612), _status, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 0.85, 0.35))

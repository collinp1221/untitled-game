extends Control
## Inventory & equipment screen (I from exploration, or from the status screen). Rough (D-021).
## Enter: equip / unequip gear, or use a potion. Esc / I: back.

var _list: ItemList
var _info: Label
var _status: Label
## One entry per list row: {piece: GearPiece} or {id: StringName}.
var _rows: Array[Dictionary] = []


func _ready() -> void:
	var title := Label.new()
	title.text = "INVENTORY"
	title.position = Vector2(48, 28)
	title.add_theme_font_size_override("font_size", 28)
	add_child(title)
	_list = ItemList.new()
	_list.position = Vector2(48, 80)
	_list.size = Vector2(520, 520)
	_list.item_activated.connect(_activate)
	_list.item_selected.connect(_on_selected)
	add_child(_list)
	_info = Label.new()
	_info.position = Vector2(610, 80)
	_info.size = Vector2(620, 460)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_info)
	_status = Label.new()
	_status.position = Vector2(610, 560)
	add_child(_status)
	var hint := Label.new()
	hint.text = "Enter: equip / unequip / use    Esc or I: back"
	hint.position = Vector2(48, 640)
	hint.modulate = Color(1, 1, 1, 0.6)
	add_child(hint)
	_refresh(0)
	_list.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode in [KEY_ESCAPE, KEY_I]:
		get_tree().change_scene_to_file(Game.EXPLORATION_SCENE)


func _refresh(select: int) -> void:
	var inv := Game.hero.inventory
	_list.clear()
	_rows.clear()
	for piece: GearPiece in inv.gear:
		var slot := _slot_of(piece)
		_list.add_item(("[%s] " % slot.capitalize() if slot != "" else "") + piece.display_name())
		_rows.append({"piece": piece})
	var ids := inv.stacks.keys()
	ids.sort()
	for id: StringName in ids:
		var def := ItemDef.load_by_id(id)
		_list.add_item("%s ×%d" % [def.display_name if def else String(id), inv.count(id)])
		_rows.append({"id": id})
	if _rows.size() > 0:
		select = clampi(select, 0, _rows.size() - 1)
		_list.select(select)
		_on_selected(select)
	else:
		_info.text = _hero_summary()


func _on_selected(index: int) -> void:
	var row := _rows[index]
	var lines: PackedStringArray = []
	if row.has("piece"):
		var piece: GearPiece = row["piece"]
		lines.append(piece.display_name())
		lines.append(ItemDef.Kind.keys()[piece.def.kind].capitalize())
		lines.append("")
		lines.append(piece.def.description)
		lines.append_array(piece.describe_effects())
	else:
		var def := ItemDef.load_by_id(row["id"])
		if def:
			lines.append(def.display_name)
			lines.append(ItemDef.Kind.keys()[def.kind].capitalize())
			lines.append("")
			lines.append(def.description)
	lines.append("")
	lines.append(_hero_summary())
	_info.text = "\n".join(lines)


func _activate(index: int) -> void:
	var row := _rows[index]
	var inv := Game.hero.inventory
	if row.has("piece"):
		var piece: GearPiece = row["piece"]
		var slot := _slot_of(piece)
		if slot != "":
			inv.unequip(StringName(slot), Game.hero)
			_status.text = "Unequipped %s." % piece.display_name()
		elif inv.equip(piece, Game.hero):
			_status.text = "Equipped %s." % piece.display_name()
	else:
		var def := ItemDef.load_by_id(row["id"])
		if def and def.kind == ItemDef.Kind.CONSUMABLE:
			var healed := inv.use(def.id, Game.hero)
			_status.text = "Recovered %d HP." % int(healed) if healed >= 0.0 else "Can't use that."
		else:
			_status.text = "Materials are used by the smith."
	_refresh(index)


func _slot_of(piece: GearPiece) -> String:
	var inv := Game.hero.inventory
	for s: StringName in inv.equipped:
		if inv.equipped[s] == piece:
			return String(s)
	return ""


func _hero_summary() -> String:
	var h := Game.hero
	return "HP %d/%d   ATK %d   DEF %d   SPD %d   Fire resist %d%%   Gold %d" % [
		ceili(h.hp), ceili(h.max_hp()), int(h.stats.get_value(&"atk")), int(h.stats.get_value(&"def")),
		int(h.stats.get_value(&"spd")), roundi(h.stats.get_value(&"fire_resist") * 100.0), Game.world.gold]

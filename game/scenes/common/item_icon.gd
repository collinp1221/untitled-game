class_name ItemIcon
extends RefCounted
## Draws an item's icon into a rect: its sprite if it has one, otherwise a placeholder
## (kind-colored tile with the name's initials). Presentation only.

const KIND_COLORS := {
	ItemDef.Kind.WEAPON: Color(0.75, 0.35, 0.3),
	ItemDef.Kind.ARMOR: Color(0.35, 0.5, 0.75),
	ItemDef.Kind.ACCESSORY: Color(0.75, 0.6, 0.25),
	ItemDef.Kind.CONSUMABLE: Color(0.35, 0.7, 0.45),
	ItemDef.Kind.MATERIAL: Color(0.5, 0.45, 0.4),
}


static func draw(canvas: CanvasItem, rect: Rect2, def: ItemDef, font: Font) -> void:
	if def.icon:
		canvas.draw_texture_rect(def.icon, rect.grow(-4), false)
		return
	var c: Color = KIND_COLORS.get(def.kind, Color.GRAY)
	canvas.draw_rect(rect.grow(-6), c.darkened(0.35))
	canvas.draw_rect(rect.grow(-6), c, false, 2.0)
	var initials := ""
	for word: String in def.display_name.replace("'", "").split(" ", false):
		initials += word.left(1)
	canvas.draw_string(font, Vector2(rect.position.x, rect.get_center().y + 8), initials.left(2).to_upper(),
		HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 22, Color.WHITE)

class_name MapMarker
extends RefCounted
## Something placed on a map tile: a door, enemy, chest, NPC, ...
## Defined in a map file's [markers] section as `<char> = <kind> <args...> [hidden]`.
## See docs/design/systems/exploration.md for the kinds.

## Kinds you bump into instead of stepping onto.
const BLOCKING_KINDS: PackedStringArray = ["enemy", "elite", "guardian", "npc", "sign", "trainer", "inn", "chest", "shrine", "shop", "smith"]

var symbol: String
var kind: String
var args: PackedStringArray = []
## Invisible until found by searching.
var hidden: bool = false
var pos: Vector2i


## Parses a definition like "door start_town @" or "shrine swordplay 5 hidden".
static func from_definition(p_symbol: String, definition: String) -> MapMarker:
	var m := MapMarker.new()
	m.symbol = p_symbol
	var words := definition.strip_edges().split(" ", false)
	if words.is_empty():
		return m
	m.kind = words[0]
	words.remove_at(0)
	if not words.is_empty() and words[-1] == "hidden":
		m.hidden = true
		words.remove_at(words.size() - 1)
	m.args = words
	return m


func blocks() -> bool:
	return kind in BLOCKING_KINDS


## Free text of npc/sign markers (all args joined).
func text() -> String:
	return " ".join(args)


func arg(i: int, default: String = "") -> String:
	return args[i] if i < args.size() else default

class_name MapData
extends RefCounted
## A parsed map: terrain grid, markers and settings. Maps are ASCII text files in
## game/data/maps/<id>.map. Format:
##
##   [map]
##   name = Overworld
##   ground = .              # terrain under marker tiles
##   fog = true              # unexplored tiles stay dark
##   encounter_rate = 0.08   # chance of a random encounter per step
##   encounters = bat, slime
##
##   [markers]
##   T = door start_town @   # <char> = <kind> <args...> [hidden]
##
##   [grid]
##   ~~~~~...
##
## Lines starting with ';' are comments outside [grid]. See docs/design/systems/exploration.md.

var id: String
var display_name: String
var ground: String = "."
var fog: bool = false
var encounter_rate: float = 0.0
var encounters: PackedStringArray = []
## The player may save while on this map (only the world map, D-033).
var allow_save: bool = false
var width: int = 0
var height: int = 0
## Terrain rows. Marker tiles hold `ground`.
var rows: PackedStringArray = []
var markers: Array[MapMarker] = []
## Problems found while parsing. Empty means valid.
var errors: PackedStringArray = []


static func parse(p_id: String, text: String) -> MapData:
	var m := MapData.new()
	m.id = p_id
	m.display_name = p_id
	var section := ""
	var definitions: Dictionary[String, String] = {}
	var grid: PackedStringArray = []
	for raw: String in text.replace("\r", "").split("\n"):
		var line := raw.strip_edges(false, true)
		var trimmed := line.strip_edges()
		if trimmed.begins_with("[") and trimmed.ends_with("]") and trimmed.length() > 2:
			section = trimmed.substr(1, trimmed.length() - 2)
			continue
		if section == "grid":
			if not trimmed.is_empty():
				grid.append(line)
			continue
		if trimmed.is_empty() or trimmed.begins_with(";"):
			continue
		var eq := trimmed.find("=")
		if eq < 1:
			m.errors.append("Bad line in [%s]: %s" % [section, trimmed])
			continue
		var key := trimmed.substr(0, eq).strip_edges()
		var value := trimmed.substr(eq + 1).strip_edges()
		match section:
			"map":
				m._set_setting(key, value)
			"markers":
				if key.length() != 1:
					m.errors.append("Marker symbol must be one character: '%s'" % key)
				elif Terrain.is_known(key):
					m.errors.append("Marker symbol '%s' is already a terrain character" % key)
				else:
					definitions[key] = value
			_:
				m.errors.append("Line outside a known section: %s" % trimmed)
	m._build_grid(grid, definitions)
	return m


func _set_setting(key: String, value: String) -> void:
	match key:
		"name":
			display_name = value
		"ground":
			ground = value
		"fog":
			fog = value == "true"
		"encounter_rate":
			encounter_rate = value.to_float()
		"save":
			allow_save = value == "true"
		"encounters":
			for e: String in value.split(",", false):
				encounters.append(e.strip_edges())
		_:
			errors.append("Unknown map setting: %s" % key)


func _build_grid(grid: PackedStringArray, definitions: Dictionary[String, String]) -> void:
	height = grid.size()
	if height == 0:
		errors.append("Empty grid")
		return
	width = grid[0].length()
	if not Terrain.is_known(ground):
		errors.append("Unknown ground terrain '%s'" % ground)
	for y in height:
		var row := grid[y]
		if row.length() != width:
			errors.append("Row %d has length %d, expected %d" % [y, row.length(), width])
			row = row.rpad(width, ground).substr(0, width)
		var terrain := ""
		for x in width:
			var c := row[x]
			if definitions.has(c):
				var marker := MapMarker.from_definition(c, definitions[c])
				marker.pos = Vector2i(x, y)
				markers.append(marker)
				terrain += ground
			elif Terrain.is_known(c):
				terrain += c
			else:
				errors.append("Unknown character '%s' at %d,%d" % [c, x, y])
				terrain += ground
		rows.append(terrain)


func in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < width and p.y < height


func terrain_at(p: Vector2i) -> String:
	return rows[p.y][p.x] if in_bounds(p) else ""


func is_walkable(p: Vector2i) -> bool:
	return in_bounds(p) and Terrain.is_walkable(terrain_at(p))


## All markers on a tile (usually zero or one).
func markers_at(p: Vector2i) -> Array[MapMarker]:
	var out: Array[MapMarker] = []
	for m: MapMarker in markers:
		if m.pos == p:
			out.append(m)
	return out


## The first marker with this symbol, or null.
func find_symbol(symbol: String) -> MapMarker:
	for m: MapMarker in markers:
		if m.symbol == symbol:
			return m
	return null
